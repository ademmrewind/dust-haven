import 'dart:math' as math;

import 'heroes.dart';
import 'rng.dart';

enum Side { player, enemy }

/// Savaştaki bir birim (kahraman ya da düşman).
class Unit {
  Unit({
    required this.side,
    required this.slot,
    required this.name,
    required this.cls,
    required StatBlock stats,
    this.heroId,
  })  : maxHp = stats.hp,
        hp = stats.hp,
        atk = stats.atk,
        def = stats.def,
        spd = stats.spd;

  final Side side;

  /// 0–1 ön sıra, 2–4 arka sıra.
  final int slot;
  final String name;
  final HeroClass cls;
  final String? heroId;
  final int maxHp;
  final int atk, def, spd;

  int hp;
  int energy = 0;
  int tauntRounds = 0;
  int defDownRounds = 0;

  bool get alive => hp > 0;
  bool get front => slot < 2;
  bool get ultReady => energy >= Battle.energyMax;
  int get power => maxHp ~/ 10 + atk + def;

  int get effectiveDef => defDownRounds > 0 ? def * 7 ~/ 10 : def;
}

enum EventKind { round, attack, ultimate, heal, death, end }

class Hit {
  const Hit(this.target, this.amount, {this.crit = false, this.heal = false});
  final int target;
  final int amount;
  final bool crit;
  final bool heal;
}

/// Tekrar oynatma için tek bir olay.
class BattleEvent {
  const BattleEvent(this.kind, {this.actor = -1, this.hits = const [], this.round = 0});
  final EventKind kind;
  final int actor;
  final List<Hit> hits;
  final int round;
}

class BattleResult {
  const BattleResult({required this.won, required this.stars, required this.rounds});
  final bool won;

  /// 0: kaybetti; 1: kazandı; 2: hiç kahraman kaybetmedi; 3: ayrıca 10 turdan önce bitirdi.
  final int stars;
  final int rounds;
}

/// Tur tabanlı, deterministik otomatik savaş (GDD §6.4).
///
/// Arayüz [step] ile adım adım ilerletir; oyuncu tarafında elle oynarken
/// ultimate yetenekler [requestUltimate] ile sıraya alınır.
class Battle {
  Battle({
    required List<Unit> player,
    required List<Unit> enemy,
    required int seed,
    this.autoPlayer = false,
  })  : units = [...player, ...enemy],
        _rng = Rng(seed);

  static const energyMax = 1000;
  static const maxRounds = 20;

  final List<Unit> units;
  final Rng _rng;

  /// `true` ise oyuncunun kahramanları da ultimate'i kendiliğinden kullanır.
  bool autoPlayer;

  int round = 0;
  final List<int> _order = [];
  int _cursor = 0;
  final Set<int> _ultRequests = {};
  BattleResult? result;

  bool get finished => result != null;

  Iterable<int> _alive(Side s) sync* {
    for (var i = 0; i < units.length; i++) {
      if (units[i].side == s && units[i].alive) yield i;
    }
  }

  /// Oyuncu, enerjisi dolu bir kahramanın ultimate'ini sıradaki hamlesine bağlar.
  void requestUltimate(int index) {
    final u = units[index];
    if (u.side == Side.player && u.alive && u.ultReady) _ultRequests.add(index);
  }

  bool isUltRequested(int index) => _ultRequests.contains(index);

  void _startRound(List<BattleEvent> out) {
    round++;
    for (final u in units) {
      if (u.tauntRounds > 0) u.tauntRounds--;
      if (u.defDownRounds > 0) u.defDownRounds--;
    }
    final alive = [
      for (var i = 0; i < units.length; i++)
        if (units[i].alive) i,
    ];
    alive.sort((a, b) {
      final ua = units[a], ub = units[b];
      if (ua.spd != ub.spd) return ub.spd - ua.spd;
      if (ua.side != ub.side) return ua.side.index - ub.side.index;
      return ua.slot - ub.slot;
    });
    _order
      ..clear()
      ..addAll(alive);
    _cursor = 0;
    out.add(BattleEvent(EventKind.round, round: round));
  }

  /// Bir sonraki birimin hamlesini oynatır ve oluşan olayları döndürür.
  List<BattleEvent> step() {
    final out = <BattleEvent>[];
    if (finished) return out;
    while (true) {
      if (_checkEnd(out)) return out;
      if (_cursor >= _order.length) {
        if (round >= maxRounds) {
          _finish(false, out);
          return out;
        }
        _startRound(out);
        continue;
      }
      final idx = _order[_cursor++];
      if (!units[idx].alive) continue;
      _act(idx, out);
      _checkEnd(out);
      return out;
    }
  }

  /// Savaşı sonuna kadar oynatır (otomatik ve simülasyon için).
  BattleResult runToEnd() {
    while (!finished) {
      step();
    }
    return result!;
  }

  bool _checkEnd(List<BattleEvent> out) {
    if (finished) return true;
    if (_alive(Side.enemy).isEmpty) {
      _finish(true, out);
      return true;
    }
    if (_alive(Side.player).isEmpty) {
      _finish(false, out);
      return true;
    }
    return false;
  }

