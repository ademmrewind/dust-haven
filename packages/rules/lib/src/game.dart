import 'dart:math' as math;

import 'battle.dart';
import 'buildings.dart';
import 'campaign.dart';
import 'heroes.dart';
import 'resources.dart';
import 'rng.dart';
import 'state.dart';

/// Kural ihlali; mesaj doğrudan oyuncuya gösterilebilir.
class RuleError implements Exception {
  RuleError(this.message);
  final String message;
  @override
  String toString() => message;
}

class OfflineReport {
  const OfflineReport({required this.awaySeconds, required this.gained});
  final int awaySeconds;
  final Bag gained;
}

class SummonResult {
  const SummonResult(this.heroId, {required this.isNew, required this.shards});
  final String heroId;
  final bool isNew;
  final int shards;
}

class StageOutcome {
  const StageOutcome({required this.result, required this.reward, required this.firstClear});
  final BattleResult result;
  final Bag reward;
  final bool firstClear;
}

/// Oyun motoru: bütün değişiklikler buradan geçer ve kurallarla doğrulanır.
///
/// Zaman her komutta dışarıdan verilir (`now`, ms). Faz 1'de cihaz saati;
/// online sürümde sunucu saati.
class Game {
  Game(this.state);

  final GameState state;

  static const hour = 3600 * 1000;
  static const summonGemCost = 150;
  static const legendaryPity = 60;
  static const rentQueueGems = 300;
  static const rentQueueDuration = 2 * 24 * hour;

  /// Çağrı oranları (binde): Sıradan, Nadir, Destansı, Efsanevi.
  static const summonRates = {
    Rarity.common: 600,
    Rarity.rare: 300,
    Rarity.epic: 85,
    Rarity.legendary: 15,
  };

  // ---------------------------------------------------------------- zaman

  /// Süresi dolan inşaat ve eğitimleri bitirir.
  void tick(int now) {
    final done = state.buildings.entries
        .where((e) => e.value.upgradeEndsAt != null && e.value.upgradeEndsAt! <= now)
        .toList()
      ..sort((a, b) => a.value.upgradeEndsAt!.compareTo(b.value.upgradeEndsAt!));
    for (final e in done) {
      final at = e.value.upgradeEndsAt!;
      _settle(e.key, at);
      e.value.level++;
      e.value.upgradeEndsAt = null;
      _syncStations(e.key);
    }
    for (final t in TroopType.values) {
      final job = state.training[t];
      if (job != null && job.endsAt <= now) {
        state.troops[t] = state.troops[t]! + job.count;
        state.training[t] = null;
      }
    }
    if (state.secondQueueUntil != 0 && state.secondQueueUntil <= now) {
      state.secondQueueUntil = 0;
    }
  }

  void _syncStations(BuildingType t) {
    final b = state.b(t);
    if (!t.hasStations) return;
    final slots = Economy.stationSlots(b.level);
    while (b.stations.length < slots) {
      b.stations.add(0);
    }
  }

  // ------------------------------------------------------------- üretim

  int rate(BuildingType t) {
    final b = state.b(t);
    return Economy.ratePerHour(t, b.level, b.stationSum);
  }

  int storageCap() {
    final w = state.b(BuildingType.warehouse);
    return Economy.storageCap(w.level, w.stationSum);
  }

  int _pendingAt(BuildingType t, int at) {
    final b = state.b(t);
    final r = rate(t);
    if (r == 0) return b.stored;
    final cap = r * offlineCapHours;
    final dt = math.max(0, at - b.since);
    return math.min(cap, b.stored + r * dt ~/ hour);
  }

  /// Binada toplanmayı bekleyen üretim.
  int pending(BuildingType t, int now) => _pendingAt(t, now);

  void _settle(BuildingType t, int at) {
    final b = state.b(t);
    b.stored = _pendingAt(t, at);
    b.since = at;
  }

