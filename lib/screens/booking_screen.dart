import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import 'schedule_screen.dart';

class BookingScreen extends StatelessWidget {
  const BookingScreen({super.key});

  void _openSchedule(BuildContext context, {String? courtId}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScheduleScreen(initialCourtId: courtId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking Lapangan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Pilih Lapangan',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Pilih lapangan dan jadwal bermain Anda.'),
          const SizedBox(height: 16),

          ...DummyData.courts.map((court) {
            return Card(
              child: ListTile(
                leading: const Icon(Icons.sports_tennis),
                title: Text(court.name),
                subtitle: Text(
                  '${court.isPro ? 'Pro' : 'Standar'}\n'
                  '${DummyData.formatRupiah(court.pricePerHour)} / jam',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  _openSchedule(context, courtId: court.id);
                },
              ),
            );
          }),

          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _openSchedule(context),
            icon: const Icon(Icons.calendar_month),
            label: const Text('Booking Sekarang'),
          ),
        ],
      ),
    );
  }
}
