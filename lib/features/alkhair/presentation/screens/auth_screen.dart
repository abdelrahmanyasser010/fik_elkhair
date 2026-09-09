import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import 'role_choice_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final phone = TextEditingController(text: '01012345678');
  final otp = TextEditingController(text: '1234');
  final name = TextEditingController(text: 'محمد أحمد');
  int step = 0;

  @override
  void dispose() {
    phone.dispose();
    otp.dispose();
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: PageContainer(
        child: ListView(children: [
          const SizedBox(height: 12),
          const AlkhairLogo(size: 64),
          const SizedBox(height: 28),
          Text(step == 0 ? 'أهلًا بيك' : step == 1 ? 'كود التحقق' : 'بيانات بسيطة', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(step == 0 ? 'سجل برقم موبايلك. في النسخة التجريبية كل البيانات جاهزة للتجربة.' : step == 1 ? 'أدخل الكود المرسل لرقمك. استخدم 1234 في الـDemo.' : 'الاسم والمدينة كفاية للبدء، والتوثيق تقدر تكمله من المزيد.', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 24),
          if (step == 0) TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف', prefixIcon: Icon(Icons.phone_rounded))),
          if (step == 1) TextField(controller: otp, keyboardType: TextInputType.number, maxLength: 4, decoration: const InputDecoration(labelText: 'رمز التحقق', prefixIcon: Icon(Icons.lock_outline_rounded), counterText: '')),
          if (step == 2) ...[
            TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم', prefixIcon: Icon(Icons.person_outline_rounded))),
            const SizedBox(height: 12),
            const TextField(decoration: InputDecoration(labelText: 'المدينة', hintText: 'بني سويف', prefixIcon: Icon(Icons.location_city_rounded))),
          ],
          const SizedBox(height: 18),
          FilledButton(onPressed: () {
            if (step < 2) setState(() => step++); else Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const RoleChoiceScreen()), (_) => false);
          }, child: Text(step == 0 ? 'إرسال الكود' : step == 1 ? 'تحقق' : 'دخول التطبيق')),
          const SizedBox(height: 14),
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(16)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.shield_outlined, color: AppColors.primary, size: 19), const SizedBox(width: 9), Expanded(child: Text('دخولك يعني موافقتك على الشروط وسياسة الخصوصية. التطبيق ليس خدمة إسعاف أو نقل طبي للحالات الطارئة.', style: Theme.of(context).textTheme.bodySmall))])),
        ]),
      ),
    );
  }
}
