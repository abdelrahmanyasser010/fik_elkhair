import 'package:equatable/equatable.dart';

enum UserMode { requester, helper }
enum UserGender { male, female, unspecified }
enum TripType { oneWay, roundTrip }
enum HelpRequestStatus { pending, matched, helperOnWay, arrived, inTrip, completed, cancelled }
enum VerificationStatus { notStarted, pending, verified, rejected }

enum NeedReason { medical, education, work, elderly, mobility, financial, urgent, essential, other }

extension UserGenderX on UserGender {
  String get label => switch (this) {
    UserGender.male => 'ذكر',
    UserGender.female => 'أنثى',
    UserGender.unspecified => 'أفضل عدم التحديد',
  };
}

extension TripTypeX on TripType {
  String get label => switch (this) {
    TripType.oneWay => 'ذهاب فقط',
    TripType.roundTrip => 'ذهاب وعودة',
  };
}

class PlaceRef extends Equatable {
  final String label;
  final String address;
  final String? placeId;
  final double? lat;
  final double? lng;

  const PlaceRef({required this.label, required this.address, this.placeId, this.lat, this.lng});

  @override
  List<Object?> get props => [label, address, placeId, lat, lng];
}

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

class RecurrenceRule extends Equatable {
  final Set<int> weekdays; // DateTime.monday = 1 ... sunday = 7
  final DateTime startDate;
  final DateTime? endDate;
  final bool paused;

  const RecurrenceRule({required this.weekdays, required this.startDate, this.endDate, this.paused = false});

  static const weekdayNames = <int, String>{
    DateTime.monday: 'الاثنين',
    DateTime.tuesday: 'الثلاثاء',
    DateTime.wednesday: 'الأربعاء',
    DateTime.thursday: 'الخميس',
    DateTime.friday: 'الجمعة',
    DateTime.saturday: 'السبت',
    DateTime.sunday: 'الأحد',
  };

  String get label {
    final ordered = weekdays.toList()..sort();
    if (ordered.isEmpty) return 'غير محدد';
    return ordered.map((d) => weekdayNames[d] ?? '').where((e) => e.isNotEmpty).join('، ');
  }

  RecurrenceRule copyWith({Set<int>? weekdays, DateTime? startDate, DateTime? endDate, bool? paused}) => RecurrenceRule(
    weekdays: weekdays ?? this.weekdays,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    paused: paused ?? this.paused,
  );

  @override
  List<Object?> get props => [weekdays, startDate, endDate, paused];
}

class TripLeg extends Equatable {
  final String id;
  final PlaceRef pickup;
  final PlaceRef destination;
  final DateTime scheduledAt;
  final int flexibleWindowMinutes;

  const TripLeg({required this.id, required this.pickup, required this.destination, required this.scheduledAt, this.flexibleWindowMinutes = 0});

  @override
  List<Object?> get props => [id, pickup, destination, scheduledAt, flexibleWindowMinutes];
}

class HelpRequest extends Equatable {
  final String id;
  final String requesterName;
  final bool forAnotherPerson;
  final String beneficiaryName;
  final PlaceRef pickupPlace;
  final PlaceRef destinationPlace;
  final DateTime scheduledAt;
  final TripType tripType;
  final DateTime? returnAt;
  final int flexibleWindowMinutes;
  final NeedReason reason;
  final String note;
  final RecurrenceRule? recurrence;
  final bool companion;
  final bool needsCar;
  final bool womenOnly;
  final int beneficiaryPraiseCount;
  final HelpRequestStatus status;
  final String? helperName;
  final String? helperVehicle;
  final String? contactPhone;
  final String? helperFeedback;
  final String? requesterFeedback;
  final String? cancellationReason;

