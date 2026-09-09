import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/alkhair_repository.dart';
import '../../domain/models.dart';

class AlkhairState extends Equatable {
  final bool loading;
  final UserMode mode;
  final int navIndex;
  final UserProfile? profile;
  final List<HelpRequest> myRequests;
  final List<HelpRequest> nearbyRequests;
  final List<HelpRequest> helperTrips;
  final List<HelperRoutePlan> helperSchedules;
  final HelperRoutePlan? currentHelperRoute;
  final Set<NeedReason> helperReasons;
  final int helperMaxDetourMinutes;
  final List<AppNotification> notifications;
  final bool helperAvailable;
  final bool pushEnabled;
  final bool tripAlerts;
  final bool communityAlerts;
  final bool largeText;

  const AlkhairState({
    this.loading = true,
    this.mode = UserMode.requester,
    this.navIndex = 0,
    this.profile,
    this.myRequests = const [],
    this.nearbyRequests = const [],
    this.helperTrips = const [],
    this.helperSchedules = const [],
    this.currentHelperRoute,
    this.helperReasons = const {
      NeedReason.medical,
      NeedReason.education,
      NeedReason.work,
      NeedReason.elderly,
      NeedReason.mobility,
      NeedReason.financial,
      NeedReason.urgent,
      NeedReason.essential,
      NeedReason.other,
    },
    this.helperMaxDetourMinutes = 10,
    this.notifications = const [],
    this.helperAvailable = true,
    this.pushEnabled = true,
    this.tripAlerts = true,
    this.communityAlerts = true,
    this.largeText = false,
  });

  int get unreadCount => notifications.where((e) => !e.read).length;

  List<HelpRequest> get matchedNearbyRequests {
    final result = nearbyRequests
        .where((e) => helperReasons.contains(e.reason) && e.detourMinutes <= helperMaxDetourMinutes)
        .toList()
      ..sort((a, b) => a.detourMinutes.compareTo(b.detourMinutes));
    return result;
  }

  AlkhairState copyWith({
    bool? loading,
    UserMode? mode,
    int? navIndex,
    UserProfile? profile,
    List<HelpRequest>? myRequests,
    List<HelpRequest>? nearbyRequests,
    List<HelpRequest>? helperTrips,
    List<HelperRoutePlan>? helperSchedules,
    HelperRoutePlan? currentHelperRoute,
    Set<NeedReason>? helperReasons,
    int? helperMaxDetourMinutes,
    List<AppNotification>? notifications,
    bool? helperAvailable,
    bool? pushEnabled,
    bool? tripAlerts,
    bool? communityAlerts,
    bool? largeText,
  }) => AlkhairState(
    loading: loading ?? this.loading,
    mode: mode ?? this.mode,
    navIndex: navIndex ?? this.navIndex,
    profile: profile ?? this.profile,
    myRequests: myRequests ?? this.myRequests,
    nearbyRequests: nearbyRequests ?? this.nearbyRequests,
    helperTrips: helperTrips ?? this.helperTrips,
    helperSchedules: helperSchedules ?? this.helperSchedules,
    currentHelperRoute: currentHelperRoute ?? this.currentHelperRoute,
    helperReasons: helperReasons ?? this.helperReasons,
    helperMaxDetourMinutes: helperMaxDetourMinutes ?? this.helperMaxDetourMinutes,
    notifications: notifications ?? this.notifications,
    helperAvailable: helperAvailable ?? this.helperAvailable,
    pushEnabled: pushEnabled ?? this.pushEnabled,
    tripAlerts: tripAlerts ?? this.tripAlerts,
    communityAlerts: communityAlerts ?? this.communityAlerts,
    largeText: largeText ?? this.largeText,
  );

  @override
  List<Object?> get props => [loading, mode, navIndex, profile, myRequests, nearbyRequests, helperTrips, helperSchedules, currentHelperRoute, helperReasons, helperMaxDetourMinutes, notifications, helperAvailable, pushEnabled, tripAlerts, communityAlerts, largeText];
}

class AlkhairCubit extends Cubit<AlkhairState> {
  final AlkhairRepository repository;
  AlkhairCubit(this.repository) : super(const AlkhairState());

  Future<void> bootstrap() async {
    final results = await Future.wait([
      repository.getProfile(),
      repository.getMyRequests(),
      repository.getNearbyRequests(),
      repository.getHelperTrips(),
      repository.getHelperSchedules(),
      repository.getNotifications(),
    ]);
    emit(state.copyWith(
      loading: false,
      profile: results[0] as UserProfile,
      myRequests: results[1] as List<HelpRequest>,
      nearbyRequests: results[2] as List<HelpRequest>,
      helperTrips: results[3] as List<HelpRequest>,
      helperSchedules: results[4] as List<HelperRoutePlan>,
      notifications: results[5] as List<AppNotification>,
    ));
  }

