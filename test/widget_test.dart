import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hit_gatepass/main.dart';
import 'package:hit_gatepass/services/storage_service.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Mock SharedPreferences values before initializing
    SharedPreferences.setMockInitialValues({});
    
    final storageService = await StorageService.init();

    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp(storageService: storageService));
    await tester.pumpAndSettle();

    // Verify that the login screen details are shown
    expect(find.text('HIT AssetGuard'), findsOneWidget);
    expect(find.text('Campus Asset Security System'), findsOneWidget);
    expect(find.text('Continue as Demo Guard'), findsOneWidget);
  });
}
