import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/custom_date_time_picker.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';
import 'place_picker_screen.dart';
import 'request_status_screen.dart';

class CreateRequestScreen extends StatefulWidget {
  final NeedReason? initialReason;
  final bool startRecurring;
  final bool forAnother;
  final bool startSoon;
  final bool startRoundTrip;
  const CreateRequestScreen({super.key, this.initialReason, this.startRecurring = false, this.forAnother = false, this.startSoon = false, this.startRoundTrip = false});

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  int step = 0;
  late bool forAnother;
  late bool recurring;
  bool companion = false;
  bool needsCar = false;
  bool womenOnly = false;
  late NeedReason reason;
  late DateTime scheduledAt;
  late DateTime returnAt;
  TripType tripType = TripType.oneWay;
  int flexibleWindowMinutes = 0;
  PlaceRef pickupPlace = const PlaceRef(label: 'موقعي الحالي', address: 'الموقع الحالي من GPS');
  PlaceRef? destinationPlace;

  final beneficiary = TextEditingController(text: 'والدتي');
  final note = TextEditingController();
  final Set<int> recurrenceDays = {DateTime.sunday, DateTime.tuesday, DateTime.thursday};
  DateTime? recurrenceEndDate;
  bool submitting = false;

  @override
  void initState() {
    super.initState();
    forAnother = widget.forAnother;
    recurring = widget.startRecurring;
    reason = widget.initialReason ?? NeedReason.essential;
    tripType = widget.startRoundTrip ? TripType.roundTrip : TripType.oneWay;
    scheduledAt = DateTime.now().add(Duration(minutes: widget.startSoon ? 30 : 120));
    returnAt = scheduledAt.add(const Duration(hours: 2));
  }

