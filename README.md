# बैलगाडा जोडी (Bailgada Jodi)

बैलांची जोडीदार-शोधासाठी **फक्त Android** अ‍ॅप. Flutter (ॲप) + Java Spring Boot (मॉड्युलर मोनोलिथ) + PostgreSQL 16 + Flyway + Firebase.

## रचना
```
bailgada-jodi/
├─ backend/    # Spring Boot प्रोजेक्ट (Java 17)
├─ mobile/     # Flutter अँड्रॉइड अ‍ॅप
└─ docker-compose.yml   # स्थानिक PostgreSQL
```

## १. बॅकएंड चालवणे

```bash
cd backend
# PostgreSQL सुरू करा
docker compose -f ../docker-compose.yml up -d

# गुप्त माहिती env वरून (कोडमध्ये ठेवू नका)
export DB_URL=jdbc:postgresql://localhost:5432/bailgada
export DB_USER=bailgada
export DB_PASSWORD=change-me
export APP_JWT_SECRET="$(openssl rand -base64 48)"
export APP_OTP_DEV_MODE=true                 # डेव्ह: OTP सर्व्हर लॉगमध्ये (SMS गेटवे नको)
# पहिले Admin — डिफॉल्ट हार्डकोडेड: 7774998824 / Shirke@96 (ॲपमधील Admin लॉगिनशी जुळते)
export APP_ADMIN_MOBILE=7774998824
export APP_ADMIN_PASSWORD='Shirke@96'

mvn spring-boot:run
```

> **टीप:** स्थानिक चाचणीसाठी वरील ब्लॉक पुरेसा आहे. खरा SMS गेटवे, Firebase, Play पडताळणी वगैरे
> फक्त उत्पादनासाठी लागतात — ते खालील "उत्पादन सेटिंग्ज" मध्ये आहेत.

#### उत्पादन सेटिंग्ज (स्थानिक चाचणीसाठी आवश्यक नाही)
```bash
export APP_OTP_DEV_MODE=false
export APP_SMS_PROVIDER=fast2sms          # generic | fast2sms
# --- Fast2SMS (भारत — स्वस्त OTP) ---
export APP_SMS_API_KEY=xxxxxxxx           # Fast2SMS खात्यातील Authorization Key
export APP_SMS_ROUTE=otp                  # "otp" = तयार टेम्पलेट "Your OTP: {#var#}"
# --- किंवा सर्वसाधारण HTTP गेटवे (provider=generic) ---
export APP_SMS_URL=https://sms-gateway.example.com/api/send
export APP_SMS_SENDER=BAILGADA
export APP_SMS_TEMPLATE='तुमचा बैलगाडा जोडी OTP: %s'
export APP_OTP_MAX_PER_WINDOW=5               # दर-मर्यादा: 15 मिनिटांत जास्तीत जास्त OTP
export APP_OTP_WINDOW_MINUTES=15
export FIREBASE_SERVICE_ACCOUNT_PATH=/path/serviceAccountKey.json
export PLAY_PACKAGE_NAME=com.bailgada.jodi
export PLAY_SERVICE_ACCOUNT_JSON=/path/play-service-account.json
```

डेटा कुठे साठतो हे तपासण्यासाठी:
```bash
docker exec -it bailgada-db psql -U bailgada -d bailgada -c "\dt"   # टेबल्स
```
डेटा `bailgada_pgdata` या Docker volume मध्ये टिकतो (कंटेनर पुन्हा सुरू केल्यावरही).
- Flyway स्कीमा स्वतः तयार करते (`src/main/resources/db/migration`).
- Swagger: `http://localhost:8080/swagger-ui.html`
- Health/मॉनिटरिंग: `http://localhost:8080/actuator/health`, `/actuator/info`
- उत्पादनात HTTPS (रीव्हर्स प्रॉक्सी) + रोज PostgreSQL बॅकअप लावा.

### डोकर
```bash
docker build -t bailgada-backend ./backend
docker run -p 8080:8080 -e DB_URL=jdbc:postgresql://host:5432/bailgada \
  -e DB_USER=bailgada -e DB_PASSWORD=change-me -e APP_JWT_SECRET=... bailgada-backend
```

### क्लाउडवर तैनाती — Railway (बॅकएंड) + Neon (PostgreSQL)

खर्च **$0** (दोन्ही मोफत मर्यादेत). Railway बॅकएंड चालवते, Neon PostgreSQL देते.

