import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../models/court_model.dart';
import '../utils/validators.dart';

class MembershipScreen extends StatefulWidget {
  final bool initialIsPro;

  const MembershipScreen({super.key, this.initialIsPro = false});

  @override
  State<MembershipScreen> createState() => _MembershipScreenState();
}

class _MembershipScreenState extends State<MembershipScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  late bool _isPro = widget.initialIsPro;
  CourtModel? _selectedCourt;
  DateTime? _startDate;
  int _startHour = 8;

  int get _price => _isPro ? 850000 : 550000;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final today = DateUtils.dateOnly(DateTime.now());

    final date = await showDatePicker(
      context: context,
      initialDate: _startDate ?? today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 30)),
    );

    if (!mounted || date == null) return;

    setState(() {
      _startDate = date;
    });
  }

  String _formatDate(DateTime date) {
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];

    final day = days[date.weekday - 1];

    return '$day, ${date.day}/${date.month}/${date.year}';
  }

  String _formatHour(int hour) {
    return '${hour.toString().padLeft(2, '0')}:00';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCourt == null || _startDate == null) {
      _showMessage('Pilih lapangan dan tanggal mulai.');
      return;
    }

    final sessions = DummyData.generateMembershipSessions(
      _selectedCourt!,
      _startDate!,
      _startHour,
    );

    if (!DummyData.areMembershipSessionsAvailable(sessions)) {
      _showMessage(
        'Jadwal bentrok atau melewati batas pemesanan. '
        'Silakan pilih jadwal lain.',
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Membership'),
        content: Text(
          'Total: ${DummyData.formatRupiah(_price)}\n\n'
          'Pembayaran dilakukan langsung di lokasi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Daftar'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    final member = DummyData.registerMembership(
      customerName: _nameController.text,
      customerPhone: _phoneController.text,
      court: _selectedCourt!,
      startDate: _startDate!,
      startHour: _startHour,
    );

    if (member == null) {
      _showMessage('Pendaftaran gagal. Periksa jadwal.');
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pendaftaran Berhasil'),
        content: Text(
          'Member ID: ${member.memberId}\n'
          'Kode: ${member.membershipCode}\n'
          'Status: Belum Bayar\n\n'
          'Batas pembayaran:\n'
          '${_formatDate(member.paymentDeadline)}\n'
          '${TimeOfDay.fromDateTime(member.paymentDeadline).format(context)}\n\n'
          'Silakan lakukan pembayaran kepada staf.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final availableCourts = DummyData.courts
        .where((court) => court.isPro == _isPro)
        .toList();

    final sessions = _selectedCourt != null && _startDate != null
        ? DummyData.generateMembershipSessions(
            _selectedCourt!,
            _startDate!,
            _startHour,
          )
        : [];

    return Scaffold(
      appBar: AppBar(title: const Text('Membership')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Pilih Paket Membership',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Standard')),
                ButtonSegment(value: true, label: Text('Pro')),
              ],
              selected: {_isPro},
              onSelectionChanged: (value) {
                setState(() {
                  _isPro = value.first;
                  _selectedCourt = null;
                });
              },
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DummyData.formatRupiah(_price),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text('Masa berlaku 28 hari'),
                    const Text('4 pertemuan per periode'),
                    const Text('4 jam setiap pertemuan'),
                    const Text('Total 16 jam bermain'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameController,
              validator: Validators.validateName,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              validator: Validators.validatePhone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor HP',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<CourtModel>(
              key: ValueKey(_isPro),
              initialValue: _selectedCourt,
              decoration: const InputDecoration(
                labelText: 'Pilih Lapangan',
                border: OutlineInputBorder(),
              ),
              items: availableCourts.map((court) {
                return DropdownMenuItem(value: court, child: Text(court.name));
              }).toList(),
              onChanged: (court) {
                setState(() {
                  _selectedCourt = court;
                });
              },
              validator: (value) {
                return value == null ? 'Pilih lapangan' : null;
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _selectDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(
                _startDate == null
                    ? 'Pilih Tanggal Mulai'
                    : _formatDate(_startDate!),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _startHour,
              decoration: const InputDecoration(
                labelText: 'Jam Bermain',
                border: OutlineInputBorder(),
              ),
              items: List.generate(12, (index) {
                final hour = index + 8;

                return DropdownMenuItem(
                  value: hour,
                  child: Text(
                    '${_formatHour(hour)} - '
                    '${_formatHour(hour + 4)}',
                  ),
                );
              }),
              onChanged: (hour) {
                setState(() {
                  _startHour = hour!;
                });
              },
            ),
            const SizedBox(height: 20),
            if (sessions.isNotEmpty) ...[
              const Text(
                'Jadwal Membership',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              ...List.generate(sessions.length, (index) {
                final item = sessions[index];

                final unavailable = item.timeSlots.any(
                  (time) =>
                      DummyData.isSlotBooked(
                        item.court.id,
                        item.dateKey,
                        time,
                      ) ||
                      DummyData.isSlotClosed(item.dateKey, time),
                );

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    unavailable ? Icons.cancel : Icons.check_circle,
                    color: unavailable ? Colors.red : Colors.green,
                  ),
                  title: Text('Pertemuan ${index + 1}'),
                  subtitle: Text(
                    '${_formatDate(DateTime.parse(item.dateKey))}\n'
                    '${_formatHour(_startHour)} - '
                    '${_formatHour(_startHour + 4)}',
                  ),
                  trailing: Text(
                    unavailable ? 'Tidak tersedia' : 'Tersedia',
                    style: TextStyle(
                      color: unavailable ? Colors.red : Colors.green,
                      fontSize: 12,
                    ),
                  ),
                );
              }),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _register,
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Daftar Membership'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
