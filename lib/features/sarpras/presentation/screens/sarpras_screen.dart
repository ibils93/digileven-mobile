import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class SarprasScreen extends StatelessWidget {
  const SarprasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sarana & Prasarana')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _FacilityCard(icon: Icons.class_, name: 'Ruang Kelas', total: 24, available: 22, status: 'Baik'),
          _FacilityCard(icon: Icons.science, name: 'Laboratorium', total: 4, available: 3, status: 'Baik'),
          _FacilityCard(icon: Icons.library_books, name: 'Perpustakaan', total: 1, available: 1, status: 'Baik'),
          _FacilityCard(icon: Icons.sports_basketball, name: 'Lapangan Olahraga', total: 2, available: 2, status: 'Baik'),
          _FacilityCard(icon: Icons.computer, name: 'Lab Komputer', total: 2, available: 1, status: 'Perbaikan'),
          _FacilityCard(icon: Icons.mosque, name: 'Musholla', total: 1, available: 1, status: 'Baik'),
          _FacilityCard(icon: Icons.local_parking, name: 'Area Parkir', total: 2, available: 2, status: 'Baik'),
          _FacilityCard(icon: Icons.restaurant, name: 'Kantin', total: 1, available: 1, status: 'Baik'),
        ],
      ),
    );
  }
}

class _FacilityCard extends StatelessWidget {
  final IconData icon;
  final String name;
  final int total;
  final int available;
  final String status;

  const _FacilityCard({required this.icon, required this.name, required this.total, required this.available, required this.status});

  @override
  Widget build(BuildContext context) {
    final isBaik = status == 'Baik';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: (isBaik ? AppColors.success : AppColors.warning).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: isBaik ? AppColors.success : AppColors.warning),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('$available/$total tersedia'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: (isBaik ? AppColors.success : AppColors.warning).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            status,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isBaik ? AppColors.success : AppColors.warning,
            ),
          ),
        ),
      ),
    );
  }
}
