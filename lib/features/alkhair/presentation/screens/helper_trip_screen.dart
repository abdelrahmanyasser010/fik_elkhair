import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';

class HelperTripScreen extends StatelessWidget {
  final String requestId;
  const HelperTripScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlkhairCubit>().state;
    final request = state.helperTrips.where((e) => e.id == requestId).firstOrNull;
    if (request == null) {
      return Scaffold(appBar: AppBar(title: const Text('مشوار الخير')), body: const PageContainer(child: EmptyState(icon: Icons.route_outlined, title: 'المشوار غير متاح', subtitle: 'ارجع لمساعداتي وحدّث البيانات.')));
    }

    final data = switch (request.status) {
      HelpRequestStatus.helperOnWay => ('اتجه لنقطة الانطلاق', request.pickup, 'وصلت للمكان'),
      HelpRequestStatus.arrived => ('أنت عند نقطة الانطلاق', 'اتأكد من اسم الشخص قبل بدء المشوار.', 'بدأنا المشوار'),
      HelpRequestStatus.inTrip => ('المشوار جاري', request.destination, 'إنهاء المشوار'),
      HelpRequestStatus.completed => ('تم الخير ❤️', 'شكرًا لأنك سهّلت مشوار على حد.', 'العودة للرئيسية'),
      HelpRequestStatus.cancelled => ('المشوار اتلغى', request.cancellationReason ?? 'تم إلغاء المشوار.', 'رجوع'),
      _ => ('المشوار', request.destination, 'التالي'),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('مشوار الخير')),
      body: PageContainer(
        child: ListView(children: [
          RouteMapPreview(origin: request.status == HelpRequestStatus.inTrip ? request.pickup : 'موقعي', destination: request.status == HelpRequestStatus.inTrip ? request.destination : request.pickup, badge: request.status == HelpRequestStatus.inTrip ? 'إلى الوجهة' : 'إلى نقطة الالتقاء'),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: request.status == HelpRequestStatus.completed ? AppColors.mint : Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.border)),
            child: Column(children: [
              Container(width: 52, height: 52, decoration: const BoxDecoration(color: AppColors.mint, shape: BoxShape.circle), child: Icon(request.status == HelpRequestStatus.completed ? Icons.favorite_rounded : Icons.navigation_rounded, color: AppColors.primary, size: 26)),
              const SizedBox(height: 11),
              Text(data.$1, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text(data.$2, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
            ]),
          ),
          if (request.status != HelpRequestStatus.completed && request.status != HelpRequestStatus.cancelled) ...[
            const SizedBox(height: 14),
            Card(child: Padding(padding: const EdgeInsets.all(15), child: Column(children: [
              Row(children: [
                const CircleAvatar(backgroundColor: AppColors.mint, child: Icon(Icons.person_outline_rounded, color: AppColors.primary)),
                const SizedBox(width: 9),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(request.beneficiaryName, style: Theme.of(context).textTheme.titleMedium), Text(request.reason.label, style: Theme.of(context).textTheme.bodySmall)])),
                if (request.womenOnly) const Padding(padding: EdgeInsets.only(left: 4), child: InfoPill(icon: Icons.female_rounded, text: 'سيدات فقط', color: AppColors.warm)),
                const InfoPill(icon: Icons.verified_outlined, text: 'رقم مؤكد'),
              ]),
              if (request.contactPhone != null) ...[
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: OutlinedButton.icon(onPressed: () => _showContact(context, request, false), icon: const Icon(Icons.call_outlined), label: const Text('اتصال'))),
                  const SizedBox(width: 8),
                  Expanded(child: OutlinedButton.icon(onPressed: () => _showContact(context, request, true), icon: const Icon(Icons.chat_bubble_outline), label: const Text('رسالة'))),
                ]),
              ],
            ]))),
          ],
          if (request.status == HelpRequestStatus.completed) ...[
            const SizedBox(height: 14),
            _FeedbackCard(request: request),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _next(context, request),
            icon: Icon(request.status == HelpRequestStatus.completed || request.status == HelpRequestStatus.cancelled ? Icons.home_outlined : Icons.arrow_forward_rounded),
            label: Text(data.$3),
          ),
          if (request.status != HelpRequestStatus.completed && request.status != HelpRequestStatus.cancelled) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(onPressed: () => _report(context, request.id), icon: const Icon(Icons.report_outlined), label: const Text('إبلاغ عن مشكلة')),
          ],
        ]),
      ),
    );
  }

  Future<void> _next(BuildContext context, HelpRequest request) async {
    final next = switch (request.status) {
      HelpRequestStatus.helperOnWay => HelpRequestStatus.arrived,
      HelpRequestStatus.arrived => HelpRequestStatus.inTrip,
      HelpRequestStatus.inTrip => HelpRequestStatus.completed,
      _ => null,
    };
    if (next == null) { Navigator.pop(context); return; }
    await context.read<AlkhairCubit>().advanceHelperTrip(request.id, next);
  }

  void _showContact(BuildContext context, HelpRequest request, bool message) {
    showModalBottomSheet(context: context, showDragHandle: true, builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(message ? 'رسالة للمستفيد' : 'بيانات الاتصال', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('${request.beneficiaryName} • ${request.contactPhone}', style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 8),
        Text('النسخة النهائية تفتح الاتصال/الرسائل Native بعد إتاحة رقم التواصل من الـBackend في مرحلة المشوار فقط.', style: Theme.of(context).textTheme.bodySmall),
      ]),
    ));
  }

  void _report(BuildContext context, String requestId) => showModalBottomSheet(
    context: context, showDragHandle: true,
    builder: (sheetContext) => Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 28), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('إبلاغ عن مشكلة', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      ListTile(leading: const Icon(Icons.person_off_outlined, color: AppColors.danger), title: const Text('المستفيد لم يحضر'), onTap: () => _sendReport(context, sheetContext, requestId, 'no_show')),
      ListTile(leading: const Icon(Icons.alt_route_outlined, color: AppColors.danger), title: const Text('طلب تغيير كبير في المسار'), onTap: () => _sendReport(context, sheetContext, requestId, 'route_change')),
      ListTile(leading: const Icon(Icons.warning_amber_rounded, color: AppColors.danger), title: const Text('سلوك غير لائق'), onTap: () => _sendReport(context, sheetContext, requestId, 'behavior')),
      const ListTile(leading: Icon(Icons.emergency_outlined, color: AppColors.danger), title: Text('حالة طارئة'), subtitle: Text('استخدم خدمات الطوارئ الرسمية مباشرة')),
    ])),
  );

  Future<void> _sendReport(BuildContext context, BuildContext sheetContext, String requestId, String code) async {
    Navigator.pop(sheetContext);
    await context.read<AlkhairCubit>().reportTripIssue(requestId: requestId, code: code);
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تسجيل البلاغ وربطه بالمشوار.')));
  }
}

