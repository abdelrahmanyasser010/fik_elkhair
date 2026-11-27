# فيك الخير — Flutter Demo v5 (Domain Ready)

تطبيق تنقل مجتمعي يغطي جمهورية مصر العربية. الحساب واحد: نفس المستخدم يمكنه طلب مساعدة أو تقديم مساعدة في أي وقت.

## التشغيل
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## ما أصبح جاهزًا في v5
- Flutter + Cubit + Repository abstraction.
- فصل `HelpRequest` عن `RequestMatch` حتى تكون نتيجة المطابقة مرتبطة بمسار المساعد لا بالطلب نفسه.
- State مركزي لقبول المساعدة وتقدم الرحلة، مع إمكانية استكمالها من «مساعداتي».
- حفظ محلي للجلسة، الـOnboarding، آخر وضع، والملف الشخصي في نسخة الـDemo.
- شروط فعلية للتوثيق، السيارة، وطلبات «سيدات فقط».
- مشاوير ذهاب/عودة ممثلة داخليًا كـlegs مستقلة.
- مشاوير متكررة بأيام وتواريخ فعلية مع إيقاف/استئناف.
- دعم 27 محافظة واختيار أماكن على مستوى الجمهورية.
- Demo repository قابل للاستبدال لاحقًا بـAPI repository دون إعادة بناء الواجهات.

## ما يزال تكاملًا خارجيًا
لا توجد مفاتيح Google أو Firebase أو أسرار Backend داخل المشروع. المطلوب للنسخة الحية:
- Google Maps / Places / Routes + GPS.
- Backend + OTP/Auth + قاعدة البيانات والمطابقة الحقيقية.
- FCM/APNs للإشعارات الفعلية.
- رفع ومراجعة مستندات التوثيق.
- Native call/message/share عند الحاجة.
- Admin dashboard وmoderation.

راجع `docs/PROJECT_STATUS.md` و`docs/API_INTEGRATION.md` و`docs/HANDOFF_AR.md`.

## لوحة الإدارة
تمت إضافة لوحة Next.js داخل `admin/` بواجهات إدارة المستخدمين والمساعدين والتوثيق والطلبات والمطابقات والرحلات والبلاغات والإشعارات والدعم.
راجع `docs/ADMIN_DASHBOARD.md` و`admin/README.md`.
