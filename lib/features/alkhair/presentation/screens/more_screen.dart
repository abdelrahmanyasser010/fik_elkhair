import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';
import 'helper_schedules_screen.dart';
import 'notifications_screen.dart';
import 'settings_screens.dart';
import 'auth_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AlkhairCubit>().state;
    final cubit = context.read<AlkhairCubit>();
    final p = state.profile;
    final helperMode = state.mode == UserMode.helper;

    return PageContainer(
      child: ListView(children: [
        const SizedBox(height: 8),
        Text('المزيد', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _push(context, const ProfileScreen()),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Row(children: [
                const CircleAvatar(radius: 28, backgroundColor: AppColors.mint, child: Icon(Icons.person_rounded, color: AppColors.primary, size: 28)),
                const SizedBox(width: 11),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [Flexible(child: Text(p?.name ?? 'المستخدم', style: Theme.of(context).textTheme.titleMedium)), if (p?.verified == true) const Padding(padding: EdgeInsets.only(right: 5), child: Icon(Icons.verified_rounded, color: AppColors.primary, size: 17))]),
                  Text(p?.phone ?? '', style: Theme.of(context).textTheme.bodySmall),
                ])),
                const Icon(Icons.chevron_left_rounded),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 14),
        _ModeCard(state: state, onMode: cubit.setMode),
        const SizedBox(height: 18),
        if (helperMode) ...[
          const SectionHeader(title: 'مساعدتي'),
          _tile(context, Icons.calendar_month_outlined, 'جدولي للمساعدة', state.helperSchedules.isEmpty ? 'احفظ الطرق اللي بتكررها' : '${state.helperSchedules.where((e) => e.enabled).length} جدول مفعّل', () => _push(context, const HelperSchedulesScreen())),
          _tile(context, Icons.verified_user_outlined, 'التوثيق والمركبة', p?.helperVerified == true ? 'موثّق • ${p?.vehicleType ?? ''}' : 'أكمل التوثيق قبل توصيل أشخاص', () => _push(context, const HelperProfileScreen())),
          _tile(context, Icons.place_outlined, 'أماكني المعتادة', 'المنزل، العمل، وأماكن بتكررها', () => _push(context, const SavedPlacesScreen())),
          const SizedBox(height: 18),
        ] else ...[
          const SectionHeader(title: 'حسابي'),
          _tile(context, Icons.place_outlined, 'الأماكن المحفوظة', 'سهّل إدخال مشاويرك المتكررة', () => _push(context, const SavedPlacesScreen())),
          const SizedBox(height: 18),
        ],
        const SectionHeader(title: 'الإعدادات'),
        _tile(context, Icons.notifications_active_outlined, 'مركز الإشعارات', state.unreadCount > 0 ? '${state.unreadCount} إشعار غير مقروء' : 'كل الإشعارات السابقة', () => _push(context, const NotificationsScreen())),
        _tile(context, Icons.notifications_outlined, 'إعدادات التنبيهات', state.pushEnabled ? 'مفعّلة' : 'متوقفة', () => _push(context, const NotificationSettingsScreen())),
        _tile(context, Icons.accessibility_new_rounded, 'سهولة الاستخدام', state.largeText ? 'خط أكبر مفعّل' : 'الحجم الافتراضي', () => _push(context, const AccessibilityScreen())),
        const SizedBox(height: 18),
        const SectionHeader(title: 'الدعم والمعلومات'),
        _tile(context, Icons.support_agent_rounded, 'المساعدة والدعم', 'أسئلة شائعة وتواصل معنا', () => _push(context, const HelpSupportScreen())),
        _tile(context, Icons.info_outline_rounded, 'عن فيك الخير', 'الفكرة وطريقة عمل المنصة', () => _push(context, const AboutScreen())),
        _tile(context, Icons.description_outlined, 'الشروط والأحكام', 'قواعد استخدام الخدمة', () => _push(context, const TermsScreen())),
        const SizedBox(height: 14),
        OutlinedButton.icon(onPressed: () => _logout(context), icon: const Icon(Icons.logout_rounded), label: const Text('تسجيل الخروج')),
        const SizedBox(height: 8),
        Text('نسخة تجريبية • Domain Ready • v5.0.0', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: AppColors.primary, size: 20)),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: const Icon(Icons.chevron_left_rounded),
    ),
  );

  void _push(BuildContext context, Widget screen) => Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  void _logout(BuildContext context) => showDialog(context: context, builder: (dialogContext) => AlertDialog(title: const Text('تسجيل الخروج؟'), content: const Text('هيتم إنهاء الجلسة على الجهاز فقط، وبيانات الحساب تفضل محفوظة في الـBackend عند الربط.'), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')), FilledButton(onPressed: () async { Navigator.pop(dialogContext); await context.read<AlkhairCubit>().logout(); if (!context.mounted) return; Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const AuthScreen()), (_) => false); }, child: const Text('خروج'))]));
}

class _ModeCard extends StatelessWidget {
  final AlkhairState state;
  final ValueChanged<UserMode> onMode;
  const _ModeCard({required this.state, required this.onMode});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(20)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('استخدم حسابك بالطريقة اللي تناسبك', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        SegmentedButton<UserMode>(
          segments: const [
            ButtonSegment(value: UserMode.requester, icon: Icon(Icons.front_hand_outlined), label: Text('اطلب مساعدة')),
            ButtonSegment(value: UserMode.helper, icon: Icon(Icons.volunteer_activism_outlined), label: Text('قدّم مساعدة')),
          ],
          selected: {state.mode},
          onSelectionChanged: (v) => onMode(v.first),
        ),
        const SizedBox(height: 8),
        Text('الحساب واحد: تقدر تطلب مساعدة أو تقدّم مساعدة في أي وقت، من غير حسابين منفصلين.', style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }
}
