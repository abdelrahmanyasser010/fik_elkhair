import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../cubit/alkhair_cubit.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController name;
  late final TextEditingController phone;
  late final TextEditingController city;

  @override
  void initState() {
    super.initState();
    final p = context.read<AlkhairCubit>().state.profile;
    name = TextEditingController(text: p?.name);
    phone = TextEditingController(text: p?.phone);
    city = TextEditingController(text: p?.city);
  }

  @override
  void dispose() { name.dispose(); phone.dispose(); city.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('الملف الشخصي')),
    body: PageContainer(child: ListView(children: [
      const Center(child: Stack(children: [CircleAvatar(radius: 45, backgroundColor: AppColors.mint, child: Icon(Icons.person_rounded, size: 44, color: AppColors.primary)), Positioned(left: 0, bottom: 0, child: CircleAvatar(radius: 15, backgroundColor: AppColors.primary, child: Icon(Icons.camera_alt_outlined, size: 15, color: Colors.white)))])),
      const SizedBox(height: 22),
      TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم الكامل')),
      const SizedBox(height: 11),
      TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف')),
      const SizedBox(height: 11),
      TextField(controller: city, decoration: const InputDecoration(labelText: 'المدينة')),
      const SizedBox(height: 18),
      FilledButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم الحفظ محليًا في الـDemo. API endpoint جاهز للربط.'))), child: const Text('حفظ التعديلات')),
      const SizedBox(height: 24),
      TextButton(style: TextButton.styleFrom(foregroundColor: AppColors.danger), onPressed: () => _deleteAccount(context), child: const Text('طلب حذف الحساب')),
    ])),
  );

  void _deleteAccount(BuildContext context) => showDialog(context: context, builder: (_) => AlertDialog(title: const Text('حذف الحساب'), content: const Text('في النسخة النهائية سيتم إرسال طلب حذف للحساب والبيانات وفق سياسة الاحتفاظ القانونية. الزر هنا تجريبي فقط.'), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق'))]));
}

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});
  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final Set<int> done = {0, 1};
  final items = const [('بطاقة الرقم القومي - الوجه', Icons.badge_outlined), ('بطاقة الرقم القومي - الخلف', Icons.badge_outlined), ('صورة شخصية واضحة', Icons.face_outlined)];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('توثيق الحساب')),
    body: PageContainer(child: ListView(children: [
      _info(context, 'التوثيق يساعدنا نقلل الحسابات الوهمية ويحافظ على ثقة المجتمع. بيانات الهوية لا تظهر للمستخدمين الآخرين.'),
      const SizedBox(height: 16),
      ...List.generate(items.length, (i) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Card(child: ListTile(onTap: () => setState(() => done.contains(i) ? done.remove(i) : done.add(i)), leading: Container(width: 42, height: 42, decoration: BoxDecoration(color: done.contains(i) ? AppColors.mint : AppColors.background, borderRadius: BorderRadius.circular(12)), child: Icon(done.contains(i) ? Icons.check_rounded : items[i].$2, color: done.contains(i) ? AppColors.success : AppColors.primary)), title: Text(items[i].$1), subtitle: Text(done.contains(i) ? 'تم الرفع - Demo' : 'اضغط لرفع الصورة'), trailing: const Icon(Icons.chevron_left_rounded))))),
      const SizedBox(height: 8),
      FilledButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرسال البيانات للمراجعة - Demo'))), child: const Text('إرسال للمراجعة')),
    ])),
  );
}

class HelperProfileScreen extends StatefulWidget {
  const HelperProfileScreen({super.key});
  @override
  State<HelperProfileScreen> createState() => _HelperProfileScreenState();
}

