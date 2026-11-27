import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/storage/local_session_store.dart';
import '../../data/alkhair_repository.dart';
import '../../domain/models.dart';

class AlkhairState extends Equatable {
  final bool loading;
  final UserMode mode;
  final int navIndex;
  final UserProfile? profile;
  final List<HelpRequest> myRequests;
  final List<RequestMatch> matches;
  final List<HelpRequest> helperTrips;
  final List<HelperRoutePlan> helperSchedules;
  final List<SavedPlace> savedPlaces;
  final HelperRoutePlan? currentHelperRoute;
  final Set<NeedReason> helperReasons;
  final int helperMaxDetourMinutes;
  final List<AppNotification> notifications;
  final bool pushEnabled;
  final bool tripAlerts;
  final bool communityAlerts;
  final bool largeText;
  final String errorMessage;

  const AlkhairState({
    this.loading = true,
    this.mode = UserMode.requester,
    this.navIndex = 0,
    this.profile,
    this.myRequests = const [],
    this.matches = const [],
    this.helperTrips = const [],
    this.helperSchedules = const [],
    this.savedPlaces = const [],
    this.currentHelperRoute,
    this.helperReasons = const {
      NeedReason.medical, NeedReason.education, NeedReason.work, NeedReason.elderly,
      NeedReason.mobility, NeedReason.financial, NeedReason.urgent, NeedReason.essential, NeedReason.other,
    },
    this.helperMaxDetourMinutes = 10,
    this.notifications = const [],
    this.pushEnabled = true,
    this.tripAlerts = true,
    this.communityAlerts = true,
    this.largeText = false,
    this.errorMessage = '',
  });

  int get unreadCount => notifications.where((e) => !e.read).length;

  AlkhairState copyWith({
    bool? loading, UserMode? mode, int? navIndex, UserProfile? profile,
    List<HelpRequest>? myRequests, List<RequestMatch>? matches, List<HelpRequest>? helperTrips,
    List<HelperRoutePlan>? helperSchedules, List<SavedPlace>? savedPlaces, HelperRoutePlan? currentHelperRoute,
    Set<NeedReason>? helperReasons, int? helperMaxDetourMinutes, List<AppNotification>? notifications,
    bool? pushEnabled, bool? tripAlerts, bool? communityAlerts, bool? largeText, String? errorMessage,
  }) => AlkhairState(
    loading: loading ?? this.loading, mode: mode ?? this.mode, navIndex: navIndex ?? this.navIndex,
    profile: profile ?? this.profile, myRequests: myRequests ?? this.myRequests, matches: matches ?? this.matches,
    helperTrips: helperTrips ?? this.helperTrips, helperSchedules: helperSchedules ?? this.helperSchedules,
    savedPlaces: savedPlaces ?? this.savedPlaces, currentHelperRoute: currentHelperRoute ?? this.currentHelperRoute,
    helperReasons: helperReasons ?? this.helperReasons, helperMaxDetourMinutes: helperMaxDetourMinutes ?? this.helperMaxDetourMinutes,
    notifications: notifications ?? this.notifications, pushEnabled: pushEnabled ?? this.pushEnabled,
    tripAlerts: tripAlerts ?? this.tripAlerts, communityAlerts: communityAlerts ?? this.communityAlerts,
    largeText: largeText ?? this.largeText, errorMessage: errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [loading, mode, navIndex, profile, myRequests, matches, helperTrips, helperSchedules, savedPlaces, currentHelperRoute, helperReasons, helperMaxDetourMinutes, notifications, pushEnabled, tripAlerts, communityAlerts, largeText, errorMessage];
}

class AlkhairCubit extends Cubit<AlkhairState> {
  final AlkhairRepository repository;
  AlkhairCubit(this.repository) : super(const AlkhairState());

