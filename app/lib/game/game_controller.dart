import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:haven_rules/haven_rules.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// main() içinde doldurulur.
final prefsProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError());

/// Faz 1: zaman cihaz saatinden gelir. Online sürümde sunucu saati olacak.
final clockProvider = Provider<int Function()>(
  (ref) =>
      () => DateTime.now().millisecondsSinceEpoch,
);

final gameProvider = NotifierProvider<GameController, Game>(GameController.new);

String dayKey(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// Oyun durumunu tutar, her saniye zamanlayıcıları işler ve cihaza kaydeder.
class GameController extends Notifier<Game> {
  static const storageKey = 'dust_haven_state_v1';

  Timer? _timer;
  int _sinceSave = 0;

  /// Açılışta gösterilecek çevrimdışı kazanç raporu.
  OfflineReport? pendingReport;

  int now() => ref.read(clockProvider)();

  @override
  Game build() {
    final prefs = ref.read(prefsProvider);
    final t = now();
    GameState? s;
    final raw = prefs.getString(storageKey);
    if (raw != null) {
      try {
        s = GameState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        s = null; // bozuk kayıt: yeni oyun
      }
    }
    final game = Game(s ?? GameState.initial(t));
    if (s != null) {
      final rep = game.openSession(t);
      if (rep.awaySeconds >= 300 && !rep.gained.isEmpty) pendingReport = rep;
    } else {
      game.quickFormation();
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
    ref.onDispose(() => _timer?.cancel());
    _save(game);
    return game;
  }

  @override
  bool updateShouldNotify(Game previous, Game next) => true;

  void _onTick() {
    state.tick(now());
    _sinceSave++;
    if (_sinceSave >= 10) _save(state);
    state = state;
  }

  void _save(Game g) {
    _sinceSave = 0;
    ref.read(prefsProvider).setString(storageKey, jsonEncode(g.state.toJson()));
  }

  /// Bir komutu çalıştırır; kural hatasını mesaj olarak döndürür.
  String? run(void Function(Game g, int now) action) {
    try {
      action(state, now());
      state.touch(now());
      _save(state);
      state = state;
      return null;
    } on RuleError catch (e) {
      return e.message;
    }
  }

  /// Uygulama öne gelince: çevrimdışı birikeni toplar.
  OfflineReport? resume() {
    final rep = state.openSession(now());
    _save(state);
    state = state;
    return rep.awaySeconds >= 300 && !rep.gained.isEmpty ? rep : null;
  }

  void pause() {
    state.touch(now());
    _save(state);
  }

  /// Geliştirme: kaydı silip yeni oyun başlatır.
  void resetGame() {
    final t = now();
    final g = Game(GameState.initial(t))..quickFormation();
    _save(g);
    state = g;
  }

  /// Geliştirme: kaynak ve Akik ekler (yalnız test için).
  void devGrant() {
    state.state.resources += const Bag({
      Res.water: 50000,
      Res.food: 50000,
      Res.scrap: 50000,
      Res.fuel: 20000,
      Res.gems: 5000,
      Res.seals: 10,
    });
    _save(state);
    state = state;
  }
}
