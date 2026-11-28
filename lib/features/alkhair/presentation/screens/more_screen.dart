import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/volunteer_setup_sheet.dart';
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
        _RoleSwitchCard(
          state: state,
          onSwitchToRequester: () {
            cubit.setMode(UserMode.requester);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('تم التحويل لوضع طالب المساعدة 🤲')),
            );
          },
          onSwitchToHelper: () async {
            final ok = await showVolunteerSetupSheet(context);
            if (ok == true && context.mounted) {
              cubit.setMode(UserMode.helper);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('أهلاً بك في وضع المتطوع 🚗❤️')),
              );
            }
          },
        ),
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

class _RoleSwitchCard extends StatelessWidget {
  final AlkhairState state;
  final VoidCallback onSwitchToRequester;
  final VoidCallback onSwitchToHelper;

  const _RoleSwitchCard({
    required this.state,
    required this.onSwitchToRequester,
    required this.onSwitchToHelper,
  });

  @override
  Widget build(BuildContext context) {
    final isHelper = state.mode == UserMode.helper;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isHelper ? AppColors.mint.withValues(alpha: 0.6) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isHelper ? AppColors.primary.withValues(alpha: 0.3) : AppColors.border,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isHelper ? AppColors.primary : AppColors.warm,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isHelper ? Icons.volunteer_activism_rounded : Icons.person_pin_circle_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isHelper ? 'وضعك الحالي: متطوع (تقديم مساعدة)' : 'وضعك الحالي: طالب مساعدة',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
                    ),
                    Text(
                      isHelper
                          ? 'تظهر لك مسارات المتطوعين وفرص الخير القريبة'
                          : 'تظهر لك شاشات طلب المساعدة وتتبعها',
                      style: const TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  isHelper
                      ? 'محتاج مساعدة في مشوار لنفسك أو لحد من أهلك؟'
                      : 'معاك عربية وعايز تساعد حد في سكتك؟',
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: isHelper ? onSwitchToRequester : onSwitchToHelper,
                icon: Icon(
                  isHelper ? Icons.front_hand_outlined : Icons.volunteer_activism_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
                label: Text(
                  isHelper ? 'التبديل للمستفيد' : 'التطوع بعربيتي',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: AppColors.primary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
