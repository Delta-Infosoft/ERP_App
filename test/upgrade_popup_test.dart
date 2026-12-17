import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:erp_app/common/upgrade/force_update_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upgrader/upgrader.dart';
import 'package:version/version.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'erp_app',
      packageName: 'com.deltainfosoft.erp_app',
      version: '1.0.5',
      buildNumber: '1',
      buildSignature: '',
    );
    AppBrand.testFontFamily = 'Inter';
  });

  Future<void> pumpGate(
    WidgetTester tester,
    String storeVersion,
    Size size,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final upgrader = Upgrader(
      durationUntilAlertAgain: Duration.zero,
      upgraderOS: MockUpgraderOS(android: true),
      storeController: UpgraderStoreController(
        onAndroid: () => FakeUpgraderStore(storeVersion),
        oniOS: () => FakeUpgraderStore(storeVersion),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            ForceUpdateGate(upgrader: upgrader, child: child!),
        home: const Scaffold(body: Text('home')),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  for (final size in const [Size(300, 500), Size(393, 852), Size(852, 393)]) {
    testWidgets('newer store version blocks the app at $size', (tester) async {
      await pumpGate(tester, '9.9.9', size);
      expect(find.text('Update required'), findsOneWidget);
      expect(find.text('Update now'), findsOneWidget);
      expect(find.text('Installed'), findsNothing);
      expect(find.text('Available'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('same version shows no popup', (tester) async {
    await pumpGate(tester, '1.0.5', const Size(393, 852));
    expect(find.text('Update required'), findsNothing);
  });
}

/// Pretends the store serves [version].
class FakeUpgraderStore extends UpgraderStore {
  FakeUpgraderStore(this.version);

  final String version;

  @override
  Future<UpgraderVersionInfo> getVersionInfo({
    required UpgraderState state,
    required Version installedVersion,
    required String? country,
    required String? language,
  }) async {
    final storeVersion = Version.parse(version);
    return UpgraderVersionInfo(
      installedVersion: installedVersion,
      appStoreListingURL:
          'https://play.google.com/store/apps/details?id=${state.packageInfo?.packageName}',
      appStoreVersion: storeVersion,
      isCriticalUpdate: true,
      minAppVersion: storeVersion,
    );
  }
}