class _HelperProfileScreenState extends State<HelperProfileScreen> {
  String vehicle = 'سيارة';
  final uploaded = <String>{'رخصة القيادة', 'رخصة المركبة'};
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('التوثيق والمركبة')),
    body: PageContainer(child: ListView(children: [
      _info(context, 'التوثيق مطلوب فقط لو هتوصل أشخاص: هوية + رخصة قيادة + رخصة مركبة. المستندات للإدارة فقط، وبعد الاعتماد هتشوف حالة بسيطة «موثّق» من غير تفاصيل مزعجة.'),
      const SizedBox(height: 16),
      DropdownButtonFormField<String>(initialValue: vehicle, decoration: const InputDecoration(labelText: 'وسيلة المساعدة'), items: const ['سيارة', 'موتوسيكل', 'توصيل طلبات/دواء فقط'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => vehicle = v ?? vehicle)),
      const SizedBox(height: 11),
      const TextField(decoration: InputDecoration(labelText: 'نوع وموديل المركبة', hintText: 'هيونداي إلنترا 2017')),
      const SizedBox(height: 11),
      const TextField(decoration: InputDecoration(labelText: 'رقم اللوحة')),
      const SizedBox(height: 16),
      ...['بطاقة الهوية', 'رخصة القيادة', 'رخصة المركبة', 'صورة واضحة للمركبة'].map((e) => Padding(padding: const EdgeInsets.only(bottom: 9), child: Card(child: ListTile(onTap: () => setState(() => uploaded.contains(e) ? uploaded.remove(e) : uploaded.add(e)), leading: Icon(uploaded.contains(e) ? Icons.check_circle_rounded : Icons.upload_file_rounded, color: uploaded.contains(e) ? AppColors.success : AppColors.primary), title: Text(e), subtitle: Text(uploaded.contains(e) ? 'تم الرفع' : 'مطلوب للتوثيق'))))),
      const SizedBox(height: 8),
      FilledButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرسال بيانات المتطوع للمراجعة - Demo'))), child: const Text('حفظ وإرسال للمراجعة')),
      const SizedBox(height: 10),
      _info(context, 'تواريخ انتهاء الرخص تُراجع في الخلفية. التطبيق ينبهك فقط قبل الانتهاء أو لو مطلوب إجراء؛ مش هنعرض لك شاشة مليانة تواريخ كل مرة.'),
    ])),
  );
}

class SavedPlacesScreen extends StatefulWidget {
  const SavedPlacesScreen({super.key});
  @override
  State<SavedPlacesScreen> createState() => _SavedPlacesScreenState();
}

