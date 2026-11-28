import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/egypt_governorates.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/custom_dropdown_picker.dart';
import '../../domain/models.dart';
import '../cubit/alkhair_cubit.dart';
import 'place_picker_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController name;
  late final TextEditingController phone;
  late String governorate;
  late UserGender gender;

  @override
  void initState() {
    super.initState();
    final p = context.read<AlkhairCubit>().state.profile;
    name = TextEditingController(text: p?.name);
    phone = TextEditingController(text: p?.phone);
    governorate = p?.governorate ?? 'القاهرة';
    gender = p?.gender ?? UserGender.male;
  }

  @override void dispose() { name.dispose(); phone.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('الملف الشخصي')),
    body: PageContainer(child: ListView(children: [
      const Center(child: CircleAvatar(radius: 45, backgroundColor: AppColors.mint, child: Icon(Icons.person_rounded, size: 44, color: AppColors.primary))),
      const SizedBox(height: 22),
      TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم الكامل')),
      const SizedBox(height: 11),
      TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف')),
      const SizedBox(height: 11),
      AppDropdownPicker<String>(
        label: 'المحافظة',
        value: governorate,
        prefixIcon: Icons.location_city_rounded,
        enableSearch: true,
        items: EgyptGovernorates.all.map((g) => DropdownOption(value: g, label: g)).toList(),
        onChanged: (v) => setState(() => governorate = v),
      ),
      const SizedBox(height: 11),
      AppDropdownPicker<UserGender>(
        label: 'النوع (ذكر / أنثى)',
        value: gender,
        prefixIcon: Icons.person_outline_rounded,
        items: UserGender.values.map((g) => DropdownOption(value: g, label: g.label)).toList(),
        onChanged: (v) => setState(() => gender = v),
      ),
      const SizedBox(height: 6),
      Text('مطلوب لتطبيق تفضيل «سيدات فقط» وضمان خصوصية وأمان المشاوير.', style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 18),
      FilledButton(onPressed: _save, child: const Text('حفظ التعديلات')),
      const SizedBox(height: 24),
      TextButton(style: TextButton.styleFrom(foregroundColor: AppColors.danger), onPressed: _deleteAccount, child: const Text('طلب حذف الحساب')),
    ])),
  );

  Future<void> _save() async {
    await context.read<AlkhairCubit>().updateProfile(name: name.text.trim(), phone: phone.text.trim(), governorate: governorate, gender: gender);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ بياناتك.')));
  }

  void _deleteAccount() => showDialog(context: context, builder: (dialogContext) => AlertDialog(
    title: const Text('طلب حذف الحساب'),
    content: const Text('سيتم تسجيل طلب حذف الحساب والبيانات. في الـBackend النهائي يطبّق الطلب حسب سياسة الاحتفاظ والمتطلبات القانونية.'),
    actions: [
      TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
      FilledButton(onPressed: () async { Navigator.pop(dialogContext); await context.read<AlkhairCubit>().requestAccountDeletion(); if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تسجيل طلب حذف الحساب.'))); }, child: const Text('تأكيد الطلب')),
    ],
  ));
}

class VerificationScreen extends StatelessWidget {
  const VerificationScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('توثيق الحساب')),
    body: PageContainer(child: ListView(children: [
      _info(context, 'توثيق الهوية العام ليس شرطًا لإنشاء طلب في النسخة الحالية. توثيق المساعد يظهر عند محاولة توصيل أشخاص.'),
      const SizedBox(height: 14),
      const EmptyState(icon: Icons.verified_user_outlined, title: 'التوثيق عند الحاجة', subtitle: 'سنطلب أقل قدر ممكن من المستندات حسب نوع المساعدة، وتبقى المستندات للإدارة فقط.'),
    ])),
  );
}

class HelperProfileScreen extends StatefulWidget {
  const HelperProfileScreen({super.key});
  @override State<HelperProfileScreen> createState() => _HelperProfileScreenState();
}

class _HelperProfileScreenState extends State<HelperProfileScreen> {
  late String vehicle;
  late final TextEditingController vehicleLabel;
  final uploaded = <String>{};

