import 'dart:convert';

import 'package:haven_rules/haven_rules.dart';
import 'package:test/test.dart';

const t0 = 1_800_000_000_000;
const sec = 1000;
const hour = 3600 * sec;

Game fresh({int hq = 1}) {
  final s = GameState.initial(t0);
  s.b(BuildingType.hq).level = hq;
  return Game(s);
}

void main() {
  group('Rng', () {
    test('aynı tohum aynı dizi', () {
      final a = Rng(42), b = Rng(42);
      expect([for (var i = 0; i < 20; i++) a.nextU32()],
          [for (var i = 0; i < 20; i++) b.nextU32()]);
    });
    test('değerler 32 bit içinde', () {
      final r = Rng(1);
      for (var i = 0; i < 1000; i++) {
        final v = r.nextU32();
        expect(v, inInclusiveRange(1, 0xFFFFFFFF));
      }
    });
  });

  group('Ekonomi formülleri (GDD tablolarıyla aynı)', () {
    test('Kuyu maliyeti', () {
      expect(Economy.upgradeCost(BuildingType.well, 1)[Res.scrap], 60);
      expect(Economy.upgradeCost(BuildingType.well, 10)[Res.scrap], 3100);
      expect(Economy.upgradeCost(BuildingType.well, 20)[Res.scrap], 248000);
      expect(Economy.upgradeCost(BuildingType.well, 5)[Res.fuel], 0);
      expect(Economy.upgradeCost(BuildingType.well, 6)[Res.fuel], greaterThan(0));
    });
    test('Ana Avlu maliyeti ve süresi', () {
      expect(Economy.upgradeCost(BuildingType.hq, 20)[Res.scrap], 3819000);
      expect(Economy.upgradeSeconds(BuildingType.hq, 1), 30);
      expect(Economy.upgradeSeconds(BuildingType.well, 10), 1208); // 20 dk 8 sn
    });
    test('istasyon yükseltmeleri ucuz', () {
      expect(Economy.stationCost(1), 20);
      expect(Economy.stationCost(40), 6530);
      expect(Economy.stationSlots(1), 2);
      expect(Economy.stationSlots(16), 10);
      expect(Economy.stationCap(16), 32);
    });
    test('istasyonlar üretimi artırır', () {
      final base = Economy.ratePerHour(BuildingType.well, 5, 0);
      expect(Economy.ratePerHour(BuildingType.well, 5, 20), (base * 1.05).round());
    });
    test('akik bedeli', () {
      expect(Economy.gemsToFinish(0), 0);
      expect(Economy.gemsToFinish(3600), 20);
      expect(Economy.gemsToFinish(8 * 3600), 115);
    });
  });

  group('İnşaat', () {
    test('yükseltme süre sonunda biter', () {
      final g = fresh(hq: 3);
      g.startUpgrade(BuildingType.well, t0);
      expect(g.state.b(BuildingType.well).level, 1);
      g.tick(t0 + 17 * sec);
      expect(g.state.b(BuildingType.well).level, 1);
      g.tick(t0 + 18 * sec);
      expect(g.state.b(BuildingType.well).level, 2);
    });
    test('tek kuyruk: ikinci inşaat başlamaz', () {
      final g = fresh(hq: 3);
      g.startUpgrade(BuildingType.well, t0);
      expect(g.upgradeBlocker(BuildingType.garden, t0), 'İnşaat kuyruğu dolu.');
      expect(() => g.startUpgrade(BuildingType.garden, t0), throwsA(isA<RuleError>()));
    });
    test('kiralık 2. kuyruk', () {
      final g = fresh(hq: 3);
      g.rentSecondQueue(t0);
      expect(g.buildSlots(t0), 2);
      g.startUpgrade(BuildingType.well, t0);
      g.startUpgrade(BuildingType.garden, t0);
      expect(g.buildSlots(t0 + Game.rentQueueDuration), 1);
    });
    test('bina Ana Avlu seviyesini geçemez', () {
      final g = fresh();
      expect(g.upgradeBlocker(BuildingType.well, t0), contains('Ana Avlu'));
    });
    test('kısa işler ücretsiz bitirilir', () {
      final g = fresh();
      g.startUpgrade(BuildingType.hq, t0);
      expect(g.finishCost(BuildingType.hq, t0), 0);
      g.finishNow(BuildingType.hq, t0);
      expect(g.state.hqLevel, 2);
    });
    test('Ana Avlu gereklilikleri', () {
      final g = fresh();
      g.state.resources += const Bag({Res.scrap: 100000, Res.water: 100000});
      g.startUpgrade(BuildingType.hq, t0);
      g.finishNow(BuildingType.hq, t0);
      // Ana Avlu 3 için Kuyu 2 ve Ambar 2 gerekir.
      expect(g.upgradeBlocker(BuildingType.hq, t0), 'Kuyu 2. seviye gerekli.');
    });
  });

  group('Üretim', () {
    test('üretim birikir ve toplanır', () {
      final g = fresh();
      final before = g.state.resources[Res.water];
      final got = g.collect(BuildingType.well, t0 + hour);
      expect(got, Economy.ratePerHour(BuildingType.well, 1, 0));
      expect(g.state.resources[Res.water], before + got);
    });
    test('çevrimdışı birikim 12 saatle sınırlı', () {
      final g = fresh();
      final r = g.rate(BuildingType.garden);
      expect(g.pending(BuildingType.garden, t0 + 48 * hour), r * 12);
    });
    test('ambar kapasitesi aşılmaz, artan binada kalır', () {
      final g = fresh();
      g.state.resources = g.state.resources.withValue(Res.water, g.storageCap() - 10);
      g.collect(BuildingType.well, t0 + 2 * hour);
      expect(g.state.resources[Res.water], g.storageCap());
      expect(g.state.b(BuildingType.well).stored, greaterThan(0));
    });
    test('oturum açılışı raporu', () {
      final g = fresh();
      final rep = g.openSession(t0 + 3 * hour);
      expect(rep.awaySeconds, 3 * 3600);
      expect(rep.gained[Res.scrap], greaterThan(0));
    });
    test('istasyon yükseltme anında ve ucuz', () {
      final g = fresh();
      final scrap = g.state.resources[Res.scrap];
      g.upgradeStation(BuildingType.well, 0, t0);
      expect(g.state.b(BuildingType.well).stations[0], 1);
      expect(g.state.resources[Res.scrap], scrap - 20);
      g.upgradeStation(BuildingType.well, 0, t0);
      expect(g.stationBlocker(BuildingType.well, 0), contains('binayı yükselt'));
    });
  });

  group('Kahraman ve çağrı', () {
    test('seviye tavanı Ana Avlu\'ya bağlı', () {
      final g = fresh();
      g.state.resources += const Bag({Res.food: 1000000});
      while (g.levelUpBlocker('ayten') == null) {
        g.levelUp('ayten');
      }
      expect(g.state.hero('ayten')!.level, HeroMath.levelCap(1));
    });
    test('günlük ücretsiz çağrı bir kez', () {
      final g = fresh();
      g.state.resources = const Bag({});
      g.summon(1, day: '2027-01-01');
      expect(() => g.summon(1, day: '2027-01-01'), throwsA(isA<RuleError>()));
      g.summon(1, day: '2027-01-02');
    });
    test('merhamet sayacı: 60 çağrıda en az bir Efsanevi', () {
      for (var seed = 1; seed < 30; seed++) {
        final g = fresh();
        g.state.rngState = seed;
        g.state.resources = const Bag({Res.gems: 1000000});
        final res = [for (var i = 0; i < 6; i++) ...g.summon(10, day: 'x')];
        expect(res.any((r) => heroDef(r.heroId).rarity == Rarity.legendary), isTrue);
      }
    });
    test('10\'lu çağrıda en az bir Destansı', () {
      for (var seed = 1; seed < 50; seed++) {
        final g = fresh();
        g.state.rngState = seed;
        g.state.resources = const Bag({Res.gems: 1000000});
        final res = g.summon(10, day: 'x');
        expect(res.any((r) => heroDef(r.heroId).rarity.index >= Rarity.epic.index), isTrue);
      }
    });
    test('oranlar yaklaşık tutuyor', () {
      final g = fresh();
      g.state.resources = const Bag({Res.gems: 1 << 40});
      final counts = <Rarity, int>{};
      for (var i = 0; i < 2000; i++) {
        for (final r in g.summon(10, day: 'x')) {
          final ra = heroDef(r.heroId).rarity;
          counts[ra] = (counts[ra] ?? 0) + 1;
        }
      }
      expect(counts[Rarity.common]! / 20000, closeTo(0.59, 0.03));
      expect(counts[Rarity.legendary]! / 20000, closeTo(0.02, 0.01));
    });
  });

  group('Diziliş', () {
    test('hızlı diziliş elindeki kadar kahraman dizer', () {
      final g = fresh();
      g.quickFormation();
      expect(g.state.formation.whereType<String>().length, 2);
    });
    test('hızlı diziliş en güçlü 5\'i seçer, yakın dövüşçüler önde', () {
      final g = fresh();
      for (final id in ['kazim', 'nazli', 'gul', 'defne', 'mert', 'sema']) {
        g.state.heroes.add(HeroState(id: id));
      }
      g.quickFormation();
      final f = g.state.formation;
      expect(f.whereType<String>().length, 5);
      expect(f, isNot(contains('kazim')));
      expect(heroDef(f[0]!).cls.melee, isTrue);
    });
  });

  group('Savaş', () {
    test('aynı tohumla aynı sonuç', () {
      BattleResult run() {
        final g = fresh();
        g.state.rngState = 99;
        final b = g.startStage(1)..autoPlayer = true;
        return b.runToEnd();
      }

      final a = run(), b = run();
      expect(a.won, b.won);
      expect(a.rounds, b.rounds);
      expect(a.stars, b.stars);
    });
    test('başlangıç takımı ilk bölümü kazanır', () {
      final g = fresh();
      final r = g.startStage(1).runToEnd();
      expect(r.won, isTrue);
      final out = g.finishStage(1, r, t0);
      expect(out.firstClear, isTrue);
      expect(g.state.highestStage, 1);
    });
    test('kapalı bölüm başlatılamaz', () {
      expect(() => fresh().startStage(5), throwsA(isA<RuleError>()));
    });
    test('elle oynarken ultimate yalnızca istenince', () {
      final g = fresh();
      final b = g.startStage(1);
      var ult = 0;
      while (!b.finished) {
        for (final e in b.step()) {
          if (e.kind == EventKind.ultimate && b.units[e.actor].side == Side.player) ult++;
        }
      }
      expect(ult, 0);
    });
  });

  group('Devriye', () {
    test('300 bölüm üretilir, güç artar', () {
      var prev = 0;
      for (var n = 1; n <= campaignStages; n++) {
        final s = Campaign.stage(n);
        expect(s.enemies, isNotEmpty);
        if (n % 10 != 0 && n % 10 != 1) expect(s.power, greaterThanOrEqualTo(prev));
        prev = s.boss ? prev : s.power;
      }
    });
    test('kilitler 10 ve 25. bölümde', () {
      final g = fresh();
      expect(g.speedUnlocked(9), isFalse);
      expect(g.speedUnlocked(10), isTrue);
      expect(g.autoUnlocked(24), isFalse);
      expect(g.autoUnlocked(25), isTrue);
    });
    test('patron ödülü büyük ve mühür verir', () {
      expect(Campaign.reward(10)[Res.seals], 1);
      expect(Campaign.reward(10)[Res.scrap], greaterThan(Campaign.reward(9)[Res.scrap]));
    });
  });

  group('Asker', () {
    test('eğitim kapasiteyle sınırlı ve süre sonunda tamamlanır', () {
      final g = fresh();
      expect(g.trainBlocker(TroopType.shield, 5, t0), contains('Koğuşu'));
      g.state.b(BuildingType.barracks).level = 1;
      expect(g.troopCap(), 20);
      expect(g.trainBlocker(TroopType.shield, 21, t0), 'Asker kapasitesi dolu.');
      g.train(TroopType.shield, 10, t0);
      g.tick(t0 + 30 * sec);
      expect(g.state.troops[TroopType.shield], 10);
    });
  });

  test('durum JSON ile gidip gelir', () {
    final g = fresh(hq: 3);
    g.startUpgrade(BuildingType.well, t0);
    g.summon(1, day: 'd');
    g.upgradeStation(BuildingType.garden, 1, t0);
    final json = jsonEncode(g.state.toJson());
    final back = GameState.fromJson(jsonDecode(json) as Map<String, dynamic>);
    expect(jsonEncode(back.toJson()), json);
  });
}