  void setMode(UserMode mode) => emit(state.copyWith(mode: mode, navIndex: 0));
  void setNav(int index) => emit(state.copyWith(navIndex: index));
  void setHelperAvailable(bool value) => emit(state.copyWith(helperAvailable: value));
  void setPush(bool value) => emit(state.copyWith(pushEnabled: value));
  void setTripAlerts(bool value) => emit(state.copyWith(tripAlerts: value));
  void setCommunityAlerts(bool value) => emit(state.copyWith(communityAlerts: value));
  void setLargeText(bool value) => emit(state.copyWith(largeText: value));
  void setHelperReasons(Set<NeedReason> value) => emit(state.copyWith(helperReasons: value));
  void setHelperMaxDetour(int value) => emit(state.copyWith(helperMaxDetourMinutes: value));

  void startHelperRoute({
    required String pickup,
    required String destination,
    required DateTime departureAt,
    required int maxDetourMinutes,
    required Set<NeedReason> acceptedReasons,
  }) {
    final route = HelperRoutePlan(
      id: 'NOW-${DateTime.now().millisecondsSinceEpoch}',
      title: 'مشواري الحالي',
      pickup: pickup,
      destination: destination,
      departureAt: departureAt,
      daysLabel: 'اليوم',
      recurring: false,
      enabled: true,
      maxDetourMinutes: maxDetourMinutes,
      acceptedReasons: acceptedReasons,
    );
    emit(state.copyWith(
      currentHelperRoute: route,
      helperReasons: acceptedReasons,
      helperMaxDetourMinutes: maxDetourMinutes,
      helperAvailable: true,
    ));
  }

  Future<void> saveHelperSchedule(HelperRoutePlan plan) async {
    await repository.saveHelperSchedule(plan);
    await refresh();
  }

  Future<void> toggleHelperSchedule(String id, bool enabled) async {
    await repository.toggleHelperSchedule(id, enabled);
    await refresh();
  }

  Future<HelpRequest> createRequest({
    required bool forAnother,
    required String beneficiary,
    required String pickup,
    required String destination,
    required DateTime scheduledAt,
    required NeedReason reason,
    required String note,
    required bool recurring,
    required String recurrenceLabel,
    required bool companion,
    required bool needsCar,
  }) async {
    final request = HelpRequest(
      id: 'REQ-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      requesterName: state.profile?.name ?? 'مستخدم',
      forAnotherPerson: forAnother,
      beneficiaryName: forAnother ? beneficiary : (state.profile?.name ?? 'مستخدم'),
      pickup: pickup,
      destination: destination,
      scheduledAt: scheduledAt,
      reason: reason,
      note: note,
      recurring: recurring,
      recurrenceLabel: recurrenceLabel,
      companion: companion,
      needsCar: needsCar,
      routeDistanceKm: 1.1,
      detourMinutes: 7,
      status: HelpRequestStatus.pending,
    );
    await repository.createRequest(request);
    await refresh();
    return request;
  }

  Future<void> refresh() async {
    final results = await Future.wait([
      repository.getMyRequests(),
      repository.getNearbyRequests(),
      repository.getHelperTrips(),
      repository.getHelperSchedules(),
      repository.getNotifications(),
    ]);
    emit(state.copyWith(
      myRequests: results[0] as List<HelpRequest>,
      nearbyRequests: results[1] as List<HelpRequest>,
      helperTrips: results[2] as List<HelpRequest>,
      helperSchedules: results[3] as List<HelperRoutePlan>,
      notifications: results[4] as List<AppNotification>,
    ));
  }

  Future<void> markRead(String id) async {
    await repository.markNotificationRead(id);
    await refresh();
  }

  Future<void> markAllRead() async {
    await repository.markAllNotificationsRead();
    await refresh();
  }

  Future<void> demoAdvanceRequest(String id) async {
    final req = state.myRequests.firstWhere((e) => e.id == id);
    final next = switch (req.status) {
      HelpRequestStatus.pending => HelpRequestStatus.matched,
      HelpRequestStatus.matched => HelpRequestStatus.helperOnWay,
      HelpRequestStatus.helperOnWay => HelpRequestStatus.arrived,
      HelpRequestStatus.arrived => HelpRequestStatus.inTrip,
      HelpRequestStatus.inTrip => HelpRequestStatus.completed,
      _ => req.status,
    };
    await repository.updateRequestStatus(id, next);
    await refresh();
  }
}
