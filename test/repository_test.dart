import 'package:feek_alkhair/features/alkhair/data/demo_alkhair_repository.dart';
import 'package:feek_alkhair/features/alkhair/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('matching requires a helper route and keeps women-only requests away from male helper', () async {
    final repo = DemoAlkhairRepository();
    final noRoute = await repo.getMatches(route: null, acceptedReasons: NeedReason.values.toSet(), maxDetourMinutes: 25);
    expect(noRoute, isEmpty);

    final now = DateTime.now();
    final route = HelperRoutePlan(
      id: 'NOW', title: 'مشوار',
      pickupPlace: const PlaceRef(label: 'مدينة نصر', address: 'القاهرة'),
      destinationPlace: const PlaceRef(label: 'وسط القاهرة', address: 'القاهرة'),
      departureAt: now.add(const Duration(minutes: 10)), enabled: true, maxDetourMinutes: 25,
      acceptedReasons: NeedReason.values.toSet(),
    );
    final matches = await repo.getMatches(route: route, acceptedReasons: NeedReason.values.toSet(), maxDetourMinutes: 25);
    expect(matches, isNotEmpty);
    expect(matches.any((m) => m.request.womenOnly), isFalse);
  });

  test('accepting a match creates one central helper trip and advancing updates it', () async {
    final repo = DemoAlkhairRepository();
    final now = DateTime.now();
    final route = HelperRoutePlan(
      id: 'NOW', title: 'مشوار',
      pickupPlace: const PlaceRef(label: 'مدينة نصر', address: 'القاهرة'),
      destinationPlace: const PlaceRef(label: 'وسط القاهرة', address: 'القاهرة'),
      departureAt: now.add(const Duration(minutes: 10)), enabled: true, maxDetourMinutes: 25,
      acceptedReasons: NeedReason.values.toSet(),
    );
    final matches = await repo.getMatches(route: route, acceptedReasons: NeedReason.values.toSet(), maxDetourMinutes: 25);
    final accepted = await repo.acceptMatch(matches.first.id);
    expect(accepted.status, HelpRequestStatus.helperOnWay);
    expect((await repo.getHelperTrips()).first.id, accepted.id);

    final arrived = await repo.advanceHelperTrip(accepted.id, HelpRequestStatus.arrived);
    expect(arrived.status, HelpRequestStatus.arrived);
    expect((await repo.getHelperTrips()).first.status, HelpRequestStatus.arrived);
  });

  test('helper trip state machine rejects skipping stages', () async {
    final repo = DemoAlkhairRepository();
    final now = DateTime.now();
    final route = HelperRoutePlan(
      id: 'NOW-SM', title: 'مشوار',
      pickupPlace: const PlaceRef(label: 'مدينة نصر', address: 'القاهرة'),
      destinationPlace: const PlaceRef(label: 'وسط القاهرة', address: 'القاهرة'),
      departureAt: now.add(const Duration(minutes: 10)), enabled: true, maxDetourMinutes: 25,
      acceptedReasons: NeedReason.values.toSet(),
    );
    final matches = await repo.getMatches(route: route, acceptedReasons: NeedReason.values.toSet(), maxDetourMinutes: 25);
    final accepted = await repo.acceptMatch(matches.first.id);
    expect(
      () => repo.advanceHelperTrip(accepted.id, HelpRequestStatus.completed),
      throwsA(isA<StateError>()),
    );
  });

  test('creating an overlapping request is rejected', () async {
    final repo = DemoAlkhairRepository();
    final existing = (await repo.getMyRequests()).first;
    final request = HelpRequest(
      id: 'REQ-CONFLICT',
      requesterName: 'محمد أحمد',
      forAnotherPerson: false,
      beneficiaryName: 'محمد أحمد',
      pickupPlace: const PlaceRef(label: 'المنزل', address: 'القاهرة'),
      destinationPlace: const PlaceRef(label: 'المستشفى', address: 'القاهرة'),
      scheduledAt: existing.scheduledAt.add(const Duration(minutes: 10)),
      reason: NeedReason.essential,
      note: '',
      companion: false,
      needsCar: false,
      status: HelpRequestStatus.pending,
    );
    expect(() => repo.createRequest(request), throwsA(isA<StateError>()));
  });

}
