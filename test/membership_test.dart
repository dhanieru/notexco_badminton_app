import 'package:flutter_test/flutter_test.dart';
import 'package:notexco_app/data/dummy_data.dart';
import 'package:notexco_app/models/membership_record.dart';

void main() {
  setUp(() {
    DummyData.membershipHistory.clear();
  });

  test('Pendaftaran membership dan jadwal berulang', () {
    final court = DummyData.courts.first;
    final date = DateTime.now().add(const Duration(days: 7));

    final member = DummyData.registerMembership(
      customerName: 'Andi',
      customerPhone: '081234567890',
      court: court,
      startDate: date,
      startHour: 18,
    )!;

    expect(member.price, 550000);
    expect(member.sessions.length, 4);
    expect(member.status, MembershipStatus.pendingPayment);

    for (final item in member.sessions) {
      expect(item.timeSlots.length, 4);

      for (final time in item.timeSlots) {
        expect(DummyData.isSlotBooked(court.id, item.dateKey, time), true);
      }
    }

    final duplicate = DummyData.registerMembership(
      customerName: 'Budi',
      customerPhone: '081234567891',
      court: court,
      startDate: date,
      startHour: 18,
    );

    expect(duplicate, isNull);
    expect(DummyData.membershipHistory.length, 1);

    member.cancelledAt = DateTime.now();

    expect(
      DummyData.isSlotBooked(court.id, member.sessions.first.dateKey, '18:00'),
      false,
    );
  });

  test('Jam mulai membership tidak valid', () {
    final sessions = DummyData.generateMembershipSessions(
      DummyData.courts.first,
      DateTime.now(),
      20,
    );

    expect(sessions, isEmpty);
  });
}
