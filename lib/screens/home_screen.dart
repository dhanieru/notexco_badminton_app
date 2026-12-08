import 'package:flutter/material.dart';
import '../theme/app_palette.dart';
import '../data/dummy_data.dart';
import '../models/court_model.dart';
import 'staf_screen.dart';
import 'schedule_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openSchedule(BuildContext context, {String? initialCourtId}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScheduleScreen(initialCourtId: initialCourtId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onLongPress: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const StafDashboardScreen(),
              ),
            );
          },
          child: const Text(
            DummyData.gorName,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        centerTitle: false,

        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Riwayat Booking',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HistoryScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.mustard,
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -25,
                    top: -15,
                    bottom: -15,
                    child: Transform(
                      transform: Matrix4.skewX(-0.28),
                      child: Container(
                        width: 110,
                        color: AppColors.charcoal.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 98,
                    top: -15,
                    bottom: -15,
                    child: Transform(
                      transform: Matrix4.skewX(-0.28),
                      child: Container(
                        width: 24,
                        color: AppColors.charcoal.withValues(alpha: 0.55),
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF24272B),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'BUKA • ${DummyData.gorHours}',
                            style: TextStyle(
                              color: AppColors.mustard,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          DummyData.gorName.replaceFirst(' ', '\n'),
                          style: TextStyle(
                            color: AppColors.charcoal,
                            fontSize: 22,
                            height: 1.15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.blue,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.phone, color: Colors.white, size: 13),
                              SizedBox(width: 6),
                              Text(
                                DummyData.gorPhoneNumber,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Fasilitas GOR',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: DummyData.facilities.map((facility) {
              return Chip(
                avatar: Icon(Icons.check_circle, size: 16, color: colorScheme.primary),
                label: Text(facility, style: const TextStyle(fontSize: 12)),
                backgroundColor: colorScheme.surfaceContainerLowest,
                side: BorderSide(color: Colors.grey.shade300),
                visualDensity: VisualDensity.compact,
              );
            }).toList(),
          ),

          const SizedBox(height: 22),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Daftar Lapangan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                '3 Standar • 1 Pro',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
          const SizedBox(height: 10),

          ...DummyData.courts.map((court) => _buildCourtCard(context, court)),
        ],
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: () => _openSchedule(context),
            icon: const Icon(Icons.calendar_month),
            label: const Text(
              'Booking Sekarang',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCourtCard(BuildContext context, CourtModel court) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: court.isPro ? Colors.amber.shade600 : Colors.grey.shade300,
          width: court.isPro ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: court.isPro
                    ? Colors.amber.shade50
                    : colorScheme.primaryContainer.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.sports_tennis,
                color: court.isPro ? Colors.amber.shade800 : colorScheme.primary,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        court.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: court.isPro ? Colors.amber.shade100 : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          court.isPro ? 'PRO VYNIL' : 'STANDAR',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: court.isPro ? Colors.amber.shade900 : Colors.grey.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    court.description,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${DummyData.formatRupiah(court.pricePerHour)} / jam',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            OutlinedButton(
              onPressed: () => _openSchedule(context, initialCourtId: court.id),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Pilih', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}