  /// Toplanan miktarı ambara ekler; sığmayan kısım binada kalır.
  int _addCapped(Res r, int amount) {
    if (!r.capped) {
      state.resources = state.resources.withValue(r, state.resources[r] + amount);
      return amount;
    }
    final room = math.max(0, storageCap() - state.resources[r]);
    final take = math.min(room, amount);
    state.resources = state.resources.withValue(r, state.resources[r] + take);
    return take;
  }

  /// Ödülleri ekler (temel kaynaklar ambar kapasitesiyle sınırlı).
  Bag grant(Bag bag) {
    final got = <Res, int>{};
    for (final e in bag.entries) {
      got[e.key] = _addCapped(e.key, e.value);
    }
    return Bag.of(got);
  }

  int collect(BuildingType t, int now) {
    tick(now);
    final r = t.produces;
    if (r == null) return 0;
    _settle(t, now);
    final b = state.b(t);
    final took = _addCapped(r, b.stored);
    b.stored -= took;
    return took;
  }

  Bag patrolPending(int now) {
    final dt = math.min(now - state.patrolSince, offlineCapHours * hour);
    if (dt <= 0) return Bag.empty;
    return Campaign.patrolIncomePerHour(state.highestStage).scale(dt / hour);
  }

  Bag collectPatrol(int now) {
    final got = grant(patrolPending(now));
    state.patrolSince = now;
    return got;
  }

  Bag collectAll(int now) {
    tick(now);
    final got = <Res, int>{};
    for (final t in BuildingType.values) {
      final r = t.produces;
      if (r == null) continue;
      got[r] = (got[r] ?? 0) + collect(t, now);
    }
    return Bag.of(got) + collectPatrol(now);
  }

  /// Oyun açılırken: zamanlayıcıları işler, birikeni toplar, raporu döndürür.
  OfflineReport openSession(int now) {
    tick(now);
    final away = math.max(0, (now - state.lastSeenAt) ~/ 1000);
    final gained = collectAll(now);
    state.lastSeenAt = now;
    return OfflineReport(awaySeconds: away, gained: gained);
  }

  void touch(int now) => state.lastSeenAt = now;

  // ------------------------------------------------------------- inşaat

  int buildSlots(int now) {
    var n = 1;
    if (state.secondQueuePermanent || state.secondQueueUntil > now) n++;
    if (state.thirdQueue) n++;
    return n;
  }

  int activeBuilds() =>
      state.buildings.values.where((b) => b.upgrading).length;

  /// Yükseltmeyi engelleyen ilk sebep; engel yoksa `null`.
  String? upgradeBlocker(BuildingType t, int now) {
    tick(now);
    final b = state.b(t);
    final target = b.level + 1;
    if (b.upgrading) return 'Zaten yükseltiliyor.';
    if (target > maxBuildingLevel) return 'En yüksek seviyede.';
    if (state.hqLevel < t.unlockHq) {
      return '${BuildingType.hq.label} ${t.unlockHq}. seviyede açılır.';
    }
    if (t != BuildingType.hq && target > state.hqLevel) {
      return 'Önce ${BuildingType.hq.label} seviyesini yükselt.';
    }
    if (t == BuildingType.hq) {
      for (final e in Economy.hqRequirements(target).entries) {
        if (state.b(e.key).level < e.value) {
          return '${e.key.label} ${e.value}. seviye gerekli.';
        }
      }
    }
    if (activeBuilds() >= buildSlots(now)) return 'İnşaat kuyruğu dolu.';
    if (!state.resources.covers(Economy.upgradeCost(t, target))) {
      return 'Kaynak yetersiz.';
    }
    return null;
  }

  void startUpgrade(BuildingType t, int now) {
    final why = upgradeBlocker(t, now);
    if (why != null) throw RuleError(why);
    final b = state.b(t);
    final target = b.level + 1;
    state.resources -= Economy.upgradeCost(t, target);
    if (b.level == 0) b.since = now;
    b.upgradeEndsAt = now + Economy.upgradeSeconds(t, target) * 1000;
  }