class _SavedPlacesScreenState extends State<SavedPlacesScreen> {
  final places = <(String, String, IconData)>[
    ('المنزل', 'حي مقبل - بني سويف', Icons.home_outlined),
    ('مركز الغسيل', 'شارع عبد السلام عارف', Icons.local_hospital_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الأماكن المحفوظة')),
      body: PageContainer(
        child: ListView(
          children: [
            ...places.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Card(
                  child: ListTile(
                    leading: Icon(p.$3, color: AppColors.primary),
                    title: Text(p.$1),
                    subtitle: Text(p.$2),
                    trailing: IconButton(
                      onPressed: () => setState(() => places.remove(p)),
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                  ),
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => setState(
                () => places.add(
                  ('مكان جديد', 'حدد العنوان عند ربط الخرائط', Icons.place_outlined),
                ),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('إضافة مكان'),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AlkhairCubit>().state;
    final c = context.read<AlkhairCubit>();
    return Scaffold(appBar: AppBar(title: const Text('إعدادات الإشعارات')), body: PageContainer(child: ListView(children: [
      SwitchListTile.adaptive(value: s.pushEnabled, onChanged: c.setPush, title: const Text('السماح بالإشعارات'), subtitle: const Text('Push Notifications على الجهاز')),
      const Divider(),
      SwitchListTile.adaptive(value: s.tripAlerts, onChanged: s.pushEnabled ? c.setTripAlerts : null, title: const Text('تحديثات المشوار'), subtitle: const Text('قبول الطلب، الوصول، بدء وانتهاء المشوار')),
      SwitchListTile.adaptive(value: s.communityAlerts, onChanged: s.pushEnabled ? c.setCommunityAlerts : null, title: const Text('فرص الخير في سكتك'), subtitle: const Text('تنبيهات للمسارات الحالية والجداول الثابتة اللي أنت مفعّلها')),
      const SizedBox(height: 12),
      _info(context, 'عند الربط الحقيقي: Firebase Cloud Messaging أو OneSignal → Device token → Backend → Topics/targeted notifications. سجل الإشعارات داخل التطبيق منفصل عن Push.'),
    ])));
  }
}

class AccessibilityScreen extends StatelessWidget {
  const AccessibilityScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<AlkhairCubit>().state;
    final c = context.read<AlkhairCubit>();
    return Scaffold(appBar: AppBar(title: const Text('سهولة الاستخدام')), body: PageContainer(child: ListView(children: [
      SwitchListTile.adaptive(value: s.largeText, onChanged: c.setLargeText, title: const Text('نص وأزرار أكبر'), subtitle: const Text('وضع مناسب لمن يفضل عناصر أوضح')),
      const Divider(),
      const ListTile(leading: Icon(Icons.contrast_rounded, color: AppColors.primary), title: Text('تباين واضح'), subtitle: Text('الواجهة مصممة بألوان واضحة وخلفيات هادئة'), trailing: Icon(Icons.check_circle_rounded, color: AppColors.success)),
      const ListTile(leading: Icon(Icons.touch_app_outlined, color: AppColors.primary), title: Text('مساحات لمس كبيرة'), subtitle: Text('الأزرار الأساسية بارتفاع مناسب للاستخدام السهل'), trailing: Icon(Icons.check_circle_rounded, color: AppColors.success)),
      const ListTile(leading: Icon(Icons.record_voice_over_outlined, color: AppColors.primary), title: Text('قارئ الشاشة'), subtitle: Text('يتم إضافة Semantic labels لكل العناصر قبل الإنتاج'), trailing: Icon(Icons.schedule_rounded, color: AppColors.warm)),
    ])));
  }
}

class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('الخصوصية والأمان')), body: PageContainer(child: ListView(children: [
    _info(context, 'المبدأ: أقل قدر ممكن من البيانات يظهر للطرف الآخر، وتفاصيل الاتصال تُفتح فقط بعد قبول الطلب حسب الحاجة.'),
    const SizedBox(height: 14),
    _simpleTile(context, Icons.devices_outlined, 'الأجهزة والجلسات', 'مراجعة الأجهزة المسجل عليها الحساب'),
    _simpleTile(context, Icons.location_searching_outlined, 'صلاحية الموقع', 'أثناء استخدام التطبيق فقط'),
    _simpleTile(context, Icons.block_outlined, 'الحسابات المحظورة', 'إدارة المستخدمين المحظورين'),
    _simpleTile(context, Icons.download_outlined, 'تنزيل نسخة من بياناتي', 'طلب نسخة من بيانات الحساب'),
    _simpleTile(context, Icons.delete_outline_rounded, 'حذف بياناتي', 'طلب حذف وفق السياسة'),
  ])));
}

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('المساعدة والدعم')), body: PageContainer(child: ListView(children: [
    _info(context, 'لو عندك مشكلة مرتبطة بمشوار نشط، استخدم زر «أمان / إبلاغ» من شاشة الرحلة عشان نربط البلاغ بالرحلة مباشرة.'),
    const SizedBox(height: 16),
    ...const [('إزاي أطلب مساعدة؟', 'حدد المشوار والموعد وسبب الاحتياج المختصر ثم انشر الطلب.'), ('إزاي أساعد حد؟', 'حوّل وضع الحساب إلى «أقدر أساعد»، حدّد مسارك وشوف الطلبات المناسبة.'), ('هل الخدمة إسعاف؟', 'لا. الحالات الطبية الطارئة يجب استخدام خدمات الطوارئ الرسمية.'), ('هل لازم أدفع؟', 'النسخة الحالية مبنية على المساعدة التطوعية. أي دعم وقود مستقبلي سيظهر بوضوح قبل الرحلة.')].map((e) => ExpansionTile(title: Text(e.$1), children: [Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 14), child: Align(alignment: Alignment.centerRight, child: Text(e.$2, style: Theme.of(context).textTheme.bodySmall)))])),
    const SizedBox(height: 14),
    FilledButton.icon(onPressed: () => _contact(context), icon: const Icon(Icons.support_agent_rounded), label: const Text('تواصل مع الدعم')),
  ])));
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('عن فيك الخير')), body: PageContainer(child: ListView(children: [
    const Center(child: AlkhairLogo(size: 82)),
    const SizedBox(height: 24),
    Text('فكرة بسيطة: لو حد محتاج مشوار ضروري، وحد تاني ماشي في اتجاه مناسب، نخلي الخير أسهل بينهم.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
    const SizedBox(height: 20),
    _value(context, Icons.favorite_outline_rounded, 'كرامة المستخدم', 'لا نطلب من الشخص يثبت فقره أو مرضه أمام الناس.'),
    _value(context, Icons.shield_outlined, 'الأمان والثقة', 'التوثيق والبلاغات ومشاركة حالة الرحلة جزء أساسي من المنتج.'),
    _value(context, Icons.route_outlined, 'المساعدة في السكة', 'الهدف تقليل العبء على المتطوع عبر مطابقة الحالات القريبة من مساره.'),
    _value(context, Icons.medical_services_outlined, 'ليس نقلًا طبيًا', 'التطبيق لا يحل محل الإسعاف أو خدمات الرعاية الطبية المتخصصة.'),
  ])));
}

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});
  @override
  Widget build(BuildContext context) => const _LegalPage(title: 'الشروط والأحكام', intro: 'نص Demo تمهيدي يحتاج مراجعة قانونية قبل الإطلاق.', sections: [('طبيعة الخدمة', 'فيك الخير منصة لتسهيل المساعدة التطوعية في المشاوير، وليست خدمة إسعاف أو نقل طبي متخصص.'), ('سلوك المستخدمين', 'يجب تقديم بيانات صحيحة، الالتزام بالمواعيد قدر الإمكان، واحترام الطرف الآخر وعدم استخدام المنصة لأي غرض غير مشروع.'), ('السلامة', 'يحق للطرفين إلغاء المشاركة عند وجود مخاوف سلامة، مع استخدام قنوات البلاغ الرسمية داخل التطبيق.'), ('المسؤولية', 'يجب صياغة حدود المسؤولية والتغطية التأمينية وشروط المتطوعين وفق القانون المحلي قبل الإنتاج.')]);
}

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});
  @override
  Widget build(BuildContext context) => const _LegalPage(title: 'سياسة الخصوصية', intro: 'صياغة Demo لتوضيح هيكل البيانات، وليست سياسة قانونية نهائية.', sections: [('البيانات الأساسية', 'الاسم، رقم الهاتف، المدينة، وبيانات التوثيق عند الحاجة.'), ('بيانات الموقع', 'تُستخدم لمطابقة المسارات وتنفيذ المشوار، ويجب تحديد مدة الاحتفاظ بها في النسخة النهائية.'), ('بيانات حساسة', 'لا نطلب تقريرًا طبيًا أو تشخيصًا تفصيليًا كشرط للطلب. أي توثيق اختياري مستقبلي للحالات المتكررة يكون للإدارة فقط وبأقل قدر ممكن من البيانات.'), ('المشاركة', 'لا تظهر بيانات الاتصال الكاملة للأطراف قبل الوصول لمرحلة تستلزم ذلك، ولا تُباع بيانات المستخدمين.'), ('حقوق المستخدم', 'يتم توفير طلب تصحيح البيانات وتنزيلها وحذف الحساب وفق المتطلبات القانونية.')]);
}

