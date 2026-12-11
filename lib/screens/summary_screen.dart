import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../data/dummy_data.dart';
import '../models/booking_item.dart';
import '../models/booking_record.dart';
import 'schedule_screen.dart';
import 'ticket_screen.dart';
import '../utils/validators.dart';

class SummaryScreen extends StatefulWidget {
  final List<BookingItem> bookingItems;

  const SummaryScreen({super.key, required this.bookingItems});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  late List<BookingItem> _items;
  bool _isRentingRacket = false;
  int _racketCount = 0;

  @override
  void initState() {
    super.initState();
    _items = List<BookingItem>.from(widget.bookingItems);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  int get _courtSubtotal {
    return _items.fold(0, (sum, item) => sum + item.subtotal);
  }

  int get _racketSubtotal {
    return _isRentingRacket ? _racketCount * DummyData.racketRentalPrice : 0;
  }

  int get _grandTotal => _courtSubtotal + _racketSubtotal;

  void _removeItem(int index) {
    if (_items.length <= 1) return;
    setState(() {
      _items.removeAt(index);
    });
  }

  Future<void> _addAnotherCourt() async {
    final newItem = await Navigator.push<BookingItem>(
      context,
      MaterialPageRoute(builder: (_) => ScheduleScreen(existingItems: _items)),
    );

    if (!mounted || newItem == null) return;

    setState(() {
      _items.add(newItem);
    });
  }

  void _toggleRacketSwitch(bool value) {
    setState(() {
      _isRentingRacket = value;
      _racketCount = value ? 1 : 0;
    });
  }

  void _incrementRacket() {
    setState(() {
      if (_racketCount < 10) _racketCount++;
    });
  }

  void _decrementRacket() {
    setState(() {
      if (_racketCount > 1) _racketCount--;
    });
  }

  String _generateBookingCode() {
    int number = DummyData.bookingHistory.length + 1;
    String code;

    do {
      code = 'EXCO-${number.toString().padLeft(4, '0')}';
      number++;
    } while (DummyData.bookingHistory.any(
      (record) => record.bookingCode == code,
    ));

    return code;
  }

  Future<void> _confirmCheckout() async {
    if (!_formKey.currentState!.validate()) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Booking'),
        content: Text(
          'Total pembayaran: '
          '${DummyData.formatRupiah(_grandTotal)}\n\n'
          'Apakah Anda yakin ingin melanjutkan booking?',
        ),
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

    _processCheckout();
  }

  void _processCheckout() {
    if (!_formKey.currentState!.validate()) return;

    for (final item in _items) {
      for (final time in item.timeSlots) {
        if (DummyData.isSlotClosed(item.dateKey, time)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Jadwal sudah melewati batas pemesanan.'),
            ),
          );
          return;
        }

        if (DummyData.isSlotBooked(item.court.id, item.dateKey, time)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${item.court.name} pada '
                '${item.dateLabel} jam $time '
                'sudah dipesan.',
              ),
              backgroundColor: Colors.red.shade700,
            ),
          );

