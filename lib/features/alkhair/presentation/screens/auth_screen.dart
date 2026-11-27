import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/egypt_governorates.dart';
import '../../../../core/storage/local_session_store.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';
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
  String governorate = 'القاهرة';
  UserGender gender = UserGender.unspecified;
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
          Text(step == 0 ? 'سجل برقم موبايلك. في النسخة التجريبية كل البيانات جاهزة للتجربة.' : step == 1 ? 'أدخل الكود المرسل لرقمك. استخدم 1234 في الـDemo.' : 'الاسم والمحافظة كفاية للبدء. «فيك الخير» متاح على مستوى الجمهورية، والتوثيق تقدر تكمله من المزيد.', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 24),
          if (step == 0) TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف', prefixIcon: Icon(Icons.phone_rounded))),
          if (step == 1) TextField(controller: otp, keyboardType: TextInputType.number, maxLength: 4, decoration: const InputDecoration(labelText: 'رمز التحقق', prefixIcon: Icon(Icons.lock_outline_rounded), counterText: '')),
          if (step == 2) ...[
            TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم', prefixIcon: Icon(Icons.person_outline_rounded))),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: governorate,
              decoration: const InputDecoration(labelText: 'المحافظة', prefixIcon: Icon(Icons.location_city_rounded)),
              items: EgyptGovernorates.all.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
              onChanged: (v) => setState(() => governorate = v ?? governorate),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<UserGender>(
              initialValue: gender,
              decoration: const InputDecoration(labelText: 'النوع - اختياري', prefixIcon: Icon(Icons.person_outline_rounded)),
              items: UserGender.values.map((g) => DropdownMenuItem(value: g, child: Text(g.label))).toList(),
              onChanged: (v) => setState(() => gender = v ?? gender),
            ),
            const SizedBox(height: 6),
            Text('نستخدمه فقط لتطبيق تفضيل «سيدات فقط» لو اخترته في الطلبات.', style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: 18),
          FilledButton(onPressed: () async {
            if (step < 2) {
              setState(() => step++);
            } else {
              await context.read<AlkhairCubit>().completeDemoSignIn(name: name.text.trim(), phone: phone.text.trim(), governorate: governorate, gender: gender);
              await LocalSessionStore.setSignedIn(true);
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const RoleChoiceScreen()), (_) => false);
            }
          }, child: Text(step == 0 ? 'إرسال الكود' : step == 1 ? 'تحقق' : 'دخول التطبيق')),
          const SizedBox(height: 14),
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(16)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.shield_outlined, color: AppColors.primary, size: 19), const SizedBox(width: 9), Expanded(child: Text('دخولك يعني موافقتك على شروط الاستخدام. التطبيق ليس خدمة إسعاف أو نقل طبي للحالات الطارئة.', style: Theme.of(context).textTheme.bodySmall))])),
        ]),
      ),
    );
  }
}
