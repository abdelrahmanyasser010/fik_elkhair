import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/storage/local_session_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../alkhair/presentation/cubit/alkhair_cubit.dart';
import '../../alkhair/presentation/screens/auth_screen.dart';
import '../../alkhair/presentation/screens/main_shell.dart';
import '../../alkhair/presentation/screens/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1200), _route);
  }

  Future<void> _route() async {
    final onboarding = await LocalSessionStore.onboardingComplete();
    final signedIn = await LocalSessionStore.signedIn();
    final mode = await LocalSessionStore.lastMode();
    if (!mounted) return;
    if (!onboarding) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const OnboardingScreen()));
    } else if (!signedIn) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
    } else {
      context.read<AlkhairCubit>().setMode(mode);
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainShell()));
    }
  }

  @override void dispose() { _timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(body: Container(
    width: double.infinity,
    decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF7FBF9), Color(0xFFE8F6F1)])),
    child: SafeArea(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Spacer(), const AlkhairLogo(size: 88), const SizedBox(height: 34),
      Container(padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18), decoration: BoxDecoration(color: Colors.white.withValues(alpha: .78), borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.border)), child: Column(children: [Text('﴿ وَمَن تَطَوَّعَ خَيْرًا فَإِنَّ اللَّهَ شَاكِرٌ عَلِيمٌ ﴾', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.primaryDark, height: 1.8)), const SizedBox(height: 6), Text('سورة البقرة - 158', style: Theme.of(context).textTheme.bodySmall)])),
      const Spacer(), const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.2, color: AppColors.primary)), const SizedBox(height: 28),
    ]))),
  ));
}
