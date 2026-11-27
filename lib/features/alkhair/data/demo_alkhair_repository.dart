import '../../../core/storage/local_session_store.dart';
import '../domain/models.dart';
import 'alkhair_repository.dart';

class DemoAlkhairRepository implements AlkhairRepository {
  late UserProfile _profile;
  final List<HelpRequest> _my = [];
  final List<HelpRequest> _community = [];
  final List<HelpRequest> _helperTrips = [];
  final List<AppNotification> _notifications = [];
  final List<HelperRoutePlan> _helperSchedules = [];
  final List<SavedPlace> _savedPlaces = [];
  final Map<String, RequestMatch> _matchCatalog = {};

  DemoAlkhairRepository() {
    final now = DateTime.now();
    _profile = const UserProfile(
      name: 'محمد أحمد',
      phone: '01012345678',
      verified: true,
      governorate: 'القاهرة',
      gender: UserGender.male,
      helperVerification: VerificationStatus.verified,
      vehicleType: 'سيارة',
      vehicleLabel: 'هيونداي إلنترا',
      completedGoodTrips: 17,
    );

    PlaceRef p(String label, String address) => PlaceRef(label: label, address: address);
    RecurrenceRule recurring(Set<int> days) => RecurrenceRule(weekdays: days, startDate: now);

    _my.addAll([
      HelpRequest(
        id: 'REQ-1001', requesterName: 'محمد أحمد', forAnotherPerson: false, beneficiaryName: 'محمد أحمد',
        pickupPlace: p('المنزل - مدينة نصر', 'مدينة نصر، القاهرة'), destinationPlace: p('مستشفى دار الفؤاد - مدينة نصر', 'مدينة نصر، القاهرة'),
        scheduledAt: now.add(const Duration(days: 1, hours: 2)), tripType: TripType.roundTrip, returnAt: now.add(const Duration(days: 1, hours: 5)), flexibleWindowMinutes: 30,
        reason: NeedReason.medical, note: 'موعد متابعة، لا أحتاج مساعدة طبية أثناء الطريق.', companion: true, needsCar: true,
        status: HelpRequestStatus.matched, helperName: 'أحمد مصطفى', helperVehicle: 'هيونداي فيرنا', contactPhone: '01000000001',
      ),
      HelpRequest(
        id: 'REQ-0974', requesterName: 'محمد أحمد', forAnotherPerson: true, beneficiaryName: 'والدتي',
        pickupPlace: p('ميدان الحجاز - مصر الجديدة', 'مصر الجديدة، القاهرة'), destinationPlace: p('مركز غسيل كلوي - روكسي', 'روكسي، القاهرة'),
        scheduledAt: now.subtract(const Duration(days: 3)), flexibleWindowMinutes: 15, reason: NeedReason.medical, note: 'جلسة دورية.',
        recurrence: recurring({DateTime.sunday, DateTime.tuesday, DateTime.thursday}), companion: true, needsCar: true,
        status: HelpRequestStatus.completed, helperName: 'محمود علي', helperVehicle: 'كيا سيراتو', contactPhone: '01000000002',
      ),
    ]);

    _community.addAll([
      HelpRequest(
        id: 'HELP-21', requesterName: 'سارة م.', forAnotherPerson: false, beneficiaryName: 'سارة',
        pickupPlace: p('عباس العقاد - مدينة نصر', 'مدينة نصر، القاهرة'), destinationPlace: p('جامعة عين شمس', 'العباسية، القاهرة'),
        scheduledAt: now.add(const Duration(hours: 1, minutes: 20)), reason: NeedReason.education, note: 'عندي امتحان الساعة 4.',
        companion: false, needsCar: false, womenOnly: true, beneficiaryPraiseCount: 2, status: HelpRequestStatus.pending, contactPhone: '01000000021',
      ),
      HelpRequest(
        id: 'HELP-22', requesterName: 'عم حسين', forAnotherPerson: false, beneficiaryName: 'حسين',
        pickupPlace: p('ميدان الحجاز - مصر الجديدة', 'مصر الجديدة، القاهرة'), destinationPlace: p('مستشفى هليوبوليس', 'مصر الجديدة، القاهرة'),
        scheduledAt: now.add(const Duration(hours: 2, minutes: 40)), reason: NeedReason.medical, note: 'موعد كشف.',
        companion: true, needsCar: true, beneficiaryPraiseCount: 4, status: HelpRequestStatus.pending, contactPhone: '01000000022',
      ),
      HelpRequest(
        id: 'HELP-23', requesterName: 'أميرة أحمد', forAnotherPerson: true, beneficiaryName: 'والدي',
        pickupPlace: p('حدائق القبة', 'حدائق القبة، القاهرة'), destinationPlace: p('مركز غسيل كلوي - روكسي', 'روكسي، القاهرة'),
        scheduledAt: now.add(const Duration(days: 1, hours: 1)), reason: NeedReason.medical, note: 'علاج دوري، معه مرافق.',
        recurrence: recurring({DateTime.saturday, DateTime.tuesday}), companion: true, needsCar: true, beneficiaryPraiseCount: 5,
        status: HelpRequestStatus.pending, contactPhone: '01000000023',
      ),
      HelpRequest(
        id: 'HELP-24', requesterName: 'محمود ر.', forAnotherPerson: false, beneficiaryName: 'محمود',
        pickupPlace: p('الهرم - الجيزة', 'الهرم، الجيزة'), destinationPlace: p('مجمع التحرير - القاهرة', 'وسط البلد، القاهرة'),
        scheduledAt: now.add(const Duration(hours: 3)), reason: NeedReason.essential, note: 'إنهاء أوراق ضرورية.',
        companion: false, needsCar: false, status: HelpRequestStatus.pending, contactPhone: '01000000024',
      ),
    ]);

    _matchCatalog.addAll({
      'M21': RequestMatch(id: 'M21', request: _community[0], detourMinutes: 4, pickupDistanceKm: .8, pickupEtaMinutes: 6, score: .92),
      'M22': RequestMatch(id: 'M22', request: _community[1], detourMinutes: 7, pickupDistanceKm: 1.3, pickupEtaMinutes: 9, score: .86),
      'M23': RequestMatch(id: 'M23', request: _community[2], detourMinutes: 10, pickupDistanceKm: 2.1, pickupEtaMinutes: 13, score: .78),
      'M24': RequestMatch(id: 'M24', request: _community[3], detourMinutes: 14, pickupDistanceKm: 2.6, pickupEtaMinutes: 15, score: .63),
    });

    _helperTrips.addAll([
      HelpRequest(
        id: 'GOOD-301', requesterName: 'أم خالد', forAnotherPerson: false, beneficiaryName: 'خالد',
        pickupPlace: p('سيدي بشر - الإسكندرية', 'سيدي بشر، الإسكندرية'), destinationPlace: p('مستشفى جمال عبد الناصر', 'الإسكندرية'),
        scheduledAt: now.subtract(const Duration(days: 2, hours: 3)), reason: NeedReason.medical, note: 'موعد متابعة.',
        companion: true, needsCar: true, status: HelpRequestStatus.completed, helperName: 'محمد أحمد', helperVehicle: 'هيونداي إلنترا',
      ),
      HelpRequest(
        id: 'GOOD-287', requesterName: 'يوسف ع.', forAnotherPerson: false, beneficiaryName: 'يوسف',
        pickupPlace: p('المنصورة', 'المنصورة، الدقهلية'), destinationPlace: p('جامعة المنصورة', 'المنصورة، الدقهلية'),
        scheduledAt: now.subtract(const Duration(days: 6)), reason: NeedReason.education, note: 'امتحان صباحي.',
        companion: false, needsCar: false, status: HelpRequestStatus.completed, helperName: 'محمد أحمد', helperVehicle: 'هيونداي إلنترا',
      ),
    ]);

    _helperSchedules.add(
      HelperRoutePlan(
        id: 'SCH-1', title: 'طريق الشغل الصبح',
        pickupPlace: p('مدينة نصر', 'القاهرة'), destinationPlace: p('وسط القاهرة', 'القاهرة'),
        departureAt: DateTime(now.year, now.month, now.day, 8),
        recurrence: recurring({DateTime.sunday, DateTime.monday, DateTime.tuesday, DateTime.wednesday, DateTime.thursday}),
        enabled: true, maxDetourMinutes: 10,
        acceptedReasons: const {NeedReason.medical, NeedReason.education, NeedReason.elderly, NeedReason.mobility, NeedReason.essential},
      ),
    );

    _savedPlaces.addAll([
      SavedPlace(id: 'SP1', title: 'المنزل', place: p('المنزل', 'مدينة نصر، القاهرة'), iconKey: 'home'),
      SavedPlace(id: 'SP2', title: 'العمل', place: p('العمل', 'وسط القاهرة'), iconKey: 'work'),
    ]);

    _notifications.addAll([
      AppNotification(id: 'N1', title: 'تم قبول طلبك ❤️', body: 'أحمد مصطفى وافق يساعدك في مشوار المستشفى غدًا.', createdAt: now.subtract(const Duration(minutes: 18)), read: false, type: 'matched'),
      AppNotification(id: 'N2', title: 'تذكير بالموعد', body: 'مشوارك إلى المستشفى غدًا. تأكد من نقطة الانطلاق.', createdAt: now.subtract(const Duration(hours: 3)), read: false, type: 'reminder'),
      AppNotification(id: 'N3', title: 'في حد في سكتك ❤️', body: 'ظهر طلب مناسب لجدول «طريق الشغل الصبح».', createdAt: now.subtract(const Duration(hours: 5)), read: true, type: 'route_match'),
    ]);
  }

