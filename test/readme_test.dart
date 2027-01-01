import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seed_ui/seed_ui.dart';

import 'readme/first_app.dart' as first;
import 'readme/themed_app.dart' as themed;

// The README's first examples are what a newcomer pastes into an empty project.
// They live as files of their own, so they are compiled and run, and the README
// has to show them word for word.
void main() {
  for (final name in ['first_app', 'themed_app']) {
    test('the README shows $name.dart as it is', () {
      final code = File('test/readme/$name.dart').readAsStringSync();
      expect(
        File('README.md').readAsStringSync(),
        contains('```dart\n$code```'),
      );
    });
  }

  testWidgets('the first example runs with nothing set up', (tester) async {
    await tester.pumpWidget(const first.MyApp());
    await tester.tap(find.text('Hello'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the second themes the kit and shows a message', (tester) async {
    await tester.pumpWidget(const themed.MyApp());
    final context = tester.element(find.text('Save'));
    expect(
      ConfigProvider.of(context).token.seed.colorPrimary,
      const Color(0xFF722ED1),
    );

    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Saved'), findsOneWidget);

    // Let the message go, so no timer outlives the test.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
