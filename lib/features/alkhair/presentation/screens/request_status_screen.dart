import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';

class RequestStatusScreen extends StatelessWidget {
  final String requestId;
  const RequestStatusScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlkhairCubit>().state;
    final request = state.myRequests.where((e) => e.id == requestId).firstOrNull;
    if (request == null) return const Scaffold(body: Center(child: Text('الطلب غير موجود')));

    return Scaffold(
      appBar: AppBar(title: Text('طلب ${request.id}')),
      body: PageContainer(
        child: ListView(children: [
          _StatusHero(request: request),
          const SizedBox(height: 14),
          RouteMapPreview(origin: request.pickup, destination: request.destination, badge: request.status == HelpRequestStatus.pending ? 'جاري البحث' : request.tripType.label),
          const SizedBox(height: 16),
          Card(child: Padding(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('تفاصيل المشوار', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 13),
            _detail(context, Icons.my_location_rounded, 'من', request.pickup),
            const SizedBox(height: 10), _detail(context, Icons.location_on_rounded, 'إلى', request.destination),
            const Divider(height: 24),
            Wrap(spacing: 7, runSpacing: 7, children: [InfoPill(icon: Icons.favorite_outline_rounded, text: request.reason.label), InfoPill(icon: Icons.schedule_rounded, text: _time(request.scheduledAt)), InfoPill(icon: request.tripType == TripType.roundTrip ? Icons.compare_arrows_rounded : Icons.arrow_forward_rounded, text: request.tripType.label), if (request.flexibleWindowMinutes > 0) InfoPill(icon: Icons.timelapse_rounded, text: '± ${request.flexibleWindowMinutes} د'), if (request.recurring) InfoPill(icon: Icons.repeat_rounded, text: request.recurrenceLabel), if (request.companion) const InfoPill(icon: Icons.group_outlined, text: 'معه مرافق')]),
            if (request.tripType == TripType.roundTrip && request.returnAt != null) ...[const SizedBox(height: 10), _detail(context, Icons.keyboard_return_rounded, 'عودة', _time(request.returnAt!))],
            if (request.note.isNotEmpty) ...[const Divider(height: 24), Text('ملاحظة', style: Theme.of(context).textTheme.bodySmall), const SizedBox(height: 3), Text(request.note, style: Theme.of(context).textTheme.bodyMedium)],
          ]))),
          if (request.recurring) ...[
            const SizedBox(height: 12),
            Card(child: ListTile(
              leading: Icon(request.recurrence!.paused ? Icons.play_circle_outline_rounded : Icons.pause_circle_outline_rounded, color: AppColors.primary),
              title: Text(request.recurrence!.paused ? 'استئناف المشوار المتكرر' : 'إيقاف المشوار المتكرر مؤقتًا'),
              subtitle: Text(request.recurrence!.paused ? 'السلسلة متوقفة حاليًا' : 'الأيام: ${request.recurrenceLabel}${request.recurrence!.endDate == null ? '' : ' • حتى ${request.recurrence!.endDate!.day}/${request.recurrence!.endDate!.month}'}'),
              onTap: () => context.read<AlkhairCubit>().setRequestRecurrencePaused(request.id, !request.recurrence!.paused),
            )),
          ],
          if (request.helperName != null && request.status != HelpRequestStatus.completed) ...[
            const SizedBox(height: 14),
            Card(child: Padding(padding: const EdgeInsets.all(15), child: Column(children: [
              Row(children: [const CircleAvatar(radius: 24, backgroundColor: AppColors.mint, child: Icon(Icons.person_rounded, color: AppColors.primary)), const SizedBox(width: 11), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(request.helperName!, style: Theme.of(context).textTheme.titleMedium), Text(request.helperVehicle ?? 'سيارة موثقة', style: Theme.of(context).textTheme.bodySmall)])), const InfoPill(icon: Icons.verified_rounded, text: 'موثّق')]),
              const SizedBox(height: 12),
              Row(children: [Expanded(child: OutlinedButton.icon(onPressed: () => _showContact(context, request, false), icon: const Icon(Icons.call_outlined), label: const Text('اتصال'))), const SizedBox(width: 8), Expanded(child: OutlinedButton.icon(onPressed: () => _showContact(context, request, true), icon: const Icon(Icons.chat_bubble_outline_rounded), label: const Text('رسالة')))]),
            ]))),
          ],
          const SizedBox(height: 14),
          _SafetyCard(request: request),
          const SizedBox(height: 16),
          if (request.status != HelpRequestStatus.completed && request.status != HelpRequestStatus.cancelled)
            OutlinedButton.icon(onPressed: () => _showCancel(context), icon: const Icon(Icons.close_rounded, color: AppColors.danger), label: const Text('إلغاء الطلب')),
          if (request.status != HelpRequestStatus.completed && request.status != HelpRequestStatus.cancelled) ...[
            const SizedBox(height: 8),
            TextButton(onPressed: () => context.read<AlkhairCubit>().demoAdvanceRequest(request.id), child: const Text('تجربة المرحلة التالية')),
          ],
          if (request.status == HelpRequestStatus.completed) ...[
            if (request.requesterFeedback != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  const Icon(Icons.check_circle_outline_rounded, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(child: Text(
                    request.requesterFeedback == 'respectful'
                        ? 'تم شكر المتطوع والدعاء له بالخير ❤️'
                        : 'تم تسجيل ملاحظتك لمراجعة الإدارة.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                  )),
                ]),
              ),
            ] else ...[
              FilledButton.icon(
                onPressed: () => _showRequesterFeedback(context, request),
                icon: const Icon(Icons.favorite_rounded),
                label: const Text('طمنا.. وصلت بالسلامة؟ (تقييم المتطوع)'),
              ),
            ],
          ],
        ]),
      ),
    );
  }

  Widget _detail(BuildContext context, IconData icon, String label, String value) => Row(children: [Icon(icon, color: AppColors.primary, size: 18), const SizedBox(width: 9), SizedBox(width: 38, child: Text(label, style: Theme.of(context).textTheme.bodySmall)), Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyMedium))]);
  String _time(DateTime d) => '${d.day}/${d.month} • ${d.hour > 12 ? d.hour - 12 : d.hour}:${d.minute.toString().padLeft(2, '0')} ${d.hour >= 12 ? 'م' : 'ص'}';

  void _showContact(BuildContext context, HelpRequest request, bool message) => showModalBottomSheet(context: context, showDragHandle: true, builder: (_) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(message ? 'رسالة للمتطوع' : 'بيانات الاتصال', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      Text('${request.helperName ?? 'المتطوع'} • ${request.contactPhone ?? 'رقم التواصل يظهر بعد المطابقة'}', style: Theme.of(context).textTheme.bodyLarge),
      const SizedBox(height: 8),
      Text('في الإنتاج يفتح الاتصال/الرسائل Native بعد إتاحة الرقم من الـBackend في مرحلة المشوار فقط.', style: Theme.of(context).textTheme.bodySmall),
    ]),
  ));

  void _showCancel(BuildContext context) => showModalBottomSheet(context: context, showDragHandle: true, builder: (sheetContext) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('سبب الإلغاء', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      ...['تغير الموعد', 'لقيت وسيلة تانية', 'ظرف طارئ', 'سبب آخر'].map((reason) => ListTile(
        title: Text(reason),
        onTap: () async {
          Navigator.pop(sheetContext);
          await context.read<AlkhairCubit>().cancelRequest(requestId, reason);
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إلغاء الطلب وتحديث حالته.')));
        },
      )),
    ]),
  ));

  void _showRequesterFeedback(BuildContext context, HelpRequest request) => showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('طمنا.. وصلت بالسلامة؟ 🤲', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            'تقييمك للمتطوع بيساعدنا نضمن تجربة محترمة وآمنة ونحافظ على روح الخير في المجتمع.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              Navigator.pop(context);
              context.read<AlkhairCubit>().submitFeedback(
                requestId: request.id,
                isHelper: false,
                isPositive: true,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('الحمد لله على سلامتك ❤️ تم إرسال شكرك للمتطوع ودعاؤك له.')),
              );
            },
            icon: const Icon(Icons.thumb_up_alt_rounded),
            label: const Text('إنسان محترم وخلوق وجزاه الله خير 🤲'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.muted),
            onPressed: () => _showRequesterProblemSheet(context, request),
            icon: const Icon(Icons.warning_amber_rounded),
            label: const Text('عندي ملاحظة أو حصلت مشكلة'),
          ),
        ],
      ),
    ),
  );

  void _showRequesterProblemSheet(BuildContext context, HelpRequest request) {
    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('إبلاغ عن مشكلة أثناء المشوار', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              'التطبيق تطوعي ومجاني لوجه الله بالكامل. أي طلب لأي مبالغ مالية أو تصرف غير لائق يتم التعامل معه فورًا.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            ListTile(
              leading: const Icon(Icons.money_off_rounded, color: AppColors.danger),
              title: const Text('طلب مني فلوس أو إكرامية أو حق بنزين'),
              subtitle: const Text('مخالفة صريحة لقواعد التطبيق التطوعي'),
              onTap: () => _submitRequesterFlag(context, request, 'asked_for_money'),
            ),
            ListTile(
              leading: const Icon(Icons.shield_outlined, color: AppColors.danger),
              title: const Text('قيادة غير آمنة أو سلوك غير لائق'),
              subtitle: const Text('ملاحظة أمان بخصوص أسلوب التعامل أو القيادة'),
              onTap: () => _submitRequesterFlag(context, request, 'unsafe_or_inappropriate'),
            ),
            ListTile(
              leading: const Icon(Icons.timer_outlined, color: AppColors.muted),
              title: const Text('تأخر كثيرًا أو لم يلتزم بالموعد'),
              subtitle: const Text('تأخر عن الموعد المحدد بدون عذر'),
              onTap: () => _submitRequesterFlag(context, request, 'delay'),
            ),
          ],
        ),
      ),
    );
  }

  void _submitRequesterFlag(BuildContext context, HelpRequest request, String flag) {
    Navigator.pop(context);
    context.read<AlkhairCubit>().submitFeedback(
      requestId: request.id,
      isHelper: false,
      isPositive: false,
      flag: flag,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم تسجيل ملاحظتك للإدارة لمراجعة حساب المتطوع حفاظًا على أمان المجتمع.')),
    );
  }
}