  Future<void> bootstrap() async {
    emit(state.copyWith(loading: true, errorMessage: ''));
    try {
      final results = await Future.wait([
        repository.getProfile(), repository.getMyRequests(), repository.getHelperTrips(),
        repository.getHelperSchedules(), repository.getSavedPlaces(), repository.getNotifications(),
      ]);
      emit(state.copyWith(
        loading: false, errorMessage: '', profile: results[0] as UserProfile,
        myRequests: results[1] as List<HelpRequest>, helperTrips: results[2] as List<HelpRequest>,
        helperSchedules: results[3] as List<HelperRoutePlan>, savedPlaces: results[4] as List<SavedPlace>,
        notifications: results[5] as List<AppNotification>,
      ));
      await refreshMatches();
    } catch (_) {
      emit(state.copyWith(loading: false, errorMessage: 'تعذر تحميل البيانات. جرّب مرة تانية.'));
    }
  }

  void setMode(UserMode mode) { emit(state.copyWith(mode: mode, navIndex: 0)); LocalSessionStore.saveMode(mode); }
  void setNav(int index) => emit(state.copyWith(navIndex: index));
  void setPush(bool value) => emit(state.copyWith(pushEnabled: value));
  void setTripAlerts(bool value) => emit(state.copyWith(tripAlerts: value));
  void setCommunityAlerts(bool value) => emit(state.copyWith(communityAlerts: value));
  void setLargeText(bool value) => emit(state.copyWith(largeText: value));

  Future<void> setHelperReasons(Set<NeedReason> value) async { emit(state.copyWith(helperReasons: value)); await refreshMatches(); }
  Future<void> setHelperMaxDetour(int value) async { emit(state.copyWith(helperMaxDetourMinutes: value)); await refreshMatches(); }

  Future<void> startHelperRoute({
    required String pickup, required String destination, required DateTime departureAt,
    int flexibleWindowMinutes = 15, PlaceRef? pickupPlace, PlaceRef? destinationPlace,
    required int maxDetourMinutes, required Set<NeedReason> acceptedReasons,
  }) async {
    final route = HelperRoutePlan(
      id: 'NOW-${DateTime.now().millisecondsSinceEpoch}', title: 'مشواري الحالي',
      pickupPlace: pickupPlace ?? PlaceRef(label: pickup, address: pickup),
      destinationPlace: destinationPlace ?? PlaceRef(label: destination, address: destination),
      departureAt: departureAt, flexibleWindowMinutes: flexibleWindowMinutes, enabled: true,
      maxDetourMinutes: maxDetourMinutes, acceptedReasons: acceptedReasons,
    );
    emit(state.copyWith(currentHelperRoute: route, helperReasons: acceptedReasons, helperMaxDetourMinutes: maxDetourMinutes));
    await refreshMatches();
  }

  Future<void> saveHelperSchedule(HelperRoutePlan plan) async { await repository.saveHelperSchedule(plan); await refresh(); }
  Future<void> toggleHelperSchedule(String id, bool enabled) async { await repository.toggleHelperSchedule(id, enabled); await refresh(); }

  Future<HelpRequest> createRequest({
    required bool forAnother, required String beneficiary, required String pickup, required String destination,
    PlaceRef? pickupPlace, PlaceRef? destinationPlace, required DateTime scheduledAt, TripType tripType = TripType.oneWay,
    DateTime? returnAt, int flexibleWindowMinutes = 0, required NeedReason reason, required String note,
    RecurrenceRule? recurrence, required bool companion, required bool needsCar, bool womenOnly = false,
  }) async {
    final request = HelpRequest(
      id: 'REQ-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}', requesterName: state.profile?.name ?? 'مستخدم',
      forAnotherPerson: forAnother, beneficiaryName: forAnother ? beneficiary : (state.profile?.name ?? 'مستخدم'),
      pickupPlace: pickupPlace ?? PlaceRef(label: pickup, address: pickup), destinationPlace: destinationPlace ?? PlaceRef(label: destination, address: destination),
      scheduledAt: scheduledAt, tripType: tripType, returnAt: returnAt, flexibleWindowMinutes: flexibleWindowMinutes,
      reason: reason, note: note, recurrence: recurrence, companion: companion, needsCar: needsCar, womenOnly: womenOnly,
      status: HelpRequestStatus.pending,
    );
    final created = await repository.createRequest(request);
    await refresh();
    return created;
  }