  const HelpRequest({
    required this.id,
    required this.requesterName,
    required this.forAnotherPerson,
    required this.beneficiaryName,
    required this.pickupPlace,
    required this.destinationPlace,
    required this.scheduledAt,
    this.tripType = TripType.oneWay,
    this.returnAt,
    this.flexibleWindowMinutes = 0,
    required this.reason,
    required this.note,
    this.recurrence,
    required this.companion,
    required this.needsCar,
    this.womenOnly = false,
    this.beneficiaryPraiseCount = 0,
    required this.status,
    this.helperName,
    this.helperVehicle,
    this.contactPhone,
    this.helperFeedback,
    this.requesterFeedback,
    this.cancellationReason,
  });

  String get pickup => pickupPlace.label;
  String get destination => destinationPlace.label;
  bool get recurring => recurrence != null;
  String get recurrenceLabel => recurrence?.label ?? '';

  List<TripLeg> get legs => [
    TripLeg(id: '$id-outbound', pickup: pickupPlace, destination: destinationPlace, scheduledAt: scheduledAt, flexibleWindowMinutes: flexibleWindowMinutes),
    if (tripType == TripType.roundTrip && returnAt != null)
      TripLeg(id: '$id-return', pickup: destinationPlace, destination: pickupPlace, scheduledAt: returnAt!, flexibleWindowMinutes: flexibleWindowMinutes),
  ];

  HelpRequest copyWith({
    HelpRequestStatus? status,
    String? helperName,
    String? helperVehicle,
    String? contactPhone,
    TripType? tripType,
    DateTime? returnAt,
    int? flexibleWindowMinutes,
    PlaceRef? pickupPlace,
    PlaceRef? destinationPlace,
    RecurrenceRule? recurrence,
    bool clearRecurrence = false,
    bool? womenOnly,
    int? beneficiaryPraiseCount,
    String? helperFeedback,
    String? requesterFeedback,
    String? cancellationReason,
  }) => HelpRequest(
    id: id,
    requesterName: requesterName,
    forAnotherPerson: forAnotherPerson,
    beneficiaryName: beneficiaryName,
    pickupPlace: pickupPlace ?? this.pickupPlace,
    destinationPlace: destinationPlace ?? this.destinationPlace,
    scheduledAt: scheduledAt,
    tripType: tripType ?? this.tripType,
    returnAt: returnAt ?? this.returnAt,
    flexibleWindowMinutes: flexibleWindowMinutes ?? this.flexibleWindowMinutes,
    reason: reason,
    note: note,
    recurrence: clearRecurrence ? null : (recurrence ?? this.recurrence),
    companion: companion,
    needsCar: needsCar,
    womenOnly: womenOnly ?? this.womenOnly,
    beneficiaryPraiseCount: beneficiaryPraiseCount ?? this.beneficiaryPraiseCount,
    status: status ?? this.status,
    helperName: helperName ?? this.helperName,
    helperVehicle: helperVehicle ?? this.helperVehicle,
    contactPhone: contactPhone ?? this.contactPhone,
    helperFeedback: helperFeedback ?? this.helperFeedback,
    requesterFeedback: requesterFeedback ?? this.requesterFeedback,
    cancellationReason: cancellationReason ?? this.cancellationReason,
  );

  @override
  List<Object?> get props => [id, status, helperName, helperVehicle, tripType, returnAt, flexibleWindowMinutes, pickupPlace, destinationPlace, recurrence, womenOnly, beneficiaryPraiseCount, helperFeedback, requesterFeedback, cancellationReason];
}

class RequestMatch extends Equatable {
  final String id;
  final HelpRequest request;
  final int detourMinutes;
  final double pickupDistanceKm;
  final int pickupEtaMinutes;
  final double score;

  const RequestMatch({required this.id, required this.request, required this.detourMinutes, required this.pickupDistanceKm, required this.pickupEtaMinutes, required this.score});

  @override
  List<Object?> get props => [id, request, detourMinutes, pickupDistanceKm, pickupEtaMinutes, score];
}

