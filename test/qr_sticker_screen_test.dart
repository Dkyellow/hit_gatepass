import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hit_gatepass/models/asset.dart';
import 'package:hit_gatepass/screens/qr_sticker_screen.dart';
import 'package:hit_gatepass/services/storage_service.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('QrStickerScreen renders a real QR code', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storageService = await StorageService.init();
    final asset = Asset(
      id: 'HIT-LAP-2026-004821',
      ownerName: 'Leslie Sarai',
      institutionalId: 'HIT2023XXXX',
      phoneNumber: '+263 77 123 4567',
      type: AssetType.laptop,
      brand: 'HP',
      model: 'EliteBook 850 G8',
      serialNumber: 'SN850G8001',
      productNumber: 'PN850G8',
      colour: 'Silver',
      description: 'Demo asset',
      registrationDate: '10 August 2026',
      status: AssetStatus.active,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: QrStickerScreen(asset: asset, storageService: storageService),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(QrImageView), findsOneWidget);
  });
}
