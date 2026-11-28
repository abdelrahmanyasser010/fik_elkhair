import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/map_constants.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models.dart';

class MapLocationPickerScreen extends StatefulWidget {
  final String title;
  final PlaceRef? initialPlace;

  const MapLocationPickerScreen({
    super.key,
    required this.title,
    this.initialPlace,
  });

  @override
  State<MapLocationPickerScreen> createState() => _MapLocationPickerScreenState();
}

class _MapLocationPickerScreenState extends State<MapLocationPickerScreen> {
  late final MapController _mapController;
  late LatLng _currentCenter;
  PlaceRef? _selectedPlace;
  bool _isLoadingAddress = false;
  bool _isLocatingUser = false;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();

    if (widget.initialPlace?.lat != null && widget.initialPlace?.lng != null) {
      _currentCenter = LatLng(widget.initialPlace!.lat!, widget.initialPlace!.lng!);
      _selectedPlace = widget.initialPlace;
    } else {
      _currentCenter = const LatLng(
        MapConstants.defaultLatitude,
        MapConstants.defaultLongitude,
      );
    }

    // تحديد عنوان النقطة الأولى
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_selectedPlace == null) {
        _fetchAddressForCenter();
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  void _onPositionChanged(MapCamera camera, bool hasGesture) {
    _currentCenter = camera.center;
    if (hasGesture) {
      // إلغاء أي طلب سابق أثناء التحريك
      _debounceTimer?.cancel();
      setState(() {
        _isLoadingAddress = true;
      });
      // بعد توقف حركة اليد بـ 600ms نجلب العنوان
      _debounceTimer = Timer(const Duration(milliseconds: 650), () {
        _fetchAddressForCenter();
      });
    }
  }

  Future<void> _fetchAddressForCenter() async {
    if (!mounted) return;
    setState(() => _isLoadingAddress = true);

    final place = await LocationService.instance.reverseGeocode(
      _currentCenter.latitude,
      _currentCenter.longitude,
    );

    if (!mounted) return;
    setState(() {
      _isLoadingAddress = false;
      _selectedPlace = place ??
          PlaceRef(
            label: 'موقع محدد',
            address: '${_currentCenter.latitude.toStringAsFixed(4)}, ${_currentCenter.longitude.toStringAsFixed(4)}',
            lat: _currentCenter.latitude,
            lng: _currentCenter.longitude,
          );
    });
  }

  Future<void> _locateUser() async {
    setState(() => _isLocatingUser = true);

    final position = await LocationService.instance.getCurrentPosition();

    if (!mounted) return;
    setState(() => _isLocatingUser = false);

    if (position != null) {
      final userLatLng = LatLng(position.latitude, position.longitude);
      _mapController.move(userLatLng, 16.0);
      _currentCenter = userLatLng;
      _fetchAddressForCenter();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر تحديد موقعك الحالي. تأكد من تفعيل الـ GPS وإعطاء الصلاحية.'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMapbox = MapConstants.isUsingMapbox;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isMapbox ? AppColors.primary.withValues(alpha: 0.12) : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.layers_rounded,
                  size: 14,
                  color: isMapbox ? AppColors.primary : AppColors.muted,
                ),
                const SizedBox(width: 4),
                Text(
                  isMapbox ? 'Mapbox' : 'OpenStreetMap',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isMapbox ? AppColors.primary : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // 1. الخريطة التفاعلية
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentCenter,
              initialZoom: MapConstants.defaultZoom,
              minZoom: 4,
              maxZoom: 18,
              onPositionChanged: _onPositionChanged,
            ),
            children: [
              TileLayer(
                urlTemplate: MapConstants.tileUrlTemplate,
                userAgentPackageName: 'com.feekalkhair.app',
                maxZoom: 19,
              ),
            ],
          ),

          // 2. دبوس المنتصف الثابت مع نقطة الهبوط
          Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 36), // ليكون سن الدبوس على المركز بالضبط
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.place_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryDark,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3. أزرار التحكم الجانبية (GPS + Zoom)
          Positioned(
            left: 16,
            bottom: 220,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'map_locate_user',
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  onPressed: _isLocatingUser ? null : _locateUser,
                  child: _isLocatingUser
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location_rounded),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'map_zoom_in',
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.ink,
                  onPressed: () {
                    final zoom = _mapController.camera.zoom + 1;
                    _mapController.move(_currentCenter, zoom);
                  },
                  child: const Icon(Icons.add_rounded),
                ),
                const SizedBox(height: 4),
                FloatingActionButton.small(
                  heroTag: 'map_zoom_out',
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.ink,
                  onPressed: () {
                    final zoom = _mapController.camera.zoom - 1;
                    _mapController.move(_currentCenter, zoom);
                  },
                  child: const Icon(Icons.remove_rounded),
                ),
              ],
            ),
          ),

          // 4. البطاقة السفلية لتأكيد المكان
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.mint,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.location_on_rounded, color: AppColors.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (_isLoadingAddress)
                                Row(
                                  children: [
                                    const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'جاري تحديد العنوان بدقة...',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.muted),
                                    ),
                                  ],
                                )
                              else ...[
                                Text(
                                  _selectedPlace?.label ?? 'الموقع المحدد',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _selectedPlace?.address ?? '${_currentCenter.latitude.toStringAsFixed(4)}, ${_currentCenter.longitude.toStringAsFixed(4)}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.muted),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: _isLoadingAddress
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.check_circle_rounded),
                      label: Text(
                        _isLoadingAddress ? 'جاري تحديد العنوان...' : 'تأكيد هذا المكان',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      onPressed: _isLoadingAddress
                          ? null
                          : () {
                              final result = _selectedPlace ??
                                  PlaceRef(
                                    label: 'موقع محدد',
                                    address:
                                        '${_currentCenter.latitude.toStringAsFixed(4)}, ${_currentCenter.longitude.toStringAsFixed(4)}',
                                    lat: _currentCenter.latitude,
                                    lng: _currentCenter.longitude,
                                  );
                              Navigator.pop(context, result);
                            },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
