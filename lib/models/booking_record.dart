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
}