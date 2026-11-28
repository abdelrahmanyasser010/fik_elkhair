import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';
import 'helper_request_details_screen.dart';
import 'helper_route_intent_screen.dart';
import 'helper_schedules_screen.dart';
import 'notifications_screen.dart';

class HelperHomeScreen extends StatelessWidget {
  const HelperHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlkhairCubit>().state;
    final cubit = context.read<AlkhairCubit>();
    final profile = state.profile;
    final matches = state.matches;
    final current = state.currentHelperRoute;
    final enabledSchedules = state.helperSchedules.where((e) => e.enabled).toList();

    return PageContainer(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 96),
      child: RefreshIndicator(
        onRefresh: cubit.refresh,
        child: ListView(children: [
          Row(children: [
            Container(width: 44, height: 44, decoration: const BoxDecoration(color: AppColors.mint, shape: BoxShape.circle), child: const Icon(Icons.volunteer_activism_rounded, color: AppColors.primary)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('أهلًا ${profile?.name.split(' ').first ?? ''} ❤️', style: Theme.of(context).textTheme.titleMedium),
              Text('${profile?.completedGoodTrips ?? 0} مشوار خير لحد دلوقتي', style: Theme.of(context).textTheme.bodySmall),
            ])),
            IconButton.filledTonal(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())), icon: Badge(isLabelVisible: state.unreadCount > 0, child: const Icon(Icons.notifications_none_rounded))),
          ]),
          const SizedBox(height: 16),
          if (profile != null && !profile.canTransportPeople)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.warmSoft, borderRadius: BorderRadius.circular(18)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.verified_user_outlined, color: Color(0xFF9B6420)),
                  const SizedBox(width: 9),
                  Expanded(child: Text('تقدر تحدد طريقك وتشوف الفكرة، لكن قبول توصيل أشخاص يحتاج توثيق حساب المساعدة أولًا.', style: Theme.of(context).textTheme.bodySmall)),
                ]),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.primaryDark, AppColors.primary]), borderRadius: BorderRadius.circular(24)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 48, height: 48, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.route_rounded, color: Colors.white)),
                const Spacer(),
                const Wrap(spacing: 6, children: [InfoPill(icon: Icons.favorite_rounded, text: 'فيك الخير', color: AppColors.warm), InfoPill(icon: Icons.public_rounded, text: 'كل الجمهورية', color: AppColors.warm)]),
              ]),
              const SizedBox(height: 18),
              Text('طالع مشوار؟ ممكن حد يكون في سكتك', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
              const SizedBox(height: 6),
              Text('حدد وجهتك والوقت. فرص الخير لا تظهر إلا بعد تحديد مسارك عشان ما نرميش عليك طلبات عشوائية.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: .84))),
              const SizedBox(height: 15),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.primaryDark),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelperRouteIntentScreen())),
                icon: const Icon(Icons.near_me_rounded),
                label: const Text('أنا خارج دلوقتي'),
              ),
            ]),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'سهّل الخير على نفسك'),
          Row(children: [
            Expanded(child: _ActionCard(icon: Icons.calendar_month_outlined, title: 'جدولي الثابت', subtitle: enabledSchedules.isEmpty ? 'احفظ طريق بتكرره' : '${enabledSchedules.length} جدول مفعّل', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelperSchedulesScreen())))),
            const SizedBox(width: 10),
            Expanded(child: _ActionCard(icon: Icons.tune_rounded, title: 'تفضيلات المساعدة', subtitle: 'الفئات وأقصى انحراف مناسب ليك', onTap: () => _showFilters(context))),
          ]),
          const SizedBox(height: 18),
          if (current != null) ...[
            SectionHeader(title: 'مشوارك الحالي', action: 'تعديل', onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelperRouteIntentScreen()))),
            Card(child: Padding(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [const Icon(Icons.route_rounded, color: AppColors.primary), const SizedBox(width: 8), Expanded(child: Text('${current.pickup} → ${current.destination}', style: Theme.of(context).textTheme.titleMedium))]),
              const SizedBox(height: 10),
              Wrap(spacing: 7, runSpacing: 7, children: [
                InfoPill(icon: Icons.schedule_rounded, text: _time(current.departureAt)),
                InfoPill(icon: Icons.add_road_rounded, text: 'حتى ${state.helperMaxDetourMinutes} د'),
                InfoPill(icon: Icons.favorite_outline_rounded, text: '${matches.length} مناسب'),
              ]),
              const SizedBox(height: 12),
              RouteMapPreview(origin: current.pickup, destination: current.destination, badge: current.flexibleWindowMinutes > 0 ? '± ${current.flexibleWindowMinutes} د' : 'موعد ثابت'),
            ]))),
            const SizedBox(height: 18),
          ] else if (enabledSchedules.isNotEmpty) ...[
            SectionHeader(title: 'الجدول الأقرب', action: 'إدارة', onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelperSchedulesScreen()))),
            _SchedulePreview(plan: enabledSchedules.first, onUse: () async {
              final plan = enabledSchedules.first;
              await cubit.startHelperRoute(
                pickup: plan.pickup, destination: plan.destination, departureAt: DateTime.now().add(const Duration(minutes: 10)),
                flexibleWindowMinutes: plan.flexibleWindowMinutes, pickupPlace: plan.pickupPlace, destinationPlace: plan.destinationPlace,
                maxDetourMinutes: plan.maxDetourMinutes, acceptedReasons: plan.acceptedReasons,
              );
            }),
            const SizedBox(height: 18),
          ],
          Row(children: [
            Expanded(child: Text(current != null ? 'أنسب ناس لمشوارك' : 'فرص الخير', style: Theme.of(context).textTheme.titleMedium)),
            TextButton.icon(onPressed: () => _showFilters(context), icon: const Icon(Icons.tune_rounded, size: 18), label: const Text('فلترة')),
          ]),
          Text(current == null ? 'حدد مشوارك الحالي أو فعّل طريق محفوظ الأول؛ بعدها تظهر المطابقات المناسبة فقط.' : 'الترتيب هنا مبني على Match منفصل عن الطلب: وقت مناسب، نوع الحالة، المركبة وأقل انحراف متوقع.', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 10),
          if (!state.pushEnabled || !state.communityAlerts)
            const EmptyState(icon: Icons.notifications_off_outlined, title: 'تنبيهات فرص الخير متوقفة', subtitle: 'فعّل «فرص الخير في سكتك» من إعدادات الإشعارات لو حابب توصلك فرص مناسبة تلقائيًا.')
          else if (current == null)
            const EmptyState(icon: Icons.near_me_outlined, title: 'حدد طريقك الأول', subtitle: 'اضغط «أنا خارج دلوقتي» أو فعّل جدول محفوظ، وبعدها نعرض الحالات اللي تناسب مسارك.')
          else if (matches.isEmpty)
            const EmptyState(icon: Icons.route_outlined, title: 'مفيش طلب مناسب دلوقتي', subtitle: 'وده طبيعي. مش هنوريك طلبات بعيدة لمجرد ملء الشاشة.')
          else
            ...matches.map((m) => Padding(padding: const EdgeInsets.only(bottom: 10), child: _NearbyCard(match: m))),
          const SizedBox(height: 10),
          Card(child: ListTile(onTap: () => cubit.setMode(UserMode.requester), leading: const Icon(Icons.front_hand_outlined, color: AppColors.primary), title: const Text('محتاج مساعدة في مشوار؟'), subtitle: const Text('بدّل لوضع طلب المساعدة من نفس الحساب'), trailing: const Icon(Icons.chevron_left_rounded))),
          const SizedBox(height: 8),
          Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: AppColors.warmSoft, borderRadius: BorderRadius.circular(16)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.volunteer_activism_outlined, color: Color(0xFF9B6420)), const SizedBox(width: 9), Expanded(child: Text('ولا جدول ولا إشعار معناه التزام. كل مرة أنت اللي تقرر تساعد أو تعدّي الطلب بدون أي ضغط.', style: Theme.of(context).textTheme.bodySmall))])),
        ]),
      ),
    );
  }

  void _showFilters(BuildContext context) {
    final cubit = context.read<AlkhairCubit>();
    var selected = Set<NeedReason>.from(cubit.state.helperReasons);
    var maxDetour = cubit.state.helperMaxDetourMinutes;
    showModalBottomSheet(
      context: context, showDragHandle: true, isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(builder: (context, setLocal) => SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('فلترة فرص الخير', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 5),
          Text('اختار فئات عامة تناسبك. مش بنفلتر حسب تشخيصات مرضية تفصيلية.', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          Wrap(spacing: 7, runSpacing: 7, children: NeedReason.values.map((r) => FilterChip(label: Text(r.label), selected: selected.contains(r), onSelected: (v) => setLocal(() { if (v) { selected.add(r); } else if (selected.length > 1) { selected.remove(r); } }))).toList()),
          const SizedBox(height: 14),
          Row(children: [Expanded(child: Text('أقصى زيادة في الطريق', style: Theme.of(context).textTheme.titleMedium)), Text('$maxDetour د')]),
          Slider(value: maxDetour.toDouble(), min: 5, max: 25, divisions: 4, onChanged: (v) => setLocal(() => maxDetour = v.round())),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: FilledButton(onPressed: () async { await cubit.setHelperReasons(selected); await cubit.setHelperMaxDetour(maxDetour); if (sheetContext.mounted) Navigator.pop(sheetContext); }, child: const Text('تطبيق'))),
        ]),
      ))),
    );
  }

  String _time(DateTime d) => '${d.hour > 12 ? d.hour - 12 : (d.hour == 0 ? 12 : d.hour)}:${d.minute.toString().padLeft(2, '0')} ${d.hour >= 12 ? 'م' : 'ص'}';
}

