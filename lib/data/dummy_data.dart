import '../models/court_model.dart';
import '../models/booking_item.dart';
import '../models/booking_record.dart';
import '../models/membership_record.dart';
import '../utils/validators.dart';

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
      description:
          'Lantai interlock standar latihan dengan sirkulasi udara baik.',
    ),
    CourtModel(
      id: 'C2',
      name: 'Lapangan 2',
      type: 'Standar',
      pricePerHour: 40000,
      isPro: false,
      description:
          'Lantai interlock standar latihan dengan sirkulasi udara baik.',
    ),
    CourtModel(
      id: 'C3',
      name: 'Lapangan 3',
      type: 'Standar',
      pricePerHour: 40000,
      isPro: false,
      description:
          'Lantai interlock standar latihan dengan sirkulasi udara baik..',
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
    '08:00',
    '09:00',
    '10:00',
    '11:00',
    '12:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
    '18:00',
    '19:00',
    '20:00',
    '21:00',
    '22:00',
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

  static final List<MembershipRecord> membershipHistory = [];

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

    return isMemberSlotBooked(courtId, dateKey, time);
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

    final minimumTime = DateTime.now().add(const Duration(hours: 1));

    return schedule.isBefore(minimumTime);
  }

  static List<BookingItem> generateMembershipSessions(
    CourtModel court,
    DateTime startDate,
    int startHour,
  ) {
    if (startHour < 8 || startHour > 19) return [];

    return List.generate(4, (index) {
      final date = DateTime(
        startDate.year,
        startDate.month,
        startDate.day + (index * 7),
      );

      final dateKey = date.toIso8601String().split('T').first;

      return BookingItem(
        court: court,
        dateKey: dateKey,
        dateLabel: '${date.day}/${date.month}/${date.year}',
        timeSlots: List.generate(4, (i) {
          final hour = startHour + i;
          return '${hour.toString().padLeft(2, '0')}:00';
        }),
      );
    });
  }

  static bool isMemberSlotBooked(String courtId, String dateKey, String time) {
    for (final member in membershipHistory) {
      final status = member.status;

      if (status == MembershipStatus.cancelled ||
          status == MembershipStatus.expired ||
          status == MembershipStatus.paymentExpired) {
        continue;
      }

      for (final item in member.sessions) {
        if (item.court.id == courtId &&
            item.dateKey == dateKey &&
            item.timeSlots.contains(time)) {
          return true;
        }
      }
    }

    return false;
  }

  static bool payMembership(MembershipRecord member) {
    if (!membershipHistory.contains(member) ||
        member.status != MembershipStatus.pendingPayment) {
      return false;
    }

    member.paidAt = DateTime.now();
    return true;
  }

  static bool cancelMembership(
    MembershipRecord member, {
    bool isStaff = false,
  }) {
    if (!membershipHistory.contains(member)) return false;

    final status = member.status;

    final allowed =
        status == MembershipStatus.pendingPayment ||
        (isStaff &&
            (status == MembershipStatus.active ||
                status == MembershipStatus.scheduled));

    if (!allowed) return false;

    member.cancelledAt = DateTime.now();
    return true;
  }

  static bool canRenewMembership(MembershipRecord member) {
    if (!membershipHistory.contains(member) ||
        !member.isPaid ||
        member.isCancelled) {
      return false;
    }

    return !membershipHistory.any(
      (other) =>
          other.memberId == member.memberId &&
          other.startDate.isAfter(member.startDate) &&
          other.status != MembershipStatus.cancelled &&
          other.status != MembershipStatus.paymentExpired,
    );
  }

  static DateTime renewalDate(MembershipRecord member) {
    var date = member.endDate;
    final minimum = DateTime.now().add(const Duration(hours: 1));

    while (!DateTime(
      date.year,
      date.month,
      date.day,
      member.startHour,
    ).isAfter(minimum)) {
      date = date.add(const Duration(days: 7));
    }

    return date;
  }

  static MembershipRecord? renewMembership(MembershipRecord member) {
    if (!canRenewMembership(member)) return null;

    return registerMembership(
      customerName: member.customerName,
      customerPhone: member.customerPhone,
      court: member.court,
      startDate: renewalDate(member),
      startHour: member.startHour,
      memberId: member.memberId,
    );
  }

  static void resetBookings() {
    bookingHistory
      ..clear()
      ..add(_createExpiredDummyRecord());

    membershipHistory.clear();

    bookedSlots
      ..clear()
      ..addAll({
        'C1_${getTodayKey()}': ['19:00', '20:00', '21:00'],
        'C2_${getTodayKey()}': ['18:00', '19:00', '20:00'],
        'C3_${getTodayKey()}': ['19:00', '20:00'],
        'C4_${getTodayKey()}': ['17:00'],
      });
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

  static bool areMembershipSessionsAvailable(List<BookingItem> sessions) {
    if (sessions.length != 4) return false;

    for (final item in sessions) {
      for (final time in item.timeSlots) {
        if (isSlotClosed(item.dateKey, time) ||
            isSlotBooked(item.court.id, item.dateKey, time)) {
          return false;
        }
      }
    }

    return true;
  }

  static MembershipRecord? registerMembership({
    required String customerName,
    required String customerPhone,
    required CourtModel court,
    required DateTime startDate,
    required int startHour,
    String? memberId,
  }) {
    if (Validators.validateName(customerName) != null ||
        Validators.validatePhone(customerPhone) != null ||
        !courts.contains(court)) {
      return null;
    }

    final date = DateTime(startDate.year, startDate.month, startDate.day);

    final sessions = generateMembershipSessions(court, date, startHour);

    if (!areMembershipSessionsAvailable(sessions)) {
      return null;
    }

    final number = (membershipHistory.length + 1).toString().padLeft(4, '0');

    final member = MembershipRecord(
      memberId: memberId ?? 'MEM-$number',
      membershipCode: 'EXCO-M$number',
      customerName: customerName.trim(),
      customerPhone: customerPhone.trim(),
      court: court,
      createdAt: DateTime.now(),
      startDate: date,
      startHour: startHour,
      sessions: sessions,
    );

    if (member.status != MembershipStatus.pendingPayment) {
      return null;
    }

    membershipHistory.insert(0, member);

    return member;
  }
}