  @override
  void dispose() {
    beneficiary.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('طلب مساعدة'),
        actions: [Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Center(child: Text('${step + 1}/4', style: Theme.of(context).textTheme.bodySmall)))],
      ),
      body: PageContainer(
        child: Column(children: [
          LinearProgressIndicator(
            value: (step + 1) / 4,
            minHeight: 5,
            backgroundColor: AppColors.border,
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(99),
          ),
          const SizedBox(height: 18),
          Expanded(child: SingleChildScrollView(child: _content(context))),
          const SizedBox(height: 12),
          Row(children: [
            if (step > 0) Expanded(child: OutlinedButton(onPressed: () => setState(() => step--), child: const Text('رجوع'))),
            if (step > 0) const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: FilledButton(
                onPressed: submitting ? null : (step == 3 ? _submit : _next),
                child: Text(submitting ? 'جاري النشر...' : (step == 3 ? 'انشر الطلب' : 'التالي')),
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _content(BuildContext context) {
    if (step == 0) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('المشوار لمين؟', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text('تقدر تطلب لنفسك أو لشخص قريب منك من نفس الحساب.', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 18),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, icon: Icon(Icons.person_outline_rounded), label: Text('ليا')),
            ButtonSegment(value: true, icon: Icon(Icons.group_outlined), label: Text('لشخص تاني')),
          ],
          selected: {forAnother},
          onSelectionChanged: (v) => setState(() => forAnother = v.first),
        ),
        if (forAnother) ...[
          const SizedBox(height: 14),
          TextField(controller: beneficiary, decoration: const InputDecoration(labelText: 'اسم أو صلة الشخص', hintText: 'مثال: والدتي')),
        ],
        const SizedBox(height: 22),
        Text('حدد المشوار', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        PlacePickerTile(
          label: 'من',
          value: pickupPlace.label,
          icon: Icons.my_location_rounded,
          onTap: () => _pickPlace(isPickup: true),
        ),
        const SizedBox(height: 9),
        PlacePickerTile(
          label: 'إلى',
          value: destinationPlace?.label ?? 'حدد الوجهة',
          icon: Icons.location_on_outlined,
          selected: destinationPlace != null,
          onTap: () => _pickPlace(isPickup: false),
        ),
        const SizedBox(height: 12),
        RouteMapPreview(
          origin: pickupPlace.label,
          destination: destinationPlace?.label ?? 'حدد الوجهة',
          originLat: pickupPlace.lat,
          originLng: pickupPlace.lng,
          destinationLat: destinationPlace?.lat,
          destinationLng: destinationPlace?.lng,
          badge: destinationPlace == null ? 'اختر الوجهة' : 'المسار',
          showRoute: destinationPlace != null,
        ),
        const SizedBox(height: 8),
        Text('في الربط النهائي، المسافة والمدة والمسار هيتحسبوا تلقائيًا من خدمة الخرائط.', style: Theme.of(context).textTheme.bodySmall),
      ]);
    }

    if (step == 1) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('إمتى المشوار؟', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text('حدد الموعد، ولو وقتك مرن ده يزوّد فرصة نلاقي حد طريقه مناسب.', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 18),
        SegmentedButton<TripType>(
          segments: const [
            ButtonSegment(value: TripType.oneWay, icon: Icon(Icons.arrow_forward_rounded), label: Text('ذهاب فقط')),
            ButtonSegment(value: TripType.roundTrip, icon: Icon(Icons.compare_arrows_rounded), label: Text('ذهاب وعودة')),
          ],
          selected: {tripType},
          onSelectionChanged: (v) => setState(() => tripType = v.first),
        ),
        const SizedBox(height: 14),
        _DateTimeCard(
          title: 'موعد الذهاب',
          value: _dateTime(scheduledAt),
          icon: Icons.calendar_month_rounded,
          onTap: () => _pickDateTime(isReturn: false),
        ),
        if (tripType == TripType.roundTrip) ...[
          const SizedBox(height: 10),
          _DateTimeCard(
            title: 'موعد العودة التقريبي',
            value: _dateTime(returnAt),
            icon: Icons.keyboard_return_rounded,
            onTap: () => _pickDateTime(isReturn: true),
          ),
        ],
        const SizedBox(height: 18),
        Text('مرونة الموعد', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 5),
        Text('مثلاً ±30 دقيقة معناها ممكن تتحرك قبل أو بعد الموعد بنص ساعة.', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [0, 15, 30, 60].map((m) => ChoiceChip(
            label: Text(m == 0 ? 'وقت محدد' : '± $m دقيقة'),
            selected: flexibleWindowMinutes == m,
            onSelected: (_) => setState(() => flexibleWindowMinutes = m),
          )).toList(),
        ),
        const SizedBox(height: 14),
        SwitchListTile.adaptive(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          value: recurring,
          onChanged: (v) => setState(() => recurring = v),
          title: const Text('المشوار متكرر'),
          subtitle: const Text('مفيد للعلاج، الدراسة أو الالتزامات الدورية'),
        ),
        if (recurring) ...[
          const SizedBox(height: 10),
          Text('اختار الأيام', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: RecurrenceRule.weekdayNames.entries.map((e) => FilterChip(
              label: Text(e.value),
              selected: recurrenceDays.contains(e.key),
              onSelected: (v) => setState(() {
                if (v) { recurrenceDays.add(e.key); } else if (recurrenceDays.length > 1) { recurrenceDays.remove(e.key); }
              }),
            )).toList(),
          ),
          const SizedBox(height: 10),
          Card(child: ListTile(
            leading: const Icon(Icons.event_busy_outlined, color: AppColors.primary),
            title: const Text('تاريخ نهاية التكرار - اختياري'),
            subtitle: Text(recurrenceEndDate == null ? 'بدون تاريخ نهاية' : '${recurrenceEndDate!.day}/${recurrenceEndDate!.month}/${recurrenceEndDate!.year}'),
            trailing: recurrenceEndDate == null ? const Icon(Icons.chevron_left_rounded) : IconButton(onPressed: () => setState(() => recurrenceEndDate = null), icon: const Icon(Icons.close_rounded)),
            onTap: _pickRecurrenceEndDate,
          )),
        ],
      ]);
    }

    if (step == 2) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('ليه محتاج التوصيلة؟', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text('اختيار عام يساعد المطابقة. مش مطلوب تقرير طبي أو إثبات، ومش محتاج تكتب تشخيص أو تفاصيل خاصة.', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: NeedReason.values.map((r) => ChoiceChip(label: Text(r.label), selected: reason == r, onSelected: (_) => setState(() => reason = r))).toList(),
        ),
        const SizedBox(height: 16),
        TextField(controller: note, maxLines: 3, maxLength: 180, decoration: const InputDecoration(labelText: 'توضيح مختصر - اختياري', hintText: 'مثال: عندي موعد كشف الساعة 4')),
        CheckboxListTile(contentPadding: EdgeInsets.zero, value: companion, onChanged: (v) => setState(() => companion = v ?? false), title: const Text('معايا مرافق')),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: needsCar,
          onChanged: (v) => setState(() => needsCar = v ?? false),
          title: const Text('أحتاج سيارة وليست موتوسيكل'),
          subtitle: const Text('اختارها لو طبيعة المشوار أو الحركة تستلزم سيارة'),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: womenOnly,
          onChanged: (v) => setState(() => womenOnly = v ?? false),
          title: const Text('أفضل متطوعة سيدة (سيدات فقط)'),
          subtitle: const Text('للأمهات والبنات الراغبات في التوصيل مع متطوعات سيدات'),
        ),
      ]);
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('راجع طلبك', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 6),
      Text('تأكد من الطريق والوقت قبل نشر الطلب.', style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 16),
      RouteMapPreview(origin: pickupPlace.label, destination: destinationPlace?.label ?? 'الوجهة', badge: tripType.label),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            _row(context, Icons.person_outline_rounded, 'الطلب', forAnother ? 'لـ ${beneficiary.text.trim().isEmpty ? 'شخص آخر' : beneficiary.text.trim()}' : 'لي'),
            const Divider(height: 22),
            _row(context, Icons.my_location_rounded, 'من', pickupPlace.label),
            const SizedBox(height: 10),
            _row(context, Icons.location_on_outlined, 'إلى', destinationPlace?.label ?? 'لم يتم التحديد'),
            const Divider(height: 22),
            _row(context, Icons.schedule_rounded, 'الذهاب', _dateTime(scheduledAt)),
            if (tripType == TripType.roundTrip) ...[
              const SizedBox(height: 10),
              _row(context, Icons.keyboard_return_rounded, 'العودة', _dateTime(returnAt)),
            ],
            if (flexibleWindowMinutes > 0) ...[
              const SizedBox(height: 10),
              _row(context, Icons.timelapse_rounded, 'المرونة', '± $flexibleWindowMinutes دقيقة'),
            ],
            const SizedBox(height: 10),
            _row(context, Icons.favorite_outline_rounded, 'الاحتياج', reason.label),
            if (recurring) ...[
              const SizedBox(height: 10),
              _row(context, Icons.repeat_rounded, 'التكرار', RecurrenceRule(weekdays: recurrenceDays, startDate: scheduledAt, endDate: recurrenceEndDate).label + (recurrenceEndDate == null ? '' : ' • حتى ${recurrenceEndDate!.day}/${recurrenceEndDate!.month}')),
            ],
            if (womenOnly) ...[
              const SizedBox(height: 10),
              _row(context, Icons.female_rounded, 'التفضيل', 'سيدات فقط (متطوعة سيدة)'),
            ],
          ]),
        ),
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(16)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(child: Text('قبل القبول، المساعد يشوف بيانات المشوار اللازمة للمطابقة فقط. بيانات التواصل تظهر عند الحاجة بعد قبول المساعدة.', style: Theme.of(context).textTheme.bodySmall)),
        ]),
      ),
    ]);
  }

  void _next() {
    if (step == 0 && destinationPlace == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('حدد الوجهة الأول')));
      return;
    }
    if (step == 0 && forAnother && beneficiary.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اكتب اسم أو صلة الشخص')));
      return;
    }
    setState(() => step++);
  }

  Widget _row(BuildContext context, IconData icon, String label, String value) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 19),
          const SizedBox(width: 9),
          SizedBox(width: 72, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      );

  Future<void> _pickPlace({required bool isPickup}) async {
    final selected = await Navigator.push<PlaceRef>(
      context,
      MaterialPageRoute(
        builder: (_) => PlacePickerScreen(
          title: isPickup ? 'حدد نقطة الانطلاق' : 'حدد الوجهة',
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

  Future<void> _pickDateTime({required bool isReturn}) async {
    final initial = isReturn ? returnAt : scheduledAt;
    final picked = await showAppDateTimePicker(
      context: context,
      initialDateTime: initial,
      title: isReturn ? 'اختر موعد العودة' : 'اختر موعد الذهاب',
      firstDate: isReturn ? scheduledAt : DateTime.now(),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isReturn) {
        returnAt = picked.isAfter(scheduledAt) ? picked : scheduledAt.add(const Duration(hours: 2));
      } else {
        scheduledAt = picked;
        if (!returnAt.isAfter(scheduledAt)) returnAt = scheduledAt.add(const Duration(hours: 2));
      }
    });
  }

  Future<void> _pickRecurrenceEndDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: scheduledAt,
      lastDate: scheduledAt.add(const Duration(days: 730)),
      initialDate: recurrenceEndDate ?? scheduledAt.add(const Duration(days: 90)),
    );
    if (picked != null && mounted) setState(() => recurrenceEndDate = picked);
  }

  Future<void> _submit() async {
    final destination = destinationPlace;
    if (destination == null || submitting) return;
    setState(() => submitting = true);
    try {
      final req = await context.read<AlkhairCubit>().createRequest(
        forAnother: forAnother,
        beneficiary: beneficiary.text.trim(),
        pickup: pickupPlace.label,
        destination: destination.label,
        pickupPlace: pickupPlace,
        destinationPlace: destination,
        scheduledAt: scheduledAt,
        tripType: tripType,
        returnAt: tripType == TripType.roundTrip ? returnAt : null,
        flexibleWindowMinutes: flexibleWindowMinutes,
        reason: reason,
        note: note.text.trim(),
        recurrence: recurring ? RecurrenceRule(weekdays: recurrenceDays, startDate: scheduledAt, endDate: recurrenceEndDate) : null,
        companion: companion,
        needsCar: needsCar,
        womenOnly: womenOnly,
      );
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => RequestStatusScreen(requestId: req.id)));
    } on StateError catch (e) {
      if (!mounted) return;
      final message = e.message == 'schedule_conflict'
          ? 'عندك طلب أو مشوار مساعدة متداخل مع الوقت ده. غيّر الموعد أو ألغِ المشوار المتعارض.'
          : 'تعذر نشر الطلب الآن. جرّب مرة تانية.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  String _dateTime(DateTime d) => '${d.day}/${d.month}/${d.year} • ${_time(d)}';
  String _time(DateTime d) {
    final h = d.hour == 0 ? 12 : (d.hour > 12 ? d.hour - 12 : d.hour);
    return '$h:${d.minute.toString().padLeft(2, '0')} ${d.hour >= 12 ? 'م' : 'ص'}';
  }
}

class _DateTimeCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  const _DateTimeCard({required this.title, required this.value, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: Icon(icon, color: AppColors.primary),
          title: Text(title),
          subtitle: Text(value),
          trailing: const Icon(Icons.edit_calendar_rounded),
          onTap: onTap,
        ),
      );
}