class _StatusHero extends StatelessWidget {
  final HelpRequest request;
  const _StatusHero({required this.request});

  @override
  Widget build(BuildContext context) {
    final data = switch (request.status) {
      HelpRequestStatus.pending => (Icons.search_rounded, 'بنبحث عن حد طريقه مناسب', 'هنبلغك فور ما حد يقدر يساعدك.'),
      HelpRequestStatus.matched => (Icons.handshake_outlined, 'حد وافق يساعدك ❤️', '${request.helperName ?? 'المتطوع'} أكد المشوار.'),
      HelpRequestStatus.helperOnWay => (Icons.directions_car_outlined, 'في الطريق إليك', 'تابع حالة الوصول واستعد في نقطة الانطلاق.'),
      HelpRequestStatus.arrived => (Icons.location_on_rounded, 'وصل لنقطة الانطلاق', 'تأكد من الاسم والسيارة قبل بدء المشوار.'),
      HelpRequestStatus.inTrip => (Icons.route_rounded, 'المشوار جاري', 'تقدر تشارك حالة الرحلة مع شخص تثق به.'),
      HelpRequestStatus.completed => (Icons.check_circle_outline_rounded, 'تم المشوار بالخير', 'نتمنى إن المشوار كان سهل وآمن.'),
      HelpRequestStatus.cancelled => (Icons.cancel_outlined, 'تم إلغاء الطلب', 'تقدر تعمل طلب جديد في أي وقت.'),
    };
    return Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(22)), child: Row(children: [Container(width: 50, height: 50, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: Icon(data.$1, color: AppColors.primary, size: 25)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(data.$2, style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 3), Text(data.$3, style: Theme.of(context).textTheme.bodySmall)]))]));
  }
}

