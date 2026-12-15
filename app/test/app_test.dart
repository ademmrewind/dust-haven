import 'package:dust_haven/game/game_controller.dart';
import 'package:dust_haven/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('oyun açılır, sekmeler arasında gezilir', (tester) async {
    // Telefon boyutunda bir ekran (432 x 960).
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: const DustHavenApp(),
    ));
    await tester.pump();
    expect(find.text('Hepsini topla'), findsWidgets);
    expect(find.text('Bölge 1/30 · Han Kapısı'), findsNothing);

    await tester.tap(find.text('Devriye').first);
    await tester.pump();
    expect(find.text('Bölüm 1'), findsOneWidget);
    expect(find.text('Hızlı diziliş'), findsWidgets);

    await tester.tap(find.text('Kahraman').first);
    await tester.pump();
    expect(find.textContaining('Kahramanlar '), findsWidgets);

    await tester.tap(find.text('Çağrı').first);
    await tester.pump();
    expect(find.text('Kahraman Çağrısı'), findsWidgets);
    expect(prefs.getString(GameController.storageKey), isNotNull);

    // Zamanlayıcıyı durdurmak için ağacı kaldır.
    await tester.pumpWidget(const SizedBox());
  });
}
