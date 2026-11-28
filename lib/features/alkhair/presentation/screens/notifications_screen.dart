import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _onlyUnread = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlkhairCubit>().state;
    final cubit = context.read<AlkhairCubit>();

    final allList = state.notifications;
    final displayed = _onlyUnread ? allList.where((n) => !n.read).toList() : allList;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإشعارات'),
        actions: [
          if (state.unreadCount > 0)
            TextButton.icon(
              onPressed: cubit.markAllRead,
              icon: const Icon(Icons.done_all_rounded, size: 18),
              label: const Text('تحديد الكل كمقروء', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ),
        ],
      ),
      body: PageContainer(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            // شريط الفلترة
            Row(
              children: [
                ChoiceChip(
                  label: Text('الكل (${allList.length})'),
                  selected: !_onlyUnread,
                  onSelected: (_) => setState(() => _onlyUnread = false),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('غير مقروءة'),
                      if (state.unreadCount > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _onlyUnread ? Colors.white : AppColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${state.unreadCount}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _onlyUnread ? AppColors.primary : Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  selected: _onlyUnread,
                  onSelected: (_) => setState(() => _onlyUnread = true),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // قائمة الإشعارات
            Expanded(
              child: displayed.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: const BoxDecoration(
                              color: AppColors.mint,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.notifications_none_rounded, size: 48, color: AppColors.primary),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _onlyUnread ? 'مفيش إشعارات غير مقروءة' : 'مفيش إشعارات حالياً',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'أي تحديث عن مشاويرك ومساعداتك هيظهر هنا فوراً.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: displayed.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        return _NotificationCard(
                          notification: displayed[index],
                          onTap: () => cubit.markRead(displayed[index].id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const _NotificationCard({
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final typeInfo = _getTypeInfo(notification.type);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: notification.read ? Colors.white : AppColors.mint.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: notification.read ? AppColors.border : AppColors.primary.withValues(alpha: 0.3),
            width: notification.read ? 1.0 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // أيقونة نوع الإشعار
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: typeInfo.bgColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(typeInfo.icon, color: typeInfo.iconColor, size: 22),
            ),
            const SizedBox(width: 12),

            // محتوى الإشعار
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: notification.read ? FontWeight.w600 : FontWeight.bold,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      if (!notification.read)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    notification.body,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: notification.read ? AppColors.muted : AppColors.ink,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded, size: 13, color: AppColors.muted),
                      const SizedBox(width: 4),
                      Text(
                        _relativeTime(notification.createdAt),
                        style: const TextStyle(fontSize: 11.5, color: AppColors.muted, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  _TypeInfo _getTypeInfo(String type) => switch (type) {
        'matched' => const _TypeInfo(
            icon: Icons.handshake_rounded,
            iconColor: AppColors.primary,
            bgColor: AppColors.mint,
          ),
        'reminder' => const _TypeInfo(
            icon: Icons.alarm_rounded,
            iconColor: Color(0xFFD97706),
            bgColor: Color(0xFFFEF3C7),
          ),
        'route_match' => const _TypeInfo(
            icon: Icons.explore_rounded,
            iconColor: Color(0xFF0284C7),
            bgColor: Color(0xFFE0F2FE),
          ),
        'good' => const _TypeInfo(
            icon: Icons.favorite_rounded,
            iconColor: Color(0xFFE11D48),
            bgColor: Color(0xFFFFE4E6),
          ),
        _ => const _TypeInfo(
            icon: Icons.notifications_rounded,
            iconColor: AppColors.primary,
            bgColor: AppColors.mint,
          ),
      };

  String _relativeTime(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    if (diff.inDays == 1) return 'أمس';
    return 'منذ ${diff.inDays} يوم';
  }
}

class _TypeInfo {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;

  const _TypeInfo({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
  });
}