  Future<void> refreshMatches() async {
    final matches = await repository.getMatches(route: state.currentHelperRoute, acceptedReasons: state.helperReasons, maxDetourMinutes: state.helperMaxDetourMinutes);
    emit(state.copyWith(matches: matches));
  }

  Future<void> refresh() async {
    final results = await Future.wait([
      repository.getProfile(), repository.getMyRequests(), repository.getHelperTrips(),
      repository.getHelperSchedules(), repository.getSavedPlaces(), repository.getNotifications(),
    ]);
    emit(state.copyWith(
      profile: results[0] as UserProfile, myRequests: results[1] as List<HelpRequest>, helperTrips: results[2] as List<HelpRequest>,
      helperSchedules: results[3] as List<HelperRoutePlan>, savedPlaces: results[4] as List<SavedPlace>, notifications: results[5] as List<AppNotification>,
    ));
    await refreshMatches();
  }

  Future<void> updateProfile({required String name, required String phone, required String governorate, required UserGender gender}) async {
    final p = state.profile;
    if (p == null) return;
    final updated = await repository.updateProfile(p.copyWith(name: name, phone: phone, governorate: governorate, gender: gender));
    emit(state.copyWith(profile: updated));
    await refreshMatches();
  }

  Future<void> completeDemoSignIn({required String name, required String phone, required String governorate, required UserGender gender}) async {
    await updateProfile(name: name, phone: phone, governorate: governorate, gender: gender);
  }

  Future<HelpRequest> acceptMatch(String matchId) async { final request = await repository.acceptMatch(matchId); await refresh(); return request; }
  Future<void> advanceHelperTrip(String requestId, HelpRequestStatus status) async { await repository.advanceHelperTrip(requestId, status); await refresh(); }
  Future<void> cancelRequest(String requestId, String reason) async { await repository.cancelRequest(requestId, reason); await refresh(); }
  Future<void> setRequestRecurrencePaused(String requestId, bool paused) async { await repository.setRequestRecurrencePaused(requestId, paused); await refresh(); }

  Future<void> savePlace(SavedPlace place) async { await repository.savePlace(place); await refresh(); }
  Future<void> deleteSavedPlace(String id) async { await repository.deleteSavedPlace(id); await refresh(); }
  Future<void> submitHelperVerification({required String vehicleType, required String vehicleLabel}) async { final p = await repository.submitHelperVerification(vehicleType: vehicleType, vehicleLabel: vehicleLabel); emit(state.copyWith(profile: p)); await refreshMatches(); }

  Future<void> markRead(String id) async { await repository.markNotificationRead(id); await refresh(); }
  Future<void> markAllRead() async { await repository.markAllNotificationsRead(); await refresh(); }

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
    await repository.updateRequestStatus(id, next); await refresh();
  }

  Future<void> submitFeedback({required String requestId, required bool isHelper, required bool isPositive, String? flag}) async {
    await repository.submitTripFeedback(requestId: requestId, isHelper: isHelper, isPositive: isPositive, flag: flag); await refresh();
  }
  Future<void> reportTripIssue({required String requestId, required String code, String? note}) async { await repository.reportTripIssue(requestId: requestId, code: code, note: note); await refresh(); }
  Future<void> submitSupportTicket({required String subject, required String message}) async { await repository.submitSupportTicket(subject: subject, message: message); await refresh(); }
  Future<void> requestAccountDeletion() async { await repository.requestAccountDeletion(); await refresh(); }
  Future<void> logout() => LocalSessionStore.logout();
}
