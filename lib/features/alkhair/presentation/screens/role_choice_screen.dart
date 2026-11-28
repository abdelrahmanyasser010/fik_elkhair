import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/volunteer_setup_sheet.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';
import 'main_shell.dart';

class RoleChoiceScreen extends StatelessWidget {
  const RoleChoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageContainer(
        padding: const EdgeInsets.fromLTRB(18, 24, 18, 24),
        child: Column(children: [
          const Spacer(),
          const AlkhairLogo(size: 72),
          const SizedBox(height: 28),
          Text('تحب تستخدم «فيك الخير» إزاي دلوقتي؟', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 7),
          Text('الحساب واحد، وتقدر تبدّل في أي وقت بين طلب المساعدة وتقديمها. الخدمة مصممة لكل محافظات الجمهورية.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 22),
          _RoleCard(
            icon: Icons.front_hand_outlined,
            title: 'محتاج مساعدة',
            subtitle: 'عندي مشوار ضروري وعايز حد طريقه مناسب يساعدني.',
            button: 'اطلب مساعدة',
            onTap: () => _open(context, UserMode.requester),
          ),
          const SizedBox(height: 12),
          _RoleCard(
            icon: Icons.volunteer_activism_outlined,
            title: 'أقدر أساعد',
            subtitle: 'أنا ماشي في طريق وممكن آخد حد معايا لو المشوار مناسب.',
            button: 'سجل كمتطوع',
            onTap: () => _openHelper(context),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.warmSoft, borderRadius: BorderRadius.circular(15)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.info_outline_rounded, size: 19, color: Color(0xFF9B6420)),
              const SizedBox(width: 8),
              Expanded(child: Text('الحالات الطارئة أو التي تحتاج رعاية طبية متخصصة ليست ضمن الخدمة.', style: Theme.of(context).textTheme.bodySmall)),
            ]),
          ),
        ]),
      ),
    );
  }

  void _open(BuildContext context, UserMode mode) {
    context.read<AlkhairCubit>().setMode(mode);
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const MainShell()), (_) => false);
  }

  void _openHelper(BuildContext context) async {
    final ok = await showVolunteerSetupSheet(context);
    if (ok == true && context.mounted) {
      context.read<AlkhairCubit>().setMode(UserMode.helper);
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const MainShell()), (_) => false);
    }
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String button;
  final VoidCallback onTap;
  const _RoleCard({required this.icon, required this.title, required this.subtitle, required this.button, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 50, height: 50, decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(15)), child: Icon(icon, color: AppColors.primary, size: 25)),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 13),
          FilledButton(onPressed: onTap, child: Text(button)),
        ]),
      ),
    );
  }
}
