# فيك الخير — API Integration Contract v2

الواجهة الحالية تعمل على Mock Repository. عند الربط الحقيقي استبدل `MockAlkhairRepository` بتنفيذ HTTP مع الحفاظ على Cubit/UI.

## 1) Auth / profile
- `POST /auth/otp/request`
- `POST /auth/otp/verify`
- `GET /me`
- `PATCH /me`

## 2) طلبات المساعدة
- `POST /help-requests`
- `GET /help-requests/mine`
- `GET /help-requests/{id}`
- `PATCH /help-requests/{id}/cancel`
- `PATCH /help-requests/{id}/status`

الطلب العادي لا يحتاج تقريرًا طبيًا. خزّن `reason` كفئة عامة فقط. لا تجعل التشخيص الطبي جزءًا إجباريًا من الـpayload.

## 3) المتطوع — مشوار حالي
- `POST /helper/routes/match`
  - pickup lat/lng
  - destination lat/lng
  - departure_at
  - max_detour_minutes
  - accepted_reason_codes[]
  - vehicle_type

الـBackend هو المسؤول عن إرجاع الطلبات مرتبة حسب:
1. route overlap
2. detour minutes
3. pickup distance
4. schedule compatibility
5. vehicle/case compatibility

لا تعتمد على straight-line distance فقط.

## 4) جدول المتطوع
- `GET /helper/schedules`
- `POST /helper/schedules`
- `PATCH /helper/schedules/{id}`
- `PATCH /helper/schedules/{id}/enabled`
- `DELETE /helper/schedules/{id}`

الجدول لا يقبل أي طلب تلقائيًا. دوره إرسال match notification فقط، والمتطوع يقرر كل مرة.

## 5) Maps
يفضل تنفيذ المطابقة على الـBackend باستخدام Google Maps Platform:
- Places / Geocoding للعناوين
- Routes API لحساب الطريق الأساسي
- route matrix / route calculations لحساب الانحراف الحقيقي

التطبيق يرسل coordinates والقيود، والـBackend يعيد `distance_from_route_km` و`detour_minutes` وmatch score.

## 6) التوثيق
Requester:
- OTP ورقم هاتف كافيان في الـMVP للطلب العادي.
- لا تطلب تقريرًا طبيًا افتراضيًا.

Helper carrying people:
- identity verification
- driving licence
- vehicle licence
- vehicle data/photo
- backend review status
- expiry dates تدار في الخلفية مع تنبيه قبل الحاجة لإجراء.

مستندات التوثيق لا تظهر للطرف الآخر.

## 7) Notifications
- `GET /notifications`
- `PATCH /notifications/{id}/read`
- `POST /notifications/read-all`
- `POST /devices/push-token`

Push events:
- request matched
- helper on the way / arrived / trip started / completed
- helper schedule match
- saved route reminder
- verification action required

## 8) Privacy
- أظهر موقعًا تقريبيًا قبل قبول المساعدة، وليس عنوان المنزل الدقيق.
- بيانات الاتصال تُفتح فقط بعد match وفق قواعد المنتج.
- لا تعرض تقارير أو بيانات صحية للمتطوع.
- ضع retention policy منفصلة للموقع، الرحلات، ومستندات التوثيق.
