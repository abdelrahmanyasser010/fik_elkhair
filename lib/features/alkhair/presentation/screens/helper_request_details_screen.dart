import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models.dart';
import 'helper_trip_screen.dart';

class HelperRequestDetailsScreen extends StatelessWidget {
  final HelpRequest request;
  const HelperRequestDetailsScreen({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل طلب المساعدة')),
      body: PageContainer(
        child: ListView(children: [
          const MockMap(label: 'الانحراف التقريبي عن مسارك'),
          const SizedBox(height: 14),
          Row(children: [InfoPill(icon: Icons.add_road_rounded, text: '+${request.detourMinutes} دقائق فقط', color: AppColors.warm), const SizedBox(width: 8), InfoPill(icon: Icons.straighten_rounded, text: '${request.routeDistanceKm} كم عن مسارك')]),
          const SizedBox(height: 16),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const CircleAvatar(radius: 22, backgroundColor: AppColors.mint, child: Icon(Icons.person_outline_rounded, color: AppColors.primary)), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(request.requesterName, style: Theme.of(context).textTheme.titleMedium), Text(request.forAnotherPerson ? 'الطلب لـ ${request.beneficiaryName}' : 'الطلب لنفسه', style: Theme.of(context).textTheme.bodySmall)])), const InfoPill(icon: Icons.verified_user_outlined, text: 'حساب موثّق')]),
            const Divider(height: 24),
            _detail(context, Icons.my_location_rounded, 'من', request.pickup), const SizedBox(height: 10),
            _detail(context, Icons.location_on_outlined, 'إلى', request.destination), const SizedBox(height: 10),
            _detail(context, Icons.schedule_rounded, 'الموعد', '${request.scheduledAt.day}/${request.scheduledAt.month} • ${request.scheduledAt.hour}:${request.scheduledAt.minute.toString().padLeft(2, '0')}'),
            const Divider(height: 24),
            Wrap(spacing: 7, runSpacing: 7, children: [InfoPill(icon: Icons.favorite_outline_rounded, text: request.reason.label), if (request.companion) const InfoPill(icon: Icons.group_outlined, text: 'معه مرافق'), if (request.needsCar) const InfoPill(icon: Icons.directions_car_outlined, text: 'يحتاج سيارة'), if (request.recurring) const InfoPill(icon: Icons.repeat_rounded, text: 'متكرر')]),
            if (request.note.isNotEmpty) ...[const SizedBox(height: 14), Text('توضيح صاحب الطلب', style: Theme.of(context).textTheme.bodySmall), const SizedBox(height: 3), Text(request.note, style: Theme.of(context).textTheme.bodyMedium)],
          ]))),
          const SizedBox(height: 14),
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.warmSoft, borderRadius: BorderRadius.circular(16)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.info_outline_rounded, color: Color(0xFF9B6420)), const SizedBox(width: 9), Expanded(child: Text('قبولك يعني إنك ناوي تلتزم بالمشوار. التطبيق لا يطلب منك تقديم أي رعاية طبية، والحالات الطارئة ليست ضمن الخدمة.', style: Theme.of(context).textTheme.bodySmall))])),
          const SizedBox(height: 18),
          FilledButton.icon(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HelperTripScreen(request: request.copyWith(status: HelpRequestStatus.helperOnWay, helperName: 'محمد أحمد', helperVehicle: 'هيونداي إلنترا')))), icon: const Icon(Icons.volunteer_activism_rounded), label: const Text('أقدر أساعد في المشوار')),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('مش مناسب لطريقي')),
        ]),
      ),
    );
  }

  Widget _detail(BuildContext context, IconData icon, String label, String value) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: AppColors.primary, size: 18), const SizedBox(width: 9), SizedBox(width: 55, child: Text(label, style: Theme.of(context).textTheme.bodySmall)), Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyMedium))]);
}
