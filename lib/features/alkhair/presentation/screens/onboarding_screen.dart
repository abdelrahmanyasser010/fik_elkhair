import 'package:flutter/material.dart';

import '../../../../core/storage/local_session_store.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'auth_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final controller = PageController();
  int index = 0;

  final pages = const [
    _OnboardingData(icon: Icons.volunteer_activism_rounded, title: 'مشوار بسيط.. ممكن يبقى خير كبير', body: 'اطلب توصيلة لمشوار ضروري، أو ساعد حد طريقه قريب من طريقك.'),
    _OnboardingData(icon: Icons.route_rounded, title: 'لو في سكتك، خد حد معاك', body: 'بنقرب لك الطلبات من مسارك عشان المساعدة تكون سهلة ومناسبة للطرفين.'),
    _OnboardingData(icon: Icons.map_outlined, title: 'من أي محافظة في مصر', body: 'حدد مشوارك، والمسار هو اللي يحدد مين مناسب يساعدك — مش اسم المحافظة.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageContainer(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
        child: Column(children: [
          Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: _finish, child: const Text('تخطي'))),
          Expanded(
            child: PageView.builder(
              controller: controller,
              itemCount: pages.length,
              onPageChanged: (v) => setState(() => index = v),
              itemBuilder: (_, i) {
                final page = pages[i];
                return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(width: 132, height: 132, decoration: const BoxDecoration(color: AppColors.mint, shape: BoxShape.circle), child: Icon(page.icon, size: 62, color: AppColors.primary)),
                  const SizedBox(height: 34),
                  Text(page.title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  Text(page.body, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.muted)),
                ]);
              },
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(pages.length, (i) => AnimatedContainer(duration: const Duration(milliseconds: 200), margin: const EdgeInsets.symmetric(horizontal: 3), width: i == index ? 24 : 7, height: 7, decoration: BoxDecoration(color: i == index ? AppColors.primary : AppColors.border, borderRadius: BorderRadius.circular(99))))),
          const SizedBox(height: 22),
          FilledButton(onPressed: index == pages.length - 1 ? _finish : () => controller.nextPage(duration: const Duration(milliseconds: 260), curve: Curves.easeOut), child: Text(index == pages.length - 1 ? 'ابدأ الخير' : 'التالي')),
        ]),
      ),
    );
  }

  Future<void> _finish() async {
    await LocalSessionStore.markOnboardingComplete();
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
  }
}

class _OnboardingData {
  final IconData icon;
  final String title;
  final String body;
  const _OnboardingData({required this.icon, required this.title, required this.body});
}
