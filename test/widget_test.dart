import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nova_store/core/di/injection.dart';
import 'package:nova_store/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    configureDependencies();
    await tester.pumpWidget(const MyApp());
    expect(find.byType(MaterialApp), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });
}
