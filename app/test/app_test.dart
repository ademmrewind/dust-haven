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
    expect(find.text('Hepsini topla'), findsOneWidget);
    expect(find.text('Avlu 1'), findsOneWidget);

    await tester.tap(find.text('Devriye'));
    await tester.pump();
    expect(find.text('Bölüm 1'), findsOneWidget);
    expect(find.text('Hızlı diziliş'), findsOneWidget);

    await tester.tap(find.text('Kahraman'));
    await tester.pump();
    expect(find.textContaining('Kahramanlar ('), findsOneWidget);

    await tester.tap(find.text('Çağrı'));
    await tester.pump();
    expect(find.text('Telsiz Çağrısı'), findsOneWidget);
    expect(prefs.getString(GameController.storageKey), isNotNull);

    // Zamanlayıcıyı durdurmak için ağacı kaldır.
    await tester.pumpWidget(const SizedBox());
  });
}