  void _finish(bool won, List<BattleEvent> out) {
    var stars = 0;
    if (won) {
      stars = 1;
      final lost = units.any((u) => u.side == Side.player && !u.alive);
      if (!lost) {
        stars = 2;
        if (round <= 10) stars = 3;
      }
    }
    result = BattleResult(won: won, stars: stars, rounds: round);
    out.add(const BattleEvent(EventKind.end));
  }

  Side _other(Side s) => s == Side.player ? Side.enemy : Side.player;

  int? _target(Unit actor) {
    final foes = _alive(_other(actor.side)).toList();
    if (foes.isEmpty) return null;
    final taunters = foes.where((i) => units[i].tauntRounds > 0).toList();
    if (taunters.isNotEmpty) return taunters.first;
    if (actor.cls.melee) {
      final fronts = foes.where((i) => units[i].front).toList();
      final pool = fronts.isNotEmpty ? fronts : foes;
      pool.sort((a, b) => units[a].slot - units[b].slot);
      return pool.first;
    }
    foes.sort((a, b) {
      final d = units[a].hp - units[b].hp;
      return d != 0 ? d : units[a].slot - units[b].slot;
    });
    return foes.first;
  }

  int _damage(Unit a, Unit t, int multPermille, List<bool> critOut) {
    // Ölçekten bağımsız savunma: saldırı ve savunma birlikte büyüse de
    // savaşın süresi değişmez.
    final def = t.effectiveDef;
    var dmg = a.atk * multPermille ~/ 1000;
    dmg = dmg * 2 * a.atk ~/ math.max(1, 2 * a.atk + def);
    if (a.cls.beats == t.cls) dmg = dmg * 120 ~/ 100;
    if (t.cls.beats == a.cls) dmg = dmg * 90 ~/ 100;
    final crit = _rng.chance(100);
    if (crit) dmg = dmg * 3 ~/ 2;
    dmg = dmg * (950 + _rng.nextInt(101)) ~/ 1000;
    critOut.add(crit);
    return math.max(1, dmg);
  }

  Hit _hit(int actorIdx, int targetIdx, int multPermille) {
    final a = units[actorIdx], t = units[targetIdx];
    final crit = <bool>[];
    final dmg = math.min(t.hp, _damage(a, t, multPermille, crit));
    t.hp -= dmg;
    if (t.alive) t.energy = math.min(energyMax, t.energy + 60);
    return Hit(targetIdx, dmg, crit: crit.first);
  }

  Hit _heal(int targetIdx, int amount) {
    final t = units[targetIdx];
    final v = math.min(amount, t.maxHp - t.hp);
    t.hp += v;
    return Hit(targetIdx, v, heal: true);
  }

  void _deaths(List<Hit> hits, List<BattleEvent> out) {
    for (final h in hits) {
      if (!h.heal && !units[h.target].alive) {
        out.add(BattleEvent(EventKind.death, actor: h.target));
      }
    }
  }

  void _act(int idx, List<BattleEvent> out) {
    final u = units[idx];
    final wantsUlt = u.ultReady &&
        (u.side == Side.enemy || autoPlayer || _ultRequests.contains(idx));
    _ultRequests.remove(idx);
    if (wantsUlt) {
      u.energy = 0;
      final hits = _ultimate(idx);
      out.add(BattleEvent(EventKind.ultimate, actor: idx, hits: hits, round: round));
      _deaths(hits, out);
      return;
    }
    // Hekim: yarı canın altında dost varsa sargı yapar.
    if (u.cls == HeroClass.medic) {
      final hurt = _alive(u.side)
          .where((i) => units[i].hp * 2 < units[i].maxHp)
          .toList()
        ..sort((a, b) => units[a].hp - units[b].hp);
      if (hurt.isNotEmpty) {
        final h = _heal(hurt.first, u.atk);
        u.energy = math.min(energyMax, u.energy + 250);
        out.add(BattleEvent(EventKind.heal, actor: idx, hits: [h], round: round));
        return;
      }
    }
    final t = _target(u);
    if (t == null) return;
    final h = _hit(idx, t, 1000);
    u.energy = math.min(energyMax, u.energy + 250);
    out.add(BattleEvent(EventKind.attack, actor: idx, hits: [h], round: round));
    _deaths([h], out);
  }

  List<Hit> _ultimate(int idx) {
    final u = units[idx];
    switch (u.cls) {
      case HeroClass.guardian:
        u.tauntRounds = 3; // bu tur + 2 tur
        return [_heal(idx, u.maxHp * 12 ~/ 100)];
      case HeroClass.raider:
        final t = _target(u);
        return t == null ? [] : [_hit(idx, t, 2500)];
      case HeroClass.marksman:
        return [for (final t in _alive(_other(u.side)).toList()) _hit(idx, t, 1200)];
      case HeroClass.medic:
        return [for (final t in _alive(u.side).toList()) _heal(t, u.atk * 3 ~/ 2)];
      case HeroClass.engineer:
        final t = _target(u);
        if (t == null) return [];
        final h = _hit(idx, t, 1500);
        units[t].defDownRounds = 3;
        return [h];
    }
  }
}