class _FeedbackCard extends StatelessWidget {
  final HelpRequest request;
  const _FeedbackCard({required this.request});
  @override
  Widget build(BuildContext context) {
    if (request.helperFeedback != null) {
      return Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(16)), child: const Row(children: [Icon(Icons.check_circle_outline_rounded, color: AppColors.primary), SizedBox(width: 8), Expanded(child: Text('تم تسجيل تقييمك للمستفيد. جزاك الله خيرًا.'))]));
    }
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('طمنا.. عملت الخير معاه؟ ❤️', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 6),
      Text('تقييم بسيط يساعدنا نحافظ على جودة المجتمع من غير ما يظهر للطرف الآخر.', style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 14),
      FilledButton.icon(onPressed: () => context.read<AlkhairCubit>().submitFeedback(requestId: request.id, isHelper: true, isPositive: true), icon: const Icon(Icons.thumb_up_alt_rounded), label: const Text('كل شيء كان تمام ❤️')),
      const SizedBox(height: 8),
      OutlinedButton.icon(onPressed: () => context.read<AlkhairCubit>().submitFeedback(requestId: request.id, isHelper: true, isPositive: false, flag: 'issue'), icon: const Icon(Icons.flag_outlined), label: const Text('عندي ملاحظة')),
    ])));
  }
}

extension _IterableFirstOrNull<T> on Iterable<T> { T? get firstOrNull => isEmpty ? null : first; }
