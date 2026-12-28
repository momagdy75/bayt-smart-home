import 'package:bayt/l10n/strings.dart';
import 'package:bayt/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every string exists in both languages', () {
    for (final MapEntry(:key, :value) in Strings.table.entries) {
      expect(value.$1, isNotEmpty, reason: key);
      expect(value.$2, isNotEmpty, reason: key);
    }
  });

  test('Arabic uses Arabic-Indic digits', () {
    expect(const Strings(true).number(-28), '-٢٨');
    expect(const Strings(false).number(-28), '-28');
  });

  testWidgets('switching language flips the layout direction', (tester) async {
    await tester.pumpWidget(const BaytApp());
    TextDirection direction() => Directionality.of(tester.element(find.byType(ListView)));
    expect(find.text('غرفة المعيشة'), findsOneWidget);
    expect(direction(), TextDirection.rtl);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Living room'), findsOneWidget);
    expect(direction(), TextDirection.ltr);
  });
}
