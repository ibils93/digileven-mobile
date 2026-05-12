import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class BeritaScreen extends StatelessWidget {
  const BeritaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final berita = [
      {'title': 'Penerimaan Peserta Didik Baru 2026', 'date': '10 Mei 2026', 'category': 'Pengumuman', 'image': Icons.school},
      {'title': 'Juara 1 Olimpiade Matematika Nasional', 'date': '8 Mei 2026', 'category': 'Prestasi', 'image': Icons.emoji_events},
      {'title': 'Workshop Kurikulum Merdeka', 'date': '5 Mei 2026', 'category': 'Kegiatan', 'image': Icons.work},
      {'title': 'Peringatan Hari Pendidikan Nasional', 'date': '2 Mei 2026', 'category': 'Kegiatan', 'image': Icons.flag},
      {'title': 'Libur Idul Fitri 1447 H', 'date': '28 Apr 2026', 'category': 'Pengumuman', 'image': Icons.event},
      {'title': 'Kunjungan Studi ke Universitas', 'date': '25 Apr 2026', 'category': 'Kegiatan', 'image': Icons.account_balance},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Berita & Artikel')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: berita.length,
        itemBuilder: (context, index) {
          final item = berita[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(item['image'] as IconData, color: AppColors.primary),
              ),
              title: Text(item['title'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(item['date'] as String),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item['category'] as String,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.info),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