  int remainingSeconds(BuildingType t, int now) {
    final end = state.b(t).upgradeEndsAt;
    if (end == null) return 0;
    return math.max(0, ((end - now) / 1000).ceil());
  }

  /// Bitirme bedeli: kalan süre kısaysa ücretsiz (0).
  int finishCost(BuildingType t, int now) {
    final s = remainingSeconds(t, now);
    return s <= Economy.freeFinishSeconds ? 0 : Economy.gemsToFinish(s);
  }

  void finishNow(BuildingType t, int now) {
    final b = state.b(t);
    if (!b.upgrading) throw RuleError('Yükseltme yok.');
    final gems = finishCost(t, now);
    if (state.resources[Res.gems] < gems) throw RuleError('Akik yetersiz.');
    state.resources -= Bag({Res.gems: gems});
    b.upgradeEndsAt = now;
    tick(now);
  }

  void rentSecondQueue(int now) {
    if (state.secondQueuePermanent) throw RuleError('2. kuyruk zaten kalıcı.');
    if (state.resources[Res.gems] < rentQueueGems) throw RuleError('Akik yetersiz.');
    state.resources -= const Bag({Res.gems: rentQueueGems});
    final from = math.max(now, state.secondQueueUntil);
    state.secondQueueUntil = from + rentQueueDuration;
  }

  // ----------------------------------------------------------- istasyon

  String? stationBlocker(BuildingType t, int index) {
    final b = state.b(t);
    if (!t.hasStations || !b.built) return 'İstasyon yok.';
    if (index >= b.stations.length) return 'Bu yuva henüz kapalı.';
    final target = b.stations[index] + 1;
    if (target > Economy.stationCap(b.level)) {
      return 'Önce binayı yükselt (en fazla ${Economy.stationCap(b.level)}).';
    }
    if (state.resources[t.stationRes] < Economy.stationCost(target)) {
      return '${t.stationRes.label} yetersiz.';
    }
    return null;
  }

  void upgradeStation(BuildingType t, int index, int now) {
    tick(now);
    final why = stationBlocker(t, index);
    if (why != null) throw RuleError(why);
    _settle(t, now);
    final b = state.b(t);
    final target = b.stations[index] + 1;
    state.resources -= Bag({t.stationRes: Economy.stationCost(target)});
    b.stations[index] = target;
  }

  // ---------------------------------------------------------- kahraman

  StatBlock heroStats(HeroState h) => HeroMath.stats(h.def, h.level, h.stars);

  int heroPower(HeroState h) => heroStats(h).power;

  int levelCap() => HeroMath.levelCap(state.hqLevel);

  String? levelUpBlocker(String id) {
    final h = state.hero(id);
    if (h == null) return 'Kahraman yok.';
    if (h.level >= levelCap()) {
      return 'Seviye tavanı ${levelCap()}; ${BuildingType.hq.label} yükselt.';
    }
    if (!state.resources.covers(HeroMath.levelUpCost(h.level))) {
      return 'Erzak yetersiz.';
    }
    return null;
  }

  void levelUp(String id) {
    final why = levelUpBlocker(id);
    if (why != null) throw RuleError(why);
    final h = state.hero(id)!;
    state.resources -= HeroMath.levelUpCost(h.level);
    h.level++;
  }

  void starUp(String id) {
    final h = state.hero(id);
    if (h == null) throw RuleError('Kahraman yok.');
    final need = HeroMath.shardsForNextStar(h.stars);
    if (need == null) throw RuleError('En yüksek yıldızda.');
    if (h.shards < need) throw RuleError('Parça yetersiz ($need gerekli).');
    h.shards -= need;
    h.stars++;
  }

  bool freeSummonAvailable(String day) => state.lastFreeSummonDay != day;

