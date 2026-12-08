import 'package:flutter/material.dart';
import '../theme/app_palette.dart';
import '../data/dummy_data.dart';
import '../models/booking_record.dart';

enum BookingFilter { all, unpaid, paid, expired, cancelled }
enum BookingSort { newest, oldest, nearestSchedule }

class StafDashboardScreen extends StatefulWidget {
  const StafDashboardScreen({super.key});

  @override
  State<StafDashboardScreen> createState() => _StafDashboardScreenState();
}

class _StafDashboardScreenState extends State<StafDashboardScreen> {
  BookingFilter _selectedFilter = BookingFilter.all;
  BookingSort _selectedSort = BookingSort.newest;

  List<BookingRecord> get _processedRecords {
    final filtered = DummyData.bookingHistory.where((r) {
      switch (_selectedFilter) {
        case BookingFilter.all:
          return true;
        case BookingFilter.unpaid:
          return !r.isPaid && !r.isCancelled && !r.isExpired;
        case BookingFilter.paid:
          return r.isPaid && !r.isCancelled;
        case BookingFilter.expired:
          return r.isExpired;
        case BookingFilter.cancelled:
          return r.isCancelled;
      }
    }).toList();

    filtered.sort((a, b) {
      switch (_selectedSort) {
        case BookingSort.newest:
          return b.createdAt.compareTo(a.createdAt);
        case BookingSort.oldest:
          return a.createdAt.compareTo(b.createdAt);
        case BookingSort.nearestSchedule:
          return a.earliestSchedule.compareTo(b.earliestSchedule);
      }
    });

    return filtered;
  }

  Future<void> _confirmMarkAsPaid(BookingRecord record) async {
    if (record.isPaid || record.isCancelled || record.isExpired) {
      setState(() {});
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Konfirmasi Pembayaran',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Tandai booking ${record.bookingCode} (${record.customerName}) sebesar ${DummyData.formatRupiah(record.grandTotal)} sebagai LUNAS?\n\n'
          '*Status lunas akan terkunci dan tidak dapat diubah kembali.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.green.shade700,
              foregroundColor: Colors.white,
            ),
            child: const Text('Ya, Tandai Lunas'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    if (record.isExpired) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal: Waktu booking ${record.bookingCode} sudah expired.'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      record.isPaid = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Booking ${record.bookingCode} dikonfirmasi LUNAS.'),
        backgroundColor: Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _confirmResetData() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Reset Data Simulasi?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Semua riwayat booking baru akan dihapus dan jadwal lapangan kembali ke kondisi awal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                //DummyData.resetBookings();
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Data jadwal & riwayat booking telah di-reset.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute WITA';
  }

  String _getFilterLabel(BookingFilter filter) {
    switch (filter) {
      case BookingFilter.all:
        return 'Semua';
      case BookingFilter.unpaid:
        return 'Belum Bayar';
      case BookingFilter.paid:
        return 'Lunas';
      case BookingFilter.expired:
        return 'Expired';
      case BookingFilter.cancelled:
        return 'Dibatalkan';
    }
  }

  String _getSortLabel(BookingSort sort) {
    switch (sort) {
      case BookingSort.newest:
        return 'Terbaru';
      case BookingSort.oldest:
        return 'Terlama';
      case BookingSort.nearestSchedule:
        return 'Jadwal Main';
    }
  }

