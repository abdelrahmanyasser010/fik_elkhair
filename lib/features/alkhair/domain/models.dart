import 'package:equatable/equatable.dart';

enum UserMode { requester, helper }
enum HelpRequestStatus { pending, matched, helperOnWay, arrived, inTrip, completed, cancelled }

enum NeedReason { medical, education, work, elderly, mobility, financial, urgent, essential, other }

extension NeedReasonX on NeedReason {
  String get label => switch (this) {
    NeedReason.medical => 'علاج أو مستشفى',
    NeedReason.education => 'دراسة أو امتحان',
    NeedReason.work => 'عمل أو مقابلة',
    NeedReason.elderly => 'كبير سن',
    NeedReason.mobility => 'صعوبة حركة',
    NeedReason.financial => 'ظرف مادي',
    NeedReason.urgent => 'ظرف عاجل',
    NeedReason.essential => 'مشوار ضروري',
    NeedReason.other => 'سبب آخر',
  };
}

class HelpRequest extends Equatable {
  final String id;
  final String requesterName;
  final bool forAnotherPerson;
  final String beneficiaryName;
  final String pickup;
  final String destination;
  final DateTime scheduledAt;
  final NeedReason reason;
  final String note;
  final bool recurring;
  final String recurrenceLabel;
  final bool companion;
  final bool needsCar;
  final double routeDistanceKm;
  final int detourMinutes;
  final HelpRequestStatus status;
  final String? helperName;
  final String? helperVehicle;

  const HelpRequest({
    required this.id,
    required this.requesterName,
    required this.forAnotherPerson,
    required this.beneficiaryName,
    required this.pickup,
    required this.destination,
    required this.scheduledAt,
    required this.reason,
    required this.note,
    required this.recurring,
    required this.recurrenceLabel,
    required this.companion,
    required this.needsCar,
    required this.routeDistanceKm,
    required this.detourMinutes,
    required this.status,
    this.helperName,
    this.helperVehicle,
  });

  HelpRequest copyWith({HelpRequestStatus? status, String? helperName, String? helperVehicle}) => HelpRequest(
    id: id,
    requesterName: requesterName,
    forAnotherPerson: forAnotherPerson,
    beneficiaryName: beneficiaryName,
    pickup: pickup,
    destination: destination,
    scheduledAt: scheduledAt,
    reason: reason,
    note: note,
    recurring: recurring,
    recurrenceLabel: recurrenceLabel,
    companion: companion,
    needsCar: needsCar,
    routeDistanceKm: routeDistanceKm,
    detourMinutes: detourMinutes,
    status: status ?? this.status,
    helperName: helperName ?? this.helperName,
    helperVehicle: helperVehicle ?? this.helperVehicle,
  );

  @override
  List<Object?> get props => [id, status, helperName, helperVehicle];
}

class HelperRoutePlan extends Equatable {
  final String id;
  final String title;
  final String pickup;
  final String destination;
  final DateTime departureAt;
  final String daysLabel;
  final bool recurring;
  final bool enabled;
  final int maxDetourMinutes;
  final Set<NeedReason> acceptedReasons;

  const HelperRoutePlan({
    required this.id,
    required this.title,
    required this.pickup,
    required this.destination,
    required this.departureAt,
    required this.daysLabel,
    required this.recurring,
    required this.enabled,
    required this.maxDetourMinutes,
    required this.acceptedReasons,
  });

  HelperRoutePlan copyWith({
    String? title,
    String? pickup,
    String? destination,
    DateTime? departureAt,
    String? daysLabel,
    bool? recurring,
    bool? enabled,
    int? maxDetourMinutes,
    Set<NeedReason>? acceptedReasons,
  }) => HelperRoutePlan(
    id: id,
    title: title ?? this.title,
    pickup: pickup ?? this.pickup,
    destination: destination ?? this.destination,
    departureAt: departureAt ?? this.departureAt,
    daysLabel: daysLabel ?? this.daysLabel,
    recurring: recurring ?? this.recurring,
    enabled: enabled ?? this.enabled,
    maxDetourMinutes: maxDetourMinutes ?? this.maxDetourMinutes,
    acceptedReasons: acceptedReasons ?? this.acceptedReasons,
  );

  @override
  List<Object?> get props => [id, title, pickup, destination, departureAt, daysLabel, recurring, enabled, maxDetourMinutes, acceptedReasons];
}

class AppNotification extends Equatable {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;
  final String type;

  const AppNotification({required this.id, required this.title, required this.body, required this.createdAt, required this.read, required this.type});
  AppNotification copyWith({bool? read}) => AppNotification(id: id, title: title, body: body, createdAt: createdAt, read: read ?? this.read, type: type);
  @override
  List<Object?> get props => [id, read];
}

class UserProfile extends Equatable {
  final String name;
  final String phone;
  final bool verified;
  final String city;
  final String emergencyContact;
  final String emergencyPhone;
  final bool helperVerified;
  final String vehicleType;
  final String vehicleLabel;
  final int completedGoodTrips;

  const UserProfile({required this.name, required this.phone, required this.verified, required this.city, required this.emergencyContact, required this.emergencyPhone, required this.helperVerified, required this.vehicleType, required this.vehicleLabel, required this.completedGoodTrips});

  UserProfile copyWith({String? name, String? phone, String? city, String? emergencyContact, String? emergencyPhone, bool? helperVerified, String? vehicleType, String? vehicleLabel}) => UserProfile(
    name: name ?? this.name,
    phone: phone ?? this.phone,
    verified: verified,
    city: city ?? this.city,
    emergencyContact: emergencyContact ?? this.emergencyContact,
    emergencyPhone: emergencyPhone ?? this.emergencyPhone,
    helperVerified: helperVerified ?? this.helperVerified,
    vehicleType: vehicleType ?? this.vehicleType,
    vehicleLabel: vehicleLabel ?? this.vehicleLabel,
    completedGoodTrips: completedGoodTrips,
  );

  @override
  List<Object?> get props => [name, phone, city, emergencyContact, emergencyPhone, helperVerified, vehicleType, vehicleLabel, completedGoodTrips];
}