  @override Future<UserProfile> getProfile() async { _profile = await LocalSessionStore.loadProfile() ?? _profile; return _profile; }
  @override Future<UserProfile> updateProfile(UserProfile profile) async { _profile = profile; await LocalSessionStore.saveProfile(_profile); return _profile; }
  @override Future<List<HelpRequest>> getMyRequests() async => List.unmodifiable(_my);
  @override Future<List<HelpRequest>> getHelperTrips() async => List.unmodifiable(_helperTrips);
  @override Future<List<HelperRoutePlan>> getHelperSchedules() async => List.unmodifiable(_helperSchedules);
  @override Future<List<SavedPlace>> getSavedPlaces() async => List.unmodifiable(_savedPlaces);
  @override Future<List<AppNotification>> getNotifications() async => List.unmodifiable(_notifications);

  @override
  Future<List<RequestMatch>> getMatches({required HelperRoutePlan? route, required Set<NeedReason> acceptedReasons, required int maxDetourMinutes}) async {
    if (route == null) return const [];
    final now = DateTime.now();
    final profile = _profile;
    final matches = _matchCatalog.values.where((m) {
      final r = m.request;
      if (r.status != HelpRequestStatus.pending) return false;
      if (!acceptedReasons.contains(r.reason) || m.detourMinutes > maxDetourMinutes) return false;
      if (r.womenOnly && profile.gender != UserGender.female) return false;
      final requiresCar = r.needsCar || r.reason == NeedReason.medical || r.reason == NeedReason.elderly || r.reason == NeedReason.mobility;
      if (requiresCar && !profile.hasCar) return false;
      final helperWindowStart = route.departureAt.subtract(Duration(minutes: route.flexibleWindowMinutes));
      final helperWindowEnd = route.departureAt.add(Duration(minutes: route.flexibleWindowMinutes + 240));
      final requestWindowStart = r.scheduledAt.subtract(Duration(minutes: r.flexibleWindowMinutes));
      final requestWindowEnd = r.scheduledAt.add(Duration(minutes: r.flexibleWindowMinutes + 60));
      final timeCompatible = requestWindowEnd.isAfter(helperWindowStart) && requestWindowStart.isBefore(helperWindowEnd);
      final sameMetroArea = _sameArea(route.pickup, route.destination, r.pickup, r.destination);
      final noScheduleConflict = !_hasScheduleConflict(r, excludeRequestId: r.id);
      return timeCompatible && sameMetroArea && noScheduleConflict && r.scheduledAt.isAfter(now.subtract(const Duration(hours: 1)));
    }).toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    return matches;
  }

