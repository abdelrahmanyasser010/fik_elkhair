import 'dart:async';
import 'package:flutter/material.dart';

import '../../../../core/constants/map_constants.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models.dart';
import 'map_location_picker_screen.dart';

class PlacePickerScreen extends StatefulWidget {
  final String title;
  final PlaceRef? initial;
  const PlacePickerScreen({super.key, required this.title, this.initial});

  @override
  State<PlacePickerScreen> createState() => _PlacePickerScreenState();
}

class _PlacePickerScreenState extends State<PlacePickerScreen> {
  final search = TextEditingController();
  bool _isLocatingGps = false;
  bool _isSearchingOnline = false;
  List<PlaceRef> _onlineResults = [];
  Timer? _searchDebounce;

  static const defaultPlaces = <PlaceRef>[
    PlaceRef(label: 'رمسيس', address: 'ميدان رمسيس، القاهرة', lat: 30.0631, lng: 31.2464),
    PlaceRef(label: 'مدينة نصر', address: 'مدينة نصر، القاهرة', lat: 30.0617, lng: 31.3369),
    PlaceRef(label: 'التجمع الخامس', address: 'القاهرة الجديدة، القاهرة', lat: 30.0074, lng: 31.4285),
    PlaceRef(label: 'الدقي', address: 'الدقي، الجيزة', lat: 30.0385, lng: 31.2124),
    PlaceRef(label: '6 أكتوبر', address: 'مدينة 6 أكتوبر، الجيزة', lat: 29.9723, lng: 30.9575),
    PlaceRef(label: 'الإسكندرية', address: 'محطة الرمل، الإسكندرية', lat: 31.2001, lng: 29.9187),
    PlaceRef(label: 'دمنهور', address: 'دمنهور، البحيرة', lat: 31.0379, lng: 30.4699),
    PlaceRef(label: 'طنطا', address: 'طنطا، الغربية', lat: 30.7865, lng: 31.0004),
    PlaceRef(label: 'المنصورة', address: 'المنصورة، الدقهلية', lat: 31.0409, lng: 31.3785),
    PlaceRef(label: 'الزقازيق', address: 'الزقازيق، الشرقية', lat: 30.5877, lng: 31.5020),
    PlaceRef(label: 'بني سويف', address: 'ميدان المديرية، بني سويف', lat: 29.0661, lng: 31.0994),
    PlaceRef(label: 'الفيوم', address: 'الفيوم', lat: 29.3084, lng: 30.8428),
    PlaceRef(label: 'المنيا', address: 'المنيا', lat: 28.1099, lng: 30.7503),
    PlaceRef(label: 'أسيوط', address: 'أسيوط', lat: 27.1801, lng: 31.1837),
    PlaceRef(label: 'سوهاج', address: 'سوهاج', lat: 26.5569, lng: 31.6948),
    PlaceRef(label: 'قنا', address: 'قنا', lat: 26.1551, lng: 32.7160),
    PlaceRef(label: 'الأقصر', address: 'الأقصر', lat: 25.6872, lng: 32.6396),
    PlaceRef(label: 'أسوان', address: 'أسوان', lat: 24.0889, lng: 32.8998),
    PlaceRef(label: 'السويس', address: 'السويس', lat: 29.9668, lng: 32.5498),
    PlaceRef(label: 'الإسماعيلية', address: 'الإسماعيلية', lat: 30.5965, lng: 32.2715),
    PlaceRef(label: 'بورسعيد', address: 'بورسعيد', lat: 31.2653, lng: 32.3019),
  ];

  @override
  void dispose() {
    _searchDebounce?.cancel();
    search.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();

    final query = value.trim();
    if (query.length < 3) {
      setState(() {
        _onlineResults = [];
        _isSearchingOnline = false;
      });
      return;
    }

    _searchDebounce = Timer(const Duration(milliseconds: 700), () async {
      if (!mounted) return;
      setState(() => _isSearchingOnline = true);

      final results = await LocationService.instance.searchPlaces(query);

      if (!mounted) return;
      setState(() {
        _onlineResults = results;
        _isSearchingOnline = false;
      });
    });
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _isLocatingGps = true);

    final pos = await LocationService.instance.getCurrentPosition();

    if (!mounted) return;

