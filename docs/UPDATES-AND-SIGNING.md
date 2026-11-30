# به‌روزرسانی بدون حذف نسخهٔ قبلی: Package ID، امضا، نسخه‌بندی و داده‌ها

وضعیت این سند (r3 + آماده‌سازی Manus): **زیرساخت آماده است، ولی «به‌روزرسانی بدون حذف» هنوز برقرار نیست.** دلیلش در بخش ۳ است. هیچ کلید، رمز یا Secret در این مخزن یا این سند وجود ندارد.

## ۱) Package ID

| نسخه | Package ID | نام اپ |
|---|---|---|
| رسمی (ثابت و دائمی) | `com.rayangarden.rayan_garden` | Rayan Garden |
| آزمایشی (`side_by_side`) | `com.rayangarden.rayan_garden.test` | Rayan Garden Test |

- شناسهٔ رسمی از `flutter create --org com.rayangarden --project-name rayan_garden` ساخته می‌شود و در همهٔ workflowهای تاریخچهٔ مخزن (1.0.x، 1.2.0، r3) همین است. این شواهد دربارهٔ **تنظیمات ساخت** است، نه دربارهٔ APK نصب‌شدهٔ روی گوشی شما.
- **شناسهٔ نسخهٔ نصب‌شده تأیید نشده.** برای تأیید، یکی از این دو را بدهید:
  - فایل APK نسخهٔ 1.2.0، یا
  - خروجی این دستورها از گوشی (USB debugging روشن):
    ```bash
    adb shell pm list packages | grep -i rayan
    adb shell dumpsys package <package-id-found> | grep -E "versionCode|versionName"
    adb shell pm path <package-id-found>        # مسیر APK نصب‌شده
    adb pull <path-from-previous-command> installed.apk
    ```
  سپس: `apksigner verify --print-certs installed.apk` و `aapt2 dump badging installed.apk | head -1`.
- نسخهٔ آزمایشی با بازنویسی `applicationId` در Gradle ساخته می‌شود (نه با خصوصیت `applicationIdSuffix`). نتیجه یکی است: شناسهٔ مستقل. workflow شناسهٔ داخل APK نهایی را با `aapt2` بررسی می‌کند.

## ۲) نسخه‌بندی

- `pubspec.yaml`: `version: <versionName>+<versionCode>`، فعلاً `1.3.0+13`.
- `versionCode` فقط باید زیاد شود، هرگز تکراری یا کمتر نباشد. آخرین نسخهٔ رسمی منتشرشده 1.2.0 با کد ۱۲ است؛ r3 با ۱۳ بالاتر است.
- workflow سه چیز را الزام می‌کند: نسخهٔ `pubspec.yaml` با `EXPECTED_VERSION_NAME/CODE` یکی باشد، `EXPECTED_VERSION_CODE` از `LAST_RELEASED_VERSION_CODE` بیشتر باشد، و نسخهٔ داخل APK نهایی (با `aapt2`) همان باشد.
- برای هر انتشار رسمی تازه (مثلاً 1.3.1):
  1. در `pubspec.yaml` نسخه را مثلاً `1.3.1+14` کنید.
  2. در `main.yml` مقدارهای `EXPECTED_VERSION_NAME: 1.3.1` و `EXPECTED_VERSION_CODE: '14'` را عوض کنید.
  3. پس از انتشار موفق، `LAST_RELEASED_VERSION_CODE` را به `'14'` ببرید.
- نسخهٔ آزمایشی همان `versionName/versionCode` را دارد ولی با شناسهٔ `.test`، نام «Rayan Garden Test» و نام فایل `...-test-test-debug-signed.apk` به‌روشنی قابل تشخیص است.

## ۳) امضا

