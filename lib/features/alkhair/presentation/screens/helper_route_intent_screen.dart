import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/custom_date_time_picker.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';
import 'place_picker_screen.dart';

class HelperRouteIntentScreen extends StatefulWidget {
  const HelperRouteIntentScreen({super.key});

  @override
  State<HelperRouteIntentScreen> createState() => _HelperRouteIntentScreenState();
}

class _HelperRouteIntentScreenState extends State<HelperRouteIntentScreen> {
  PlaceRef pickupPlace = const PlaceRef(label: 'موقعي الحالي', address: 'الموقع الحالي من GPS');
  PlaceRef? destinationPlace;
  late DateTime departureAt;
  int departureFlexMinutes = 15;
  int maxDetour = 10;
  late Set<NeedReason> reasons;

  @override
  void initState() {
    super.initState();
    departureAt = DateTime.now().add(const Duration(minutes: 10));
    final state = context.read<AlkhairCubit>().state;
    maxDetour = state.helperMaxDetourMinutes;
    reasons = Set<NeedReason>.from(state.helperReasons);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('أنا خارج دلوقتي')),
      body: PageContainer(
        child: ListView(children: [
          Text('قول لنا طريقك بس', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text('حدد منين ورايح فين، وإحنا نرتب لك الحالات اللي تدخل في سكتك من غير ضغط.', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 18),
          PlacePickerTile(
            label: 'من',
            value: pickupPlace.label,
            icon: Icons.my_location_rounded,
            onTap: () => _pickPlace(isPickup: true),
          ),
          const SizedBox(height: 9),
          PlacePickerTile(
            label: 'رايح',
            value: destinationPlace?.label ?? 'حدد وجهتك',
            icon: Icons.location_on_outlined,
            selected: destinationPlace != null,
            onTap: () => _pickPlace(isPickup: false),
          ),
          const SizedBox(height: 12),
          RouteMapPreview(
            origin: pickupPlace.label,
            destination: destinationPlace?.label ?? 'حدد وجهتك',
            originLat: pickupPlace.lat,
            originLng: pickupPlace.lng,
            destinationLat: destinationPlace?.lat,
            destinationLng: destinationPlace?.lng,
            badge: destinationPlace == null ? 'اختر الوجهة' : 'طريقك',
            showRoute: destinationPlace != null,
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              onTap: _pickTime,
              leading: const Icon(Icons.schedule_rounded, color: AppColors.primary),
              title: const Text('هتتحرك إمتى؟'),
              subtitle: Text(_time(departureAt)),
              trailing: const Icon(Icons.edit_calendar_rounded),
            ),
          ),
          const SizedBox(height: 14),
          Text('مرونة التحرك', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 5),
          Text('لو وقتك مرن، نقدر نلاقي Match أفضل من غير ما نغيّر يومك.', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 9),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [0, 15, 30, 60].map((m) => ChoiceChip(
              label: Text(m == 0 ? 'في الموعد' : '± $m دقيقة'),
              selected: departureFlexMinutes == m,
              onSelected: (_) => setState(() => departureFlexMinutes = m),
            )).toList(),
          ),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: Text('أقصى زيادة في طريقك', style: Theme.of(context).textTheme.titleMedium)),
            InfoPill(icon: Icons.add_road_rounded, text: '$maxDetour دقيقة'),
          ]),
          Slider(
            value: maxDetour.toDouble(),
            min: 5,
            max: 25,
            divisions: 4,
            label: '$maxDetour دقيقة',
            onChanged: (v) => setState(() => maxDetour = v.round()),
          ),
          Text('لو حالة هتزودك أكتر من الرقم ده مش هنظهرها كاقتراح مناسب.', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 18),
          Text('إيه أنواع الطلبات اللي تحب تظهر لك؟', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 5),
          Text('فئات عامة فقط، من غير تشخيصات أو تفاصيل مرضية.', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: NeedReason.values.map((reason) => FilterChip(
              label: Text(reason.label),
              selected: reasons.contains(reason),
              onSelected: (selected) => setState(() {
                if (selected) {
                  reasons.add(reason);
                } else if (reasons.length > 1) {
                  reasons.remove(reason);
                }
              }),
            )).toList(),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(16)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.route_outlined, color: AppColors.primary),
              const SizedBox(width: 9),
              Expanded(child: Text('بعد ربط الخرائط، المطابقة هتعتمد على المسار الحقيقي، وقت التحرك، والزيادة الفعلية بالدقائق—not مجرد المسافة بين نقطتين.', style: Theme.of(context).textTheme.bodySmall)),
            ]),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(onPressed: _start, icon: const Icon(Icons.favorite_rounded), label: const Text('شوف مين في سكتي')),
          const SizedBox(height: 8),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('مش هساعد دلوقتي')),
        ]),
      ),
    );
  }

  Future<void> _pickPlace({required bool isPickup}) async {
    final selected = await Navigator.push<PlaceRef>(
      context,
      MaterialPageRoute(
        builder: (_) => PlacePickerScreen(
          title: isPickup ? 'حدد نقطة البداية' : 'حدد وجهتك',
          initial: isPickup ? pickupPlace : destinationPlace,
        ),
      ),
    );
    if (selected == null || !mounted) return;
    setState(() {
      if (isPickup) {
        pickupPlace = selected;
      } else {
        destinationPlace = selected;
      }
    });
  }

  Future<void> _pickTime() async {
    final picked = await showAppDateTimePicker(
      context: context,
      initialDateTime: departureAt,
      title: 'هتتحرك إمتى؟',
    );
    if (picked != null && mounted) {
      setState(() => departureAt = picked);
    }
  }

  void _start() {
    final destination = destinationPlace;
    if (destination == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('حدد وجهتك الأول')));
      return;
    }
    context.read<AlkhairCubit>().startHelperRoute(
      pickup: pickupPlace.label,
      destination: destination.label,
      pickupPlace: pickupPlace,
      destinationPlace: destination,
      departureAt: departureAt,
      flexibleWindowMinutes: departureFlexMinutes,
      maxDetourMinutes: maxDetour,
      acceptedReasons: reasons,
    );
    Navigator.pop(context);
  }

  String _time(DateTime d) {
    final h = d.hour == 0 ? 12 : (d.hour > 12 ? d.hour - 12 : d.hour);
    return '$h:${d.minute.toString().padLeft(2, '0')} ${d.hour >= 12 ? 'م' : 'ص'}';
  }
}