          return;
        }
      }
    }

    final bookingCode = _generateBookingCode();
    final customerName = _nameController.text.trim();
    final customerPhone = _phoneController.text.trim();
    final finalRacketCount = _isRentingRacket ? _racketCount : 0;

    final record = BookingRecord(
      bookingCode: bookingCode,
      createdAt: DateTime.now(),
      customerName: customerName,
      customerPhone: customerPhone,
      items: List<BookingItem>.from(_items),
      racketCount: finalRacketCount,
      courtSubtotal: _courtSubtotal,
      racketSubtotal: _racketSubtotal,
      grandTotal: _grandTotal,
    );
    DummyData.saveBookingRecord(record);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => TicketScreen(
          bookingCode: bookingCode,
          customerName: _nameController.text.trim(),
          customerPhone: _phoneController.text.trim(),
          bookingItems: _items,
          racketCount: _isRentingRacket ? _racketCount : 0,
          courtSubtotal: _courtSubtotal,
          racketSubtotal: _racketSubtotal,
          grandTotal: _grandTotal,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.charcoal,
        foregroundColor: Colors.white,
        title: const Text(
          'Konfirmasi Pesanan',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Jadwal Dipilih',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.charcoal,
                  ),
                ),
                Text(
                  '${_items.map((item) => item.court.id).toSet().length} Lapangan',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            ...List.generate(_items.length, (index) {
              final item = _items[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: item.court.isPro
                        ? AppColors.mustard
                        : Colors.grey.shade300,
                    width: item.court.isPro ? 1.5 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            item.court.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.charcoal,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: item.court.isPro
                                  ? AppColors.mustard
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              item.court.isPro ? 'PRO VYNIL' : 'STANDAR',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppColors.charcoal,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (_items.length > 1)
                            InkWell(
                              onTap: () => _removeItem(index),
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: Colors.red.shade600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            item.dateLabel,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: item.timeSlots.map((slot) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.charcoal,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              slot,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.mustard,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const Divider(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${item.totalHours} jam x ${DummyData.formatRupiah(item.court.pricePerHour)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          Text(
                            DummyData.formatRupiah(item.subtotal),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.blue,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),

            OutlinedButton.icon(
              onPressed: _addAnotherCourt,
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text(
                'Tambah Lapangan / Jadwal Lain',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.charcoal,
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.charcoal),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const SizedBox(height: 22),

            const Text(
              'Data Pemesan',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Nama Pemesan',
                      hintText: 'Contoh: Steven',
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    validator: Validators.validateName,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Nomor WhatsApp / HP',
                      hintText: 'Contoh: 081234567890',
                      prefixIcon: const Icon(Icons.phone_android_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    validator: Validators.validatePhone,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            const Text(
              'Tambahan Perlengkapan',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isRentingRacket
                      ? AppColors.mustard
                      : Colors.grey.shade300,
                  width: _isRentingRacket ? 1.5 : 1,
                ),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    value: _isRentingRacket,
                    onChanged: _toggleRacketSwitch,
                    activeThumbColor: AppColors.charcoal,
                    activeTrackColor: AppColors.mustard,
                    title: const Text(
                      'Tambah Sewa Raket? (Opsional)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.charcoal,
                      ),
                    ),
                    subtitle: Text(
                      '${DummyData.formatRupiah(DummyData.racketRentalPrice)} / raket per sesi',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),

                  Visibility(
                    visible: _isRentingRacket,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.grey.shade200),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Jumlah Raket',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.charcoal,
                                ),
                              ),
                              Text(
                                'Subtotal: ${DummyData.formatRupiah(_racketSubtotal)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.blue,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              _buildStepperButton(
                                icon: Icons.remove,
                                onTap: _racketCount > 1
                                    ? _decrementRacket
                                    : null,
                              ),
                              SizedBox(
                                width: 38,
                                child: Text(
                                  '$_racketCount',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.charcoal,
                                  ),
                                ),
                              ),
                              _buildStepperButton(
                                icon: Icons.add,
                                onTap: _incrementRacket,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  _buildPriceRow(
                    'Subtotal Sewa Lapangan',
                    DummyData.formatRupiah(_courtSubtotal),
                  ),
                  if (_isRentingRacket && _racketCount > 0) ...[
                    const SizedBox(height: 8),
                    _buildPriceRow(
                      'Sewa Raket ($_racketCount unit)',
                      DummyData.formatRupiah(_racketSubtotal),
                    ),
                  ],
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Pembayaran',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.charcoal,
                        ),
                      ),
                      Text(
                        DummyData.formatRupiah(_grandTotal),
                        style: const TextStyle(
                          fontSize: 18,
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

      bottomNavigationBar: Container(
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
                      'Total Bayar',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Text(
                      DummyData.formatRupiah(_grandTotal),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppColors.charcoal,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: _confirmCheckout,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text(
                  'Checkout Sekarang',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.charcoal,
                  foregroundColor: AppColors.mustard,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepperButton({
    required IconData icon,
    required VoidCallback? onTap,
  }) {
    final isDisabled = onTap == null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isDisabled ? Colors.grey.shade200 : AppColors.charcoal,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 18,
          color: isDisabled ? Colors.grey.shade400 : AppColors.mustard,
        ),
      ),
    );
  }

  Widget _buildPriceRow(String label, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
        ),
        Text(
          amount,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.charcoal,
          ),
        ),
      ],
    );
  }
}