  @override
  void initState() {
    super.initState();
    final p = context.read<AlkhairCubit>().state.profile;
    vehicle = p?.vehicleType.isNotEmpty == true ? p!.vehicleType : 'سيارة';
    vehicleLabel = TextEditingController(text: p?.vehicleLabel);
    if (p?.helperVerified == true) uploaded.addAll({'بطاقة الهوية', 'رخصة القيادة', 'رخصة المركبة', 'صورة واضحة للمركبة'});
  }

  @override void dispose() { vehicleLabel.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final peopleTransport = vehicle != 'توصيل طلبات/دواء فقط';
    final requiredDocs = peopleTransport ? ['بطاقة الهوية', 'رخصة القيادة', 'رخصة المركبة', 'صورة واضحة للمركبة'] : ['بطاقة الهوية'];
    return Scaffold(
      appBar: AppBar(title: const Text('التوثيق ووسيلة المساعدة')),
      body: PageContainer(child: ListView(children: [
        _info(context, peopleTransport ? 'لو هتوصل أشخاص، نحتاج هوية + رخصة قيادة + رخصة مركبة. المستندات للإدارة فقط.' : 'لو هتساعد في توصيل طلب/دواء فقط، نقل الأشخاص مش هيظهر لك ولا يحتاج بيانات مركبة.'),
        const SizedBox(height: 16),
        AppDropdownPicker<String>(
          label: 'وسيلة المساعدة',
          value: vehicle,
          prefixIcon: Icons.directions_car_rounded,
          items: const [
            DropdownOption(value: 'سيارة', label: 'سيارة', icon: Icons.directions_car_rounded, subtitle: 'مناسب لنقل الأشخاص والطلبات'),
            DropdownOption(value: 'موتوسيكل', label: 'موتوسيكل', icon: Icons.two_wheeler_rounded, subtitle: 'مناسب للطلبات والأفراد'),
            DropdownOption(value: 'توصيل طلبات/دواء فقط', label: 'توصيل طلبات/دواء فقط', icon: Icons.local_shipping_rounded, subtitle: 'بدون نقل ركاب'),
          ],
          onChanged: (v) => setState(() => vehicle = v),
        ),
        if (peopleTransport) ...[
          const SizedBox(height: 11),
          TextField(controller: vehicleLabel, decoration: const InputDecoration(labelText: 'نوع وموديل المركبة', hintText: 'مثال: هيونداي إلنترا 2017')),
        ],
        const SizedBox(height: 16),
        ...requiredDocs.map((e) => Padding(padding: const EdgeInsets.only(bottom: 9), child: Card(child: ListTile(
          onTap: () => setState(() => uploaded.contains(e) ? uploaded.remove(e) : uploaded.add(e)),
          leading: Icon(uploaded.contains(e) ? Icons.check_circle_rounded : Icons.upload_file_rounded, color: uploaded.contains(e) ? AppColors.success : AppColors.primary),
          title: Text(e), subtitle: Text(uploaded.contains(e) ? 'مرفوع في الـDemo' : 'اضغط لإضافة المستند'),
        )))),
        const SizedBox(height: 8),
        FilledButton(onPressed: uploaded.length >= requiredDocs.length ? _submit : null, child: const Text('حفظ وإرسال للمراجعة')),
        const SizedBox(height: 10),
        _info(context, 'في الـDemo يتم اعتماد التوثيق فورًا لاختبار الـflow. في الإنتاج يتحول إلى Pending حتى مراجعة الإدارة.'),
      ])),
    );
  }

