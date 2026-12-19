import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:nova_store/core/di/injection.dart';
import 'package:nova_store/main.dart';

void main() {
  final getIt = GetIt.instance;

  setUp(() async {
    await getIt.reset();
    configureDependencies();
    if (!getIt.isRegistered<Duration>()) {
      getIt.registerSingleton<Duration>(const Duration(seconds: 30));
    }
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(MaterialApp), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });
}
