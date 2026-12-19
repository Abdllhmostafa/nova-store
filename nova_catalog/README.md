# كتالوج Nova Store — ٥٠ قطعة ملابس

مجلد جاهز تحطه في الريبو وترفعه على Firestore بالسكريبت اللي جنبه.
الأسعار بالجنيه في الـ CSV، وبالقرش (رقم صحيح) في `catalog.json` زي ما الـ schema في الدوكيومنت بيقول.

## الملفات

| الملف | وظيفته |
| --- | --- |
| `catalog.json` | المصدر الأساسي. ده اللي السكريبت بيقرأ منه، وفيه الكاتيجوريز والمنتجات كاملة بالـ variants. |
| `catalog.csv` | نفس الـ ٥٠ منتج في صف واحد لكل منتج، تفتحه في Excel أو Google Sheets وتعدّل منه. |
| `categories.csv` | الـ ٥ كاتيجوريز في صف لكل واحدة. |
| `seed.mjs` | سكريبت `firebase-admin` بيقرأ `catalog.json` ويكتب الداتا على Firestore. |
| `csv-to-json.mjs` | بعد ما تعدّل الـ CSV، بينفّذ التعديلات على `catalog.json` من غير ما تلمس JSON بإيدك. |
| `README.md` | الملف ده. |

الأرقام الحالية: ٥ كاتيجوريز، ٥٠ منتج، ٣٩٦ variant، إجمالي مخزون ٢٢٨٥ قطعة، وأسعار من ٣٥٩ لـ ٢٧٩٩ جنيه.
فيه ٣٣ تركيبة مقاس+لون مخزونها صفر، مقصودة عشان تجرب شاشة "خلص من المخزن" من غير ما تظبط داتا بنفسك.

## الكاتيجوريز

| id | English | عربي | المقاسات |
| --- | --- | --- | --- |
| `shirts` | Shirts | قمصان | S / M / L / XL |
| `tshirts` | T-Shirts | تيشيرتات | S / M / L / XL |
| `trousers` | Trousers | بناطيل | 30 / 32 / 34 / 36 |
| `outerwear` | Outerwear | جواكيت وأوتروير | S / M / L / XL |
| `dresses` | Dresses | فساتين | XS / S / M / L |

البناطيل بمقاسات وسط (30–36) مش S–XL، وده مقصود: الفلاتر لازم تاخد قايمة المقاسات من الداتا نفسها مش من قايمة ثابتة في الكود.

## حقول المنتج

| الحقل | النوع | معناه |
| --- | --- | --- |
| `id` | string | نفس الـ document id في `products`. |
| `title` / `titleAr` | string | الاسم بالإنجليزي والعربي. |
| `description` | string | وصف عربي قصير (قماش، قصة، استخدام). |
| `categoryId` | string | `shirts` مثلًا. |
| `categoryName` / `categoryNameAr` | string | منسوخين جوه المنتج عشان الـ UI يقرأهم من غير join. |
| `price` | int | السعر بالقرش. ٨٩٩ جنيه = `89900`. |
| `oldPrice` | int أو null | السعر قبل الخصم، بالقرش. |
| `imageCover` | string | رابط الصورة الأساسية. |
| `images` | string[] | كل صور المنتج. |
| `sizes` / `colors` | string[] | مقاسات وألوان المنتج، مشتقة من الـ variants، موجودة عشان الفلترة بـ `array-contains`. |
| `variantKeys` | string[] | كل تركيبة مقاس+لون كقيمة واحدة، مثل `M|black`. دي اللي بتتفلتر بيها لما تحتاج مقاس ولون مع بعض، لأن Firestore بتسمح بـ `array-contains` واحدة في الاستعلام. |
| `variants` | object[] | كل تركيبة مقاس+لون بمخزونها لوحدها. |
| `quantity` | int | مجموع مخزون كل الـ variants. |
| `rating` / `ratingCount` / `sold` | number | تقييمات وهمية معقولة للعرض. |
| `isActive` | bool | إظهار/إخفاء المنتج. |
| `searchKeywords` | string[] | كلمات البحث. |
| `order` | int | ترتيب المنتج. |
| `createdAt` | ISO string | السكريبت بيحوّله `Timestamp`. |

### شكل الـ variant

```json
{
  "sku": "shirt-01-M-white",
  "size": "M",
  "color": "white",
  "colorHex": "#f4f2ee",
  "stock": 7
}
```

`sku` هو الـ id اللي هتستخدمه في الكارت والأوردر. كل مقاس+لون له مخزون لوحده، والـ `sku` مبني على `productId-المقاس-اللون` عشان يبقى مقروء ومش متكرر.

## تشغيل السيدنج

