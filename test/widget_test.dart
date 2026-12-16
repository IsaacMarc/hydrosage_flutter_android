import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosage_app/main.dart';
import 'package:hydrosage_app/models/almanac_models.dart';
import 'package:hydrosage_app/providers/crop_provider.dart';
import 'package:hydrosage_app/providers/diagnostics_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('HydroSageApp renders 6-tab navigation and Almanac on 360px viewport',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const HydroSageApp());
    expect(find.byType(HydroSageApp), findsOneWidget);
    expect(find.text('HydroSage'), findsOneWidget);
    expect(find.text('Almanac'), findsOneWidget);

    // Navigate to Controls and ensure no overflow
    await tester.tap(find.text('Controls'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Mamdani Fuzzy-PID Auto Mode'), findsOneWidget);

    // Navigate to Almanac and test search & 3D IoT tab
    await tester.tap(find.text('Almanac'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('HydroSage Almanac'), findsOneWidget);

    await tester.tap(find.text('3D IoT & System'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('3D NFT Hydroponic Rack'), findsOneWidget);
  });

  test('AlmanacCatalog includes plants, diseases, deficiencies, tips, and 3D IoT parts', () {
    expect(
      AlmanacCatalog.entries.where((e) => e.category == AlmanacCategory.leafyGreens).length,
      7,
    );
    expect(
      AlmanacCatalog.entries.any((e) => e.category == AlmanacCategory.diseases),
      isTrue,
    );
    expect(
      AlmanacCatalog.entries.any((e) => e.category == AlmanacCategory.deficiencies),
      isTrue,
    );
    expect(
      AlmanacCatalog.entries.any((e) => e.category == AlmanacCategory.hydroponicTips),
      isTrue,
    );
    expect(AlmanacCatalog.iotComponents.length, greaterThanOrEqualTo(6));
  });

  test('CropProvider supports day updates, batch editing, and adding batches', () {
    final provider = CropProvider();
    provider.setCurrentDay(24);
    expect(provider.currentDay, 24);

    provider.updateBatch(
      batchId: provider.activeBatch.id,
      batchName: 'Batch 1 Edited',
      channelLabel: 'NFT Channel Z',
      cropId: 'spinach',
      currentDay: 14,
      plantCount: 20,
    );
    expect(provider.activeBatch.batchName, 'Batch 1 Edited');
    expect(provider.activeCrop.id, 'spinach');
    expect(provider.currentDay, 14);

    provider.addBatch(
      batchName: 'Batch 4',
      channelLabel: 'NFT Channel D',
      cropId: 'kale',
      currentDay: 5,
      plantCount: 10,
    );
    expect(provider.batches.length, 4);
    expect(provider.activeCrop.id, 'kale');
    expect(provider.currentDay, 5);
  });

  test('DiagnosticsProvider saves scan records with timestamp', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final diag = DiagnosticsProvider();
    await diag.saveCurrentScan(batchLabel: 'Batch 1', cropName: 'Bok Choy');
    expect(diag.recentScans.length, 1);
    expect(diag.recentScans.first.cropName, 'Bok Choy');
    expect(diag.recentScans.first.conditionLabel, 'Healthy Leaf');
  });
}