class HelperRoutePlan extends Equatable {
  final String id;
  final String title;
  final PlaceRef pickupPlace;
  final PlaceRef destinationPlace;
  final DateTime departureAt;
  final int flexibleWindowMinutes;
  final RecurrenceRule? recurrence;
  final bool enabled;
  final int maxDetourMinutes;
  final Set<NeedReason> acceptedReasons;

  const HelperRoutePlan({
    required this.id,
    required this.title,
    required this.pickupPlace,
    required this.destinationPlace,
    required this.departureAt,
    this.flexibleWindowMinutes = 15,
    this.recurrence,
    required this.enabled,
    required this.maxDetourMinutes,
    required this.acceptedReasons,
  });

  String get pickup => pickupPlace.label;
  String get destination => destinationPlace.label;
  bool get recurring => recurrence != null;
  String get daysLabel => recurrence?.label ?? 'اليوم';

  HelperRoutePlan copyWith({
    String? title,
    PlaceRef? pickupPlace,
    PlaceRef? destinationPlace,
    DateTime? departureAt,
    int? flexibleWindowMinutes,
    RecurrenceRule? recurrence,
    bool? enabled,
    int? maxDetourMinutes,
    Set<NeedReason>? acceptedReasons,
  }) => HelperRoutePlan(
    id: id,
    title: title ?? this.title,
    pickupPlace: pickupPlace ?? this.pickupPlace,
    destinationPlace: destinationPlace ?? this.destinationPlace,
    departureAt: departureAt ?? this.departureAt,
    flexibleWindowMinutes: flexibleWindowMinutes ?? this.flexibleWindowMinutes,
    recurrence: recurrence ?? this.recurrence,
    enabled: enabled ?? this.enabled,
    maxDetourMinutes: maxDetourMinutes ?? this.maxDetourMinutes,
    acceptedReasons: acceptedReasons ?? this.acceptedReasons,
  );

  @override
  List<Object?> get props => [id, title, pickupPlace, destinationPlace, departureAt, flexibleWindowMinutes, recurrence, enabled, maxDetourMinutes, acceptedReasons];
}

class SavedPlace extends Equatable {
  final String id;
  final String title;
  final PlaceRef place;
  final String iconKey;

  const SavedPlace({required this.id, required this.title, required this.place, this.iconKey = 'place'});
  @override
  List<Object?> get props => [id, title, place, iconKey];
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
  final String governorate;
  final UserGender gender;
  final VerificationStatus helperVerification;
  final String vehicleType;
  final String vehicleLabel;
  final int completedGoodTrips;

  const UserProfile({
    required this.name,
    required this.phone,
    required this.verified,
    required this.governorate,
    this.gender = UserGender.unspecified,
    this.helperVerification = VerificationStatus.notStarted,
    required this.vehicleType,
    required this.vehicleLabel,
    required this.completedGoodTrips,
  });

  bool get helperVerified => helperVerification == VerificationStatus.verified;
  bool get canTransportPeople => helperVerified && vehicleType != 'توصيل طلبات/دواء فقط';
  bool get hasCar => vehicleType == 'سيارة';

  UserProfile copyWith({
    String? name,
    String? phone,
    String? governorate,
    UserGender? gender,
    VerificationStatus? helperVerification,
    String? vehicleType,
    String? vehicleLabel,
    int? completedGoodTrips,
  }) => UserProfile(
    name: name ?? this.name,
    phone: phone ?? this.phone,
    verified: verified,
    governorate: governorate ?? this.governorate,
    gender: gender ?? this.gender,
    helperVerification: helperVerification ?? this.helperVerification,
    vehicleType: vehicleType ?? this.vehicleType,
    vehicleLabel: vehicleLabel ?? this.vehicleLabel,
    completedGoodTrips: completedGoodTrips ?? this.completedGoodTrips,
  );

  @override
  List<Object?> get props => [name, phone, governorate, gender, helperVerification, vehicleType, vehicleLabel, completedGoodTrips];
}