  @override
  Widget build(BuildContext context) {
    final records = DummyData.bookingHistory;
    final displayedRecords = _processedRecords;
    final totalRevenue = records
        .where((r) => r.isPaid && !r.isCancelled)
        .fold(0, (sum, r) => sum + r.grandTotal);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.cream,
        appBar: AppBar(
          backgroundColor: AppColors.charcoal,
          foregroundColor: Colors.white,
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dashboard Staf',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
              ),
              Text(
                DummyData.gorName,
                style: TextStyle(fontSize: 11, color: AppColors.mustard),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: _confirmResetData,
              tooltip: 'Reset Simulasi',
              icon: const Icon(Icons.refresh_rounded, color: AppColors.mustard),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: AppColors.mustard,
            indicatorWeight: 3,
            labelColor: AppColors.mustard,
            unselectedLabelColor: Colors.white70,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            tabs: [
              Tab(
                icon: Icon(Icons.receipt_long_rounded, size: 19),
                text: 'List Booking',
              ),
              Tab(
                icon: Icon(Icons.people_alt_rounded, size: 19),
                text: 'Member',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildBookingListTab(records, displayedRecords, totalRevenue),
            _buildMemberPlaceholderTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingListTab(
    List<BookingRecord> allRecords,
    List<BookingRecord> displayedRecords,
    int totalRevenue) {
    final activeCount = allRecords
      .where((r) => !r.isCancelled && !r.isExpired)
      .length;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: _buildStatBox(
                  label: 'Booking Aktif',
                  value: '$activeCount dari ${allRecords.length}',
                  valueColor: AppColors.charcoal,
                ),
              ),
              Container(width: 1, height: 34, color: Colors.grey.shade300),
              Expanded(
                child: _buildStatBox(
                  label: 'Pemasukan Lunas',
                  value: DummyData.formatRupiah(totalRevenue),
                  valueColor: AppColors.blue,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),

        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: BookingFilter.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (context, index) {
                      final filter = BookingFilter.values[index];
                      final isSelected = _selectedFilter == filter;
                      return ChoiceChip(
                        label: Text(
                          _getFilterLabel(filter),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? AppColors.mustard
                                : AppColors.charcoal,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.charcoal,
                        backgroundColor: AppColors.cream,
                        showCheckmark: false,
                        visualDensity: VisualDensity.compact,
                        onSelected: (_) {
                          setState(() {
                            _selectedFilter = filter;
                          });
                        },
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<BookingSort>(
                initialValue: _selectedSort,
                onSelected: (sort) {
                  setState(() {
                    _selectedSort = sort;
                    if (sort == BookingSort.nearestSchedule &&
                      (_selectedFilter == BookingFilter.all ||
                          _selectedFilter == BookingFilter.expired ||
                          _selectedFilter == BookingFilter.cancelled)) {
                        _selectedFilter = BookingFilter.unpaid;
                      }
                  });
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: BookingSort.newest,
                    child: Text('Terbaru Dipesan', style: TextStyle(fontSize: 13)),
                  ),
                  PopupMenuItem(
                    value: BookingSort.nearestSchedule,
                    child: Text('Jadwal Main Terdekat', style: TextStyle(fontSize: 13)),
                  ),
                  PopupMenuItem(
                    value: BookingSort.oldest,
                    child: Text('Terlama Dipesan', style: TextStyle(fontSize: 13)),
                  ),
                ],
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.sort_rounded,
                          size: 16, color: AppColors.charcoal),
                      const SizedBox(width: 4),
                      Text(
                        _getSortLabel(_selectedSort),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.charcoal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        
        Expanded(
          child: displayedRecords.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 56,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          allRecords.isEmpty
                              ? 'Belum Ada Transaksi Masuk'
                              : 'Tidak Ada Data di Filter Ini',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.charcoal,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          allRecords.isEmpty
                              ? 'Pesanan yang dibuat dari halaman utama akan otomatis tercatat di sini.'
                              : 'Coba ubah filter status di atas untuk melihat daftar booking lainnya.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: displayedRecords.length,
                  itemBuilder: (context, index) {
                    return _buildBookingCard(displayedRecords[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildStatBox({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildBookingCard(BookingRecord record) {
    final bool isCancelled = record.isCancelled;
    final bool isExpired = record.isExpired;
    final bool isPaid = record.isPaid;
    final bool isInactive = isCancelled || isExpired;
    final bool canMarkPaid = !isInactive && !isPaid;

    final Color borderColor = isCancelled
        ? Colors.red.shade300
        : (isExpired
            ? Colors.grey.shade400
            : (isPaid ? Colors.green.shade400 : Colors.grey.shade300));

    final Color badgeBg = isCancelled
        ? Colors.red.shade50
        : (isExpired
            ? Colors.grey.shade200
            : (isPaid ? Colors.green.shade50 : Colors.orange.shade50));

    final Color badgeBorder = isCancelled
        ? Colors.red.shade600
        : (isExpired
            ? Colors.grey.shade600
            : (isPaid ? Colors.green.shade600 : Colors.orange.shade700));

    final Color badgeTextColor = isCancelled
        ? Colors.red.shade700
        : (isExpired
            ? Colors.grey.shade800
            : (isPaid ? Colors.green.shade700 : Colors.orange.shade800));

    final IconData badgeIcon = isCancelled
        ? Icons.cancel_rounded
        : (isExpired
            ? Icons.timer_off_rounded
            : (isPaid ? Icons.lock_rounded : Icons.pending_actions_rounded));

    final String badgeLabel = isCancelled
        ? 'DIBATALKAN'
        : (isExpired ? 'EXPIRED' : (isPaid ? 'LUNAS' : 'BELUM BAYAR'));

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: isInactive ? Colors.grey.shade50 : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: borderColor,
          width: (isPaid || isInactive) ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isInactive
                            ? Colors.grey.shade600
                            : AppColors.charcoal,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        record.bookingCode,
                        style: TextStyle(
                          color: isInactive ? Colors.white : AppColors.mustard,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatTime(record.createdAt),
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: canMarkPaid ? () => _confirmMarkAsPaid(record) : null,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: badgeBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(badgeIcon, size: 13, color: badgeTextColor),
                        const SizedBox(width: 4),
                        Text(
                          badgeLabel,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: badgeTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.person, size: 15, color: AppColors.charcoal),
                const SizedBox(width: 6),
                Text(
                  record.customerName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.charcoal,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '(${record.customerPhone})',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
            const Divider(height: 18),
            ...record.items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.sports_tennis,
                      size: 14,
                      color: isInactive ? Colors.grey : AppColors.blue,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${item.court.name} • ${item.dateLabel}\nJam: ${item.timeSlots.join(', ')}',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.35,
                          decoration:
                              isInactive ? TextDecoration.lineThrough : null,
                          color: isInactive
                              ? Colors.grey.shade600
                              : AppColors.charcoal,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (record.racketCount > 0) ...[
              const SizedBox(height: 2),
              Text(
                '+ Sewa Raket (${record.racketCount} unit)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
            const Divider(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isCancelled
                      ? 'Dibatalkan oleh pemesan'
                      : (isExpired
                          ? 'Melewati batas waktu pembayaran'
                          : (isPaid
                              ? 'Pembayaran terverifikasi'
                              : 'Ketuk badge status untuk konfirmasi lunas')),
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                ),
                Text(
                  DummyData.formatRupiah(record.grandTotal),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    decoration:
                        isInactive ? TextDecoration.lineThrough : null,
                    color: isInactive ? Colors.grey.shade500 : AppColors.blue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberPlaceholderTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.mustard.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.card_membership_rounded,
                size: 42,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Manajemen Member GOR',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Daftar member bulanan dan jadwal rutin akan ditampilkan di tab ini pada tahap pengembangan berikutnya.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}