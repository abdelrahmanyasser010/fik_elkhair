# API Integration Contract — Feek Alkhair v5

الواجهة تتعامل مع `AlkhairRepository`. عند توفر الـBackend، أنشئ `ApiAlkhairRepository` بدون تغيير الشاشات أو الـCubit contract.

## Auth / profile
- `POST /auth/request-otp`
- `POST /auth/verify-otp`
- `GET /me`
- `PATCH /me`
- `POST /me/delete-request`

## Requests
- `GET /requests/mine`
- `POST /requests`
- `POST /requests/{id}/cancel`
- `PATCH /requests/{id}/recurrence` (`paused`, `end_date`, weekdays)

`HelpRequest` لا يحتوي detour أو pickup distance. الرحلات ذهاب/عودة ترسل `legs[]` مستقلة.

## Helper routes / matching
- `GET /helper/routes`
- `POST /helper/routes`
- `PATCH /helper/routes/{id}`
- `POST /helper/matches`

Request body للمطابقة يشمل route polyline/points، وقت التحرك، flexible window، max detour، accepted reasons وبيانات capability للمساعد.

Response: `RequestMatch[]` وفي كل Match:
- `match_id`
- `request`
- `detour_minutes`
- `pickup_distance_km`
- `pickup_eta_minutes`
- `score`

- `POST /helper/matches/{matchId}/accept`
- `PATCH /helper/trips/{requestId}/status`

## Verification
- `POST /helper/verification/documents`
- `POST /helper/verification/submit`
- `GET /helper/verification`

الـBackend هو مصدر الحقيقة لحالة التوثيق وصلاحية المركبة. لا يثق في client flags.

## Saved places
- `GET /saved-places`
- `POST /saved-places`
- `DELETE /saved-places/{id}`

## Notifications
- `GET /notifications`
- `PATCH /notifications/{id}/read`
- `POST /notifications/read-all`
- `POST /devices/push-token`

## Safety / feedback / support
- `POST /trips/{id}/feedback`
- `POST /trips/{id}/reports`
- `POST /support/tickets`

## Server-side rules required
- women-only request => female helper only.
- needs-car request => verified car helper only.
- accepting people trips => verified helper only.
- request acceptance must be atomic to prevent two helpers accepting the same request.
- status transitions validated server-side.
- contact data returned only after authorized match/acceptance stage.
