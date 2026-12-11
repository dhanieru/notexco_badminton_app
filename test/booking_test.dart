import 'package:flutter_test/flutter_test.dart';
import 'package:notexco_app/data/dummy_data.dart';

void main() {
  test('Booking expired tidak mengunci jadwal', () {
    final record = DummyData.bookingHistory.first;
    final item = record.items.first;

    expect(record.isExpired, true);

    expect(
      DummyData.isSlotBooked(
        item.court.id,
        item.dateKey,
        item.timeSlots.first,
      ),
      false,
    );
  });
}