  Future<void> _submit() async {
    await context.read<AlkhairCubit>().submitHelperVerification(vehicleType: vehicle, vehicleLabel: vehicle == 'توصيل طلبات/دواء فقط' ? 'طلبات/دواء فقط' : vehicleLabel.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم اعتماد بيانات المساعدة في الـDemo.')));
    Navigator.pop(context);
  }
}

class SavedPlacesScreen extends StatelessWidget {
  const SavedPlacesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final places = context.watch<AlkhairCubit>().state.savedPlaces;
    return Scaffold(
      appBar: AppBar(title: const Text('الأماكن المحفوظة')),
      body: PageContainer(child: ListView(children: [
        if (places.isEmpty) const EmptyState(icon: Icons.place_outlined, title: 'مفيش أماكن محفوظة', subtitle: 'احفظ المنزل أو العمل لتسريع تحديد المشوار.')
        else ...places.map((p) => Padding(padding: const EdgeInsets.only(bottom: 9), child: Card(child: ListTile(
          leading: Icon(p.iconKey == 'home' ? Icons.home_outlined : p.iconKey == 'work' ? Icons.work_outline_rounded : Icons.place_outlined, color: AppColors.primary),
          title: Text(p.title), subtitle: Text(p.place.address),
          trailing: IconButton(onPressed: () => context.read<AlkhairCubit>().deleteSavedPlace(p.id), icon: const Icon(Icons.delete_outline_rounded)),
        )))),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: () => _add(context), icon: const Icon(Icons.add_rounded), label: const Text('إضافة مكان')),
      ])),
    );
  }

  Future<void> _add(BuildContext context) async {
    final selected = await Navigator.push<PlaceRef>(context, MaterialPageRoute(builder: (_) => const PlacePickerScreen(title: 'حدد المكان')));
    if (selected == null || !context.mounted) return;
    final title = await showDialog<String>(context: context, builder: (dialogContext) {
      final c = TextEditingController();
      return AlertDialog(title: const Text('اسم المكان'), content: TextField(controller: c, autofocus: true, decoration: const InputDecoration(hintText: 'مثال: المنزل أو العمل')), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')), FilledButton(onPressed: () => Navigator.pop(dialogContext, c.text.trim()), child: const Text('حفظ'))]);
    });
    if (title == null || title.isEmpty || !context.mounted) return;
    await context.read<AlkhairCubit>().savePlace(SavedPlace(id: 'SP-${DateTime.now().millisecondsSinceEpoch}', title: title, place: selected));
  }
}

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});
  @override Widget build(BuildContext context) {
    final s = context.watch<AlkhairCubit>().state; final c = context.read<AlkhairCubit>();
    return Scaffold(appBar: AppBar(title: const Text('إعدادات الإشعارات')), body: PageContainer(child: ListView(children: [
      SwitchListTile.adaptive(value: s.pushEnabled, onChanged: c.setPush, title: const Text('السماح بالإشعارات'), subtitle: const Text('Push Notifications على الجهاز')),
      const Divider(),
      SwitchListTile.adaptive(value: s.tripAlerts, onChanged: s.pushEnabled ? c.setTripAlerts : null, title: const Text('تحديثات المشوار'), subtitle: const Text('قبول الطلب، الوصول، بدء وانتهاء المشوار')),
      SwitchListTile.adaptive(value: s.communityAlerts, onChanged: s.pushEnabled ? c.setCommunityAlerts : null, title: const Text('فرص الخير في سكتك'), subtitle: const Text('تنبيهات للمسارات الحالية والجداول الثابتة المفعلة')),
      const SizedBox(height: 12), _info(context, 'Firebase/Push الحقيقي يتربط لاحقًا؛ سجل الإشعارات داخل التطبيق شغال من الـRepository.'),
    ])));
  }
}

class AccessibilityScreen extends StatelessWidget {
  const AccessibilityScreen({super.key});
  @override Widget build(BuildContext context) {
    final s = context.watch<AlkhairCubit>().state; final c = context.read<AlkhairCubit>();
    return Scaffold(appBar: AppBar(title: const Text('سهولة الاستخدام')), body: PageContainer(child: ListView(children: [
      SwitchListTile.adaptive(value: s.largeText, onChanged: c.setLargeText, title: const Text('نص وأزرار أكبر'), subtitle: const Text('وضع مناسب لمن يفضل عناصر أوضح')),
      const Divider(),
      const ListTile(leading: Icon(Icons.contrast_rounded, color: AppColors.primary), title: Text('تباين واضح'), trailing: Icon(Icons.check_circle_rounded, color: AppColors.success)),
      const ListTile(leading: Icon(Icons.touch_app_outlined, color: AppColors.primary), title: Text('مساحات لمس كبيرة'), trailing: Icon(Icons.check_circle_rounded, color: AppColors.success)),
    ])));
  }
}

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('المساعدة والدعم')), body: PageContainer(child: ListView(children: [
    _info(context, 'لو المشكلة مرتبطة بمشوار نشط، استخدم «إبلاغ عن مشكلة» من شاشة الرحلة عشان البلاغ يرتبط بالمشوار.'),
    const SizedBox(height: 16),
    ...const [('إزاي أطلب مساعدة؟', 'حدد المشوار والموعد وسبب الاحتياج المختصر ثم انشر الطلب.'), ('إزاي أساعد حد؟', 'حوّل إلى «قدّم مساعدة»، حدّد مسارك وشوف المطابقات المناسبة.'), ('هل الخدمة إسعاف؟', 'لا. الحالات الطبية الطارئة تستخدم خدمات الطوارئ الرسمية.'), ('هل لازم أدفع؟', 'المنتج الحالي قائم على المساعدة التطوعية.')].map((e) => ExpansionTile(title: Text(e.$1), children: [Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 14), child: Align(alignment: Alignment.centerRight, child: Text(e.$2, style: Theme.of(context).textTheme.bodySmall)))])),
    const SizedBox(height: 14),
    FilledButton.icon(onPressed: () => _supportTicket(context), icon: const Icon(Icons.support_agent_rounded), label: const Text('راسل الدعم')),
  ])));
}

