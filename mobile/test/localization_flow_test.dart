import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bailgada_jodi/app.dart';
import 'package:bailgada_jodi/providers/app_state.dart';
import 'package:bailgada_jodi/services/secure_store.dart';

/// भाषा बदलल्यावर स्क्रीन बांधताना काहीही अपवाद (exception) होत नाही
/// आणि लॉगिन स्क्रीन व्यवस्थित दिसते — हे सुनिश्चित करणारी चाचणी.
/// (हेच पूर्वी "पडदा काळा होणे" बगचे मूळ होते.)
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('पहिलं पान लॉगिन असते व भाषा बदलल्यावर क्रॅश होत नाही', (tester) async {
    final state = AppState(SecureStore());
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const BailgadaJodiApp(),
      ),
    );

    // पहिलं पान = लॉगिन (मराठी), भाषा निवड पहिली नाही.
    expect(find.text('भाषा निवडा / भाषा चुनें / Choose Language'), findsNothing);
    expect(find.text('लॉगिन'), findsOneWidget);

    // मराठी -> हिंदी -> इंग्रजी असे बदल करून पाहा.
    for (final code in ['hi', 'en', 'mr']) {
      await state.chooseLanguage(code);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull,
          reason: 'भाषा $code बदलल्यावर अपवाद झाला');
    }

    // इंग्रजीत लॉगिन बटण दिसावे.
    await state.chooseLanguage('en');
    await tester.pumpAndSettle();
    expect(find.text('Login'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('हार्डकोडेड Admin लॉगिन → मुख्यपृष्ठ व पुन्हा उघडल्यावर लॉगिन टिकते',
      (tester) async {
    final state = AppState(SecureStore());
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const BailgadaJodiApp(),
      ),
    );

    // सुरुवातीला लॉगिन स्क्रीन.
    expect(find.text('लॉगिन'), findsOneWidget);

    // हार्डकोडेड Admin क्रमांक + पासवर्डने लॉगिन.
    await state.login(AppState.adminMobile, AppState.adminPassword);
    await tester.pumpAndSettle();

    expect(state.loggedIn, isTrue);
    expect(state.role, 'ADMIN');
    // लॉगिननंतर थेट मुख्यपृष्ठ (लॉगिन स्क्रीन नाही).
    expect(find.text('लॉगिन'), findsNothing);
    expect(find.text('बैलगाडा जोडी'), findsWidgets);
    expect(tester.takeException(), isNull);

    // स्थिती जतन: नवीन AppState (ॲप पुन्हा उघडल्यासारखे) — लॉगिन टिकावे.
    final reopened = AppState(SecureStore());
    await reopened.bootstrap();
    expect(reopened.loggedIn, isTrue);
    expect(reopened.role, 'ADMIN');
  });
}
