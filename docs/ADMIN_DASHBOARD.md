# Admin Dashboard — Next.js

تمت إضافة لوحة الإدارة داخل `/admin` كجزء من مشروع فيك الخير.

## الوحدات
1. **Overview**: مؤشرات تشغيل، توثيق معلق، بلاغات مفتوحة، طلبات تحتاج متابعة.
2. **Live Map**: واجهة جاهزة لـGoogle Maps، markers، polylines، live trip locations. حاليًا Placeholder صريح.
3. **Users**: بحث، محافظة، حالة الحساب، توثيق المساعد، إيقاف/إعادة تفعيل.
4. **Helpers**: وسيلة المساعدة، حالة التوثيق، التقييم، المسار الحالي.
5. **Verification**: طابور مراجعة مستندات واعتماد/رفض.
6. **Requests**: الطلب، المستفيد، المسار، الموعد، الذهاب/العودة، التكرار، سيارة، سيدات فقط، الحالة.
7. **Matches**: منفصلة عن الطلب وتعرض detour, pickup distance, ETA, score.
8. **Trips**: حالة الرحلة وتسلسلها.
9. **Reports**: الأولوية والمراجعة والإغلاق.
10. **Notifications**: Broadcast مستهدف؛ الإرسال الحقيقي من Backend عبر FCM/APNs.
11. **Support**: Tickets منفصلة عن بلاغات السلامة.
12. **Settings**: قواعد التشغيل + تصور roles.

## Admin API المطلوب
### Auth / RBAC
- `POST /admin/auth/login`
- `POST /admin/auth/logout`
- `GET /admin/me`
- Roles: `super_admin`, `operations`, `verification`, `support`, `viewer`.

### Overview / map
- `GET /admin/overview`
- `GET /admin/live-trips`
- WebSocket/SSE لتحديث الرحلات النشطة عند الحاجة.

### Users / helpers
- `GET /admin/users`
- `GET /admin/users/{id}`
- `PATCH /admin/users/{id}/status`
- `GET /admin/helpers`
- `GET /admin/helpers/{id}`

### Verification
- `GET /admin/verifications`
- `GET /admin/verifications/{id}`
- `POST /admin/verifications/{id}/approve`
- `POST /admin/verifications/{id}/reject`
- المستندات تُعرض عبر signed URLs قصيرة العمر ولا تكون Public URLs.

### Requests / matches / trips
- `GET /admin/requests`
- `GET /admin/requests/{id}`
- `GET /admin/matches`
- `GET /admin/trips`
- `GET /admin/trips/{id}`

### Safety
- `GET /admin/reports`
- `GET /admin/reports/{id}`
- `POST /admin/reports/{id}/resolve`
- إجراءات مثل تعليق الحساب يجب أن تُسجل في Audit log.

### Notifications / support
- `POST /admin/notifications/broadcast`
- `GET /admin/notifications/history`
- `GET /admin/support/tickets`
- `PATCH /admin/support/tickets/{id}`

### Settings / audit
- `GET /admin/settings`
- `PATCH /admin/settings`
- `GET /admin/audit-log`

## قواعد مهمة للـBackend
- Admin permissions enforced server-side؛ إخفاء الزر في الواجهة ليس Authorization.
- كل approve/reject/suspend/report resolution يُسجل معه admin id + timestamp + reason.
- لا تُعرض بيانات الاتصال الحساسة إلا للصلاحيات المطلوبة.
- لا تُرسل تقارير أو معلومات صحية تفصيلية في Push notifications.
- القواعد الأساسية: verified helper, women-only, needs-car, schedule conflicts، وحالة الرحلة تُفرض على السيرفر أيضًا.
