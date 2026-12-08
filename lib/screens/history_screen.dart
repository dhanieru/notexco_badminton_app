
import 'package:flutter/material.dart';
import '../data/dummy_data.dart';
import '../theme/app_palette.dart';
import '../models/booking_record.dart';
import 'ticket_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() =>
      _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  Future<void> _cancelBooking(BookingRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Batalkan Booking?',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Apakah Anda yakin ingin membatalkan '
            'booking ${record.bookingCode}?\n\n'
            '*Jadwal yang telah dipesan akan '
            'kembali tersedia.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Tidak'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
              ),
              child: const Text('Ya, Batalkan'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    final success = DummyData.cancelBooking(record);

    if (success) {
      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking berhasil dibatalkan.'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking gagal dibatalkan.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    final history = DummyData.bookingHistory;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.charcoal,
        foregroundColor: Colors.white,
        title: const Text(
          'Riwayat Booking',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: history.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Belum Ada Riwayat Booking',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.charcoal,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Pemesanan Anda akan tampil di sini.',
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: history.length,
              itemBuilder: (context, index) {
                final record = history[index];

                final statusColor = record.isCancelled
                    ? Colors.red.shade700
                    : (record.isExpired
                      ? Colors.grey.shade700
                      : Colors.green.shade700);

                final statusText = record.isCancelled
                    ? 'Dibatalkan'
                    : (record.isExpired
                      ? 'Expired'
                      : (record.isPaid ? 'Lunas' : 'Terkonfirmasi'));

                final canCancel = !record.isCancelled && !record.isExpired && !record.isPaid;

                return Card(
                  color: Colors.white,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: Colors.grey.shade300,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        
                      Row(
                        children: [
                          const Icon(
                            Icons.confirmation_number_outlined,
                            color: AppColors.charcoal,
                          ),

                          const SizedBox(width: 8),

                          Expanded(
                            child: Text(
                              record.bookingCode,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.charcoal,
                              ),
                            ),
                          ),

                          const SizedBox(width: 8),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              statusText,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),


                        const Divider(height: 24),

                        ...record.items.map((item) {
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: 12,
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.court.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(item.dateLabel),
                                const SizedBox(height: 4),
                                Text(
                                  'Jam: ${item.timeSlots.join(', ')}',
                                ),
                                Text(
                                  'Durasi: ${item.totalHours} jam',
                                ),
                              ],
                            ),
                          );
                        }),

                        const Divider(),

                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Pembayaran',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              DummyData.formatRupiah(
                                record.grandTotal,
                              ),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.blue,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TicketScreen(
                                    bookingCode: record.bookingCode,
                                    customerName: record.customerName,
                                    customerPhone: record.customerPhone,
                                    bookingItems: record.items,
                                    racketCount: record.racketCount,
                                    courtSubtotal: record.courtSubtotal,
                                    racketSubtotal: record.racketSubtotal,
                                    grandTotal: record.grandTotal,
                                    fromHistory: true,
                                    isCancelled: record.isCancelled,
                                    isExpired: record.isExpired,
                                    isPaid: record.isPaid,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.confirmation_number_outlined,
                            ),
                            label: const Text('Lihat E-Ticket'),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.charcoal,
                              foregroundColor: AppColors.mustard,
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        if (!record.isCancelled) ...[
                          const SizedBox(height: 8),

                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: canCancel
                                ? () => _cancelBooking(record)
                                : null,
                              icon: const Icon(Icons.cancel_outlined),
                              label: Text(
                                record.isPaid
                                    ? 'Sudah Lunas (Tidak Dapat Dibatalkan)'
                                    : (record.isExpired
                                      ? 'Waktu Habis (Expired)'
                                      : 'Batalkan Booking'),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red.shade700,
                                disabledForegroundColor: Colors.grey.shade500,
                                side: BorderSide(
                                  color: canCancel
                                      ? Colors.red.shade700
                                      : Colors.grey.shade300,
                                ),
                                backgroundColor: canCancel
                                    ? Colors.white
                                    : Colors.grey.shade100,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
