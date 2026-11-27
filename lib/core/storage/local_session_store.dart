import 'package:shared_preferences/shared_preferences.dart';

import '../../features/alkhair/domain/models.dart';

class LocalSessionStore {
  static const _onboardingKey = 'onboarding_complete';
  static const _signedInKey = 'signed_in';
  static const _modeKey = 'user_mode';

  static Future<bool> onboardingComplete() async => (await SharedPreferences.getInstance()).getBool(_onboardingKey) ?? false;
  static Future<bool> signedIn() async => (await SharedPreferences.getInstance()).getBool(_signedInKey) ?? false;

  static Future<void> markOnboardingComplete() async => (await SharedPreferences.getInstance()).setBool(_onboardingKey, true);
  static Future<void> setSignedIn(bool value) async => (await SharedPreferences.getInstance()).setBool(_signedInKey, value);

  static Future<UserMode> lastMode() async {
    final raw = (await SharedPreferences.getInstance()).getString(_modeKey);
    return raw == UserMode.helper.name ? UserMode.helper : UserMode.requester;
  }

  static Future<void> saveMode(UserMode mode) async => (await SharedPreferences.getInstance()).setString(_modeKey, mode.name);


  static Future<UserProfile?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('profile_name');
    final phone = prefs.getString('profile_phone');
    final governorate = prefs.getString('profile_governorate');
    if (name == null || phone == null || governorate == null) return null;
    final genderRaw = prefs.getString('profile_gender');
    final verificationRaw = prefs.getString('helper_verification');
    final gender = UserGender.values.where((e) => e.name == genderRaw).firstOrNull ?? UserGender.unspecified;
    final verification = VerificationStatus.values.where((e) => e.name == verificationRaw).firstOrNull ?? VerificationStatus.notStarted;
    return UserProfile(
      name: name, phone: phone, verified: prefs.getBool('profile_verified') ?? true, governorate: governorate, gender: gender,
      helperVerification: verification, vehicleType: prefs.getString('vehicle_type') ?? 'سيارة', vehicleLabel: prefs.getString('vehicle_label') ?? '',
      completedGoodTrips: prefs.getInt('completed_good_trips') ?? 0,
    );
  }

  static Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_name', profile.name);
    await prefs.setString('profile_phone', profile.phone);
    await prefs.setString('profile_governorate', profile.governorate);
    await prefs.setString('profile_gender', profile.gender.name);
    await prefs.setBool('profile_verified', profile.verified);
    await prefs.setString('helper_verification', profile.helperVerification.name);
    await prefs.setString('vehicle_type', profile.vehicleType);
    await prefs.setString('vehicle_label', profile.vehicleLabel);
    await prefs.setInt('completed_good_trips', profile.completedGoodTrips);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_signedInKey, false);
    await prefs.remove(_modeKey);
  }
}


extension _IterableFirstOrNull<T> on Iterable<T> { T? get firstOrNull => isEmpty ? null : first; }