  /// [count] (1 ya da 10) çağrı yapar. Ödeme sırası: günlük ücretsiz
  /// (yalnız tekli), Çağrı Mührü, Akik.
  List<SummonResult> summon(int count, {required String day}) {
    assert(count == 1 || count == 10);
    if (count == 1 && freeSummonAvailable(day)) {
      state.lastFreeSummonDay = day;
    } else if (state.resources[Res.seals] >= count) {
      state.resources -= Bag({Res.seals: count});
    } else if (state.resources[Res.gems] >= summonGemCost * count) {
      state.resources -= Bag({Res.gems: summonGemCost * count});
    } else {
      throw RuleError('Çağrı Mührü ya da Akik yetersiz.');
    }
    final rng = Rng(state.rngState);
    final rarities = <Rarity>[];
    for (var i = 0; i < count; i++) {
      var r = _rollRarity(rng);
      state.pity++;
      if (state.pity >= legendaryPity) r = Rarity.legendary;
      if (r == Rarity.legendary) state.pity = 0;
      rarities.add(r);
    }
    // 10'lu çağrıda en az bir Destansı garanti.
    if (count == 10 && rarities.every((r) => r.index < Rarity.epic.index)) {
      rarities[9] = Rarity.epic;
    }
    final out = <SummonResult>[];
    for (final r in rarities) {
      final pool = heroDefs.where((h) => h.rarity == r).toList();
      final def = pool[rng.nextInt(pool.length)];
      final owned = state.hero(def.id);
      if (owned == null) {
        state.heroes.add(HeroState(id: def.id));
        out.add(SummonResult(def.id, isNew: true, shards: 0));
      } else {
        owned.shards += r.dupShards;
        out.add(SummonResult(def.id, isNew: false, shards: r.dupShards));
      }
    }
    state.rngState = rng.state;
    return out;
  }

  Rarity _rollRarity(Rng rng) {
    var roll = rng.nextInt(1000);
    for (final r in Rarity.values.reversed) {
      final p = summonRates[r]!;
      if (roll < p) return r;
      roll -= p;
    }
    return Rarity.common;
  }

  // ------------------------------------------------------------- diziliş

  void setFormation(List<String?> f) {
    if (f.length != 5) throw RuleError('Diziliş 5 yuvadır.');
    final ids = f.whereType<String>().toList();
    if (ids.toSet().length != ids.length) throw RuleError('Aynı kahraman iki kez.');
    if (ids.any((id) => state.hero(id) == null)) throw RuleError('Kahraman yok.');
    state.formation = List.of(f);
  }

  /// Hızlı diziliş: en güçlü 5 kahraman; yakın dövüşçüler öne.
  void quickFormation() {
    final best = [...state.heroes]
      ..sort((a, b) => heroPower(b) - heroPower(a));
    final pick = best.take(5).toList()
      ..sort((a, b) {
        final ma = a.def.cls.melee ? 0 : 1, mb = b.def.cls.melee ? 0 : 1;
        if (ma != mb) return ma - mb;
        if (a.def.cls == HeroClass.guardian && b.def.cls != HeroClass.guardian) return -1;
        if (b.def.cls == HeroClass.guardian && a.def.cls != HeroClass.guardian) return 1;
        return heroPower(b) - heroPower(a);
      });
    final f = List<String?>.filled(5, null);
    // Ön sıraya en fazla 2 yakın dövüşçü; kalanlar arkaya.
    final front = pick.where((h) => h.def.cls.melee).take(2).toList();
    final rest = pick.where((h) => !front.contains(h)).toList();
    for (var i = 0; i < front.length; i++) {
      f[i] = front[i].id;
    }
    var slot = front.isEmpty ? 0 : 2;
    for (final h in rest) {
      if (slot > 4) break;
      if (slot < 2 && f[slot] != null) slot = 2;
      f[slot++] = h.id;
    }
    state.formation = f;
  }