class _LegalPage extends StatelessWidget {
  final String title;
  final String intro;
  final List<(String, String)> sections;
  const _LegalPage({required this.title, required this.intro, required this.sections});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(title)), body: PageContainer(child: ListView(children: [
    _info(context, intro), const SizedBox(height: 16),
    ...sections.map((s) => Padding(padding: const EdgeInsets.only(bottom: 15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(s.$1, style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 4), Text(s.$2, style: Theme.of(context).textTheme.bodySmall)]))),
  ])));
}

Widget _info(BuildContext context, String text) => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(16)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 20), const SizedBox(width: 9), Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall))]));
Widget _simpleTile(BuildContext context, IconData icon, String title, String subtitle) => Card(child: ListTile(onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$title - Demo'))), leading: Icon(icon, color: AppColors.primary), title: Text(title), subtitle: Text(subtitle), trailing: const Icon(Icons.chevron_left_rounded)));
Widget _value(BuildContext context, IconData icon, String title, String body) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Card(child: Padding(padding: const EdgeInsets.all(14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(width: 42, height: 42, decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: AppColors.primary)), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 3), Text(body, style: Theme.of(context).textTheme.bodySmall)]))]))));
void _contact(BuildContext context) => showModalBottomSheet(context: context, showDragHandle: true, builder: (_) => Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 28), child: Column(mainAxisSize: MainAxisSize.min, children: [ListTile(leading: const Icon(Icons.chat_outlined, color: AppColors.primary), title: const Text('محادثة الدعم'), subtitle: const Text('تحتاج API/Chat service')), ListTile(leading: const Icon(Icons.phone_outlined, color: AppColors.primary), title: const Text('اتصال بالدعم'), subtitle: const Text('يتم ضبط الرقم من إعدادات الـBackend')), ListTile(leading: const Icon(Icons.email_outlined, color: AppColors.primary), title: const Text('البريد الإلكتروني'), subtitle: const Text('يتم ضبطه من إعدادات النظام'))])));
