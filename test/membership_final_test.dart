import 'package:flutter_test/flutter_test.dart';
import 'package:notexco_app/data/dummy_data.dart';
import 'package:notexco_app/models/booking_record.dart';
import 'package:notexco_app/models/membership_record.dart';

MembershipRecord createMember() {
  return DummyData.registerMembership(
    customerName: 'Andi',
    customerPhone: '081234567890',
    court: DummyData.courts.first,
    startDate: DateTime.now().add(const Duration(days: 7)),
    startHour: 18,
  )!;
}

void main() {
  setUp(() {
    DummyData.resetBookings();
  });

  test('Pembayaran dan pembatalan membership', () {
    final member = createMember();

    expect(member.status, MembershipStatus.pendingPayment);
    expect(DummyData.payMembership(member), true);
    expect(member.status, MembershipStatus.scheduled);

    expect(DummyData.payMembership(member), false);
    expect(DummyData.cancelMembership(member), false);

    expect(DummyData.cancelMembership(member, isStaff: true), true);

    expect(member.status, MembershipStatus.cancelled);

    for (final item in member.sessions) {
      for (final time in item.timeSlots) {
        expect(
          DummyData.isSlotBooked(item.court.id, item.dateKey, time),
          false,
        );
      }
    }
  });

  test('Perpanjangan membership', () {
    final member = createMember();

    expect(DummyData.renewMembership(member), isNull);

    DummyData.payMembership(member);

    final renewed = DummyData.renewMembership(member)!;

    expect(renewed.memberId, member.memberId);
    expect(renewed.membershipCode, isNot(member.membershipCode));
    expect(renewed.startDate, member.endDate);
    expect(renewed.sessions.length, 4);
    expect(renewed.status, MembershipStatus.pendingPayment);

    expect(DummyData.renewMembership(member), isNull);
  });

  test('Bentrok booking reguler pada pertemuan keempat', () {
    final court = DummyData.courts.first;
    final date = DateTime.now().add(const Duration(days: 7));

    final sessions = DummyData.generateMembershipSessions(court, date, 18);

    DummyData.saveBookingRecord(
      BookingRecord(
        bookingCode: 'TEST-001',
        createdAt: DateTime.now(),
        customerName: 'Budi',
        customerPhone: '081234567891',
        items: [sessions.last],
        racketCount: 0,
        courtSubtotal: 160000,
        racketSubtotal: 0,
        grandTotal: 160000,
      ),
    );

    expect(
      DummyData.registerMembership(
        customerName: 'Andi',
        customerPhone: '081234567890',
        court: court,
        startDate: date,
        startHour: 18,
      ),
      isNull,
    );

    expect(DummyData.membershipHistory, isEmpty);
  });

  test('Pembayaran expired melepaskan slot', () {
    final member = createMember();

    final expired = MembershipRecord(
      memberId: 'MEM-TEST',
      membershipCode: 'EXCO-MTEST',
      customerName: member.customerName,
      customerPhone: member.customerPhone,
      court: member.court,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      startDate: member.startDate,
      startHour: member.startHour,
      sessions: member.sessions,
    );

    DummyData.membershipHistory
      ..clear()
      ..add(expired);

    expect(expired.status, MembershipStatus.paymentExpired);
    expect(DummyData.payMembership(expired), false);

    final item = expired.sessions.first;

    expect(
      DummyData.isSlotBooked(item.court.id, item.dateKey, item.timeSlots.first),
      false,
    );
  });

  test('Reset data simulasi', () {
    createMember();

    DummyData.resetBookings();

    expect(DummyData.membershipHistory, isEmpty);
    expect(DummyData.bookingHistory.length, 1);
    expect(DummyData.bookingHistory.first.isExpired, true);

    expect(
      DummyData.isSlotBooked('C1', DummyData.getTodayKey(), '19:00'),
      true,
    );
  });
}
