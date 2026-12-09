# WorkLife Calendar — تقويم الشغل

تقويم عربي (RTL) بيعرض الشهر والسنة، وبيتابع نشاطك وإحصائياته. التطبيق كله صفحة HTML واحدة بتشتغل جوّه WebView على أندرويد، شغال أوفلاين بالكامل: مفيش صلاحية إنترنت خالص، والبيانات بتتحفظ على التليفون نفسه.

## التنزيل والتثبيت

1. نزّل `worklife-calendar.apk` من صفحة [Releases](../../releases).
2. افتح الملف، ولو اتطلب منك اسمح بالتثبيت من مصدر غير معروف.
3. اضغط **تثبيت**، ولو ظهر تحذير Play Protect اختار **Install anyway**.

## مهم جدًا عن بياناتك

- البيانات محفوظة على تليفونك بس.
- **متسمحش التطبيق قبل أي تحديث.** التحديث بيتثبت فوق القديم وبياناتك بتفضل زي ما هي، لكن المسح بيمسح كل حاجة.
- مفيش نسخة احتياطية تلقائية في النسخة دي.

## إيه اللي بيعمله

- عرض الشهر والسنة بالعربي، من اليمين للشمال.
- تسجيل نشاط اليوم وإحصائيات.
- وضع ليلي بيتبع إعداد التليفون.
- من غير إنترنت ومن غير أي صلاحية على الجهاز.

## البناء من المصدر

محتاج JDK 17 و Android SDK فيه build-tools و platform 33:

```bash
ANDROID_HOME=$HOME/Android/Sdk bash build.sh
```

التوقيع: أندرويد مش بيقبل تحديث إلا لو متوقّع بنفس المفتاح القديم، فالمفتاح مش موجود في الريبو. لو عندك مفتاحك:

```bash
ANDROID_HOME=$HOME/Android/Sdk KEYSTORE=worklife.keystore KS_ALIAS=worklife KS_PASS=... bash build.sh
```

من غير مفتاح السكربت بيطلع APK غير موقّع.

### ملفات المشروع

| الملف | إيه ده |
|---|---|
| `assets/index.html` | التطبيق كله: الواجهة والمنطق في ملف واحد |
| `src/com/amr/worklife/MainActivity.java` | شاشة أندرويد: WebView |
| `res/values/styles.xml` | ثيم الشاشة |
| `res/drawable/ic_launcher.xml` | الأيقونة |
| `build.sh` | بناء APK من غير Gradle |

## English

An Arabic, right-to-left work/life calendar for Android with month and year views, daily activity tracking and statistics. The whole app is one HTML page inside a WebView: fully offline, no internet permission, and everything is stored on the device. Install the APK from Releases. Never uninstall before an update, that deletes the saved data.

Build with `bash build.sh` (JDK 17 + Android SDK build-tools + platform 33).

## License

MIT
