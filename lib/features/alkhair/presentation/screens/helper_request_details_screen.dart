import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';
import 'helper_trip_screen.dart';
import 'settings_screens.dart';

class HelperRequestDetailsScreen extends StatelessWidget {
  final RequestMatch match;
  const HelperRequestDetailsScreen({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    final request = match.request;
    final profile = context.watch<AlkhairCubit>().state.profile;
    final blockReason = _blockReason(profile, request);

    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل طلب المساعدة')),
      body: PageContainer(
        child: ListView(children: [
          RouteMapPreview(origin: request.pickup, destination: request.destination, badge: '+${match.detourMinutes} د'),
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 8, children: [
            InfoPill(icon: Icons.add_road_rounded, text: '+${match.detourMinutes} دقائق', color: AppColors.warm),
            InfoPill(icon: Icons.straighten_rounded, text: '${match.pickupDistanceKm.toStringAsFixed(1)} كم لنقطة الالتقاء'),
            InfoPill(icon: Icons.timer_outlined, text: '${match.pickupEtaMinutes} د للوصول'),
          ]),
          const SizedBox(height: 16),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const CircleAvatar(radius: 22, backgroundColor: AppColors.mint, child: Icon(Icons.person_outline_rounded, color: AppColors.primary)),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(request.requesterName, style: Theme.of(context).textTheme.titleMedium), Text(request.forAnotherPerson ? 'الطلب لـ ${request.beneficiaryName}' : 'الطلب لنفسه', style: Theme.of(context).textTheme.bodySmall)])),
              const InfoPill(icon: Icons.verified_user_outlined, text: 'رقم مؤكد'),
            ]),
            const Divider(height: 24),
            _detail(context, Icons.my_location_rounded, 'من', request.pickup), const SizedBox(height: 10),
            _detail(context, Icons.location_on_outlined, 'إلى', request.destination), const SizedBox(height: 10),
            _detail(context, Icons.schedule_rounded, 'الموعد', '${request.scheduledAt.day}/${request.scheduledAt.month} • ${_time(request.scheduledAt)}'),
            if (request.tripType == TripType.roundTrip && request.returnAt != null) ...[const SizedBox(height: 10), _detail(context, Icons.keyboard_return_rounded, 'العودة', '${request.returnAt!.day}/${request.returnAt!.month} • ${_time(request.returnAt!)}')],
            if (request.flexibleWindowMinutes > 0) ...[const SizedBox(height: 10), _detail(context, Icons.timelapse_rounded, 'المرونة', '± ${request.flexibleWindowMinutes} دقيقة')],
            const Divider(height: 24),
            Wrap(spacing: 7, runSpacing: 7, children: [
              InfoPill(icon: Icons.favorite_outline_rounded, text: request.reason.label),
              if (request.womenOnly) const InfoPill(icon: Icons.female_rounded, text: 'سيدات فقط', color: AppColors.warm),
              if (request.beneficiaryPraiseCount > 0) InfoPill(icon: Icons.thumb_up_alt_rounded, text: 'أشاد به ${request.beneficiaryPraiseCount} متطوعين سابقًا', color: AppColors.primary),
              if (request.companion) const InfoPill(icon: Icons.group_outlined, text: 'معه مرافق'),
              if (request.needsCar) const InfoPill(icon: Icons.directions_car_outlined, text: 'يحتاج سيارة'),
              if (request.recurring) const InfoPill(icon: Icons.repeat_rounded, text: 'متكرر'),
            ]),
            if (request.note.isNotEmpty) ...[const SizedBox(height: 14), Text('توضيح صاحب الطلب', style: Theme.of(context).textTheme.bodySmall), const SizedBox(height: 3), Text(request.note, style: Theme.of(context).textTheme.bodyMedium)],
            if (request.recurring) ...[const SizedBox(height: 10), _detail(context, Icons.event_repeat_rounded, 'الأيام', request.recurrenceLabel)],
          ]))),
          const SizedBox(height: 14),
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.warmSoft, borderRadius: BorderRadius.circular(16)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.info_outline_rounded, color: Color(0xFF9B6420)), const SizedBox(width: 9), Expanded(child: Text('قبولك يعني إنك ناوي تلتزم بالمشوار. التطبيق لا يطلب منك تقديم أي رعاية طبية، والحالات الطارئة ليست ضمن الخدمة.', style: Theme.of(context).textTheme.bodySmall))])),
          if (blockReason != null) ...[
            const SizedBox(height: 12),
            Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFFFF3F0), borderRadius: BorderRadius.circular(16)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.lock_outline_rounded, color: AppColors.danger), const SizedBox(width: 9), Expanded(child: Text(blockReason, style: Theme.of(context).textTheme.bodySmall))])),
          ],
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: blockReason == null ? () => _accept(context) : () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelperProfileScreen())),
            icon: Icon(blockReason == null ? Icons.volunteer_activism_rounded : Icons.verified_user_outlined),
            label: Text(blockReason == null ? 'أقدر أساعد في المشوار' : 'أكمل التوثيق وبيانات المساعدة'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('مش مناسب لطريقي')),
        ]),
      ),
    );
  }

  String? _blockReason(UserProfile? profile, HelpRequest request) {
    if (profile == null || !profile.canTransportPeople) return 'لازم توثّق حساب المساعدة ووسيلة النقل قبل قبول توصيل أشخاص.';
    final requiresCar = request.needsCar || request.reason == NeedReason.medical || request.reason == NeedReason.elderly || request.reason == NeedReason.mobility;
    if (requiresCar && !profile.hasCar) return 'الطلب ده يحتاج سيارة، ووسيلة المساعدة الحالية في حسابك لا تناسبه.';
    if (request.womenOnly && profile.gender != UserGender.female) return 'صاحبة الطلب اختارت «سيدات فقط»، لذلك القبول متاح للمتطوعات فقط.';
    return null;
  }

  Future<void> _accept(BuildContext context) async {
    try {
      final request = await context.read<AlkhairCubit>().acceptMatch(match.id);
      if (!context.mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HelperTripScreen(requestId: request.id)));
    } on StateError catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_errorText(e.message))));
    }
  }

  String _errorText(String code) => switch (code) {
    'helper_verification_required' => 'أكمل التوثيق قبل قبول توصيل أشخاص.',
    'car_required' => 'الطلب يحتاج سيارة.',
    'female_helper_required' => 'الطلب متاح لمتطوعة سيدة فقط.',
    'request_unavailable' => 'الطلب لم يعد متاحًا.',
    'schedule_conflict' => 'عندك طلب أو مساعدة أخرى متداخلة مع الوقت ده. اختار حالة أو موعد مختلف.',
    'invalid_trip_transition' => 'حالة المشوار اتغيرت. حدّث الصفحة وحاول تاني.',
    _ => 'تعذر قبول الطلب الآن.',
  };

  Widget _detail(BuildContext context, IconData icon, String label, String value) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: AppColors.primary, size: 18), const SizedBox(width: 9), SizedBox(width: 55, child: Text(label, style: Theme.of(context).textTheme.bodySmall)), Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyMedium))]);
  String _time(DateTime d) => '${d.hour > 12 ? d.hour - 12 : (d.hour == 0 ? 12 : d.hour)}:${d.minute.toString().padLeft(2, '0')} ${d.hour >= 12 ? 'م' : 'ص'}';
}
