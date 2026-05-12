import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';

class AttendanceHistoryScreen extends ConsumerStatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  ConsumerState<AttendanceHistoryScreen> createState() => _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends ConsumerState<AttendanceHistoryScreen> {
  String _selectedPeriod = 'minggu';
  final List<Map<String, dynamic>> _history = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      _isLoading = false;
      _history.clear();
      _history.addAll(_generateMockHistory());
    });
  }

  List<Map<String, dynamic>> _generateMockHistory() {
    final now = DateTime.now();
    final history = <Map<String, dynamic>>[];
    for (int i = 0; i < 14; i++) {
      final date = now.subtract(Duration(days: i));
      final statuses = ['Hadir', 'Sakit', 'Izin', 'Alpha'];
      final status = statuses[i % 4 == 0 ? 0 : (i % 7)];
      history.add({
        'date': date,
        'status': status,
        'time': '${8 + (i % 2)}:${(i * 7) % 60}'.padLeft(5, '0'),
        'keterangan': status == 'Hadir' ? 'Tepat waktu' : status == 'Sakit' ? 'Surat dokter' : status == 'Izin' ? 'Acara keluarga' : 'Tanpa keterangan',
      });
    }
    return history;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Hadir':
        return AppColors.success;
      case 'Sakit':
        return AppColors.warning;
      case 'Izin':
        return AppColors.info;
      case 'Alpha':
        return AppColors.error;
      default:
        return AppColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Absensi'),
      ),
      body: Column(
        children: [
          // Period Selector
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _PeriodChip(label: 'Minggu', selected: _selectedPeriod == 'minggu', onTap: () => setState(() => _selectedPeriod = 'minggu')),
                const SizedBox(width: 8),
                _PeriodChip(label: 'Bulan', selected: _selectedPeriod == 'bulan', onTap: () => setState(() => _selectedPeriod = 'bulan')),
                const SizedBox(width: 8),
                _PeriodChip(label: 'Semester', selected: _selectedPeriod == 'semester', onTap: () => setState(() => _selectedPeriod = 'semester')),
              ],
            ),
          ),

          // Stats Summary
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _StatCard(label: 'Hadir', value: 18, color: AppColors.success),
                const SizedBox(width: 8),
                _StatCard(label: 'Sakit', value: 2, color: AppColors.warning),
                const SizedBox(width: 8),
                _StatCard(label: 'Izin', value: 1, color: AppColors.info),
                const SizedBox(width: 8),
                _StatCard(label: 'Alpha', value: 0, color: AppColors.error),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // History List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadHistory,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _history.length,
                      itemBuilder: (context, index) {
                        final item = _history[index];
                        final date = item['date'] as DateTime;
                        return Card(
                          child: ListTile(
                            leading: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: _getStatusColor(item['status']).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.calendar_today,
                                color: _getStatusColor(item['status']),
                                size: 20,
                              ),
                            ),
                            title: Text(
                              '${_getDayName(date.weekday)}, ${date.day} ${_getMonthName(date.month)} ${date.year}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(item['keterangan']),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  item['time'],
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(item['status']).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    item['status'],
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: _getStatusColor(item['status']),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  String _getDayName(int day) {
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return days[day - 1];
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return months[month - 1];
  }
}

class _PeriodChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PeriodChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _StatCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(
                value.toString(),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
