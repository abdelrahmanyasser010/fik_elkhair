import '../domain/models.dart';

abstract interface class AlkhairRepository {
  Future<UserProfile> getProfile();
  Future<UserProfile> updateProfile(UserProfile profile);
  Future<List<HelpRequest>> getMyRequests();
  Future<List<HelpRequest>> getHelperTrips();
  Future<List<RequestMatch>> getMatches({
    required HelperRoutePlan? route,
    required Set<NeedReason> acceptedReasons,
    required int maxDetourMinutes,
  });
  Future<List<HelperRoutePlan>> getHelperSchedules();
  Future<List<SavedPlace>> getSavedPlaces();
  Future<List<AppNotification>> getNotifications();
  Future<HelpRequest> createRequest(HelpRequest request);
  Future<HelpRequest> updateRequestStatus(String id, HelpRequestStatus status);
  Future<HelpRequest> acceptMatch(String matchId);
  Future<HelpRequest> advanceHelperTrip(String requestId, HelpRequestStatus status);
  Future<void> cancelRequest(String id, String reason);
  Future<void> setRequestRecurrencePaused(String id, bool paused);
  Future<HelperRoutePlan> saveHelperSchedule(HelperRoutePlan plan);
  Future<void> toggleHelperSchedule(String id, bool enabled);
  Future<SavedPlace> savePlace(SavedPlace place);
  Future<void> deleteSavedPlace(String id);
  Future<UserProfile> submitHelperVerification({required String vehicleType, required String vehicleLabel});
  Future<void> markNotificationRead(String id);
  Future<void> markAllNotificationsRead();
  Future<void> updatePushToken(String token);
  Future<void> submitTripFeedback({required String requestId, required bool isHelper, required bool isPositive, String? flag});
  Future<void> reportTripIssue({required String requestId, required String code, String? note});
  Future<void> submitSupportTicket({required String subject, required String message});
  Future<void> requestAccountDeletion();
}
