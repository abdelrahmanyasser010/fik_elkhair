import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';

class HelperSchedulesScreen extends StatelessWidget {
  const HelperSchedulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlkhairCubit>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('جدولي للمساعدة')),
      body: PageContainer(
        child: ListView(children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(18)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.auto_awesome_rounded, color: AppColors.primary),
              const SizedBox(width: 9),
              Expanded(child: Text('لو بتكرر نفس الطريق للشغل أو الجامعة، احفظه مرة. لما يظهر شخص مناسب لنفس الطريق والوقت هننبهك، والقرار يفضل ليك كل مرة.', style: Theme.of(context).textTheme.bodySmall)),
            ]),
          ),
          const SizedBox(height: 18),
          if (state.helperSchedules.isEmpty)
            const EmptyState(icon: Icons.calendar_month_outlined, title: 'لسه مفيش جدول', subtitle: 'احفظ طريق بتكرره وخلي التطبيق يدور لك على فرص الخير المناسبة.')
          else
            ...state.helperSchedules.map((plan) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(plan.title, style: Theme.of(context).textTheme.titleMedium)),
                      Switch.adaptive(value: plan.enabled, onChanged: (v) => context.read<AlkhairCubit>().toggleHelperSchedule(plan.id, v)),
                    ]),
                    const SizedBox(height: 8),
                    _line(context, Icons.my_location_rounded, plan.pickup),
                    const SizedBox(height: 7),
                    _line(context, Icons.location_on_outlined, plan.destination),
                    const Divider(height: 22),
                    Wrap(spacing: 7, runSpacing: 7, children: [
                      InfoPill(icon: Icons.schedule_rounded, text: _time(plan.departureAt)),
                      InfoPill(icon: Icons.calendar_today_outlined, text: plan.daysLabel),
                      InfoPill(icon: Icons.add_road_rounded, text: 'حتى ${plan.maxDetourMinutes} د'),
                    ]),
                    const SizedBox(height: 8),
                    Text(plan.enabled ? 'التنبيهات مفعلة لهذا الطريق. لن يتم قبول أي حالة تلقائيًا.' : 'الجدول متوقف مؤقتًا.', style: Theme.of(context).textTheme.bodySmall),
                  ]),
                ),
              ),
            )),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddHelperScheduleScreen())),
            icon: const Icon(Icons.add_rounded),
            label: const Text('أضف طريق ثابت'),
          ),
        ]),
      ),
    );
  }

  Widget _line(BuildContext context, IconData icon, String value) => Row(children: [Icon(icon, size: 17, color: AppColors.primary), const SizedBox(width: 8), Expanded(child: Text(value))]);
  String _time(DateTime d) => '${d.hour > 12 ? d.hour - 12 : d.hour}:${d.minute.toString().padLeft(2, '0')} ${d.hour >= 12 ? 'م' : 'ص'}';
}

class AddHelperScheduleScreen extends StatefulWidget {
  const AddHelperScheduleScreen({super.key});

  @override
  State<AddHelperScheduleScreen> createState() => _AddHelperScheduleScreenState();
}

class _AddHelperScheduleScreenState extends State<AddHelperScheduleScreen> {
  final title = TextEditingController(text: 'طريق ثابت');
  final pickup = TextEditingController(text: 'المنزل');
  final destination = TextEditingController(text: 'العمل');
  TimeOfDay time = const TimeOfDay(hour: 8, minute: 0);
  int maxDetour = 10;
  final Set<String> days = {'أحد', 'اثنين', 'ثلاثاء', 'أربعاء', 'خميس'};
  final Set<NeedReason> reasons = {NeedReason.medical, NeedReason.education, NeedReason.elderly, NeedReason.mobility, NeedReason.essential};

  @override
  void dispose() {
    title.dispose();
    pickup.dispose();
    destination.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const allDays = ['سبت', 'أحد', 'اثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة'];
    return Scaffold(
      appBar: AppBar(title: const Text('أضف طريق ثابت')),
      body: PageContainer(
        child: ListView(children: [
          TextField(controller: title, decoration: const InputDecoration(labelText: 'اسم بسيط للجدول', hintText: 'مثال: طريق الشغل الصبح')),
          const SizedBox(height: 10),
          TextField(controller: pickup, decoration: const InputDecoration(labelText: 'من', prefixIcon: Icon(Icons.my_location_rounded))),
          const SizedBox(height: 10),
          TextField(controller: destination, decoration: const InputDecoration(labelText: 'إلى', prefixIcon: Icon(Icons.location_on_outlined))),
          const SizedBox(height: 12),
          Card(child: ListTile(onTap: _pickTime, leading: const Icon(Icons.schedule_rounded, color: AppColors.primary), title: const Text('وقت التحرك'), subtitle: Text(time.format(context)), trailing: const Icon(Icons.edit_rounded))),
          const SizedBox(height: 16),
          Text('الأيام', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(spacing: 7, runSpacing: 7, children: allDays.map((d) => FilterChip(label: Text(d), selected: days.contains(d), onSelected: (v) => setState(() { if (v) { days.add(d); } else if (days.length > 1) { days.remove(d); } }))).toList()),
          const SizedBox(height: 16),
          Row(children: [Expanded(child: Text('أقصى انحراف', style: Theme.of(context).textTheme.titleMedium)), Text('$maxDetour دقيقة')]),
          Slider(value: maxDetour.toDouble(), min: 5, max: 25, divisions: 4, onChanged: (v) => setState(() => maxDetour = v.round())),
          const SizedBox(height: 12),
          Text('الحالات اللي تناسبك', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(spacing: 7, runSpacing: 7, children: NeedReason.values.map((r) => FilterChip(label: Text(r.label), selected: reasons.contains(r), onSelected: (v) => setState(() { if (v) { reasons.add(r); } else if (reasons.length > 1) { reasons.remove(r); } }))).toList()),
          const SizedBox(height: 20),
          FilledButton(onPressed: _save, child: const Text('حفظ الجدول')),
        ]),
      ),
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: time);
    if (picked != null) setState(() => time = picked);
  }

  Future<void> _save() async {
    final now = DateTime.now();
    final plan = HelperRoutePlan(
      id: 'SCH-${DateTime.now().millisecondsSinceEpoch}',
      title: title.text.trim().isEmpty ? 'طريق ثابت' : title.text.trim(),
      pickup: pickup.text.trim().isEmpty ? 'نقطة الانطلاق' : pickup.text.trim(),
      destination: destination.text.trim().isEmpty ? 'الوجهة' : destination.text.trim(),
      departureAt: DateTime(now.year, now.month, now.day, time.hour, time.minute),
      daysLabel: days.join('، '),
      recurring: true,
      enabled: true,
      maxDetourMinutes: maxDetour,
      acceptedReasons: reasons,
    );
    await context.read<AlkhairCubit>().saveHelperSchedule(plan);
    if (mounted) Navigator.pop(context);
  }
}