class _SafetyCard extends StatelessWidget {
  final HelpRequest request;
  const _SafetyCard({required this.request});
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('أثناء المشوار', style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 10),
    ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: const Icon(Icons.share_location_outlined, color: AppColors.primary), title: const Text('شارك حالة المشوار'), subtitle: const Text('ملخص الحالة بدون بيانات حساسة'), trailing: const Icon(Icons.chevron_left_rounded), onTap: () => _share(context)),
    ListTile(dense: true, contentPadding: EdgeInsets.zero, leading: const Icon(Icons.report_gmailerrorred_rounded, color: AppColors.danger), title: const Text('الإبلاغ عن مشكلة'), subtitle: const Text('بلاغ يصل للإدارة مع رقم المشوار'), trailing: const Icon(Icons.chevron_left_rounded), onTap: () => _report(context)),
  ])));

  void _share(BuildContext context) => showModalBottomSheet(context: context, showDragHandle: true, builder: (_) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('شارك حالة المشوار', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 10),
      Text('مشوار ${request.id} • ${request.pickup} → ${request.destination} • الحالة: ${request.status.name}', style: Theme.of(context).textTheme.bodyMedium),
      const SizedBox(height: 8),
      Text('عند ربط Native Share يتم إرسال النص أو رابط تتبع محدود الصلاحية بدون كشف بيانات إضافية.', style: Theme.of(context).textTheme.bodySmall),
    ]),
  ));

  void _report(BuildContext context) => showModalBottomSheet(context: context, showDragHandle: true, builder: (sheetContext) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('إبلاغ عن مشكلة', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      ...['طلب مال', 'قيادة غير آمنة', 'سلوك غير لائق', 'تأخير شديد'].map((label) => ListTile(title: Text(label), onTap: () async {
        Navigator.pop(sheetContext);
        await context.read<AlkhairCubit>().reportTripIssue(requestId: request.id, code: label);
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تسجيل البلاغ وربطه بالمشوار.')));
      })),
    ]),
  ));
}

extension _IterableExt<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