1. حط المجلد جوه الريبو، مثلًا `tools/seed/`، وخلي `catalog.json` و`seed.mjs` في نفس المكان.
2. نزّل الـ service account key من Firebase Console (Project settings ← Service accounts ← Generate new private key)، واحفظه **بره الريبو خالص**، مثلًا `~/keys/nova-service-account.json`.
3. في الترمنال، وقبل أي تشغيل:

```bash
export GOOGLE_APPLICATION_CREDENTIALS="$HOME/keys/nova-service-account.json"
```

4. في مجلد السكريبت:

```bash
npm init -y
npm i firebase-admin
node seed.mjs
```

السكريبت بيقرأ مسار المفتاح من `GOOGLE_APPLICATION_CREDENTIALS`، ومش بيدوّر على أي ملف مفتاح جنبه. ولو المفتاح جوه شجرة الريبو، بيوقف ويقولك تحرّكه بره. ولو مفيش متغير خالص، بيجرّب Application Default Credentials (`gcloud auth application-default login`)، ولو فشل بيطلع رسالة واضحة بالخطوة اللي تعملها.

### تجربة محلية من غير مفتاح

```bash
firebase emulators:start --only firestore
export FIRESTORE_EMULATOR_HOST=localhost:8080
node seed.mjs
```

الـ emulator بياخد الداتا ويرميها لما تقفله، وده أنسب طريق لتجربة السكريبت والقواعد قبل ما تلمس المشروع الحقيقي.

### المفتاح

- المفتاح ميدخلش الريبو بأي شكل: لا في `tools/seed/`، ولا في جذر المشروع، ولا في `assets/`.
- `.gitignore` مش كفاية لوحده. لو المفتاح دخل commit، اعتبره محروق واعمل مفتاح جديد من الـ Console وامسح القديم.
- الريبو بتاعك public، فأي مفتاح بيدخل Git بيتقرأ في دقايق.

السكريبت بيقسّم الكتابة على batches (450 عملية لكل batch لأن الحد 500) وبيعمل `merge: true`، فتقدر تشغله أكتر من مرة من غير ما تكسر الـ ids.

## تعديل الداتا بعدين

- تعديل صغير (سعر، مخزون، اسم): عدّل في `catalog.csv` وبعدها:

```bash
node csv-to-json.mjs
node seed.mjs
```

`csv-to-json.mjs` بيقرأ `categories.csv` و`catalog.csv`، وبيعيد بناء `catalog.json`. الحاجات اللي مش موجودة في الـ CSV (`ratingCount` و`sold` و`order` و`createdAt` و`searchKeywords`) بتتحفظ من `catalog.json` القديم، والـ `quantity` بيتحسب من جديد من مجموع مخزون الـ variants.

- إضافة منتج: ضيف صف جديد في `catalog.csv` بـ id جديد، وحط الـ variants في عمود `variants` بالشكل `S/white/4;M/white/2`. لازم `categories.csv` يكون فيه الـ `categoryId` اللي كتبته.
- إضافة صورة: حط الرابط في `images` بفاصل `|`، والأول هو اللي بيتقرأ كـ `imageCover`.

## الصور

الصور كلها من **Pexels**، رابط مباشر على `images.pexels.com` (hotlink شغال ومش محتاج مفتاح). رخصة Pexels تسمح بالاستخدام المجاني التجاري والتعديل من غير إسناد إلزامي، ومع ذلك مكتوب هنا المصدر عشان يبقى واضح.

كل الـ ١٠٤ روابط اللي في الملفين اتأكدت إنها بترجع صورة فعلية (HTTP 200 و`content-type: image/jpeg`) وقت بناء الكتالوج.

الصور دي صور عامة من بحث، مش صور منتجاتك الحقيقية، ومفيهاش تطابق دقيق بين الصورة واسم المنتج في كل الحالات. عشان تحوّلها لكتالوج حقيقي:

1. كلم محل ملابس في طنطا وخد منه صور المنتجات الحقيقية (أو صوّرها بنفسك على خلفية سادة).
2. ارفع الصور على Firebase Storage، وخد الـ download URL لكل صورة.
3. استبدل الروابط في `catalog.csv` (عمود `imageCover` و`images`) وشغّل `node csv-to-json.mjs` وبعده `node seed.mjs`.
4. أو حط الصور في `assets/images/catalog/` واربطها من الـ app لو مش عايز Storage.

## حاجات لازم تعرفها

- الأسعار بالقرش في `catalog.json`، وبالجنيه في `catalog.csv`. التحويل بيحصل في `csv-to-json.mjs` بس، متحوّلش بإيدك.
- الـ ٥٠ منتج مكتوبين بأسماء وأوصاف عربية واقعية، لكنها مش منتجات محل حقيقي، فمتقولش لحد إنها داتا من محل.
- السكريبت بيقرأ المفتاح من `GOOGLE_APPLICATION_CREDENTIALS` بس، وأي مسار جوه الريبو بيترفض.
