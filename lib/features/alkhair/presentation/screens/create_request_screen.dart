import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';
import 'request_status_screen.dart';

class CreateRequestScreen extends StatefulWidget {
  final NeedReason? initialReason;
  final bool startRecurring;
  final bool forAnother;
  final bool startSoon;
  const CreateRequestScreen({super.key, this.initialReason, this.startRecurring = false, this.forAnother = false, this.startSoon = false});

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  int step = 0;
  late bool forAnother;
  late bool recurring;
  bool companion = false;
  bool needsCar = false;
  late NeedReason reason;
  late DateTime scheduledAt;
  final pickup = TextEditingController(text: 'المنزل - حي مقبل');
  final destination = TextEditingController(text: 'مستشفى بني سويف التخصصي');
  final beneficiary = TextEditingController(text: 'والدتي');
  final note = TextEditingController();
  final recurrence = TextEditingController(text: 'الأحد والثلاثاء والخميس');

  @override
  void initState() {
    super.initState();
    forAnother = widget.forAnother;
    recurring = widget.startRecurring;
    reason = widget.initialReason ?? NeedReason.essential;
    scheduledAt = DateTime.now().add(Duration(minutes: widget.startSoon ? 30 : 120));
  }

  @override
  void dispose() {
    pickup.dispose(); destination.dispose(); beneficiary.dispose(); note.dispose(); recurrence.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('طلب مساعدة'), actions: [Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Center(child: Text('${step + 1}/4', style: Theme.of(context).textTheme.bodySmall)))]),
      body: PageContainer(
        child: Column(children: [
          LinearProgressIndicator(value: (step + 1) / 4, minHeight: 5, backgroundColor: AppColors.border, color: AppColors.primary, borderRadius: BorderRadius.circular(99)),
          const SizedBox(height: 18),
          Expanded(child: SingleChildScrollView(child: _content(context))),
          const SizedBox(height: 12),
          Row(children: [
            if (step > 0) Expanded(child: OutlinedButton(onPressed: () => setState(() => step--), child: const Text('رجوع'))),
            if (step > 0) const SizedBox(width: 10),
            Expanded(flex: 2, child: FilledButton(onPressed: step == 3 ? _submit : () => setState(() => step++), child: Text(step == 3 ? 'انشر الطلب' : 'التالي'))),
          ]),
        ]),
      ),
    );
  }

  Widget _content(BuildContext context) {
    if (step == 0) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('المشوار لمين؟', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 6),
      Text('تقدر تطلب لنفسك أو لشخص قريب منك.', style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 18),
      SegmentedButton<bool>(segments: const [ButtonSegment(value: false, icon: Icon(Icons.person_outline_rounded), label: Text('ليا')), ButtonSegment(value: true, icon: Icon(Icons.group_outlined), label: Text('لشخص تاني'))], selected: {forAnother}, onSelectionChanged: (v) => setState(() => forAnother = v.first)),
      if (forAnother) ...[const SizedBox(height: 14), TextField(controller: beneficiary, decoration: const InputDecoration(labelText: 'اسم أو صلة الشخص', hintText: 'مثال: والدتي'))],
      const SizedBox(height: 20),
      Text('منين ولفين؟', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 10),
      TextField(controller: pickup, decoration: const InputDecoration(labelText: 'نقطة الانطلاق', prefixIcon: Icon(Icons.my_location_rounded))),
      const SizedBox(height: 10),
      TextField(controller: destination, decoration: const InputDecoration(labelText: 'الوجهة', prefixIcon: Icon(Icons.location_on_outlined))),
      const SizedBox(height: 12),
      const MockMap(label: 'معاينة تجريبية — Google Maps عند الربط'),
    ]);

    if (step == 1) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('إمتى المشوار؟', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 6),
      Text('اختار وقت مناسب قبل الموعد بوقت كفاية.', style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 18),
      Card(child: ListTile(leading: const Icon(Icons.calendar_month_rounded, color: AppColors.primary), title: const Text('الموعد'), subtitle: Text('${scheduledAt.day}/${scheduledAt.month}/${scheduledAt.year} • ${scheduledAt.hour}:${scheduledAt.minute.toString().padLeft(2, '0')}'), trailing: const Icon(Icons.edit_calendar_rounded), onTap: _pickDateTime)),
      const SizedBox(height: 12),
      SwitchListTile.adaptive(contentPadding: const EdgeInsets.symmetric(horizontal: 12), value: recurring, onChanged: (v) => setState(() => recurring = v), title: const Text('المشوار متكرر'), subtitle: const Text('مفيد لجلسات العلاج أو الالتزامات الدورية')),
      if (recurring) ...[const SizedBox(height: 10), TextField(controller: recurrence, decoration: const InputDecoration(labelText: 'التكرار', hintText: 'مثال: الأحد والثلاثاء والخميس'))],
    ]);

    if (step == 2) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('ليه محتاج التوصيلة؟', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 6),
      Text('اختيار بسيط يساعدنا نرتب الطلبات. مش مطلوب تقرير طبي أو إثبات، ومش بنعرض تفاصيل حساسة للمتطوع.', style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 16),
      Wrap(spacing: 8, runSpacing: 8, children: NeedReason.values.map((r) => ChoiceChip(label: Text(r.label), selected: reason == r, onSelected: (_) => setState(() => reason = r))).toList()),
      const SizedBox(height: 16),
      TextField(controller: note, maxLines: 3, maxLength: 180, decoration: const InputDecoration(labelText: 'توضيح مختصر - اختياري', hintText: 'مثال: عندي موعد كشف الساعة 4')),
      CheckboxListTile(contentPadding: EdgeInsets.zero, value: companion, onChanged: (v) => setState(() => companion = v ?? false), title: const Text('معايا مرافق')),
      CheckboxListTile(contentPadding: EdgeInsets.zero, value: needsCar, onChanged: (v) => setState(() => needsCar = v ?? false), title: const Text('أحتاج سيارة وليست موتوسيكل'), subtitle: const Text('اخترها لكبير السن أو صعوبة الحركة أو عند الحاجة لسيارة')),
    ]);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('راجع طلبك', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 6),
      Text('لن نعرض رقم هاتفك أو بيانات حساسة قبل قبول المساعدة.', style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 16),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        _row(context, Icons.person_outline_rounded, 'الطلب', forAnother ? 'لـ ${beneficiary.text}' : 'لي'),
        const Divider(height: 22), _row(context, Icons.my_location_rounded, 'من', pickup.text),
        const SizedBox(height: 10), _row(context, Icons.location_on_outlined, 'إلى', destination.text),
        const Divider(height: 22), _row(context, Icons.schedule_rounded, 'الموعد', '${scheduledAt.day}/${scheduledAt.month} • ${scheduledAt.hour}:${scheduledAt.minute.toString().padLeft(2, '0')}'),
        const SizedBox(height: 10), _row(context, Icons.favorite_outline_rounded, 'نوع الاحتياج', reason.label),
        if (recurring) ...[const SizedBox(height: 10), _row(context, Icons.repeat_rounded, 'التكرار', recurrence.text)],
      ]))),
      const SizedBox(height: 14),
      Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(16)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.privacy_tip_outlined, color: AppColors.primary), const SizedBox(width: 10), Expanded(child: Text('المتطوع يشوف نقطة عامة للموقع، الوجهة، الموعد، وسبب المساعدة المختصر. البيانات الخاصة تظهر بعد قبول الطلب حسب الحاجة.', style: Theme.of(context).textTheme.bodySmall))])),
    ]);
  }

  Widget _row(BuildContext context, IconData icon, String label, String value) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: AppColors.primary, size: 19), const SizedBox(width: 9), SizedBox(width: 72, child: Text(label, style: Theme.of(context).textTheme.bodySmall)), Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyMedium))]);

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(context: context, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)), initialDate: scheduledAt);
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(scheduledAt));
    if (time == null) return;
    setState(() => scheduledAt = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  Future<void> _submit() async {
    final req = await context.read<AlkhairCubit>().createRequest(forAnother: forAnother, beneficiary: beneficiary.text.trim(), pickup: pickup.text.trim(), destination: destination.text.trim(), scheduledAt: scheduledAt, reason: reason, note: note.text.trim(), recurring: recurring, recurrenceLabel: recurring ? recurrence.text.trim() : '', companion: companion, needsCar: needsCar);
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => RequestStatusScreen(requestId: req.id)));
  }
}
