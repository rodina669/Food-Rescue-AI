# Food Rescue AI - Backend (ASP.NET Core Web API)

## التشغيل لأول مرة

1. **الداتابيز:** افتحوا `Database/FoodRescueDB_Final_Clean.sql` في SSMS واضغطوا Execute مرة واحدة على الملف كله.
   بيعمل `FoodRescueDB` والجداول والداتا لوحده. (بيمسح الجداول ويعملها من جديد، فاشغلوه على داتابيز تجريبية.)
2. **الـ Connection String:** في `FoodRescue/appsettings.json` (الافتراضي `Server=localhost`).
   لو جهازكم مختلف، حطوا بتاعكم في User Secrets (كليك يمين على المشروع ← Manage User Secrets):
   `{ "ConnectionStrings": { "DefaultConnection": "..." } }`
3. **تشغيل المشروع:** افتحوا `FoodRescue.slnx` في Visual Studio واضغطوا F5 (بروفايل `https`).
   - Swagger: `https://localhost:7144/swagger`
   - المفتاح السري (JWT) وباسورد الحسابات التجريبية موجودين في `appsettings.Development.json` للتطوير فقط.

## خدمات الـ AI (اختيارية)

الإعدادات في `appsettings.json` ← `AiServices`. لو الخدمة مش شغالة:

| الخدمة | البورت | لو مش شغالة |
|---|---|---|
| Prediction (P2) | 8001 | الـ endpoint بيرجع 503 |
| Recommendation (P3) | 8002 | الـ Backend بيرتب محليًا (`source: "fallback"`) |
| Route (P4) | 8003 | الـ Backend بيرجع خط مباشر (`algorithm: "straight-line (fallback)"`) |

للتجربة من غير الخدمات: `UseMockPrediction` / `UseMockRecommendation` / `UseMockRoute` = `true`.

## الحسابات التجريبية

الباسورد `Demo1234`:
`restaurant3@foodrescue.test` و `charity1@foodrescue.test` و `volunteer3@foodrescue.test` و `admin@foodrescue.test`
(المطاعم `restaurant1` لـ `restaurant77`، والجمعيات `charity1` لـ `charity15`، والمتطوعين `volunteer1` لـ `volunteer10`).

## ملاحظات للفرونت

- كل الـ endpoints محمية: `Authorization: Bearer <token>` (الـ Token من `POST /api/auth/login`).
- مفيش `restaurantId` ولا `charityId` ولا `volunteerId` في الـ Body، بيتاخدوا من الـ Token.
- الأخطاء: 400 بيانات غلط، 401 مفيش Token أو انتهى، 403 مش بتاعك، 404 مش موجود، 409 الحالة مش بتسمح، 503 خدمة AI واقعة.
- الـ Login والتسجيل وإعادة تعيين الباسورد محدودين بـ 10 طلبات في الدقيقة لكل IP (429).
- المطعم والجمعية لازم يكون ليهم موقع (lat/lng) عشان الترشيح والمسار يشتغلوا: `PUT /api/users/location`.
