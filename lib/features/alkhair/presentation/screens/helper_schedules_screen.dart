import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/custom_date_time_picker.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';
import 'place_picker_screen.dart';

class HelperSchedulesScreen extends StatelessWidget {
  const HelperSchedulesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlkhairCubit>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('جدولي للمساعدة')),
      body: PageContainer(child: ListView(children: [
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(18)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.auto_awesome_rounded, color: AppColors.primary), const SizedBox(width: 9), Expanded(child: Text('لو بتكرر نفس الطريق للشغل أو الجامعة، احفظه مرة. لما يظهر شخص مناسب لنفس الطريق والوقت هننبهك، والقرار يفضل ليك كل مرة.', style: Theme.of(context).textTheme.bodySmall))])),
        const SizedBox(height: 18),
        if (state.helperSchedules.isEmpty)
          const EmptyState(icon: Icons.calendar_month_outlined, title: 'لسه مفيش جدول', subtitle: 'احفظ طريق بتكرره وخلي التطبيق يدور لك على فرص الخير المناسبة.')
        else
          ...state.helperSchedules.map((plan) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: Text(plan.title, style: Theme.of(context).textTheme.titleMedium)), Switch.adaptive(value: plan.enabled, onChanged: (v) => context.read<AlkhairCubit>().toggleHelperSchedule(plan.id, v))]),
            const SizedBox(height: 8), _line(context, Icons.my_location_rounded, plan.pickup), const SizedBox(height: 7), _line(context, Icons.location_on_outlined, plan.destination),
            const SizedBox(height: 11),
            RouteMapPreview(
              origin: plan.pickup,
              destination: plan.destination,
              originLat: plan.pickupPlace.lat,
              originLng: plan.pickupPlace.lng,
              destinationLat: plan.destinationPlace.lat,
              destinationLng: plan.destinationPlace.lng,
              badge: 'جدول ثابت',
            ),
            const Divider(height: 22),
            Wrap(spacing: 7, runSpacing: 7, children: [InfoPill(icon: Icons.schedule_rounded, text: _time(plan.departureAt)), if (plan.flexibleWindowMinutes > 0) InfoPill(icon: Icons.timelapse_rounded, text: '± ${plan.flexibleWindowMinutes} د'), InfoPill(icon: Icons.calendar_today_outlined, text: plan.daysLabel), InfoPill(icon: Icons.add_road_rounded, text: 'حتى ${plan.maxDetourMinutes} د')]),
            const SizedBox(height: 8), Text(plan.enabled ? 'التنبيهات مفعلة لهذا الطريق. لن يتم قبول أي حالة تلقائيًا.' : 'الجدول متوقف مؤقتًا.', style: Theme.of(context).textTheme.bodySmall),
          ]))))),
        const SizedBox(height: 8),
        FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddHelperScheduleScreen())), icon: const Icon(Icons.add_rounded), label: const Text('أضف طريق ثابت')),
        const SizedBox(height: 8),
        Text('لو عندك طريق رجوع ثابت، أضفه كجدول منفصل بوقت الرجوع عشان المطابقة تبقى أدق.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
      ])),
    );
  }
  Widget _line(BuildContext context, IconData icon, String value) => Row(children: [Icon(icon, size: 17, color: AppColors.primary), const SizedBox(width: 8), Expanded(child: Text(value))]);
  String _time(DateTime d) { final h = d.hour == 0 ? 12 : (d.hour > 12 ? d.hour - 12 : d.hour); return '$h:${d.minute.toString().padLeft(2, '0')} ${d.hour >= 12 ? 'م' : 'ص'}'; }
}

class AddHelperScheduleScreen extends StatefulWidget {
  const AddHelperScheduleScreen({super.key});
  @override State<AddHelperScheduleScreen> createState() => _AddHelperScheduleScreenState();
}

class _AddHelperScheduleScreenState extends State<AddHelperScheduleScreen> {
  final title = TextEditingController(text: 'طريق الشغل الصبح');
  PlaceRef pickupPlace = const PlaceRef(label: 'المنزل', address: 'حدد عنوان المنزل');
  PlaceRef? destinationPlace;
  TimeOfDay time = const TimeOfDay(hour: 8, minute: 0);
  int flexMinutes = 15;
  int maxDetour = 10;
  final Set<int> days = {DateTime.sunday, DateTime.monday, DateTime.tuesday, DateTime.wednesday, DateTime.thursday};
  final Set<NeedReason> reasons = {NeedReason.medical, NeedReason.education, NeedReason.elderly, NeedReason.mobility, NeedReason.essential};