**अ) Neon मध्ये डेटाबेस**
1. [neon.com](https://neon.com) ला GitHub ने साइन इन → **New Project** → PostgreSQL 17.
2. डॅशबोर्डवरून **Connection string** कॉपी करा, उदा. `postgresql://user:pass@ep-xxx.aws.neon.tech/neondb?sslmode=require`.

**ब) Railway वर बॅकएंड**
1. [railway.com](https://railway.com) → GitHub ने साइन इन → **New Project → Deploy from GitHub repo** → `shirke-lab/bailgada-jodi`.
2. सेवा → **Settings → Root Directory** = `backend` (म्हणजे `backend/Dockerfile` वापरला जाईल).
3. **Variables** टॅबमध्ये खालील टाका:

| नाव | मूल्य |
|---|---|
| `SERVER_PORT` | `${{PORT}}` |
| `DB_URL` | `jdbc:postgresql://<neon-host>/<db>?sslmode=require` |
| `DB_USER` | `<neon-user>` |
| `DB_PASSWORD` | `<neon-password>` |
| `APP_JWT_SECRET` | ४८ बाइट रँडम (उदा. `openssl rand -base64 48`) |
| `APP_OTP_DEV_MODE` | `true` (चाचणीसाठी) / `false` (खरा SMS) |
| `APP_SMS_PROVIDER` | `fast2sms` (खरा SMS साठी) — `false` असेल तरच लागते |
| `APP_SMS_API_KEY` | Fast2SMS खात्यातील Authorization Key |
| `APP_SMS_ROUTE` | `otp` |
| `APP_ADMIN_MOBILE` | `7774998824` |
| `APP_ADMIN_PASSWORD` | `Shirke@96` |

> **महत्त्वाचे:** `APP_OTP_DEV_MODE` चे मूल्य **नेमके** `true` किंवा `false` असावे (कोट्स/मोकळी जागा नको).
> `false` ठेवल्यास `APP_SMS_PROVIDER` सह `APP_SMS_API_KEY` देणे आवश्यक, नाहीतर OTP पाठवता येणार नाही.

4. **Deploy** → लॉगमध्ये Flyway migrations दिसतील (टेबल्स तयार + Admin नोंद). `railway.json` मुळे healthcheck `/actuator/health` वापरला जातो.
5. **Settings → Networking → Generate Domain** → मिळेल `https://xxxx.up.railway.app`.

> **टीप (फोटो):** Railway चे फाइलसिस्टम तात्पुरते असते. बैलांचे फोटो टिकवायचे असल्यास Railway वर
> एक **Volume** जोडून `APP_STORAGE_DIR=/data/uploads` सेट करा.

**क) ॲप त्या सर्व्हरकडे वळवा**
GitHub repo → **Settings → Secrets and variables → Actions → Variables** मध्ये नवा variable:
```
API_BASE = https://xxxx.up.railway.app
```
पुढील APK बिल्ड (workflow) आपोआप तो पत्ता वापरेल. हाताने बिल्डसाठी:
```bash
flutter build apk --release --dart-define=API_BASE=https://xxxx.up.railway.app
```

## २. अँड्रॉइड अ‍ॅप चालवणे

```bash
cd mobile
flutter create .        # android/ वगैरे प्लॅटफॉर्म फोल्डर तयार होतात (lib/ जपले जाते)
flutter pub get
# AndroidManifest मध्ये INTERNET + CAMERA परवानगी + BILLING जोडा (see खाली)
# Firebase: google-services.json android/app/ मध्ये ठेवा
flutter run --dart-define=API_BASE=http://10.0.2.2:8080
```
- एम्युलेटरसाठी API_BASE = `http://10.0.2.2:8080` (होस्ट मशीनचा localhost).
- खऱ्या डिव्हाइससाठी तुमचा सर्व्हरचा HTTPS पत्ता द्या.

