import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rihl/core/app_locale.dart';
import 'package:rihl/core/app_theme.dart';
import 'package:rihl/main.dart';

void main() {
  setUp(() {
    AppTheme.useGoogleFonts = false;
    AppLocale.change(const Locale('en'));
  });

  testWidgets('app starts on the role selection screen', (tester) async {
    await tester.pumpWidget(const RihlApp());
    // Let the splash screen finish and open the role selection screen.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Choose your user type to continue'), findsWidgets);
    expect(find.text('Shipper'), findsOneWidget);
    expect(find.text('Carrier'), findsOneWidget);
  });

  testWidgets('language toggle switches to Arabic and RTL', (tester) async {
    await tester.pumpWidget(const RihlApp());
    // Let the splash screen finish and open the role selection screen.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(find.text('اختر نوع المستخدم للمتابعة'), findsWidgets);
    final direction = Directionality.of(tester.element(find.byType(Scaffold)));
    expect(direction, TextDirection.rtl);
  });
}
