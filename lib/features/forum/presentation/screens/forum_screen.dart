import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class ForumScreen extends StatelessWidget {
  const ForumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final discussions = [
      {'title': 'Tips Belajar Matematika', 'author': 'Pak Ahmad', 'replies': 12, 'time': '2 jam lalu', 'category': 'Akademik'},
      {'title': 'Jadwal Ujian Semester', 'author': 'Bu Siti', 'replies': 8, 'time': '5 jam lalu', 'category': 'Pengumuman'},
      {'title': 'Kegiatan Ekstrakurikuler', 'author': 'Pak Lukman', 'replies': 15, 'time': '1 hari lalu', 'category': 'Kegiatan'},
      {'title': 'Persiapan Olimpiade Sains', 'author': 'Pak Eko', 'replies': 6, 'time': '2 hari lalu', 'category': 'Akademik'},
      {'title': 'Program Literasi Madrasah', 'author': 'Bu Diana', 'replies': 10, 'time': '3 hari lalu', 'category': 'Program'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Forum Diskusi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fitur buat topik baru akan segera hadir')),
              );
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: discussions.length,
        itemBuilder: (context, index) {
          final item = discussions[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: Text(
                  (item['author'] as String)[0],
                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(item['title'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text('${item['author']} • ${item['time']}'),
                ],
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.chat_bubble_outline, size: 16, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Text('${item['replies']}', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.info.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      item['category'] as String,
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.info),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
