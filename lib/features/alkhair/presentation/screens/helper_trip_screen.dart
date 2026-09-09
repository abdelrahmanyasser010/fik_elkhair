import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models.dart';

class HelperTripScreen extends StatefulWidget {
  final HelpRequest request;
  const HelperTripScreen({super.key, required this.request});

  @override
  State<HelperTripScreen> createState() => _HelperTripScreenState();
}

class _HelperTripScreenState extends State<HelperTripScreen> {
  HelpRequestStatus status = HelpRequestStatus.helperOnWay;

  @override
  Widget build(BuildContext context) {
    final data = switch (status) {
      HelpRequestStatus.helperOnWay => ('اتجه لنقطة الانطلاق', widget.request.pickup, 'وصلت للمكان'),
      HelpRequestStatus.arrived => ('أنت عند نقطة الانطلاق', 'اتأكد من اسم الشخص قبل بدء المشوار.', 'بدأنا المشوار'),
      HelpRequestStatus.inTrip => ('المشوار جاري', widget.request.destination, 'إنهاء المشوار'),
      HelpRequestStatus.completed => ('تم الخير ❤️', 'شكرًا لأنك سهّلت مشوار على حد.', 'العودة للرئيسية'),
      _ => ('المشوار', widget.request.destination, 'التالي'),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('مشوار الخير')),
      body: PageContainer(
        child: ListView(children: [
          MockMap(label: status == HelpRequestStatus.inTrip ? 'متجه إلى الوجهة' : 'متجه إلى نقطة الالتقاء'),
          const SizedBox(height: 14),
          Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: status == HelpRequestStatus.completed ? AppColors.mint : Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.border)), child: Column(children: [
            Container(width: 52, height: 52, decoration: const BoxDecoration(color: AppColors.mint, shape: BoxShape.circle), child: Icon(status == HelpRequestStatus.completed ? Icons.favorite_rounded : Icons.navigation_rounded, color: AppColors.primary, size: 26)),
            const SizedBox(height: 11),
            Text(data.$1, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(data.$2, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          ])),
          if (status != HelpRequestStatus.completed) ...[
            const SizedBox(height: 14),
            Card(child: Padding(padding: const EdgeInsets.all(15), child: Column(children: [
              Row(children: [const CircleAvatar(backgroundColor: AppColors.mint, child: Icon(Icons.person_outline_rounded, color: AppColors.primary)), const SizedBox(width: 9), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(widget.request.beneficiaryName, style: Theme.of(context).textTheme.titleMedium), Text(widget.request.reason.label, style: Theme.of(context).textTheme.bodySmall)])), const InfoPill(icon: Icons.verified_outlined, text: 'موثّق')]),
              const SizedBox(height: 12),
              Row(children: [Expanded(child: OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.call_outlined), label: const Text('اتصال'))), const SizedBox(width: 8), Expanded(child: OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.chat_bubble_outline), label: const Text('رسالة')))]),
            ]))),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: _next, icon: Icon(status == HelpRequestStatus.completed ? Icons.home_outlined : Icons.arrow_forward_rounded), label: Text(data.$3)),
          if (status != HelpRequestStatus.completed) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(onPressed: () => _report(context), icon: const Icon(Icons.shield_outlined), label: const Text('أمان / إبلاغ عن مشكلة')),
          ],
        ]),
      ),
    );
  }

  void _next() {
    if (status == HelpRequestStatus.helperOnWay) setState(() => status = HelpRequestStatus.arrived);
    else if (status == HelpRequestStatus.arrived) setState(() => status = HelpRequestStatus.inTrip);
    else if (status == HelpRequestStatus.inTrip) setState(() => status = HelpRequestStatus.completed);
    else Navigator.pop(context);
  }

  void _report(BuildContext context) => showModalBottomSheet(context: context, showDragHandle: true, builder: (_) => Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 28), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [Text('أمان المشوار', style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 10), ListTile(leading: const Icon(Icons.support_agent_rounded), title: const Text('التواصل مع الدعم')), ListTile(leading: const Icon(Icons.report_outlined, color: AppColors.danger), title: const Text('إبلاغ عن مستخدم أو مشكلة')), ListTile(leading: const Icon(Icons.emergency_outlined, color: AppColors.danger), title: const Text('حالة طارئة - استخدم خدمات الطوارئ الرسمية'))])));
}