  bool _isActive(HelpRequestStatus status) => switch (status) {
    HelpRequestStatus.pending || HelpRequestStatus.matched || HelpRequestStatus.helperOnWay || HelpRequestStatus.arrived || HelpRequestStatus.inTrip => true,
    HelpRequestStatus.completed || HelpRequestStatus.cancelled => false,
  };

  ({DateTime start, DateTime end}) _legBusyWindow(TripLeg leg) {
    final start = leg.scheduledAt.subtract(Duration(minutes: leg.flexibleWindowMinutes));
    final end = leg.scheduledAt.add(Duration(minutes: leg.flexibleWindowMinutes + 90));
    return (start: start, end: end);
  }

  bool _overlaps(HelpRequest a, HelpRequest b) {
    for (final aLeg in a.legs) {
      final aw = _legBusyWindow(aLeg);
      for (final bLeg in b.legs) {
        final bw = _legBusyWindow(bLeg);
        if (aw.end.isAfter(bw.start) && bw.end.isAfter(aw.start)) return true;
      }
    }
    return false;
  }

  bool _hasScheduleConflict(HelpRequest candidate, {String? excludeRequestId}) {
    final ownActive = _my.where((r) => r.id != excludeRequestId && _isActive(r.status));
    final helpingActive = _helperTrips.where((r) => r.id != excludeRequestId && _isActive(r.status));
    return ownActive.any((r) => _overlaps(candidate, r)) || helpingActive.any((r) => _overlaps(candidate, r));
  }

