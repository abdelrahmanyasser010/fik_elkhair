import '../domain/models.dart';

abstract interface class AlkhairRepository {
  Future<UserProfile> getProfile();
  Future<List<HelpRequest>> getMyRequests();
  Future<List<HelpRequest>> getNearbyRequests();
  Future<List<HelpRequest>> getHelperTrips();
  Future<List<HelperRoutePlan>> getHelperSchedules();
  Future<List<AppNotification>> getNotifications();
  Future<HelpRequest> createRequest(HelpRequest request);
  Future<HelpRequest> updateRequestStatus(String id, HelpRequestStatus status);
  Future<HelperRoutePlan> saveHelperSchedule(HelperRoutePlan plan);
  Future<void> toggleHelperSchedule(String id, bool enabled);
  Future<void> markNotificationRead(String id);
  Future<void> markAllNotificationsRead();
  Future<void> updatePushToken(String token);
}

/// API integration seam:
/// replace MockAlkhairRepository with an implementation that calls your backend.
/// Route matching should be returned by the backend after Google Maps/Routes
/// calculates route overlap, detour time, and pickup proximity.