  @override void dispose() { title.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('أضف طريق ثابت')),
    body: PageContainer(child: ListView(children: [
      TextField(controller: title, decoration: const InputDecoration(labelText: 'اسم بسيط للجدول', hintText: 'مثال: طريق الشغل الصبح')),
      const SizedBox(height: 12),
      PlacePickerTile(label: 'من', value: pickupPlace.label, icon: Icons.my_location_rounded, onTap: () => _pickPlace(isPickup: true)),
      const SizedBox(height: 9),
      PlacePickerTile(label: 'إلى', value: destinationPlace?.label ?? 'حدد الوجهة', icon: Icons.location_on_outlined, selected: destinationPlace != null, onTap: () => _pickPlace(isPickup: false)),
      const SizedBox(height: 12),
      RouteMapPreview(
        origin: pickupPlace.label,
        destination: destinationPlace?.label ?? 'حدد الوجهة',
        originLat: pickupPlace.lat,
        originLng: pickupPlace.lng,
        destinationLat: destinationPlace?.lat,
        destinationLng: destinationPlace?.lng,
        badge: 'المسار المتكرر',
        showRoute: destinationPlace != null,
      ),
      const SizedBox(height: 12),
      Card(child: ListTile(onTap: _pickTime, leading: const Icon(Icons.schedule_rounded, color: AppColors.primary), title: const Text('وقت التحرك'), subtitle: Text(time.format(context)), trailing: const Icon(Icons.edit_rounded))),
      const SizedBox(height: 16),
      Text('مرونة الوقت', style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 8),
      Wrap(spacing: 7, runSpacing: 7, children: [0, 15, 30, 60].map((m) => ChoiceChip(label: Text(m == 0 ? 'وقت ثابت' : '± $m د'), selected: flexMinutes == m, onSelected: (_) => setState(() => flexMinutes = m))).toList()),
      const SizedBox(height: 16),
      Text('الأيام', style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 8),
      Wrap(spacing: 7, runSpacing: 7, children: RecurrenceRule.weekdayNames.entries.map((e) => FilterChip(label: Text(e.value), selected: days.contains(e.key), onSelected: (v) => setState(() { if (v) { days.add(e.key); } else if (days.length > 1) { days.remove(e.key); } }))).toList()),
      const SizedBox(height: 16),
      Row(children: [Expanded(child: Text('أقصى زيادة على طريقك', style: Theme.of(context).textTheme.titleMedium)), Text('$maxDetour دقيقة')]),
      Slider(value: maxDetour.toDouble(), min: 5, max: 25, divisions: 4, onChanged: (v) => setState(() => maxDetour = v.round())),
      const SizedBox(height: 12),
      Text('الحالات اللي تناسبك', style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 8),
      Wrap(spacing: 7, runSpacing: 7, children: NeedReason.values.map((r) => FilterChip(label: Text(r.label), selected: reasons.contains(r), onSelected: (v) => setState(() { if (v) { reasons.add(r); } else if (reasons.length > 1) { reasons.remove(r); } }))).toList()),
      const SizedBox(height: 20), FilledButton(onPressed: _save, child: const Text('حفظ الجدول')),
    ])),
  );

  Future<void> _pickPlace({required bool isPickup}) async {
    final selected = await Navigator.push<PlaceRef>(context, MaterialPageRoute(builder: (_) => PlacePickerScreen(title: isPickup ? 'حدد نقطة البداية' : 'حدد الوجهة', initial: isPickup ? pickupPlace : destinationPlace)));
    if (selected == null || !mounted) return;
    setState(() { if (isPickup) { pickupPlace = selected; } else { destinationPlace = selected; } });
  }
  Future<void> _pickTime() async {
    final now = DateTime.now();
    final initial = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    final picked = await showAppDateTimePicker(
      context: context,
      initialDateTime: initial,
      title: 'وقت التحرك المعتاد',
    );
    if (picked != null && mounted) {
      setState(() => time = TimeOfDay(hour: picked.hour, minute: picked.minute));
    }
  }
  Future<void> _save() async {
    final destination = destinationPlace;
    if (destination == null) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('حدد وجهة الجدول الأول'))); return; }
    final now = DateTime.now();
    final plan = HelperRoutePlan(
      id: 'SCH-${DateTime.now().millisecondsSinceEpoch}', title: title.text.trim().isEmpty ? 'طريق ثابت' : title.text.trim(),
      pickupPlace: pickupPlace, destinationPlace: destination,
      departureAt: DateTime(now.year, now.month, now.day, time.hour, time.minute), flexibleWindowMinutes: flexMinutes,
      recurrence: RecurrenceRule(weekdays: days, startDate: now), enabled: true, maxDetourMinutes: maxDetour, acceptedReasons: reasons,
    );
    await context.read<AlkhairCubit>().saveHelperSchedule(plan); if (mounted) Navigator.pop(context);
  }
}
