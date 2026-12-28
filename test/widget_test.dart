import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:greenlight/core/localization/app_strings.dart';
import 'package:greenlight/data/local_db_service.dart';
import 'package:greenlight/main.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    tempDir = await Directory.systemTemp.createTemp('greenlight_test_');
    await LocalDbService.init(testPath: tempDir.path);
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  testWidgets('GreenLightApp smoke test renders splash and transitions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const GreenLightApp());

    expect(find.text('G'), findsOneWidget);
    expect(find.text('L'), findsOneWidget);

    // Advance past the SplashScreen delayed navigation and fade transition.
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.tr('get_started')), findsOneWidget);
  });
}