    if (pos == null) {
      setState(() => _isLocatingGps = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر تحديد موقعك. تأكد من تشغيل الـ GPS ومنح الصلاحية.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    // جلب العنوان العربي للنقطة
    final place = await LocationService.instance.reverseGeocode(pos.latitude, pos.longitude);

    if (!mounted) return;
    setState(() => _isLocatingGps = false);

    final finalPlace = place ??
        PlaceRef(
          label: 'موقعي الحالي',
          address: 'الموقع الحالي (${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)})',
          lat: pos.latitude,
          lng: pos.longitude,
        );

    Navigator.pop(context, finalPlace);
  }

  Future<void> _openMapPicker() async {
    final result = await Navigator.push<PlaceRef>(
      context,
      MaterialPageRoute(
        builder: (_) => MapLocationPickerScreen(
          title: widget.title,
          initialPlace: widget.initial,
        ),
      ),
    );

    if (result != null && mounted) {
      Navigator.pop(context, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = search.text.trim().toLowerCase();
    final localFiltered = q.isEmpty
        ? defaultPlaces
        : defaultPlaces.where((p) => '${p.label} ${p.address}'.toLowerCase().contains(q)).toList();

    // دمج النتائج بدون تكرار
    final combinedResults = <PlaceRef>[
      ..._onlineResults,
      ...localFiltered.where((lp) => !_onlineResults.any((op) => op.label == lp.label)),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: PageContainer(
        child: Column(
          children: [
            // حقل البحث
            TextField(
              controller: search,
              autofocus: false,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'ابحث عن منطقة، شارع، مستشفى أو مكان...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _isSearchingOnline
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : (search.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              search.clear();
                              _onSearchChanged('');
                            },
                          )
                        : null),
              ),
            ),
            const SizedBox(height: 12),

            // زر الخريطة التفاعلية
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              color: AppColors.mint.withValues(alpha: 0.5),
              child: ListTile(
                onTap: _openMapPicker,
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.map_rounded, color: Colors.white, size: 22),
                ),
                title: const Text(
                  'تحديد بدقة على الخريطة',
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                ),
                subtitle: Text(
                  MapConstants.isUsingMapbox ? 'خريطة Mapbox التفاعلية' : 'خريطة تفاعلية لتثبيت الدبوس بدقة',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(Icons.chevron_left_rounded, color: AppColors.primaryDark),
              ),
            ),
            const SizedBox(height: 6),

            // زر الموقع الحالي GPS
            Card(
              child: ListTile(
                onTap: _isLocatingGps ? null : _useCurrentLocation,
                leading: CircleAvatar(
                  backgroundColor: AppColors.mint,
                  child: _isLocatingGps
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location_rounded, color: AppColors.primary),
                ),
                title: const Text('استخدم موقعي الحالي'),
                subtitle: Text(
                  _isLocatingGps ? 'جاري تحديد موقعك عبر GPS...' : 'تحديد فوري عبر القمر الصناعي GPS',
                ),
                trailing: const Icon(Icons.chevron_left_rounded),
              ),
            ),
            const SizedBox(height: 10),

            // قائمة النتائج
            Expanded(
              child: q.isNotEmpty && combinedResults.isEmpty && !_isSearchingOnline
                  ? _CustomPlace(query: search.text.trim())
                  : ListView.separated(
                      itemCount: combinedResults.length + (q.isNotEmpty ? 1 : 0),
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        if (q.isNotEmpty && index == combinedResults.length) {
                          return _CustomPlace(query: search.text.trim());
                        }
                        final place = combinedResults[index];
                        final isOnline = _onlineResults.contains(place);

                        return Card(
                          child: ListTile(
                            onTap: () => Navigator.pop(context, place),
                            leading: Icon(
                              isOnline ? Icons.pin_drop_rounded : Icons.location_on_outlined,
                              color: AppColors.primary,
                            ),
                            title: Text(place.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text(place.address, maxLines: 2, overflow: TextOverflow.ellipsis),
                            trailing: const Icon(Icons.chevron_left_rounded),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomPlace extends StatelessWidget {
  final String query;
  const _CustomPlace({required this.query});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: query.isEmpty ? null : () => Navigator.pop(context, PlaceRef(label: query, address: query)),
        leading: const Icon(Icons.edit_location_alt_outlined, color: AppColors.primary),
        title: const Text('استخدم العنوان المكتوب'),
        subtitle: Text(query.isEmpty ? 'اكتب عنوانًا بالأعلى' : query),
        trailing: const Icon(Icons.check_circle_outline_rounded),
      ),
    );
  }
}
