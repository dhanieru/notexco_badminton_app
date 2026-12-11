import 'court_model.dart';

class BookingItem {
  final CourtModel court;
  final String dateKey;
  final String dateLabel;
  final List<String> timeSlots;

  BookingItem({
    required this.court,
    required this.dateKey,
    required this.dateLabel,
    required this.timeSlots,
  });

  int get totalHours => timeSlots.length;
  int get subtotal => totalHours * court.pricePerHour;
}