  bool _isValidHelperTransition(HelpRequestStatus from, HelpRequestStatus to) => switch (from) {
    HelpRequestStatus.helperOnWay => to == HelpRequestStatus.arrived,
    HelpRequestStatus.arrived => to == HelpRequestStatus.inTrip,
    HelpRequestStatus.inTrip => to == HelpRequestStatus.completed,
    _ => false,
  };

  bool _sameArea(String a, String b, String c, String d) {
    const cairoTokens = ['القاهرة', 'مدينة نصر', 'مصر الجديدة', 'روكسي', 'العباسية', 'حدائق القبة', 'وسط'];
    final helperCairo = cairoTokens.any((t) => a.contains(t) || b.contains(t));
    final requestCairo = cairoTokens.any((t) => c.contains(t) || d.contains(t));
    if (helperCairo && requestCairo) return true;
    final words = '$a $b'.split(' ').where((e) => e.length > 3).toSet();
    return words.any((w) => c.contains(w) || d.contains(w));
  }

  @override
  Future<HelpRequest> createRequest(HelpRequest request) async {
    if (_hasScheduleConflict(request)) throw StateError('schedule_conflict');
    _my.insert(0, request);
    _notify('تم نشر طلبك', 'هنعرض طلبك للأشخاص اللي طريقهم ووقتهم مناسبين لمشوارك.', 'request');
    return request;
  }

  @override
  Future<HelpRequest> updateRequestStatus(String id, HelpRequestStatus status) async {
    final i = _my.indexWhere((e) => e.id == id);
    if (i < 0) throw StateError('Request not found');
    var updated = _my[i].copyWith(status: status);
    if (status == HelpRequestStatus.matched && updated.helperName == null) {
      updated = updated.copyWith(helperName: 'أحمد مصطفى', helperVehicle: 'هيونداي فيرنا', contactPhone: '01000000001');
    }
    _my[i] = updated;
    _notifyForStatus(updated);
    return updated;
  }

