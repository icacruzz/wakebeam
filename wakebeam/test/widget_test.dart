import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wakebeam/app/app.dart';

void main() {
  testWidgets('WakebeamApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const WakebeamApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
