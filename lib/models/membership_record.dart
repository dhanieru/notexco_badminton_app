import 'court_model.dart';
import 'booking_item.dart';

enum MembershipStatus {
  pendingPayment,
  scheduled,
  active,
  paymentExpired,
  expired,
  cancelled,
}

class MembershipRecord {
  final String memberId;
  final String membershipCode;
  final String customerName;
  final String customerPhone;
  final CourtModel court;
  final DateTime createdAt;
  final DateTime startDate;
  final int startHour;
  final List<BookingItem> sessions;

  DateTime? paidAt;
  DateTime? cancelledAt;

  MembershipRecord({
    required this.memberId,
    required this.membershipCode,
    required this.customerName,
    required this.customerPhone,
    required this.court,
    required this.createdAt,
    required this.startDate,
    required this.startHour,
    required this.sessions,
    this.paidAt,
    this.cancelledAt,
  });

  int get price => court.isPro ? 850000 : 550000;

  DateTime get endDate => startDate.add(const Duration(days: 28));

  DateTime get paymentDeadline {
    final deadline = createdAt.add(const Duration(hours: 24));

    final firstSession = DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
      startHour,
    ).subtract(const Duration(hours: 1));

    return deadline.isBefore(firstSession) ? deadline : firstSession;
  }

  bool get isPaid => paidAt != null;

  bool get isCancelled => cancelledAt != null;

  MembershipStatus get status {
    final now = DateTime.now();

    if (isCancelled) return MembershipStatus.cancelled;

    if (!isPaid) {
      return now.isBefore(paymentDeadline)
          ? MembershipStatus.pendingPayment
          : MembershipStatus.paymentExpired;
    }

    if (!now.isBefore(endDate)) {
      return MembershipStatus.expired;
    }

    if (now.isBefore(startDate)) {
      return MembershipStatus.scheduled;
    }

    return MembershipStatus.active;
  }

  String get statusLabel {
    switch (status) {
      case MembershipStatus.pendingPayment:
        return 'Belum Bayar';
      case MembershipStatus.scheduled:
        return 'Terjadwal';
      case MembershipStatus.active:
        return 'Aktif';
      case MembershipStatus.paymentExpired:
        return 'Pembayaran Expired';
      case MembershipStatus.expired:
        return 'Expired';
      case MembershipStatus.cancelled:
        return 'Dibatalkan';
    }
  }
}