Future<void> _supportTicket(BuildContext context) async {
  final subject = TextEditingController(); final message = TextEditingController();
  final send = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(
    title: const Text('رسالة للدعم'),
    content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: subject, decoration: const InputDecoration(labelText: 'الموضوع')), const SizedBox(height: 10), TextField(controller: message, maxLines: 3, decoration: const InputDecoration(labelText: 'الرسالة'))]),
    actions: [TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('إلغاء')), FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('إرسال'))],
  ));
  if (send == true && context.mounted) {
    await context.read<AlkhairCubit>().submitSupportTicket(subject: subject.text.trim().isEmpty ? 'دعم عام' : subject.text.trim(), message: message.text.trim());
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرسال رسالة الدعم.')));
  }
  subject.dispose(); message.dispose();
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('عن فيك الخير')), body: PageContainer(child: ListView(children: [
    const Center(child: AlkhairLogo(size: 82)), const SizedBox(height: 24),
    Text('فكرة بسيطة: لو حد محتاج مشوار ضروري، وحد تاني ماشي في اتجاه مناسب، نخلي الخير أسهل بينهم.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
    const SizedBox(height: 20),
    _value(context, Icons.favorite_outline_rounded, 'كرامة المستخدم', 'لا نطلب من الشخص يثبت فقره أو مرضه أمام الناس.'),
    _value(context, Icons.route_outlined, 'المساعدة في السكة', 'المطابقة تعتمد على الطريق والوقت والملاءمة، وليس مجرد القرب.'),
    _value(context, Icons.medical_services_outlined, 'ليس نقلًا طبيًا', 'التطبيق لا يحل محل الإسعاف أو خدمات الرعاية الطبية المتخصصة.'),
  ])));
}

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});
  @override Widget build(BuildContext context) => const _LegalPage(title: 'الشروط والأحكام', intro: 'نص Demo تمهيدي يحتاج مراجعة قانونية قبل الإطلاق.', sections: [('طبيعة الخدمة', 'فيك الخير منصة لتسهيل المساعدة التطوعية في المشاوير، وليست خدمة إسعاف أو نقل طبي متخصص.'), ('سلوك المستخدمين', 'يجب تقديم بيانات صحيحة واحترام الطرف الآخر وعدم استخدام المنصة لأي غرض غير مشروع.'), ('السلامة', 'يحق للطرفين إلغاء المشاركة عند وجود مخاوف سلامة واستخدام قنوات البلاغ داخل التطبيق.'), ('المسؤولية', 'تحتاج حدود المسؤولية والتغطية التأمينية وشروط المتطوعين لمراجعة قانونية قبل الإنتاج.')]);
}

class _LegalPage extends StatelessWidget {
  final String title; final String intro; final List<(String, String)> sections;
  const _LegalPage({required this.title, required this.intro, required this.sections});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(title)), body: PageContainer(child: ListView(children: [
    _info(context, intro), const SizedBox(height: 16),
    ...sections.map((s) => Padding(padding: const EdgeInsets.only(bottom: 15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(s.$1, style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 4), Text(s.$2, style: Theme.of(context).textTheme.bodySmall)]))),
  ])));
}

Widget _info(BuildContext context, String text) => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(16)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 20), const SizedBox(width: 9), Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall))]));
Widget _value(BuildContext context, IconData icon, String title, String body) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Card(child: Padding(padding: const EdgeInsets.all(14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(width: 42, height: 42, decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: AppColors.primary)), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 3), Text(body, style: Theme.of(context).textTheme.bodySmall)]))]))));
