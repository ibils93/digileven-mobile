import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../providers/kinerja_provider.dart';

class KinerjaScreen extends ConsumerStatefulWidget {
  const KinerjaScreen({super.key});

  @override
  ConsumerState<KinerjaScreen> createState() => _KinerjaScreenState();
}

class _KinerjaScreenState extends ConsumerState<KinerjaScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = ref.read(authProvider);
      final taId = authState.user?.taId ?? authState.user?.tenantId ?? 'active';
      ref.read(kinerjaProvider.notifier).setTaId(taId);

      ref.listen<KinerjaState>(kinerjaProvider, (previous, next) {
        if (next.successMessage != null && next.successMessage!.isNotEmpty) {
          AppSnackbar.showSuccess(context, next.successMessage!);
          ref.read(kinerjaProvider.notifier).clearSuccessMessage();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(kinerjaProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.kinerjaTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              ref.read(kinerjaProvider.notifier).showAddForm();
            },
          ),
        ],
      ),
      body: state.showForm
          ? _KinerjaForm(state: state)
          : _KinerjaList(state: state),
    );
  }
}

class _KinerjaList extends ConsumerWidget {
  final KinerjaState state;

  const _KinerjaList({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.journals.isEmpty) {
      return const Center(child: Text('Belum ada jurnal kinerja'));
    }

    return Column(
      children: [
        // View Mode Toggle
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _ViewModeChip(
                label: AppStrings.kinerjaHarian,
                selected: state.viewMode == 'harian',
                onTap: () {
                  ref.read(kinerjaProvider.notifier).setViewMode('harian');
                },
              ),
              const SizedBox(width: 8),
              _ViewModeChip(
                label: AppStrings.kinerjaMingguan,
                selected: state.viewMode == 'mingguan',
                onTap: () {
                  ref.read(kinerjaProvider.notifier).setViewMode('mingguan');
                },
              ),
              const SizedBox(width: 8),
              _ViewModeChip(
                label: AppStrings.kinerjaBulanan,
                selected: state.viewMode == 'bulanan',
                onTap: () {
                  ref.read(kinerjaProvider.notifier).setViewMode('bulanan');
                },
              ),
            ],
          ),
        ),

        // Journals List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: state.journals.length,
            itemBuilder: (context, index) {
              final journal = state.journals[index];
              final category = KinerjaCategory.all.firstWhere(
                (c) => c.value == journal.kategori,
                orElse: () => KinerjaCategory.all.last,
              );

              return Card(
                child: ListTile(
                  leading: Text(
                    category.icon,
                    style: const TextStyle(fontSize: 24),
                  ),
                  title: Text(
                    journal.judul,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(category.label),
                      if (journal.durasiMenit != null)
                        Text('${journal.durasiMenit} menit'),
                    ],
                  ),
                  trailing: journal.isAutoSync
                      ? const Chip(
                          label: Text(
                            AppStrings.kinerjaAutoSync,
                            style: TextStyle(fontSize: 10),
                          ),
                          backgroundColor: AppColors.info,
                        )
                      : PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'delete') {
                              ref
                                  .read(kinerjaProvider.notifier)
                                  .deleteJournal(journal.id);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete, color: AppColors.error),
                                  SizedBox(width: 8),
                                  Text('Hapus'),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ViewModeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ViewModeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _KinerjaForm extends ConsumerWidget {
  final KinerjaState state;

  const _KinerjaForm({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kategori
          const Text(
            AppStrings.kinerjaKategori,
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: KinerjaCategory.all.map((cat) {
              final isSelected = state.selectedKategori == cat.value;
              return ChoiceChip(
                label: Text('${cat.icon} ${cat.label}'),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    ref
                        .read(kinerjaProvider.notifier)
                        .updateKategori(cat.value);
                  }
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Judul
          const Text(
            AppStrings.kinerjaJudul,
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Masukkan judul kegiatan...',
            ),
            onChanged: (value) {
              ref.read(kinerjaProvider.notifier).updateJudul(value);
            },
          ),
          const SizedBox(height: 16),

          // Deskripsi
          const Text(
            AppStrings.kinerjaDeskripsi,
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Deskripsi kegiatan...',
            ),
            onChanged: (value) {
              ref.read(kinerjaProvider.notifier).updateDeskripsi(value);
            },
          ),
          const SizedBox(height: 16),

          // Durasi
          const Text(
            AppStrings.kinerjaDurasi,
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: state.durasiMenit.toDouble(),
                  min: 15,
                  max: 240,
                  divisions: 15,
                  label: '${state.durasiMenit} menit',
                  onChanged: (value) {
                    ref
                        .read(kinerjaProvider.notifier)
                        .updateDurasi(value.round());
                  },
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${state.durasiMenit} m',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Refleksi
          const Text(
            AppStrings.kinerjaRefleksi,
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Catatan refleksi (opsional)...',
            ),
            onChanged: (value) {
              ref.read(kinerjaProvider.notifier).updateRefleksi(value);
            },
          ),
          const SizedBox(height: 24),

          // Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ref.read(kinerjaProvider.notifier).hideForm();
                  },
                  child: const Text(AppStrings.cancel),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: state.isSubmitting
                      ? null
                      : () {
                          ref.read(kinerjaProvider.notifier).submit();
                        },
                  child: state.isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(AppStrings.kinerjaSave),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
