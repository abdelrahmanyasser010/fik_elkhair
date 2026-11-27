# ربط الخرائط والمطابقة — فيك الخير

## اختيار المكان
كل نقطة يجب أن تُخزن بصيغة قريبة من:

```json
{
  "label": "مستشفى القصر العيني",
  "address": "المنيل، القاهرة",
  "place_id": "...",
  "lat": 30.0,
  "lng": 31.2
}
```

واجهة `PlacePickerScreen` الحالية هي seam للربط. عند الإنتاج، استبدل قائمة الاقتراحات المحلية بنتائج Places Autocomplete، مع إبقاء خيار GPS.

## مسار طالب المساعدة
1. pickup + destination.
2. outbound time.
3. optional return time.
4. flexible window.
5. backend يحفظ الطلب ثم يبدأ matching.

## مسار المساعد
المساعد يرسل:
- origin/destination.
- departure_at.
- flexible_window_minutes.
- max_detour_minutes.
- accepted_reasons.
- vehicle capability.

## Matching المقترح
لا تعتمد على أقرب نقطة جغرافيًا فقط. لكل طلب مرشح:
1. احسب route الأساسي للمساعد.
2. احسب route مع pickup + dropoff للطلب.
3. `detour_minutes = assisted_eta - base_eta`.
4. ارفض أي طلب يتجاوز `max_detour_minutes`.
5. تحقق من overlap الزمني مع flexible windows.
6. تحقق من vehicle requirement.
7. رتب النتائج بأقل detour ثم ملاءمة الوقت ثم الثقة.

## نتيجة API للمساعد
```json
{
  "request_id": "HELP-21",
  "detour_minutes": 4,
  "pickup_distance_m": 600,
  "route_overlap_score": 0.88,
  "estimated_pickup_at": "2026-09-09T18:40:00+03:00"
}
```

لا تُرسل تفاصيل شخصية غير لازمة قبل قبول الطلب.
