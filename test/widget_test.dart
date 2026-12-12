import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_car_installment_app/main.dart';
import 'package:flutter_car_installment_app/views/car_input_ui.dart';
import 'package:flutter_car_installment_app/views/splash_screen_ui.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets('Splash leads to the calculator after three seconds', (
    tester,
  ) async {
    await tester.pumpWidget(const FlutterCarInstallmentApp());
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(SplashScreenUi), findsOneWidget);
    expect(find.byType(CarInputUi), findsNothing);
    expect(
      tester.getCenter(find.byType(Image)).dx,
      tester.getCenter(find.byType(Scaffold)).dx,
    );

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    final form = find.byType(CarInputUi);
    expect(find.byType(SplashScreenUi), findsNothing);
    expect(Navigator.of(tester.element(form)).canPop(), isFalse);
  });

  testWidgets('Calculator validates, calculates the Figma example and resets', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const FlutterCarInstallmentApp());
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    final calculate = find.text('คำนวณ');
    final fields = find.byType(TextField);
    await tester.ensureVisible(calculate);
    await tester.tap(calculate);
    await tester.pumpAndSettle();
    expect(find.text('กรุณาป้อนราคารถ'), findsOneWidget);

    await tester.enterText(fields.at(0), '1,345,000');
    await tester.enterText(fields.at(1), '25');
    await tester.enterText(fields.at(2), '2.33');
    await tester.tap(find.text('72'));
    await tester.ensureVisible(calculate);
    await tester.tap(calculate);
    await tester.pumpAndSettle();

    expect(find.text('15969.07'), findsOneWidget);
    expect(find.text('บาท/เดือน').hitTestable(), findsOneWidget);

    await tester.tap(find.text('ยกเลิก'));
    await tester.pumpAndSettle();
    expect(find.text('ผลค่างวดรถ'), findsNothing);
    for (final field in tester.widgetList<TextField>(fields)) {
      expect(field.controller!.text, isEmpty);
    }

    await tester.enterText(fields.at(0), '240000');
    await tester.enterText(fields.at(1), '0');
    await tester.enterText(fields.at(2), '0');
    await tester.ensureVisible(calculate);
    await tester.tap(calculate);
    await tester.pumpAndSettle();
    expect(find.text('10000.00'), findsOneWidget);
  });
}