  @override
  Future<HelpRequest> acceptMatch(String matchId) async {
    final match = _matchCatalog[matchId];
    if (match == null) throw StateError('Match not found');
    final request = match.request;
    if (!_profile.canTransportPeople) throw StateError('helper_verification_required');
    final requiresCar = request.needsCar || request.reason == NeedReason.medical || request.reason == NeedReason.elderly || request.reason == NeedReason.mobility;
    if (requiresCar && !_profile.hasCar) throw StateError('car_required');
    if (request.womenOnly && _profile.gender != UserGender.female) throw StateError('female_helper_required');
    if (_hasScheduleConflict(request, excludeRequestId: request.id)) throw StateError('schedule_conflict');
    final communityIndex = _community.indexWhere((e) => e.id == request.id);
    if (communityIndex < 0 || _community[communityIndex].status != HelpRequestStatus.pending) throw StateError('request_unavailable');
    final accepted = request.copyWith(status: HelpRequestStatus.helperOnWay, helperName: _profile.name, helperVehicle: _profile.vehicleLabel);
    _community[communityIndex] = accepted;
    _matchCatalog[matchId] = RequestMatch(id: match.id, request: accepted, detourMinutes: match.detourMinutes, pickupDistanceKm: match.pickupDistanceKm, pickupEtaMinutes: match.pickupEtaMinutes, score: match.score);
    _helperTrips.insert(0, accepted);
    _notify('تم تأكيد مساعدتك ❤️', 'اتجه لنقطة الانطلاق في الموعد المحدد.', 'helper_accepted');
    return accepted;
  }

  @override
  Future<HelpRequest> advanceHelperTrip(String requestId, HelpRequestStatus status) async {
    final i = _helperTrips.indexWhere((e) => e.id == requestId);
    if (i < 0) throw StateError('Trip not found');
    final current = _helperTrips[i];
    if (!_isValidHelperTransition(current.status, status)) throw StateError('invalid_trip_transition');
    final updated = current.copyWith(status: status);
    _helperTrips[i] = updated;
    final communityIndex = _community.indexWhere((e) => e.id == requestId);
    if (communityIndex >= 0) _community[communityIndex] = updated;
    if (status == HelpRequestStatus.completed) {
      _profile = _profile.copyWith(completedGoodTrips: _profile.completedGoodTrips + 1);
      await LocalSessionStore.saveProfile(_profile);
    }
    _notifyForStatus(updated, helperSide: true);
    return updated;
  }

  @override
  Future<void> cancelRequest(String id, String reason) async {
    final i = _my.indexWhere((e) => e.id == id);
    if (i >= 0) {
      _my[i] = _my[i].copyWith(status: HelpRequestStatus.cancelled, cancellationReason: reason);
      _notify('تم إلغاء الطلب', 'اتلغى الطلب وتم تحديث حالته.', 'cancelled');
      return;
    }
    final h = _helperTrips.indexWhere((e) => e.id == id);
    if (h >= 0) {
      final cancelled = _helperTrips[h].copyWith(status: HelpRequestStatus.cancelled, cancellationReason: reason);
      _helperTrips[h] = cancelled;
      final c = _community.indexWhere((e) => e.id == id);
      if (c >= 0) _community[c] = cancelled;
      _notify('تم إلغاء المساعدة', 'اتلغت مشاركتك في المشوار وتم تحديث حالته.', 'cancelled');
    }
  }

  @override
  Future<void> setRequestRecurrencePaused(String id, bool paused) async {
    final i = _my.indexWhere((e) => e.id == id);
    if (i < 0 || _my[i].recurrence == null) return;
    _my[i] = _my[i].copyWith(recurrence: _my[i].recurrence!.copyWith(paused: paused));
    _notify(paused ? 'تم إيقاف المشوار المتكرر مؤقتًا' : 'تم استئناف المشوار المتكرر', paused ? 'لن ننشئ مواعيد جديدة للسلسلة حتى تستأنفها.' : 'السلسلة المتكررة عادت للعمل.', 'recurrence');
  }

  @override
  Future<HelperRoutePlan> saveHelperSchedule(HelperRoutePlan plan) async {
    final i = _helperSchedules.indexWhere((e) => e.id == plan.id);
    if (i >= 0) { _helperSchedules[i] = plan; } else { _helperSchedules.insert(0, plan); }
    _notify('تم حفظ جدول المساعدة', 'هنستخدم جدولك لإظهار فرص الخير المناسبة في وقتها.', 'schedule');
    return plan;
  }