### AndroidManifest परवानग्या (`android/app/src/main/AndroidManifest.xml`)
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission com.android.vending.BILLING/>
```

## ३. Firebase (नोटिफिकेशन + ॲनालिटिक्स)
1. Firebase प्रोजेक्ट तयार करा; Android अ‍ॅप (पॅकेज `com.bailgada.jodi`) जोडा.
2. `google-services.json` → `mobile/android/app/`.
3. Firebase Admin SDK सेवा खाते JSON → बॅकएंडला `FIREBASE_SERVICE_ACCOUNT_PATH` ने द्या.
4. `flutterfire configure` चालवून `firebase_options.dart` तयार करू शकता.

## ४. Google Play Billing
1. Play Console मध्ये प्लॅन कोडशी जुळणारी उत्पादने तयार करा (`MONTHLY`, `QUARTERLY`, `YEARLY`).
2. Play Developer API सेवा खाते तयार करून बॅकएंडला द्या.
3. क्लायंट खरेदीनंतर `POST /api/billing/verify` ला `purchaseToken` पाठवतो; सर्व्हर Google कडून पडताळूनच प्रीमियम देतो.

## गोपनीयता नियम (सर्व्हरवर लागू)
- **सदस्यता-पूर्वी** `/api/matching/deck` फक्त फोटो, वय, रंग, बाजू, प्रकार, **अंदाजे** अंतर परत करते.
- नाव, नंबर, पत्ता, नेमके ठिकाण सर्व्हर **पाठवतच नाही** (DTO स्तरावर वगळलेले).
- **सदस्यता-नंतर** व मालकाच्या संमतीनंतरच (`showNumber=true`) क्रमांक व संपूर्ण तपशील मिळतो.
- अ‍ॅडमिन रोल नोंदणीतून निवडता येत नाही; मालकी व भूमिका सर्व्हरवर तपासली जाते.

## मुख्य API
| क्षेत्र | एंडपॉइंट |
|---|---|
| प्रमाणीकरण | `POST /api/auth/otp`, `/register`, `/login`, `/reset-password`, `/refresh` |
| प्रोफाइल | `GET/PUT /api/users/me`, `PUT /me/language`, `POST /me/fcm-token`, `DELETE /me` |
| बैल | `POST/PUT /api/bulls`, `GET /api/bulls/mine`, `POST /api/bulls/{id}/photos` |
| जोडीदार | `GET /api/matching/deck`, `POST /swipe`, `GET /matches`, `POST /contact/{id}`, `GET/PUT /preference` |
| सदस्यता | `GET /api/billing/plans`, `/status`, `POST /verify` |
| खरेदी-विक्री | `GET /api/sales`, `GET /sales/mine`, `GET /sales/{id}`, `POST /sales`, `DELETE /sales/{id}`, `POST /sales/{id}/sold?sold=` |
| Admin | `POST /api/admin/premium`, `DELETE /premium/{userId}`, `/announcements`, `/competitions`, `GET/POST /api/admin/plans`, `PUT /plans/{id}` |
| Admin व्यवस्थापन | `GET /api/admin/reports`, `/users`, `/contact-logs`, `POST /users/{id}/block` |
| Admin विक्री मंजुरी | `GET /api/admin/sales?status=`, `POST /sales/{id}/approval` |
| तक्रार | `POST /api/reports` (युजर) · `GET/POST /api/admin/user-reports` (Admin) |
| सार्वजनिक | `GET /api/public/languages`, `/competitions`, `/announcements`, `/app-update`, `/privacy-policy`, `/terms` |

## भाषा
ॲप **मराठी, हिंदी, इंग्रजी व ७ इतर भारतीय भाषा** (तमिळ, तेलुगू, कन्नड, गुजराती, बंगाली, पंजाबी, मल्याळम) समर्थित करते.
निवड सेटिंग्जमधून बदलता येते; अनुवाद नसलेल्या ठिकाणी इंग्रजीकडे परत येते (`AppLocalizations.supportedLocales`).

## खरेदी-विक्री व गोपनीयता
- सर्वांना फक्त फोटो, किंमत, वय, प्रकार (`SaleCardDto`).
- सब्सक्राइबर/मालकालाच नाव, नंबर, पत्ता, रस्ता, नेमके ठिकाण (`SaleDetailDto`).
- ॲपमधून बैलाचे पैसे घेतले जात नाहीत; "विकला गेला" नोंदणी सुविधा.
- सबस्क्रिप्शनपूर्वी नाव/नंबर/पत्ता/नेमके ठिकाण सर्व्हर पाठवत नाही (DTO स्तरावर वगळलेले).

## CI (GitHub Actions)
`.github/workflows/ci.yml` — प्रत्येक push/PR वर बॅकएंड `mvn verify` व मोबाइल `flutter analyze` चालते.

## चाचण्या
```bash
cd backend && mvn test
```

## नैतिक मर्यादा
सट्टा, पैज व प्राण्यांवरील क्रूरता निषिद्ध; ॲपमध्ये अशी सुविधा नाही.

## पूर्ण झालेली सुविधा
- ~~खरा SMS गेटवे (OTP)~~ ✅ `HttpSmsService` (env-आधारित) + OTP दर-मर्यादा.
- ~~लॉग/मॉनिटरिंग व दर-मर्यादा~~ ✅ Spring Actuator (health/info) + OTP rate limit.
- ~~एकक चाचण्या~~ ✅ `mvn test` (JwtService, BullMapper/गोपनीयता, अंतर).
- ~~खरेदी-विक्री~~ ✅ दोन-स्तरीय DTO (कार्ड/तपशील), Admin मंजुरी, "विकला गेला".
- ~~बहुभाषा~~ ✅ १० भारतीय भाषा, सेटिंग्जमधून बदल.
- ~~अॅप अपडेट तपासणी~~ ✅ `GET /api/public/app-update`.
- ~~Admin पॅनेल~~ ✅ अहवाल, युजर/ब्लॉक, विक्री मंजुरी, तक्रारी, प्लॅन, संपर्क अहवाल.

## उत्पादनापूर्वी अजून आवश्यक
- Firebase `google-services.json`, Play सेवा खाती व खरे प्लॅन/उत्पादन आयडी (Play Console).
- रोज PostgreSQL बॅकअप; लोड व समाकलन चाचणी.
