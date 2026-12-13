import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:disaster_survival_guide/features/home/home_screen.dart';

void main() {
  testWidgets('Emergency action appears on a small phone', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Need help right now?'), findsOneWidget);
    expect(find.text('OPEN EMERGENCY HELP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Emergency action appears on a wide tablet', (tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('OPEN EMERGENCY HELP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
