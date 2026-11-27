import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models.dart';

class PlacePickerScreen extends StatefulWidget {
  final String title;
  final PlaceRef? initial;
  const PlacePickerScreen({super.key, required this.title, this.initial});

  @override
  State<PlacePickerScreen> createState() => _PlacePickerScreenState();
}

class _PlacePickerScreenState extends State<PlacePickerScreen> {
  final search = TextEditingController();

  static const places = <PlaceRef>[
    PlaceRef(label: 'رمسيس', address: 'ميدان رمسيس، القاهرة'),
    PlaceRef(label: 'مدينة نصر', address: 'مدينة نصر، القاهرة'),
    PlaceRef(label: 'التجمع الخامس', address: 'القاهرة الجديدة، القاهرة'),
    PlaceRef(label: 'الدقي', address: 'الدقي، الجيزة'),
    PlaceRef(label: '6 أكتوبر', address: 'مدينة 6 أكتوبر، الجيزة'),
    PlaceRef(label: 'الإسكندرية', address: 'الإسكندرية'),
    PlaceRef(label: 'دمنهور', address: 'البحيرة'),
    PlaceRef(label: 'طنطا', address: 'الغربية'),
    PlaceRef(label: 'كفر الشيخ', address: 'كفر الشيخ'),
    PlaceRef(label: 'شبين الكوم', address: 'المنوفية'),
    PlaceRef(label: 'بنها', address: 'القليوبية'),
    PlaceRef(label: 'المنصورة', address: 'الدقهلية'),
    PlaceRef(label: 'الزقازيق', address: 'الشرقية'),
    PlaceRef(label: 'دمياط', address: 'دمياط'),
    PlaceRef(label: 'بورسعيد', address: 'بورسعيد'),
    PlaceRef(label: 'الإسماعيلية', address: 'الإسماعيلية'),
    PlaceRef(label: 'السويس', address: 'السويس'),
    PlaceRef(label: 'العريش', address: 'شمال سيناء'),
    PlaceRef(label: 'الطور', address: 'جنوب سيناء'),
    PlaceRef(label: 'الغردقة', address: 'البحر الأحمر'),
    PlaceRef(label: 'مرسى مطروح', address: 'مطروح'),
    PlaceRef(label: 'الفيوم', address: 'الفيوم'),
    PlaceRef(label: 'بني سويف', address: 'بني سويف'),
    PlaceRef(label: 'المنيا', address: 'المنيا'),
    PlaceRef(label: 'أسيوط', address: 'أسيوط'),
    PlaceRef(label: 'سوهاج', address: 'سوهاج'),
    PlaceRef(label: 'قنا', address: 'قنا'),
    PlaceRef(label: 'الأقصر', address: 'الأقصر'),
    PlaceRef(label: 'أسوان', address: 'أسوان'),
    PlaceRef(label: 'الخارجة', address: 'الوادي الجديد'),
  ];

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = search.text.trim().toLowerCase();
    final filtered = q.isEmpty
        ? places
        : places.where((p) => '${p.label} ${p.address}'.toLowerCase().contains(q)).toList();

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: PageContainer(
        child: Column(children: [
          TextField(
            controller: search,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'ابحث عن منطقة، شارع، مستشفى أو مكان',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              onTap: () => Navigator.pop(context, const PlaceRef(label: 'موقعي الحالي', address: 'الموقع الحالي من GPS')),
              leading: const CircleAvatar(backgroundColor: AppColors.mint, child: Icon(Icons.my_location_rounded, color: AppColors.primary)),
              title: const Text('استخدم موقعي الحالي'),
              subtitle: const Text('هيتحدد من GPS عند ربط صلاحية الموقع'),
              trailing: const Icon(Icons.chevron_left_rounded),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: q.isNotEmpty && filtered.isEmpty
                ? _CustomPlace(query: search.text.trim())
                : ListView.separated(
                    itemCount: filtered.length + (q.isNotEmpty ? 1 : 0),
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      if (q.isNotEmpty && index == filtered.length) {
                        return _CustomPlace(query: search.text.trim());
                      }
                      final place = filtered[index];
                      return Card(
                        child: ListTile(
                          onTap: () => Navigator.pop(context, place),
                          leading: const Icon(Icons.location_on_outlined, color: AppColors.primary),
                          title: Text(place.label),
                          subtitle: Text(place.address),
                          trailing: const Icon(Icons.chevron_left_rounded),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(14)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.map_outlined, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'الواجهة جاهزة لربط Places Autocomplete وGPS. في النسخة المتصلة، النتائج هتيجي من خدمة الخرائط لكل الجمهورية.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ]),
          ),
        ]),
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
