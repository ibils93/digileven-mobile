import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class PerpustakaanScreen extends StatelessWidget {
  const PerpustakaanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final books = [
      {'title': 'Matematika Kelas X', 'author': 'Tim Kemendikbud', 'category': 'Pelajaran', 'available': true},
      {'title': 'Fisika Dasar', 'author': 'Halliday & Resnick', 'category': 'Pelajaran', 'available': true},
      {'title': 'Laskar Pelangi', 'author': 'Andrea Hirata', 'category': 'Novel', 'available': false},
      {'title': 'Sejarah Indonesia', 'author': 'Tim Kemendikbud', 'category': 'Pelajaran', 'available': true},
      {'title': 'Bumi Manusia', 'author': 'Pramoedya A. Toer', 'category': 'Novel', 'available': true},
      {'title': 'Kimia Organik', 'author': 'Tim Kemendikbud', 'category': 'Pelajaran', 'available': true},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Perpustakaan Digital'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _StatCard(label: 'Total Buku', value: '1,245'),
                const SizedBox(width: 8),
                _StatCard(label: 'Dipinjam', value: '89'),
                const SizedBox(width: 8),
                _StatCard(label: 'Tersedia', value: '1,156'),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: books.length,
              itemBuilder: (context, index) {
                final book = books[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Container(
                      width: 50,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.menu_book, color: AppColors.primary),
                    ),
                    title: Text(book['title'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${book['author']} • ${book['category']}'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: (book['available'] as bool ? AppColors.success : AppColors.error).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        book['available'] as bool ? 'Tersedia' : 'Dipinjam',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: book['available'] as bool ? AppColors.success : AppColors.error,
                        ),
                      ),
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

class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}
