# बैलगाडा जोडी (Bailgada Jodi)

बैलांची जोडीदार-शोधासाठी **फक्त Android** अ‍ॅप. Flutter (ॲप) + Java Spring Boot (मॉड्युलर मोनोलिथ) + PostgreSQL + Flyway + Firebase.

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
export APP_OTP_DEV_MODE=true                 # डेव्ह: OTP सर्व्हर लॉगमध्ये
export APP_ADMIN_MOBILE=9000000000            # पहिले Admin
export APP_ADMIN_PASSWORD='SrongPass@123'
# पर्यायी: Firebase
export FIREBASE_SERVICE_ACCOUNT_PATH=/path/serviceAccountKey.json
# पर्यायी: Google Play पडताळणी
export PLAY_PACKAGE_NAME=com.bailgada.jodi
export PLAY_SERVICE_ACCOUNT_JSON=/path/play-service-account.json

mvn spring-boot:run
```
- Flyway स्क्रीमा स्वतः तयार करते (`src/main/resources/db/migration`).
- Swagger: `http://localhost:8080/swagger-ui.html`
- उत्पादनात HTTPS (रीव्हर्स प्रॉक्सी) + रोज PostgreSQL बॅकअप लावा.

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
| Admin | `POST /api/admin/premium`, `/announcements`, `/competitions`, `GET /reports` |
| सार्वजनिक | `GET /api/public/languages`, `/competitions`, `/privacy-policy` |

## नैतिक मर्यादा
सट्टा, पैज व प्राण्यांवरील क्रूरता निषिद्ध; ॲपमध्ये अशी सुविधा नाही.

## पुढील पायऱ्या (उत्पादनापूर्वी आवश्यक)
- खरा SMS गेटवे (OTP) — `SmsService` ची अंमलबजावणी बदला.
- Firebase `google-services.json`, Play सेवा खाती व खरे प्लॅन आयडी.
- रोज PostgreSQL बॅकअप, लॉग/मॉनिटरिंग, दर-मर्यादा (rate limit).
- एकक व समाकलन चाचण्या; लोड चाचणी.
