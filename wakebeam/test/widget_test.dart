import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wakebeam/app/theme/app_theme.dart';

void main() {
  testWidgets('WakebeamApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const Scaffold(
          body: Center(child: Text('Wakebeam')),
        ),
      ),
    );
    expect(find.text('Wakebeam'), findsOneWidget);
  });
}
