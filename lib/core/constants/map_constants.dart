/// إعدادات وثوابت الخرائط في تطبيق فيك الخير.
class MapConstants {
  /// ضع هنا الـ Public Access Token الخاص بك من Mapbox (يبدأ بـ pk.eyJ...)
  /// إذا تركته فارغاً أو 'YOUR_MAPBOX_TOKEN_HERE' سيتم استخدام OpenStreetMap المجاني تلقائياً بدون أي مشاكل.
  static const String mapboxAccessToken = '';

  /// ستايل Mapbox الافتراضي (streets-v12 أو outdoors-v12 أو navigation-day-v1)
  static const String mapboxStyleId = 'mapbox/streets-v12';

  /// رابط بلاطات الخريطة المستخدم حالياً
  static String get tileUrlTemplate {
    if (mapboxAccessToken.trim().isNotEmpty && !mapboxAccessToken.contains('YOUR_MAPBOX')) {
      return 'https://api.mapbox.com/styles/v1/$mapboxStyleId/tiles/256/{z}/{x}/{y}@2x?access_token=$mapboxAccessToken';
    }
    // خادم OpenStreetMap المجاني
    return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  }

  /// هل نستخدم Mapbox حالياً؟
  static bool get isUsingMapbox =>
      mapboxAccessToken.trim().isNotEmpty && !mapboxAccessToken.contains('YOUR_MAPBOX');

  /// الإحداثيات الافتراضية عند فتح الخريطة لأول مرة (القاهرة - ميدان التحرير)
  static const double defaultLatitude = 30.0444;
  static const double defaultLongitude = 31.2357;
  static const double defaultZoom = 14.0;
}
