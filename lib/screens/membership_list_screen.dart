import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../models/membership_record.dart';
import '../theme/app_palette.dart';

class MembershipListScreen extends StatelessWidget {
  const MembershipListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Membership')),
      body: const MembershipList(),
    );
  }
}

class MembershipList extends StatefulWidget {
  final bool isStaff;

  const MembershipList({super.key, this.isStaff = false});

  @override
  State<MembershipList> createState() => _MembershipListState();
}

class _MembershipListState extends State<MembershipList> {
  String _filter = 'Semua';
  String _sort = 'Terbaru';
  String _phone = '';

  String _date(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _hour(int hour) {
    return '${hour.toString().padLeft(2, '0')}:00';
  }

  String _dateTime(DateTime date) {
    return '${_date(date)} '
        '${TimeOfDay.fromDateTime(date).format(context)}';
  }

  Color _statusColor(MembershipRecord member) {
    switch (member.status) {
      case MembershipStatus.active:
        return Colors.green;
      case MembershipStatus.scheduled:
        return Colors.blue;
      case MembershipStatus.pendingPayment:
        return Colors.orange.shade800;
      case MembershipStatus.cancelled:
      case MembershipStatus.paymentExpired:
        return Colors.red;
      case MembershipStatus.expired:
        return Colors.grey;
    }
  }

  Future<void> _confirmAction(
    String title,
    String message,
    bool Function() action,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Konfirmasi'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    final success = action();

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Proses berhasil'
              : 'Proses gagal. Status atau jadwal tidak tersedia.',
        ),
      ),
    );
  }

  void _showDetail(MembershipRecord member) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Kartu Membership'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.charcoal,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'EXCO BADMINTON CENTER',
                    style: TextStyle(color: AppColors.mustard, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    member.court.isPro ? 'PRO MEMBER' : 'STANDARD MEMBER',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    member.customerName,
                    style: const TextStyle(color: Colors.white),
                  ),
                  Text(
                    member.memberId,
                    style: const TextStyle(color: AppColors.mustard),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Status: ${member.statusLabel}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Kode: ${member.membershipCode}'),
            Text('Nomor HP: ${member.customerPhone}'),
            Text('Lapangan: ${member.court.name}'),
            Text('Mulai: ${_date(member.startDate)}'),
            Text('Berakhir: ${_date(member.endDate)}'),
            Text('Total: ${DummyData.formatRupiah(member.price)}'),
            Text('Pembayaran: ${member.isPaid ? "Lunas" : "Belum Bayar"}'),
            if (!member.isPaid)
              Text('Batas bayar: ${_dateTime(member.paymentDeadline)}'),
            if (member.paidAt != null)
              Text('Dibayar: ${_dateTime(member.paidAt!)}'),
            if (member.cancelledAt != null)
              Text('Dibatalkan: ${_dateTime(member.cancelledAt!)}'),
            const Divider(),
            const Text(
              'Jadwal Bermain',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            ...member.sessions.map((item) {
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${item.dateLabel}\n'
                  '${_hour(member.startHour)} - '
                  '${_hour(member.startHour + 4)}',
                ),
              );
            }),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberCard(MembershipRecord member) {
    final status = member.status;

    final canCancel =
        status == MembershipStatus.pendingPayment ||
        (widget.isStaff &&
            (status == MembershipStatus.active ||
                status == MembershipStatus.scheduled));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              member.customerName,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Text(member.membershipCode),
            const SizedBox(height: 8),
            Text(
              member.statusLabel,
              style: TextStyle(
                color: _statusColor(member),
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            Text(
              '${member.court.name} • '
              '${member.court.isPro ? "Pro" : "Standard"}',
            ),
            Text(
              '${_date(member.startDate)} - '
              '${_date(member.endDate)}',
            ),
            Text(DummyData.formatRupiah(member.price)),
            if (status == MembershipStatus.pendingPayment)
              Text(
                'Bayar sebelum: '
                '${_dateTime(member.paymentDeadline)}',
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                OutlinedButton(
                  onPressed: () => _showDetail(member),
                  child: const Text('Detail'),
                ),
                if (widget.isStaff && status == MembershipStatus.pendingPayment)
                  FilledButton(
                    onPressed: () => _confirmAction(
                      'Konfirmasi Pembayaran',
                      'Tandai ${member.membershipCode} sebagai lunas?',
                      () => DummyData.payMembership(member),
                    ),
                    child: const Text('Lunasi'),
                  ),
                if (canCancel)
                  TextButton(
                    onPressed: () => _confirmAction(
                      'Batalkan Membership',
                      member.isPaid
                          ? 'Membership lunas akan dibatalkan. '
                                'Tidak ada refund otomatis.'
                          : 'Batalkan membership ini?',
                      () => DummyData.cancelMembership(
                        member,
                        isStaff: widget.isStaff,
                      ),
                    ),
                    child: const Text(
                      'Batalkan',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                if (!widget.isStaff && DummyData.canRenewMembership(member))
                  FilledButton(
                    onPressed: () => _confirmAction(
                      'Perpanjang Membership',
                      'Mulai periode baru pada '
                          '${_date(DummyData.renewalDate(member))}.\n'
                          'Lapangan dan jam tetap sama.\n'
                          'Total: ${DummyData.formatRupiah(member.price)}',
                      () => DummyData.renewMembership(member) != null,
                    ),
                    child: const Text('Perpanjang'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = DummyData.membershipHistory;

    final records = all.where((member) {
      final matchStatus = _filter == 'Semua' || member.statusLabel == _filter;

      final matchPhone =
          widget.isStaff || member.customerPhone.contains(_phone);

      return matchStatus && matchPhone;
    }).toList();

    records.sort((a, b) {
      if (_sort == 'Terlama') {
        return a.createdAt.compareTo(b.createdAt);
      }

      if (_sort == 'Jadwal Terdekat') {
        return a.startDate.compareTo(b.startDate);
      }

      return b.createdAt.compareTo(a.createdAt);
    });

    final activeCount = all
        .where((member) => member.status == MembershipStatus.active)
        .length;

    final revenue = all
        .where((member) => member.isPaid)
        .fold<int>(0, (sum, member) => sum + member.price);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (widget.isStaff)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Statistik Membership',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Text('Total pendaftaran: ${all.length}'),
                  Text('Membership aktif: $activeCount'),
                  Text('Pendapatan: ${DummyData.formatRupiah(revenue)}'),
                ],
              ),
            ),
          ),
        if (!widget.isStaff)
          TextField(
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Cari berdasarkan nomor HP',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                _phone = value.trim();
              });
            },
          ),
        const SizedBox(height: 12),
        DropdownButton<String>(
          isExpanded: true,
          value: _filter,
          items:
              const [
                'Semua',
                'Belum Bayar',
                'Terjadwal',
                'Aktif',
                'Pembayaran Expired',
                'Expired',
                'Dibatalkan',
              ].map((value) {
                return DropdownMenuItem(value: value, child: Text(value));
              }).toList(),
          onChanged: (value) {
            setState(() {
              _filter = value!;
            });
          },
        ),
        Row(
          children: [
            Expanded(
              child: DropdownButton<String>(
                isExpanded: true,
                value: _sort,
                items: const ['Terbaru', 'Terlama', 'Jadwal Terdekat'].map((
                  value,
                ) {
                  return DropdownMenuItem(value: value, child: Text(value));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _sort = value!;
                  });
                },
              ),
            ),
            IconButton(
              tooltip: 'Perbarui status',
              onPressed: () => setState(() {}),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (records.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('Belum ada data membership.')),
          ),
        ...records.map(_buildMemberCard),
      ],
    );
  }
}
