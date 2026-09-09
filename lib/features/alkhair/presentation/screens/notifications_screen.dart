import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlkhairCubit>().state;
    return PageContainer(
      child: ListView(children: [
        const SizedBox(height: 8),
        Row(children: [Expanded(child: Text('الإشعارات', style: Theme.of(context).textTheme.headlineSmall)), if (state.unreadCount > 0) TextButton(onPressed: context.read<AlkhairCubit>().markAllRead, child: const Text('تحديد الكل كمقروء'))]),
        const SizedBox(height: 4),
        Text('تحديثات الطلب، التذكيرات، والمساعدات القريبة منك.', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 16),
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(16)), child: Row(children: [const Icon(Icons.notifications_active_outlined, color: AppColors.primary), const SizedBox(width: 10), Expanded(child: Text('Push Notifications جاهزة معماريًا. عند ربط Firebase/OneSignal هنرسل الـdevice token للـAPI.', style: Theme.of(context).textTheme.bodySmall))])),
        const SizedBox(height: 16),
        if (state.notifications.isEmpty) const EmptyState(icon: Icons.notifications_none_rounded, title: 'مفيش إشعارات', subtitle: 'أي تحديث مهم هيظهر هنا.') else ...state.notifications.map((n) => Padding(padding: const EdgeInsets.only(bottom: 10), child: _NotificationCard(notification: n))),
      ]),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final AppNotification notification;
  const _NotificationCard({required this.notification});

  @override
  Widget build(BuildContext context) {
    final icon = switch (notification.type) {'matched' => Icons.handshake_outlined, 'reminder' => Icons.alarm_rounded, 'good' => Icons.favorite_rounded, _ => Icons.notifications_outlined};
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => context.read<AlkhairCubit>().markRead(notification.id),
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: notification.read ? Colors.white : AppColors.mint, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: AppColors.primary, size: 20)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Expanded(child: Text(notification.title, style: Theme.of(context).textTheme.titleMedium)), if (!notification.read) Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle))]), const SizedBox(height: 3), Text(notification.body, style: Theme.of(context).textTheme.bodySmall), const SizedBox(height: 7), Text(_relative(notification.createdAt), style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 9.5))])),
        ]),
      ),
    );
  }

  String _relative(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    return 'منذ ${diff.inDays} يوم';
  }
}
