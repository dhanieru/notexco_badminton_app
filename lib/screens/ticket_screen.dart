import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../data/dummy_data.dart';
import '../models/booking_item.dart';
import 'main_screen.dart';

class TicketScreen extends StatelessWidget {
  final String bookingCode;
  final String customerName;
  final String customerPhone;
  final List<BookingItem> bookingItems;
  final int racketCount;
  final int courtSubtotal;
  final int racketSubtotal;
  final int grandTotal;
  final bool fromHistory;
  final bool isCancelled;
  final bool isExpired;
  final bool isPaid;

  const TicketScreen({
    super.key,
    required this.bookingCode,
    required this.customerName,
    required this.customerPhone,
    required this.bookingItems,
    required this.racketCount,
    required this.courtSubtotal,
    required this.racketSubtotal,
    required this.grandTotal,
    this.fromHistory = false,
    this.isCancelled = false,
    this.isExpired = false,
    this.isPaid = false,
  });

  void _backToHome(BuildContext context) {
    if (fromHistory) {
      Navigator.pop(context);
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: fromHistory,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !fromHistory) {
          _backToHome(context);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.cream,
        appBar: AppBar(
          backgroundColor: AppColors.charcoal,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: fromHistory,
          centerTitle: true,
          title: const Text(
            'E-Ticket Booking',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
          children: [
            Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: isCancelled
                        ? Colors.red.shade600
                        : (isExpired
                              ? Colors.grey.shade600
                              : Colors.green.shade600),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isCancelled
                        ? Icons.close_rounded
                        : (isExpired
                              ? Icons.timer_off_rounded
                              : Icons.check_rounded),
                    color: Colors.white,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  isCancelled
                      ? 'Booking Dibatalkan'
                      : (isExpired
                            ? 'Booking Kedaluwarsa (Expired)'
                            : (isPaid
                                  ? 'Pembayaran Lunas!'
                                  : (fromHistory
                                        ? 'Detail Booking'
                                        : 'Booking Berhasil Dikonfirmasi!'))),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppColors.charcoal,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isCancelled
                      ? 'E-Ticket ini sudah tidak berlaku.'
                      : (isExpired
                            ? 'Batas waktu pembayaran (maks. 30 menit setelah jadwal) telah habis.'
                            : (isPaid
                                  ? 'Pembayaran telah dikonfirmasi lunas oleh kasir GOR.'
                                  : 'Tunjukkan E-Ticket & bayar di kasir (maks. 30 menit setelah jadwal)')),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                ),
              ],
            ),

            const SizedBox(height: 20),

            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      color: AppColors.charcoal,
                      child: Stack(
                        children: [
                          Positioned(
                            right: -20,
                            top: -10,
                            bottom: -10,
                            child: Transform(
                              transform: Matrix4.skewX(-0.28),
                              child: Container(
                                width: 90,
                                color: AppColors.mustard.withValues(alpha: 0.9),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 80,
                            top: -10,
                            bottom: -10,
                            child: Transform(
                              transform: Matrix4.skewX(-0.28),
                              child: Container(
                                width: 18,
                                color: AppColors.mustard.withValues(
                                  alpha: 0.45,
                                ),
                              ),
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  DummyData.gorName,
                                  style: TextStyle(
                                    color: AppColors.mustard,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  bookingCode,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isCancelled
                                        ? Colors.red.shade700
                                        : (isExpired
                                              ? Colors.grey.shade700
                                              : (isPaid
                                                    ? Colors.green.shade700
                                                    : AppColors.blue)),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    isCancelled
                                        ? 'DIBATALKAN • TIDAK BERLAKU'
                                        : (isExpired
                                              ? 'EXPIRED • TIDAK BERLAKU'
                                              : (isPaid
                                                    ? 'TERKONFIRMASI • LUNAS'
                                                    : 'TERKONFIRMASI • BAYAR DI LOKASI')),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoColumn(
                                  'Nama Pemesan',
                                  customerName,
                                ),
                              ),
                              Expanded(
                                child: _buildInfoColumn(
                                  'No. WhatsApp / HP',
                                  customerPhone,
                                ),
                              ),
                            ],
                          ),

                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            child: Divider(height: 1),
                          ),

                          const Text(
                            'Detail Jadwal Lapangan',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.charcoal,
                            ),
                          ),
                          const SizedBox(height: 10),

                          ...bookingItems.map((item) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.cream,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: item.court.isPro
                                      ? AppColors.mustard
                                      : Colors.grey.shade300,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            item.court.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                              color: AppColors.charcoal,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: item.court.isPro
                                                  ? AppColors.mustard
                                                  : Colors.grey.shade300,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              item.court.isPro
                                                  ? 'PRO'
                                                  : 'STANDAR',
                                              style: const TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.charcoal,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        DummyData.formatRupiah(item.subtotal),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          color: AppColors.blue,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.dateLabel,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Jam: ${item.timeSlots.join(', ')} (${item.totalHours} jam)',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.charcoal,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),

                          if (racketCount > 0) ...[
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.cream,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.sports_tennis,
                                        size: 18,
                                        color: AppColors.charcoal,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Sewa Raket ($racketCount unit)',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.charcoal,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    DummyData.formatRupiah(racketSubtotal),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.blue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            child: Divider(height: 1),
                          ),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                (isCancelled || isExpired)
                                    ? 'Total Booking Awal'
                                    : (isPaid
                                          ? 'Total Dibayar (Lunas)'
                                          : 'Total Pembayaran'),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.charcoal,
                                ),
                              ),
                              Text(
                                DummyData.formatRupiah(grandTotal),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.blue,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              onPressed: () => _backToHome(context),
              icon: Icon(
                fromHistory ? Icons.arrow_back_rounded : Icons.home_rounded,
              ),
              label: Text(
                fromHistory ? 'Kembali ke Riwayat' : 'Kembali ke Beranda',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.charcoal,
                foregroundColor: AppColors.mustard,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.charcoal,
          ),
        ),
      ],
    );
  }
}
