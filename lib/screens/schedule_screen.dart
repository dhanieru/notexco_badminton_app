import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../data/dummy_data.dart';
import '../models/booking_item.dart';
import '../models/court_model.dart';
import 'summary_screen.dart';

class ScheduleScreen extends StatefulWidget {
  final String? initialCourtId;
  final List<BookingItem>? existingItems;

  const ScheduleScreen({super.key, this.initialCourtId, this.existingItems});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final ScrollController _courtScrollController = ScrollController();

  late CourtModel _selectedCourt;
  late List<Map<String, String>> _nextDays;
  late int _selectedDateIndex;
  final Set<String> _selectedTimeSlots = {};

  @override
  void initState() {
    super.initState();
    final initialIndex = DummyData.courts.indexWhere(
      (c) => c.id == widget.initialCourtId,
    );
    final validIndex = initialIndex >= 0 ? initialIndex : 0;
    _selectedCourt = DummyData.courts[validIndex];

    _nextDays = _generateNextDays();
    _selectedDateIndex = 0;

    if (validIndex > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_courtScrollController.hasClients) {
          final targetOffset = validIndex * 155.0;
          final maxScroll = _courtScrollController.position.maxScrollExtent;
          _courtScrollController.animateTo(
            targetOffset.clamp(0.0, maxScroll),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _courtScrollController.dispose();
    super.dispose();
  }

  List<Map<String, String>> _generateNextDays() {
    const dayNames = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
    const monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    final now = DateTime.now();
    return List.generate(14, (index) {
      final date = now.add(Duration(days: index));
      final key =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final dayName = index == 0 ? 'Hari Ini' : dayNames[date.weekday % 7];
      final shortDate = '${date.day} ${monthNames[date.month - 1]}';
      final fullLabel =
          '${dayNames[date.weekday % 7]}, ${date.day} ${monthNames[date.month - 1]} ${date.year}';

      return {
        'key': key,
        'dayName': dayName,
        'shortDate': shortDate,
        'fullLabel': fullLabel,
      };
    });
  }

  bool _isSlotUnavailable(String time) {
    final currentDateKey = _nextDays[_selectedDateIndex]['key']!;

    if (DummyData.isSlotBooked(_selectedCourt.id, currentDateKey, time)) {
      return true;
    }

    if (widget.existingItems != null) {
      for (final item in widget.existingItems!) {
        if (item.court.id == _selectedCourt.id &&
            item.dateKey == currentDateKey &&
            item.timeSlots.contains(time)) {
          return true;
        }
      }
    }

    return false;
  }

  bool _isSlotPassed(String time) {
    final dateKey = _nextDays[_selectedDateIndex]['key']!;

    return DummyData.isSlotClosed(dateKey, time);
  }

  void _onCourtChanged(CourtModel court) {
    if (_selectedCourt.id == court.id) return;
    setState(() {
      _selectedCourt = court;
      _selectedTimeSlots.clear();
    });
  }

  void _onDateChanged(int index) {
    if (_selectedDateIndex == index) return;
    setState(() {
      _selectedDateIndex = index;
      _selectedTimeSlots.clear();
    });
  }

  void _showClosedSlotMessage(String time) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                color: AppColors.mustard,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Slot jam $time sudah ditutup. Pemesanan minimal 1 jam sebelum main.',
                  style: const TextStyle(fontSize: 13, color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.charcoal,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 105),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  void _toggleTimeSlot(String time) {
    setState(() {
      if (_selectedTimeSlots.contains(time)) {
        _selectedTimeSlots.remove(time);
      } else {
        _selectedTimeSlots.add(time);
      }
    });
  }

  void _goToSummary() {
    final sortedTimes = _selectedTimeSlots.toList()..sort();
    final currentDay = _nextDays[_selectedDateIndex];

    final newItem = BookingItem(
      court: _selectedCourt,
      dateKey: currentDay['key']!,
      dateLabel: currentDay['fullLabel']!,
      timeSlots: sortedTimes,
    );

    if (widget.existingItems != null) {
      Navigator.pop(context, newItem);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SummaryScreen(bookingItems: [newItem])),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalHours = _selectedTimeSlots.length;
    final subtotal = totalHours * _selectedCourt.pricePerHour;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.charcoal,
        foregroundColor: Colors.white,
        title: const Text(
          'Pilih Jadwal Main',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  '1. Pilih Lapangan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.charcoal,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 92,
                  child: ListView.separated(
                    controller: _courtScrollController,
                    scrollDirection: Axis.horizontal,
                    itemCount: DummyData.courts.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final court = DummyData.courts[index];
                      final isSelected = court.id == _selectedCourt.id;

                      return GestureDetector(
                        onTap: () => _onCourtChanged(court),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 145,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.charcoal
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.mustard
                                  : (court.isPro
                                        ? AppColors.mustard.withValues(
                                            alpha: 0.7,
                                          )
                                        : Colors.grey.shade300),
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    court.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.charcoal,
                                    ),
                                  ),
                                  if (court.isPro)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.mustard,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        'PRO',
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.charcoal,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              Text(
                                court.isPro ? 'Karpet Vynil' : 'Standar',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isSelected
                                      ? Colors.grey.shade300
                                      : Colors.grey.shade600,
                                ),
                              ),
                              Text(
                                '${DummyData.formatRupiah(court.pricePerHour)}/jam',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? AppColors.mustard
                                      : AppColors.blue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 22),
                const Text(
                  '2. Pilih Tanggal',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.charcoal,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 68,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _nextDays.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final day = _nextDays[index];
                      final isSelected = index == _selectedDateIndex;

                      return GestureDetector(
                        onTap: () => _onDateChanged(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 82,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.mustard
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.charcoal
                                  : Colors.grey.shade300,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                day['dayName']!,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? AppColors.charcoal
                                      : Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                day['shortDate']!,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.charcoal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '3. Pilih Jam Main',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.charcoal,
                      ),
                    ),
                    Row(
                      children: [
                        _buildLegendDot(
                          Colors.white,
                          Colors.grey.shade400,
                          'Kosong',
                        ),
                        const SizedBox(width: 8),
                        _buildLegendDot(
                          AppColors.charcoal,
                          AppColors.mustard,
                          'Dipilih',
                        ),
                        const SizedBox(width: 8),
                        _buildLegendDot(
                          Colors.grey.shade300,
                          Colors.grey.shade400,
                          'Terisi',
                        ),
                        const SizedBox(width: 8),
                        _buildLegendDot(
                          Colors.blue.shade100,
                          Colors.blue.shade400,
                          'Member',
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.1,
                  ),
                  itemCount: DummyData.timeSlots.length,
                  itemBuilder: (context, index) {
                    final time = DummyData.timeSlots[index];
                    final isBooked = _isSlotUnavailable(time);
                    final isMember = DummyData.isMemberSlotBooked(
                      _selectedCourt.id,
                      _nextDays[_selectedDateIndex]['key']!,
                      time,
                    );
                    final isPassed = _isSlotPassed(time);
                    final isDisabled = isBooked || isPassed;
                    final isSelected = _selectedTimeSlots.contains(time);
                    return InkWell(
                      onTap: isBooked
                          ? null
                          : (isPassed
                                ? () => _showClosedSlotMessage(time)
                                : () => _toggleTimeSlot(time)),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isMember
                              ? Colors.blue.shade100
                              : isDisabled
                              ? Colors.grey.shade300
                              : (isSelected
                                    ? AppColors.charcoal
                                    : Colors.white),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isDisabled
                                ? Colors.grey.shade400
                                : (isSelected
                                      ? AppColors.mustard
                                      : Colors.grey.shade300),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              time,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                decoration: isDisabled
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: isDisabled
                                    ? Colors.grey.shade600
                                    : (isSelected
                                          ? AppColors.mustard
                                          : AppColors.charcoal),
                              ),
                            ),
                            Text(
                              isMember
                                  ? 'Member'
                                  : isBooked
                                  ? 'Booked'
                                  : isPassed
                                  ? 'Closed'
                                  : (isSelected ? 'Dipilih' : 'Tersedia'),
                              style: TextStyle(
                                fontSize: 10,
                                color: isDisabled
                                    ? Colors.grey.shade600
                                    : (isSelected
                                          ? Colors.white70
                                          : Colors.grey.shade500),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          totalHours > 0
                              ? '${_selectedCourt.name} • $totalHours Jam'
                              : 'Belum ada jam dipilih',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DummyData.formatRupiah(subtotal),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: AppColors.charcoal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: totalHours > 0 ? _goToSummary : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.charcoal,
                      foregroundColor: AppColors.mustard,
                      disabledBackgroundColor: Colors.grey.shade300,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Lanjut Checkout',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color fill, Color border, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: border),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
        ),
      ],
    );
  }
}
