import '../models/court_model.dart';
import '../models/booking_item.dart';
import '../models/booking_record.dart';

class DummyData {
  static const String gorName = 'EXCO Badminton Center';
  static const String gorAddress = 'Jl. Banua Anyar';
  static const String gorPhoneNumber = '0813169622';
  static const String gorHours = '08:00 - 23:00 WITA';
  static const int racketRentalPrice = 15000;

  static const List<String> facilities = [
    'Parkir Luas',
    'Kantin & Minuman',
    'Mushola',
    'Toilet & Ruang Ganti',
    'Sewa Raket',
  ];

  static const List<CourtModel> courts = [
    CourtModel(
      id: 'C1',
      name: 'Lapangan 1',
      type: 'Standar',
      pricePerHour: 40000,
      isPro: false,
      description: 'Lantai interlock standar latihan dengan sirkulasi udara baik.',
    ),
    CourtModel(
      id: 'C2',
      name: 'Lapangan 2',
      type: 'Standar',
      pricePerHour: 40000,
      isPro: false,
      description: 'Lantai interlock standar latihan dengan sirkulasi udara baik.',
    ),
    CourtModel(
      id: 'C3',
      name: 'Lapangan 3',
      type: 'Standar',
      pricePerHour: 40000,
      isPro: false,
      description: 'Lantai interlock standar latihan dengan sirkulasi udara baik..',
    ),
    CourtModel(
      id: 'C4',
      name: 'Lapangan 4',
      type: 'Pro (Karpet Vynil)',
      pricePerHour: 60000,
      isPro: true,
      description: 'Karpet vynil standar turnamen, anti-slip dan empuk di lutut. Sirkulasi udara bagus.',
    ),
  ];

  static const List<String> timeSlots = [
    '08:00', '09:00', '10:00', '11:00', '12:00',
    '13:00', '14:00', '15:00', '16:00', '17:00',
    '18:00', '19:00', '20:00', '21:00', '22:00',
  ];

  static final Map<String, List<String>> bookedSlots = {
    'C1_${getTodayKey()}': ['19:00', '20:00', '21:00'],
    'C2_${getTodayKey()}': ['18:00', '19:00', '20:00'],
    'C3_${getTodayKey()}': ['19:00', '20:00'],
    'C4_${getTodayKey()}': ['17:00'],
  };

  static BookingRecord _createExpiredDummyRecord() {
  final yesterday = DateTime.now().subtract(const Duration(days: 1));
  final dateKey =
      '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';

  return BookingRecord(
    bookingCode: 'EXCO-0099',
    createdAt: yesterday.subtract(const Duration(hours: 2)),
    customerName: 'Budi (Simulasi Expired)',
    customerPhone: '081299887766',
    items: [
      BookingItem(
        court: courts[0],
        dateKey: dateKey,
        dateLabel: 'Kemarin (Simulasi)',
        timeSlots: const ['19:00', '20:00'],
      ),
    ],
    racketCount: 0,
    courtSubtotal: 80000,
    racketSubtotal: 0,
    grandTotal: 80000,
    isPaid: false,
    isCancelled: false,
  );
}

  static final List<BookingRecord> bookingHistory = [
    _createExpiredDummyRecord(),
  ];

  static String getTodayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static bool isSlotBooked(String courtId, String dateKey, String time) {
    final key = '${courtId}_$dateKey';

    if (bookedSlots[key]?.contains(time) ?? false) {
      return true;
    }

    for (final record in bookingHistory) {
      if (record.isCancelled || record.isExpired) {
        continue;
      }

      for (final item in record.items) {
        if (item.court.id == courtId &&
            item.dateKey == dateKey &&
            item.timeSlots.contains(time)) {
          return true;
        }
      }
    }

    return false;
  }

  static void saveBookingRecord(BookingRecord record) {
    bookingHistory.insert(0, record);
  }

  static bool cancelBooking(BookingRecord record) {
    if (!bookingHistory.contains(record) ||
        record.isCancelled ||
        record.isPaid ||
        record.isExpired) {
      return false;
    }

    record.isCancelled = true;

    return true;
  }

  static bool isSlotClosed(String dateKey, String time) {
    final schedule = DateTime.parse('${dateKey}T$time:00');

    final minimumTime =
        DateTime.now().add(const Duration(hours: 1));

    return schedule.isBefore(minimumTime);
  }

  static String formatRupiah(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final reverseIndex = str.length - i;
      if (i > 0 && reverseIndex % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(str[i]);
    }
    return 'Rp$buffer';
  }
}