import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  int _selectedDay = DateTime.now().weekday - 1;
  final List<String> _days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];

  final Map<int, List<Map<String, String>>> _schedule = {
    0: [
      {'time': '07:00 - 08:30', 'subject': 'Matematika', 'teacher': 'Pak Ahmad', 'room': 'Ruang 101'},
      {'time': '08:30 - 10:00', 'subject': 'Bahasa Indonesia', 'teacher': 'Bu Siti', 'room': 'Ruang 101'},
      {'time': '10:15 - 11:45', 'subject': 'IPA', 'teacher': 'Pak Budi', 'room': 'Lab IPA'},
      {'time': '12:30 - 14:00', 'subject': 'Bahasa Inggris', 'teacher': 'Bu Diana', 'room': 'Ruang 101'},
    ],
    1: [
      {'time': '07:00 - 08:30', 'subject': 'Fisika', 'teacher': 'Pak Eko', 'room': 'Lab Fisika'},
      {'time': '08:30 - 10:00', 'subject': 'Sejarah', 'teacher': 'Bu Fatimah', 'room': 'Ruang 102'},
      {'time': '10:15 - 11:45', 'subject': 'Pendidikan Agama', 'teacher': 'Pak Hasan', 'room': 'Ruang 102'},
    ],
    2: [
      {'time': '07:00 - 08:30', 'subject': 'Bahasa Arab', 'teacher': 'Pak Ibrahim', 'room': 'Ruang 103'},
      {'time': '08:30 - 10:00', 'subject': 'Matematika', 'teacher': 'Pak Ahmad', 'room': 'Ruang 103'},
      {'time': '10:15 - 11:45', 'subject': 'Seni Budaya', 'teacher': 'Bu Kartini', 'room': 'Ruang Seni'},
      {'time': '12:30 - 14:00', 'subject': 'PJOK', 'teacher': 'Pak Lukman', 'room': 'Lapangan'},
    ],
    3: [
      {'time': '07:00 - 08:30', 'subject': 'Kimia', 'teacher': 'Bu Maya', 'room': 'Lab Kimia'},
      {'time': '08:30 - 10:00', 'subject': 'Bahasa Indonesia', 'teacher': 'Bu Siti', 'room': 'Ruang 104'},
      {'time': '10:15 - 11:45', 'subject': 'TIK', 'teacher': 'Pak Nurdin', 'room': 'Lab Komputer'},
    ],
    4: [
      {'time': '07:00 - 08:30', 'subject': 'Biologi', 'teacher': 'Bu Olivia', 'room': 'Lab Bio'},
      {'time': '08:30 - 10:00', 'subject': 'Geografi', 'teacher': 'Pak Rahman', 'room': 'Ruang 105'},
    ],
    5: [
      {'time': '07:00 - 08:30', 'subject': 'Bahasa Inggris', 'teacher': 'Bu Diana', 'room': 'Ruang 106'},
      {'time': '08:30 - 10:00', 'subject': 'Matematika', 'teacher': 'Pak Ahmad', 'room': 'Ruang 106'},
    ],
  };

  @override
  Widget build(BuildContext context) {
    final todaySchedule = _schedule[_selectedDay] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Pelajaran'),
      ),
      body: Column(
        children: [
          // Day Selector
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _days.length,
              itemBuilder: (context, index) {
                final isSelected = index == _selectedDay;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(_days[index]),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedDay = index),
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              },
            ),
          ),

          // Schedule List
          Expanded(
            child: todaySchedule.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_busy, size: 64, color: AppColors.textMuted),
                        const SizedBox(height: 16),
                        const Text(
                          'Tidak ada jadwal',
                          style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_days[_selectedDay]} libur',
                          style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: todaySchedule.length,
                    itemBuilder: (context, index) {
                      final item = todaySchedule[index];
                      return _ScheduleCard(
                        time: item['time']!,
                        subject: item['subject']!,
                        teacher: item['teacher']!,
                        room: item['room']!,
                        index: index,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  final String time;
  final String subject;
  final String teacher;
  final String room;
  final int index;

  const _ScheduleCard({
    required this.time,
    required this.subject,
    required this.teacher,
    required this.room,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final colors = [
      AppColors.primary,
      AppColors.success,
      AppColors.warning,
      AppColors.info,
      AppColors.purple,
      AppColors.orange,
    ];
    final color = colors[index % colors.length];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 16, color: color),
                        const SizedBox(width: 6),
                        Text(
                          time,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subject,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.person_outline, size: 14, color: AppColors.textMuted),
                        const SizedBox(width: 4),
                        Text(teacher, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.meeting_room, size: 14, color: AppColors.textMuted),
                        const SizedBox(width: 4),
                        Text(room, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
