# فيك الخير v5 — ما تبقى بعد تقفيل الـFrontend Domain

الـflows والدومين الداخليان أصبحا جاهزين للربط. البنود التالية لم تعد إعادة تصميم للـFrontend؛ هي تكاملات Production واختبارات تشغيل.

## أولوية 1 — Maps & Matching
1. Google Places لاختيار البداية والوجهة بالإحداثيات.
2. GPS وصلاحيات الموقع.
3. Google Routes / Route Matrix لحساب ETA والمسافة والانحراف الحقيقي.
4. Backend Matching يرتب أفضل الحالات حسب: المسار، الوقت، الانحراف، المركبة، القيود، وعدم تضارب المواعيد.
5. إظهار 3–5 Matches قوية فقط بدل إغراق المساعد بالطلبات.

## أولوية 2 — Backend
1. OTP/Auth + access/refresh tokens.
2. Users/Profile/Devices.
3. Requests + trip legs + recurring rules.
4. Matches/accept/reject.
5. Trip state machine كـsource of truth.
6. schedules/saved places/notifications/settings.
7. cancellation/no-show/reports/feedback/support.
8. منع تضارب حجوزات المستخدم والمساعد على السيرفر.

## أولوية 3 — Push & Realtime
1. FCM/APNs device token management.
2. إشعارات Match قوي، قبول، وصول، بدء، إنهاء، إلغاء.
3. Deep links إلى الطلب/الرحلة.
4. Realtime أو polling مناسب لتغيرات حالة الرحلة.

## أولوية 4 — التوثيق والإدارة
1. رفع الهوية ورخصة القيادة ورخصة المركبة عند نقل أشخاص.
2. مراجعة/رفض/انتهاء المستندات من Admin Dashboard.
3. moderation، البلاغات، الحظر، وaudit logs.
4. سياسات تشغيل واضحة للحالات التي لا يناسبها النقل التطوعي العادي.

## أولوية 5 — Production QA
1. `flutter analyze` و`flutter test` على CI.
2. اختبارات integration للطلب والمطابقة والقبول والرحلة.
3. Offline/error/retry مع API الحقيقي.
4. Accessibility على أحجام شاشات متعددة.
5. Crash reporting وanalytics بحد أدنى من البيانات.
6. QA Android/iOS حقيقي.
7. مراجعة قانونية وتشغيلية قبل الإطلاق العام.
