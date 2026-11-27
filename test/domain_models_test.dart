import 'package:feek_alkhair/features/alkhair/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('round trip exposes two independent legs', () {
    final now = DateTime(2026, 9, 14, 9);
    final request = HelpRequest(
      id: 'R1', requesterName: 'محمد', forAnotherPerson: false, beneficiaryName: 'محمد',
      pickupPlace: const PlaceRef(label: 'البيت', address: 'القاهرة'),
      destinationPlace: const PlaceRef(label: 'المستشفى', address: 'القاهرة'),
      scheduledAt: now, tripType: TripType.roundTrip, returnAt: now.add(const Duration(hours: 3)),
      reason: NeedReason.medical, note: '', companion: false, needsCar: true, status: HelpRequestStatus.pending,
    );
    expect(request.legs, hasLength(2));
    expect(request.legs.last.pickup.label, 'المستشفى');
    expect(request.legs.last.destination.label, 'البيت');
  });

  test('recurrence is structured and produces Arabic label', () {
    final rule = RecurrenceRule(weekdays: const {DateTime.sunday, DateTime.tuesday, DateTime.thursday}, startDate: DateTime(2026, 9, 13));
    expect(rule.label, contains('الأحد'));
    expect(rule.label, contains('الثلاثاء'));
    expect(rule.label, contains('الخميس'));
  });
}
