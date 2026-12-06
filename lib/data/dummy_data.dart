import '../models/court_model.dart';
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

  static final List<BookingRecord> bookingHistory = [];

  static String getTodayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static bool isSlotBooked(String courtId, String dateKey, String time) {
    final key = '${courtId}_$dateKey';
    return bookedSlots[key]?.contains(time) ?? false;
  }

  static void addBookings(String courtId, String dateKey, List<String> times) {
    final key = '${courtId}_$dateKey';
    bookedSlots.putIfAbsent(key, () => []);
    for (final t in times) {
      if (!bookedSlots[key]!.contains(t)) {
        bookedSlots[key]!.add(t);
      }
    }
  }

  static void saveBookingRecord(BookingRecord record) {
    bookingHistory.insert(0, record);
  }

  static bool cancelBooking(BookingRecord record) {
    if (!bookingHistory.contains(record) ||
        record.isCancelled) {
      return false;
    }

    for (final item in record.items) {
      final key = '${item.court.id}_${item.dateKey}';

      final slots = bookedSlots[key];

      if (slots == null) continue;

      for (final time in item.timeSlots) {
        final usedByOtherBooking = bookingHistory.any(
          (other) =>
              other != record &&
              !other.isCancelled &&
              other.items.any(
                (otherItem) =>
                    otherItem.court.id == item.court.id &&
                    otherItem.dateKey == item.dateKey &&
                    otherItem.timeSlots.contains(time),
              ),
        );

        if (!usedByOtherBooking) {
          slots.remove(time);
        }
      }

      if (slots.isEmpty) {
        bookedSlots.remove(key);
      }
    }

    record.isCancelled = true;

    return true;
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