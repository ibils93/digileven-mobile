import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';

class RaporScreen extends ConsumerStatefulWidget {
  const RaporScreen({super.key});

  @override
  ConsumerState<RaporScreen> createState() => _RaporScreenState();
}

class _RaporScreenState extends ConsumerState<RaporScreen> {
  String _selectedSemester = '1';
  final List<String> _semesters = ['1', '2'];

  final Map<String, List<Map<String, dynamic>>> _raporData = {
    '1': [
      {'mapel': 'Matematika', 'nilai': 85, 'predikat': 'B+', 'deskripsi': 'Baik dalam aljabar'},
      {'mapel': 'Bahasa Indonesia', 'nilai': 88, 'predikat': 'A-', 'deskripsi': 'Mampu menulis dengan baik'},
      {'mapel': 'Bahasa Inggris', 'nilai': 82, 'predikat': 'B', 'deskripsi': 'Perlu latihan speaking'},
      {'mapel': 'IPA', 'nilai': 90, 'predikat': 'A-', 'deskripsi': 'Sangat baik dalam fisika'},
      {'mapel': 'IPS', 'nilai': 78, 'predikat': 'B-', 'deskripsi': 'Cukup baik'},
      {'mapel': 'Pendidikan Agama', 'nilai': 92, 'predikat': 'A', 'deskripsi': 'Sangat baik'},
      {'mapel': 'Seni Budaya', 'nilai': 80, 'predikat': 'B', 'deskripsi': 'Kreatif'},
      {'mapel': 'PJOK', 'nilai': 85, 'predikat': 'B+', 'deskripsi': 'Aktif dan sportif'},
    ],
    '2': [
      {'mapel': 'Matematika', 'nilai': 87, 'predikat': 'A-', 'deskripsi': 'Meningkat dari semester 1'},
      {'mapel': 'Bahasa Indonesia', 'nilai': 90, 'predikat': 'A-', 'deskripsi': 'Sangat baik'},
      {'mapel': 'Bahasa Inggris', 'nilai': 85, 'predikat': 'B+', 'deskripsi': 'Meningkat'},
      {'mapel': 'IPA', 'nilai': 88, 'predikat': 'A-', 'deskripsi': 'Baik dalam kimia'},
      {'mapel': 'IPS', 'nilai': 82, 'predikat': 'B', 'deskripsi': 'Meningkat'},
      {'mapel': 'Pendidikan Agama', 'nilai': 94, 'predikat': 'A', 'deskripsi': 'Sangat baik'},
      {'mapel': 'Seni Budaya', 'nilai': 83, 'predikat': 'B+', 'deskripsi': 'Kreatif dan inovatif'},
      {'mapel': 'PJOK', 'nilai': 86, 'predikat': 'A-', 'deskripsi': 'Sangat aktif'},
    ],
  };

  Color _getNilaiColor(int nilai) {
    if (nilai >= 90) return AppColors.success;
    if (nilai >= 80) return AppColors.primary;
    if (nilai >= 70) return AppColors.warning;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    final data = _raporData[_selectedSemester] ?? [];
    final rataRata = data.isEmpty ? 0 : data.map((d) => d['nilai'] as int).reduce((a, b) => a + b) ~/ data.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rapor Digital'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fitur download akan segera hadir')),
              );
            },
            tooltip: 'Download Rapor',
          ),
        ],
      ),
      body: Column(
        children: [
          // Semester Selector
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Text('Semester:', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(width: 12),
                ..._semesters.map((s) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('Semester $s'),
                    selected: _selectedSemester == s,
                    onSelected: (_) => setState(() => _selectedSemester = s),
                  ),
                )),
              ],
            ),
          ),

          // Summary Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            rataRata.toString(),
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: _getNilaiColor(rataRata),
                            ),
                          ),
                          const Text('Rata-rata Nilai'),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 40, color: Colors.grey.shade200),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            data.length.toString(),
                            style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
                          ),
                          const Text('Mata Pelajaran'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Grades List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: data.length,
              itemBuilder: (context, index) {
                final item = data[index];
                final nilai = item['nilai'] as int;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _getNilaiColor(nilai).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          item['predikat'],
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _getNilaiColor(nilai),
                          ),
                        ),
                      ),
                    ),
                    title: Text(item['mapel'], style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(item['deskripsi']),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          nilai.toString(),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: _getNilaiColor(nilai),
                          ),
                        ),
                        const Text(
                          'Nilai',
                          style: TextStyle(fontSize: 10, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
