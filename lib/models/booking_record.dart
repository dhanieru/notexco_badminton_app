import 'booking_item.dart';

class BookingRecord {
  final String bookingCode;
  final DateTime createdAt;
  final String customerName;
  final String customerPhone;
  final List<BookingItem> items;
  final int racketCount;
  final int courtSubtotal;
  final int racketSubtotal;
  final int grandTotal;
  bool isPaid;
  bool isCancelled;

  BookingRecord({
    required this.bookingCode,
    required this.createdAt,
    required this.customerName,
    required this.customerPhone,
    required this.items,
    required this.racketCount,
    required this.courtSubtotal,
    required this.racketSubtotal,
    required this.grandTotal,
    this.isPaid = false,
    this.isCancelled = false,
  });

  DateTime get earliestSchedule {
    DateTime? earliest;
    for (final item in items) {
      final dateParts = item.dateKey.split('-');
      final year = int.parse(dateParts[0]);
      final month = int.parse(dateParts[1]);
      final day = int.parse(dateParts[2]);

      for (final slot in item.timeSlots) {
        final timeParts = slot.split(':');
        final hour = int.parse(timeParts[0]);
        final minute = int.parse(timeParts[1]);
        final dt = DateTime(year, month, day, hour, minute);

        if (earliest == null || dt.isBefore(earliest)) {
          earliest = dt;
        }
      }
    }
    return earliest ?? createdAt;
  }

  bool get isExpired {
    if (isPaid || isCancelled) return false;
    final expirationDeadline = earliestSchedule.add(
      const Duration(minutes: 30),
    );
    return DateTime.now().isAfter(expirationDeadline);
  }
}
