import '../domain/models.dart';
import 'alkhair_repository.dart';

class MockAlkhairRepository implements AlkhairRepository {
  final List<HelpRequest> _my = [];
  final List<AppNotification> _notifications = [];
  final List<HelperRoutePlan> _helperSchedules = [];

  MockAlkhairRepository() {
    final now = DateTime.now();
    _my.addAll([
      HelpRequest(id: 'REQ-1001', requesterName: 'محمد أحمد', forAnotherPerson: false, beneficiaryName: 'محمد أحمد', pickup: 'المنزل - حي مقبل', destination: 'مستشفى بني سويف التخصصي', scheduledAt: now.add(const Duration(days: 1, hours: 2)), reason: NeedReason.medical, note: 'موعد متابعة، لا أحتاج مساعدة طبية أثناء الطريق.', recurring: false, recurrenceLabel: '', companion: true, needsCar: true, routeDistanceKm: 5.4, detourMinutes: 8, status: HelpRequestStatus.matched, helperName: 'أحمد مصطفى', helperVehicle: 'هيونداي فيرنا - ب ن س ٤٢١٧'),
      HelpRequest(id: 'REQ-0974', requesterName: 'محمد أحمد', forAnotherPerson: true, beneficiaryName: 'والدتي', pickup: 'ميدان المديرية', destination: 'مركز الغسيل الكلوي', scheduledAt: now.subtract(const Duration(days: 3)), reason: NeedReason.medical, note: 'جلسة دورية.', recurring: true, recurrenceLabel: 'الأحد والثلاثاء والخميس', companion: true, needsCar: true, routeDistanceKm: 4.1, detourMinutes: 6, status: HelpRequestStatus.completed, helperName: 'محمود علي', helperVehicle: 'كيا سيراتو - س ج ٩٨١٢'),
    ]);
    _helperSchedules.addAll([
      HelperRoutePlan(
        id: 'SCH-1',
        title: 'طريق الشغل الصبح',
        pickup: 'شرق النيل',
        destination: 'وسط البلد',
        departureAt: DateTime(now.year, now.month, now.day, 8, 0),
        daysLabel: 'الأحد - الخميس',
        recurring: true,
        enabled: true,
        maxDetourMinutes: 10,
        acceptedReasons: const {NeedReason.medical, NeedReason.education, NeedReason.elderly, NeedReason.mobility, NeedReason.essential},
      ),
    ]);
    _notifications.addAll([
      AppNotification(id: 'N1', title: 'تم قبول طلبك ❤️', body: 'أحمد مصطفى وافق يساعدك في مشوار المستشفى غدًا.', createdAt: now.subtract(const Duration(minutes: 18)), read: false, type: 'matched'),
      AppNotification(id: 'N2', title: 'تذكير بالموعد', body: 'مشوارك إلى مستشفى بني سويف التخصصي غدًا. تأكد من نقطة الانطلاق.', createdAt: now.subtract(const Duration(hours: 3)), read: false, type: 'reminder'),
      AppNotification(id: 'N3', title: 'في حد في سكتك ❤️', body: 'ظهر طلب مناسب لجدول «طريق الشغل الصبح» بانحراف تجريبي 6 دقائق.', createdAt: now.subtract(const Duration(hours: 5)), read: true, type: 'route_match'),
    ]);
  }

  @override
  Future<UserProfile> getProfile() async => const UserProfile(name: 'محمد أحمد', phone: '01012345678', verified: true, city: 'بني سويف', emergencyContact: 'أحمد محمد - أخي', emergencyPhone: '01098765432', helperVerified: true, vehicleType: 'سيارة', vehicleLabel: 'هيونداي إلنترا - ب س ٣٥٢١', completedGoodTrips: 17);

  @override
  Future<List<HelpRequest>> getMyRequests() async => List.unmodifiable(_my);

  @override
  Future<List<HelpRequest>> getNearbyRequests() async {
    final now = DateTime.now();
    return [
      HelpRequest(id: 'HELP-21', requesterName: 'سارة م.', forAnotherPerson: false, beneficiaryName: 'سارة', pickup: 'كورنيش النيل', destination: 'جامعة بني سويف', scheduledAt: now.add(const Duration(hours: 1, minutes: 20)), reason: NeedReason.education, note: 'عندي امتحان الساعة 4.', recurring: false, recurrenceLabel: '', companion: false, needsCar: false, routeDistanceKm: .8, detourMinutes: 4, status: HelpRequestStatus.pending),
      HelpRequest(id: 'HELP-22', requesterName: 'عم حسين', forAnotherPerson: false, beneficiaryName: 'حسين', pickup: 'حي الزهور', destination: 'مستشفى التأمين الصحي', scheduledAt: now.add(const Duration(hours: 2, minutes: 40)), reason: NeedReason.medical, note: 'موعد كشف.', recurring: false, recurrenceLabel: '', companion: true, needsCar: true, routeDistanceKm: 1.3, detourMinutes: 7, status: HelpRequestStatus.pending),
      HelpRequest(id: 'HELP-23', requesterName: 'أميرة أحمد', forAnotherPerson: true, beneficiaryName: 'والدي', pickup: 'شرق النيل', destination: 'مركز الغسيل الكلوي', scheduledAt: now.add(const Duration(days: 1, hours: 1)), reason: NeedReason.medical, note: 'علاج دوري، معه مرافق.', recurring: true, recurrenceLabel: 'السبت والثلاثاء', companion: true, needsCar: true, routeDistanceKm: 2.1, detourMinutes: 10, status: HelpRequestStatus.pending),
      HelpRequest(id: 'HELP-24', requesterName: 'محمود ر.', forAnotherPerson: false, beneficiaryName: 'محمود', pickup: 'ميدان الزراعيين', destination: 'مجمع المصالح', scheduledAt: now.add(const Duration(hours: 3)), reason: NeedReason.essential, note: 'إنهاء أوراق ضرورية.', recurring: false, recurrenceLabel: '', companion: false, needsCar: false, routeDistanceKm: 2.6, detourMinutes: 14, status: HelpRequestStatus.pending),
    ];
  }