**وضعیت:** کلید دائمی وجود ندارد و ساخته نشده است. تا وقتی ساخته نشود:
- Build رسمی با کلید debug موقتِ runner امضا می‌شود و نام فایلش `...-official-DEBUG-SIGNED-NOT-FOR-RELEASE.apk` است.
- چنین APK فقط برای آزمایش نصب است. با Build دیگری (حتی همان نسخه) به‌روز نمی‌شود، چون هر بار کلید debug تصادفیِ تازه‌ای ساخته می‌شود.

**چرا الان روی 1.2.0 نصب مستقیم ممکن نیست:** 1.2.0 با کلید debug امضا شده (`CN=Android Debug`) که در runnerِ آن Build ساخته و پس از پایان job از بین رفته است. کلید جدید جانشین آن نمی‌شود. Android فقط وقتی «به‌روزرسانی» را می‌پذیرد که امضا یکی باشد (یا زنجیرهٔ چرخش کلید با امضای کلید قدیمی ساخته شده باشد، که کلید قدیمی را می‌خواهد). پس:
- اگر کلید 1.2.0 بازیابی نشود، **اولین نصب با کلید دائمی نیازمند یک بار حذف 1.2.0 است**. این کار فقط با تأیید صریح مالک انجام می‌شود.
- از آن به بعد، همهٔ انتشارها با همان کلید دائمی امضا می‌شوند و روی هم به‌روز می‌شوند.
- تا آن موقع، برای دیدن اپ بدون حذف 1.2.0 از Build آزمایشی `side_by_side` استفاده کنید.

### سه حالت workflow
| حالت | چطور | امضا | نتیجه |
|---|---|---|---|
| آزمایشی | اجرای دستی با `side_by_side` روشن | debug موقت (عمداً) | `...-test-test-debug-signed.apk` |
| رسمی بدون کلید | اجرای دستی یا push، بدون Secret | debug موقت + هشدار | `...-official-DEBUG-SIGNED-NOT-FOR-RELEASE.apk` |
| رسمی با کلید دائمی | چهار Secret ثبت شده باشند | کلید دائمی | `...-official-release-signed.apk` |

گزینهٔ `require_release_key` (پیش‌فرض خاموش): اگر روشن باشد و Secretها کامل نباشند، Build **شکست می‌خورد** و هرگز به کلید debug برنمی‌گردد. برای انتشار رسمی همیشه آن را روشن کنید.