  @override Future<void> toggleHelperSchedule(String id, bool enabled) async { final i = _helperSchedules.indexWhere((e) => e.id == id); if (i >= 0) _helperSchedules[i] = _helperSchedules[i].copyWith(enabled: enabled); }
  @override Future<SavedPlace> savePlace(SavedPlace place) async { final i = _savedPlaces.indexWhere((e) => e.id == place.id); if (i >= 0) { _savedPlaces[i] = place; } else { _savedPlaces.add(place); } return place; }
  @override Future<void> deleteSavedPlace(String id) async { _savedPlaces.removeWhere((e) => e.id == id); }

  @override
  Future<UserProfile> submitHelperVerification({required String vehicleType, required String vehicleLabel}) async {
    _profile = _profile.copyWith(vehicleType: vehicleType, vehicleLabel: vehicleLabel, helperVerification: VerificationStatus.verified);
    await LocalSessionStore.saveProfile(_profile);
    _notify('تم توثيق حساب المساعدة', 'حسابك جاهز لقبول مشاوير الأشخاص المناسبة.', 'verification');
    return _profile;
  }

  @override Future<void> markNotificationRead(String id) async { final i = _notifications.indexWhere((e) => e.id == id); if (i >= 0) _notifications[i] = _notifications[i].copyWith(read: true); }
  @override Future<void> markAllNotificationsRead() async { for (var i = 0; i < _notifications.length; i++) { _notifications[i] = _notifications[i].copyWith(read: true); } }
  @override Future<void> updatePushToken(String token) async {}

  @override
  Future<void> submitTripFeedback({required String requestId, required bool isHelper, required bool isPositive, String? flag}) async {
    void apply(List<HelpRequest> list) {
      final idx = list.indexWhere((r) => r.id == requestId);
      if (idx < 0) return;
      final req = list[idx];
      list[idx] = req.copyWith(
        helperFeedback: isHelper ? (isPositive ? 'eligible' : (flag ?? 'ineligible')) : req.helperFeedback,
        requesterFeedback: !isHelper ? (isPositive ? 'respectful' : (flag ?? 'issue')) : req.requesterFeedback,
      );
    }
    apply(_my); apply(_helperTrips); apply(_community);
  }

  @override Future<void> reportTripIssue({required String requestId, required String code, String? note}) async { _notify('تم استلام البلاغ', 'البلاغ مرتبط بالمشوار $requestId وسيظهر للإدارة للمراجعة.', 'report'); }
  @override Future<void> submitSupportTicket({required String subject, required String message}) async { _notify('تم إرسال رسالتك للدعم', 'هنراجع رسالتك بعنوان «$subject».', 'support'); }
  @override Future<void> requestAccountDeletion() async { _notify('تم تسجيل طلب حذف الحساب', 'الطلب مسجل في الـDemo وجاهز للربط بسياسة الحذف في الـBackend.', 'account_deletion'); }

  void _notify(String title, String body, String type) => _notifications.insert(0, AppNotification(id: 'N${DateTime.now().microsecondsSinceEpoch}', title: title, body: body, createdAt: DateTime.now(), read: false, type: type));
  void _notifyForStatus(HelpRequest r, {bool helperSide = false}) {
    final n = switch (r.status) {
      HelpRequestStatus.matched => ('تم قبول طلبك ❤️', '${r.helperName ?? 'متطوع'} وافق يساعدك في المشوار.'),
      HelpRequestStatus.helperOnWay => (helperSide ? 'بدأت مشوار الخير' : 'المتطوع في الطريق', helperSide ? 'اتجه لنقطة الانطلاق.' : 'الشخص اللي هيساعدك بدأ يتحرك لنقطة الانطلاق.'),
      HelpRequestStatus.arrived => ('وصل لنقطة الانطلاق', helperSide ? 'تأكد من اسم المستفيد قبل البدء.' : 'المتطوع وصل. تأكد من الاسم وبيانات المركبة.'),
      HelpRequestStatus.inTrip => ('بدأ المشوار', 'المشوار بدأ ويمكن متابعة حالته داخل التطبيق.'),
      HelpRequestStatus.completed => ('تم المشوار بالخير ❤️', 'اكتمل المشوار ويمكن للطرفين التقييم.'),
      _ => null,
    };
    if (n != null) _notify(n.$1, n.$2, r.status.name);
  }
}
