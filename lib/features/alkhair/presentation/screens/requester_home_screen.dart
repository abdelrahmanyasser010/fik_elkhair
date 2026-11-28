import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';
import 'create_request_screen.dart';
import 'notifications_screen.dart';
import 'request_status_screen.dart';

class RequesterHomeScreen extends StatelessWidget {
  const RequesterHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlkhairCubit>().state;
    final profile = state.profile;
    final active = state.myRequests.where((e) => e.status != HelpRequestStatus.completed && e.status != HelpRequestStatus.cancelled).toList();

    return PageContainer(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 96),
      child: RefreshIndicator(
        onRefresh: context.read<AlkhairCubit>().refresh,
        child: ListView(children: [
          Row(children: [
            Container(width: 44, height: 44, decoration: const BoxDecoration(color: AppColors.mint, shape: BoxShape.circle), child: const Icon(Icons.person_rounded, color: AppColors.primary)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('أهلًا ${profile?.name.split(' ').first ?? ''} 👋', style: Theme.of(context).textTheme.titleMedium), Text('محتاج حد يسهّل عليك مشوار؟', style: Theme.of(context).textTheme.bodySmall)])),
            IconButton.filledTonal(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())), icon: Badge(isLabelVisible: state.unreadCount > 0, child: const Icon(Icons.notifications_none_rounded))),
          ]),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.primaryDark, AppColors.primary]), borderRadius: BorderRadius.circular(24)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [Container(width: 48, height: 48, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.volunteer_activism_rounded, color: Colors.white)), const Spacer(), const Wrap(spacing: 6, children: [InfoPill(icon: Icons.favorite_rounded, text: 'فيك الخير', color: AppColors.warm), InfoPill(icon: Icons.public_rounded, text: 'كل الجمهورية', color: AppColors.warm)])]),
              const SizedBox(height: 20),
              Text('قول مشوارك بس، من غير حكايات طويلة', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
              const SizedBox(height: 6),
              Text('منين، لفين، وإمتى. هنحاول نوصلك بحد طريقه مناسب.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: .82))),
              const SizedBox(height: 16),
              FilledButton.icon(style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.primaryDark), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateRequestScreen())), icon: const Icon(Icons.add_location_alt_rounded), label: const Text('اطلب مساعدة في مشوار')),
            ]),
          ),
          const SizedBox(height: 20),
          if (active.isNotEmpty) ...[
            const SectionHeader(title: 'المشوار القادم'),
            _ActiveRequestCard(request: active.first),
            const SizedBox(height: 20),
          ],
          const SectionHeader(title: 'ابدأ بالطريقة المناسبة ليك'),
          Row(children: [
            Expanded(child: _QuickCard(icon: Icons.bolt_rounded, title: 'مشوار قريب', subtitle: 'هتتحرك قريب ومحتاج مساعدة', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateRequestScreen(startSoon: true))))),
            const SizedBox(width: 10),
            Expanded(child: _QuickCard(icon: Icons.compare_arrows_rounded, title: 'ذهاب وعودة', subtitle: 'حدد ميعاد الذهاب والرجوع', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateRequestScreen(startRoundTrip: true))))),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: _QuickCard(icon: Icons.repeat_rounded, title: 'مشوار متكرر', subtitle: 'علاج، دراسة أو التزام دوري', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateRequestScreen(startRecurring: true))))),
            const SizedBox(width: 10),
            Expanded(child: _QuickCard(icon: Icons.person_add_alt_1_outlined, title: 'لشخص تاني', subtitle: 'اطلب لوالدك أو حد قريب منك', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateRequestScreen(forAnother: true))))),
          ]),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              onTap: () => context.read<AlkhairCubit>().setMode(UserMode.helper),
              leading: const Icon(Icons.volunteer_activism_outlined, color: AppColors.primary),
              title: const Text('عندك وقت تساعد حد؟'),
              subtitle: const Text('بدّل لوضع تقديم المساعدة من نفس الحساب'),
              trailing: const Icon(Icons.chevron_left_rounded),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(18)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.info_outline_rounded, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('مش مطلوب تقرير أو إثبات', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 3),
                Text('اختار سبب عام للمشوار فقط. لو فيه توثيق خاص لحالة متكررة مستقبلًا، يبقى اختياري وللإدارة فقط.', style: Theme.of(context).textTheme.bodySmall),
              ])),
            ]),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: AppColors.warmSoft, borderRadius: BorderRadius.circular(18)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.medical_services_outlined, color: Color(0xFF9B6420)),
              const SizedBox(width: 10),
              Expanded(child: Text('«فيك الخير» للمشاوير التطوعية وليس إسعافًا أو نقلًا طبيًا متخصصًا.', style: Theme.of(context).textTheme.bodySmall)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _ActiveRequestCard extends StatelessWidget {
  final HelpRequest request;
  const _ActiveRequestCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RequestStatusScreen(requestId: request.id))),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(children: [
            Row(children: [InfoPill(icon: Icons.schedule_rounded, text: _statusLabel(request.status)), const Spacer(), Text(_timeLabel(request.scheduledAt), style: Theme.of(context).textTheme.bodySmall)]),
            const SizedBox(height: 13),
            _place(context, Icons.my_location_rounded, request.pickup),
            Padding(padding: const EdgeInsets.only(right: 10), child: Align(alignment: Alignment.centerRight, child: Container(width: 2, height: 14, color: AppColors.border))),
            _place(context, Icons.location_on_rounded, request.destination),
            if (request.helperName != null) ...[
              const Divider(height: 24),
              Row(children: [const CircleAvatar(radius: 17, backgroundColor: AppColors.mint, child: Icon(Icons.person_rounded, size: 18, color: AppColors.primary)), const SizedBox(width: 8), Expanded(child: Text('${request.helperName} هيكون معاك في المشوار', style: Theme.of(context).textTheme.bodySmall)), const Icon(Icons.chevron_left_rounded)]),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _place(BuildContext context, IconData icon, String label) => Row(children: [Icon(icon, size: 17, color: AppColors.primary), const SizedBox(width: 8), Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium))]);
  String _timeLabel(DateTime date) => '${date.day}/${date.month} • ${date.hour > 12 ? date.hour - 12 : date.hour}:${date.minute.toString().padLeft(2, '0')} ${date.hour >= 12 ? 'م' : 'ص'}';
  String _statusLabel(HelpRequestStatus s) => switch (s) {HelpRequestStatus.pending => 'بانتظار شخص يساعد', HelpRequestStatus.matched => 'تم قبول الطلب', HelpRequestStatus.helperOnWay => 'في الطريق إليك', HelpRequestStatus.arrived => 'وصل', HelpRequestStatus.inTrip => 'المشوار جاري', HelpRequestStatus.completed => 'مكتمل', HelpRequestStatus.cancelled => 'ملغي'};
}

class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _QuickCard({required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override
  Widget build(BuildContext context) => Card(child: InkWell(borderRadius: BorderRadius.circular(20), onTap: onTap, child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: AppColors.primary, size: 20)), const SizedBox(height: 10), Text(title, style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 2), Text(subtitle, maxLines: 2, style: Theme.of(context).textTheme.bodySmall)]))));
}