### راه‌اندازی کلید دائمی (فقط مالک، روی رایانهٔ خودش)
۱. ساخت keystore (رمزها را در چت، Issue، لاگ یا مخزن ننویسید و آن‌ها را بدون `\` و بدون خط جدید انتخاب کنید):
```bash
keytool -genkeypair -v -keystore rayan-release.jks -alias rayan \
  -keyalg RSA -keysize 4096 -validity 10000 \
  -dname "CN=Rayan Garden, OU=Mobile, O=Rayan Garden, L=Amol, ST=Mazandaran, C=IR"
keytool -list -v -keystore rayan-release.jks -alias rayan   # SHA256 را یادداشت کنید
```
۲. از `rayan-release.jks` چند نسخهٔ پشتیبان **آفلاین** بگیرید. اگر این فایل یا رمزهایش گم شود، دیگر نمی‌توان نسخهٔ قابل به‌روزرسانی ساخت.
۳. تبدیل به base64 و ثبت در GitHub (Settings → Secrets and variables → Actions → New repository secret):

| Secret | مقدار |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | خروجی `base64 -w0 rayan-release.jks` (در macOS: `base64 -i rayan-release.jks`) |
| `ANDROID_KEYSTORE_PASSWORD` | رمز keystore |
| `ANDROID_KEY_ALIAS` | `rayan` |
| `ANDROID_KEY_PASSWORD` | رمز کلید |

۴. اولین Build رسمی با `require_release_key` روشن: SHA-256 گواهی در لاگ `apk-cert-sha256.txt` چاپ می‌شود. آن را به‌عنوان **Variable** (نه Secret) با نام `EXPECTED_CERT_SHA256` ثبت کنید تا هر Build بعدی با آن مقایسه شود.
۵. فایل‌های `rayan-release.jks` و `key.properties` فقط روی runner ساخته می‌شوند، با دسترسی ۶۰۰، و در پایان همان job حذف می‌شوند. `.gitignore` هم `*.jks`، `*.keystore`، `*.p12`، `*.pem` و `key.properties` را نادیده می‌گیرد.

سازوکار فنی: `tool/inject_signing.py` به `android/app/build.gradle(.kts)` یک `signingConfigs.release` اضافه می‌کند که مقدارها را از `android/key.properties` می‌خواند. اگر قالب فایل Gradle آن چیزی نباشد که انتظار می‌رود، اسکریپت با خطا متوقف می‌شود و بی‌صدا به کلید debug برنمی‌گردد. پس از Build هم اگر گواهی هنوز `CN=Android Debug` باشد، Build شکست می‌خورد.

## ۴) داده‌های محلی و Migration

| داده | محل | وضعیت ارتقا |
|---|---|---|
| زبان (فارسی/انگلیسی) | `SharedPreferences`، کلید `fa` (در فایل ترجیحات خصوصی اپ با نام `flutter.fa`) | در ارتقای «روی همان امضا» حفظ می‌شود. با حذف و نصب دوباره از بین می‌رود. |
| رزروها | **محلی ذخیره نمی‌شوند.** فقط روی سرور هستند. | کد پیگیری فقط در همان نمایش پس از ثبت دیده می‌شود؛ کاربر باید آن را نگه دارد. |
| اطلاعات کاربر (نام، موبایل) | فقط در حافظهٔ موقت فرم در همان نشست | ذخیره نمی‌شود. |
| نسخهٔ 1.2.0 | هیچ افزونهٔ ذخیره‌سازی نداشت | چیزی برای حفظ نیست. |

نتیجه: **Migration لازم نیست** (فقط یک مقدار bool ساده وجود دارد و با نسخه‌های 1.2.0 تا r3 ناسازگاری ندارد). چیزی هم برای این منظور به اپ اضافه نشد.

قاعدهٔ آینده: اگر نسخه‌ای دادهٔ محلی تازه‌ای اضافه کرد (مثلاً فهرست رزروها)، باید یک کلید `schema_version` داشته باشد و Migration نسخه‌به‌نسخه، افزایشی، تکرارپذیر و بدون حذف داده باشد، همراه با تست قبل از انتشار.

## ۵) سناریوی تست «نصب نسخهٔ جدید روی قبلی» (اجرا نشده)

برای هر انتشار رسمی بعدی، پس از اینکه کلید دائمی در کار است:
۱. نسخهٔ N (امضا شده با کلید دائمی) را نصب کنید؛ زبان را روی انگلیسی بگذارید.
۲. `adb shell dumpsys package com.rayangarden.rayan_garden | grep -E "versionCode|versionName"` را یادداشت کنید.
۳. APK نسخهٔ N+1 (همان کلید، `versionCode` بالاتر) را **بدون حذف** نصب کنید: `adb install -r app.apk`. باید `Success` بدهد.
۴. دوباره `dumpsys`: `versionCode` باید بالا رفته باشد. اپ را باز کنید: زبان باید انگلیسی مانده باشد.
۵. `apksigner verify --print-certs` روی هر دو APK: SHA-256 گواهی باید یکی باشد.
۶. نتیجهٔ منفی مورد انتظار: نصب `versionCode` کمتر یا برابر رد می‌شود (`INSTALL_FAILED_VERSION_DOWNGRADE`)، و نصب با کلید دیگر رد می‌شود (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`) بدون اینکه نسخهٔ نصب‌شده تغییر کند.

**این سناریو در این محیط اجرا نشده**: Android SDK، گوشی یا شبیه‌ساز در دسترس نبود.
