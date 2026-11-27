import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';
import 'request_status_screen.dart';
import 'helper_trip_screen.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlkhairCubit>().state;
    final requester = state.mode == UserMode.requester;
    final list = requester ? state.myRequests : state.helperTrips;
    return PageContainer(
      child: ListView(children: [
        const SizedBox(height: 8),
        Text(requester ? 'طلباتي' : 'مساعداتي', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(requester ? 'تابع الطلبات الحالية وسجل المشاوير السابقة.' : 'سجل الخير اللي شاركت فيه والمشاوير المكتملة.', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 18),
        if (!requester) _HelperSummary(count: state.profile?.completedGoodTrips ?? 0),
        if (!requester) const SizedBox(height: 16),
        if (list.isEmpty) const EmptyState(icon: Icons.route_outlined, title: 'مفيش مشاوير لسه', subtitle: 'أول مشوار ليك هيظهر هنا.') else ...list.map((r) => Padding(padding: const EdgeInsets.only(bottom: 10), child: _TripCard(request: r, requester: requester))),
      ]),
    );
  }
}

class _TripCard extends StatelessWidget {
  final HelpRequest request;
  final bool requester;
  const _TripCard({required this.request, required this.requester});
  @override
  Widget build(BuildContext context) => Card(child: InkWell(borderRadius: BorderRadius.circular(20), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => requester ? RequestStatusScreen(requestId: request.id) : HelperTripScreen(requestId: request.id))), child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [InfoPill(icon: request.status == HelpRequestStatus.completed ? Icons.check_rounded : Icons.schedule_rounded, text: _status(request.status), color: request.status == HelpRequestStatus.completed ? AppColors.success : AppColors.primary), const Spacer(), Text('${request.scheduledAt.day}/${request.scheduledAt.month}/${request.scheduledAt.year}', style: Theme.of(context).textTheme.bodySmall)]),
    const SizedBox(height: 12),
    Row(children: [const Icon(Icons.my_location_rounded, size: 16, color: AppColors.primary), const SizedBox(width: 8), Expanded(child: Text(request.pickup, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium))]),
    const SizedBox(height: 7),
    Row(children: [const Icon(Icons.location_on_outlined, size: 17, color: AppColors.primary), const SizedBox(width: 8), Expanded(child: Text(request.destination, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium))]),
    const Divider(height: 22),
    Row(children: [Icon(requester ? Icons.favorite_outline_rounded : Icons.volunteer_activism_outlined, size: 17, color: AppColors.warm), const SizedBox(width: 7), Expanded(child: Text(requester ? '${request.reason.label} • ${request.tripType.label}' : 'ساعدت في تيسير المشوار', style: Theme.of(context).textTheme.bodySmall)), if (requester) const Icon(Icons.chevron_left_rounded, size: 19)]),
  ]))));
  String _status(HelpRequestStatus s) => switch (s) {HelpRequestStatus.pending => 'بانتظار المساعدة', HelpRequestStatus.matched => 'تم القبول', HelpRequestStatus.helperOnWay => 'في الطريق', HelpRequestStatus.arrived => 'وصل', HelpRequestStatus.inTrip => 'جاري', HelpRequestStatus.completed => 'مكتمل', HelpRequestStatus.cancelled => 'ملغي'};
}

class _HelperSummary extends StatelessWidget {
  final int count;
  const _HelperSummary({required this.count});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.primaryDark, AppColors.primary]), borderRadius: BorderRadius.circular(22)), child: Row(children: [const Icon(Icons.volunteer_activism_rounded, color: Colors.white, size: 34), const SizedBox(width: 13), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('$count مشوار خير', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)), Text('كل مشوار صغير ممكن يفرق في يوم حد.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70))]))]));
}