class _ActionCard extends StatelessWidget {
  final IconData icon; final String title; final String subtitle; final VoidCallback onTap;
  const _ActionCard({required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override Widget build(BuildContext context) => Card(child: InkWell(borderRadius: BorderRadius.circular(20), onTap: onTap, child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(width: 42, height: 42, decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: AppColors.primary)), const SizedBox(height: 10), Text(title, style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 2), Text(subtitle, maxLines: 2, style: Theme.of(context).textTheme.bodySmall)]))));
}

class _SchedulePreview extends StatelessWidget {
  final HelperRoutePlan plan; final VoidCallback onUse;
  const _SchedulePreview({required this.plan, required this.onUse});
  @override Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [const Icon(Icons.calendar_month_rounded, color: AppColors.primary), const SizedBox(width: 8), Expanded(child: Text(plan.title, style: Theme.of(context).textTheme.titleMedium))]),
    const SizedBox(height: 9), Text('${plan.pickup} → ${plan.destination}'), const SizedBox(height: 7),
    Text('${plan.daysLabel} • مرونة ${plan.flexibleWindowMinutes} د • أقصى زيادة ${plan.maxDetourMinutes} د', style: Theme.of(context).textTheme.bodySmall),
    const SizedBox(height: 12), SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: onUse, icon: const Icon(Icons.near_me_rounded), label: const Text('أنا طالع على الطريق ده'))),
  ])));
}