  /// Dizilişteki kahramanlara askerlerin paylaşımı.
  Map<String, int> troopShares() {
    final ids = state.formation.whereType<String>().toList();
    final out = <String, int>{};
    for (final t in TroopType.values) {
      final mine = ids.where((id) => state.hero(id)!.def.cls.troop == t).toList();
      if (mine.isEmpty) continue;
      final each = state.troops[t]! ~/ mine.length;
      for (final id in mine) {
        out[id] = each;
      }
    }
    return out;
  }

  List<Unit> formationUnits() {
    final shares = troopShares();
    return [
      for (var slot = 0; slot < 5; slot++)
        if (state.formation[slot] case final String id)
          Unit(
            side: Side.player,
            slot: slot,
            name: state.hero(id)!.def.name,
            cls: state.hero(id)!.def.cls,
            heroId: id,
            stats: HeroMath.troopBonus(heroStats(state.hero(id)!), shares[id] ?? 0),
          ),
    ];
  }

  int teamPower() => formationUnits().fold(0, (a, u) => a + u.power);

  // ------------------------------------------------------------- devriye

  int get nextStage => math.min(campaignStages, state.highestStage + 1);

  bool speedUnlocked(int stage) => stage >= speedUnlockStage;
  bool autoUnlocked(int stage) => stage >= autoUnlockStage;

  Battle startStage(int n) {
    if (n < 1 || n > nextStage) throw RuleError('Bu bölüm henüz kapalı.');
    final units = formationUnits();
    if (units.isEmpty) throw RuleError('Dizilişte kahraman yok.');
    final rng = Rng(state.rngState);
    final seed = rng.nextU32();
    state.rngState = rng.state;
    return Battle(player: units, enemy: Campaign.stage(n).buildUnits(), seed: seed);
  }

  StageOutcome finishStage(int n, BattleResult r, int now) {
    var reward = Bag.empty;
    var first = false;
    if (r.won) {
      if (n > state.highestStage) {
        collectPatrol(now); // eski oranla birikeni kapat
        state.highestStage = n;
        first = true;
        reward = grant(Campaign.reward(n));
      }
      final prev = state.stageStars[n] ?? 0;
      if (r.stars > prev) state.stageStars = {...state.stageStars, n: r.stars};
    }
    return StageOutcome(result: r, reward: reward, firstClear: first);
  }

  // --------------------------------------------------------------- asker

  int troopCap() {
    final b = state.b(BuildingType.barracks);
    return Economy.troopCap(b.level, b.stationSum);
  }

  int troopsTotal({bool withQueued = true}) {
    var n = state.troops.values.fold(0, (a, b) => a + b);
    if (withQueued) {
      for (final j in state.training.values) {
        n += j?.count ?? 0;
      }
    }
    return n;
  }

  String? trainBlocker(TroopType t, int count, int now) {
    tick(now);
    if (!state.b(BuildingType.barracks).built) return 'Önce Muhafız Koğuşu kur.';
    if (count <= 0) return 'Sayı seç.';
    if (state.training[t] != null) return 'Bu birlik zaten eğitimde.';
    if (troopsTotal() + count > troopCap()) return 'Asker kapasitesi dolu.';
    if (!state.resources.covers(t.unitCost.scale(count))) return 'Kaynak yetersiz.';
    return null;
  }

  void train(TroopType t, int count, int now) {
    final why = trainBlocker(t, count, now);
    if (why != null) throw RuleError(why);
    state.resources -= t.unitCost.scale(count);
    state.training[t] = TrainingJob(count: count, endsAt: now + count * t.unitSeconds * 1000);
  }

  void finishTraining(TroopType t, int now) {
    final job = state.training[t];
    if (job == null) throw RuleError('Eğitim yok.');
    final s = math.max(0, ((job.endsAt - now) / 1000).ceil());
    final gems = s <= Economy.freeFinishSeconds ? 0 : Economy.gemsToFinish(s);
    if (state.resources[Res.gems] < gems) throw RuleError('Akik yetersiz.');
    state.resources -= Bag({Res.gems: gems});
    state.training[t] = TrainingJob(count: job.count, endsAt: now);
    tick(now);
  }
}