  @override
  Future<List<HelpRequest>> getHelperTrips() async {
    final now = DateTime.now();
    return [
      HelpRequest(id: 'GOOD-301', requesterName: 'أم خالد', forAnotherPerson: false, beneficiaryName: 'خالد', pickup: 'ميدان الزراعيين', destination: 'مستشفى بني سويف الجامعي', scheduledAt: now.subtract(const Duration(days: 2, hours: 3)), reason: NeedReason.medical, note: 'موعد متابعة.', recurring: false, recurrenceLabel: '', companion: true, needsCar: true, routeDistanceKm: .9, detourMinutes: 5, status: HelpRequestStatus.completed, helperName: 'محمد أحمد', helperVehicle: 'هيونداي إلنترا'),
      HelpRequest(id: 'GOOD-287', requesterName: 'يوسف ع.', forAnotherPerson: false, beneficiaryName: 'يوسف', pickup: 'شرق النيل', destination: 'جامعة بني سويف', scheduledAt: now.subtract(const Duration(days: 6)), reason: NeedReason.education, note: 'امتحان صباحي.', recurring: false, recurrenceLabel: '', companion: false, needsCar: false, routeDistanceKm: 1.4, detourMinutes: 7, status: HelpRequestStatus.completed, helperName: 'محمد أحمد', helperVehicle: 'هيونداي إلنترا'),
    ];
  }

  @override
  Future<List<HelperRoutePlan>> getHelperSchedules() async => List.unmodifiable(_helperSchedules);

  @override
  Future<List<AppNotification>> getNotifications() async => List.unmodifiable(_notifications);

  @override
  Future<HelpRequest> createRequest(HelpRequest request) async {
    _my.insert(0, request);
    _notifications.insert(0, AppNotification(id: 'N${DateTime.now().millisecondsSinceEpoch}', title: 'تم نشر طلبك', body: 'هنعرض طلبك للأشخاص اللي طريقهم قريب من مشوارك.', createdAt: DateTime.now(), read: false, type: 'request'));
    return request;
  }

  @override
  Future<HelpRequest> updateRequestStatus(String id, HelpRequestStatus status) async {
    final i = _my.indexWhere((e) => e.id == id);
    if (i < 0) throw StateError('Request not found');

    var updated = _my[i].copyWith(status: status);
    if (status == HelpRequestStatus.matched && updated.helperName == null) {
      updated = updated.copyWith(helperName: 'أحمد مصطفى', helperVehicle: 'هيونداي فيرنا - ب ن س ٤٢١٧');
    }
    _my[i] = updated;

    final notification = switch (status) {
      HelpRequestStatus.matched => ('تم قبول طلبك ❤️', 'أحمد مصطفى وافق يساعدك في المشوار.'),
      HelpRequestStatus.helperOnWay => ('المتطوع في الطريق', 'الشخص اللي هيساعدك بدأ يتحرك لنقطة الانطلاق.'),
      HelpRequestStatus.arrived => ('وصل لنقطة الانطلاق', 'المتطوع وصل. تأكد من الاسم وبيانات المركبة.'),
      HelpRequestStatus.inTrip => ('بدأ المشوار', 'المشوار بدأ ويمكنك مشاركة حالته مع شخص تثق به.'),
      HelpRequestStatus.completed => ('تم المشوار بالخير ❤️', 'اكتمل المشوار. تقدر تشكر وتقيّم الشخص اللي ساعدك.'),
      _ => null,
    };
    if (notification != null) {
      _notifications.insert(0, AppNotification(id: 'N${DateTime.now().millisecondsSinceEpoch}', title: notification.$1, body: notification.$2, createdAt: DateTime.now(), read: false, type: status.name));
    }
    return updated;
  }

  @override
  Future<HelperRoutePlan> saveHelperSchedule(HelperRoutePlan plan) async {
    final i = _helperSchedules.indexWhere((e) => e.id == plan.id);
    if (i >= 0) {
      _helperSchedules[i] = plan;
    } else {
      _helperSchedules.insert(0, plan);
    }
    _notifications.insert(0, AppNotification(id: 'N${DateTime.now().millisecondsSinceEpoch}', title: 'تم حفظ جدول المساعدة', body: 'هنستخدم جدولك لإظهار فرص الخير المناسبة في وقتها.', createdAt: DateTime.now(), read: false, type: 'schedule'));
    return plan;
  }

  @override
  Future<void> toggleHelperSchedule(String id, bool enabled) async {
    final i = _helperSchedules.indexWhere((e) => e.id == id);
    if (i >= 0) _helperSchedules[i] = _helperSchedules[i].copyWith(enabled: enabled);
  }

  @override
  Future<void> markNotificationRead(String id) async {
    final i = _notifications.indexWhere((e) => e.id == id);
    if (i >= 0) _notifications[i] = _notifications[i].copyWith(read: true);
  }

  @override
  Future<void> markAllNotificationsRead() async {
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(read: true);
    }
  }

  @override
  Future<void> updatePushToken(String token) async {}
}