class _NearbyCard extends StatelessWidget {
  final RequestMatch match;
  const _NearbyCard({required this.match});
  @override Widget build(BuildContext context) {
    final request = match.request;
    return Card(child: InkWell(borderRadius: BorderRadius.circular(20), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HelperRequestDetailsScreen(match: match))), child: Padding(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [InfoPill(icon: request.reason == NeedReason.medical ? Icons.local_hospital_outlined : Icons.favorite_outline_rounded, text: request.reason.label, color: request.reason == NeedReason.medical ? AppColors.info : AppColors.primary), const Spacer(), Text('+${match.detourMinutes} د عن طريقك', style: Theme.of(context).textTheme.bodySmall)]),
      const SizedBox(height: 12), Text(request.forAnotherPerson ? '${request.requesterName} يطلب لـ ${request.beneficiaryName}' : request.requesterName, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 9), Row(children: [const Icon(Icons.my_location_rounded, size: 16, color: AppColors.primary), const SizedBox(width: 8), Expanded(child: Text(request.pickup, maxLines: 1, overflow: TextOverflow.ellipsis))]),
      const SizedBox(height: 7), Row(children: [const Icon(Icons.location_on_outlined, size: 17, color: AppColors.primary), const SizedBox(width: 8), Expanded(child: Text(request.destination, maxLines: 1, overflow: TextOverflow.ellipsis))]),
      const Divider(height: 22), Wrap(spacing: 7, runSpacing: 7, children: [
        InfoPill(icon: Icons.schedule_rounded, text: _time(request.scheduledAt)),
        InfoPill(icon: Icons.directions_walk_rounded, text: '${match.pickupDistanceKm.toStringAsFixed(1)} كم لنقطة الالتقاء'),
        if (request.womenOnly) const InfoPill(icon: Icons.female_rounded, text: 'سيدات فقط', color: AppColors.warm),
        if (request.beneficiaryPraiseCount > 0) InfoPill(icon: Icons.thumb_up_alt_rounded, text: 'أشاد به ${request.beneficiaryPraiseCount} متطوعين', color: AppColors.primary),
        if (request.recurring) const InfoPill(icon: Icons.repeat_rounded, text: 'متكرر', color: AppColors.warm),
        if (request.needsCar) const InfoPill(icon: Icons.directions_car_outlined, text: 'يحتاج سيارة'),
      ]),
    ]))));
  }
  String _time(DateTime d) => '${d.hour > 12 ? d.hour - 12 : (d.hour == 0 ? 12 : d.hour)}:${d.minute.toString().padLeft(2, '0')} ${d.hour >= 12 ? 'م' : 'ص'}';
}
