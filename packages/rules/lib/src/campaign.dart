import 'dart:math' as math;

import 'battle.dart';
import 'heroes.dart';
import 'resources.dart';
import 'rng.dart';

const campaignStages = 300;

/// 2x hız ve otomatik savaşın açıldığı bölümler (GDD §6.4.1).
const speedUnlockStage = 10;
const autoUnlockStage = 25;

class Region {
  const Region(this.name, this.foe);
  final String name;
  final String foe;
}

/// 30 bölge; her bölge 10 bölüm.
const regions = <Region>[
  Region('Han Kapısı', 'Toz Akıncısı'),
  Region('Kuru Dere', 'Su Hırsızı'),
  Region('Eski Otoyol', 'Otoyol Yağmacısı'),
  Region('Tuz Gölü Kıyısı', 'Tuz Kaçakçısı'),
  Region('Türbin Mezarlığı', 'Bakır Avcısı'),
  Region('Gömülü Kasaba', 'Çatı Haydudu'),
  Region('Kızıl Tepeler', 'Tepe Akıncısı'),
  Region('Terk Edilmiş Rafineri', 'Yakıt Haydudu'),
  Region('Kervan Yolu', 'Kervan Kesen'),
  Region('Taş Köprü', 'Köprü Bekçisi'),
  Region('Kuru Pazar', 'Pazar Çetesi'),
  Region('Demiryolu Kavşağı', 'Ray Söken'),
  Region('Bozkır Kampı', 'Bozkır Kurdu'),
  Region('Eski Baraj', 'Baraj Muhafızı'),
  Region('Sis Vadisi', 'Sis Yolcusu'),
  Region('Kızıl Ova', 'Kızıl Akıncı'),
  Region('Yıkık Kale', 'Kale Haydudu'),
  Region('Tuzla', 'Tuz Lordu'),
  Region('Kule Eteği', 'Kule Gözcüsü'),
  Region('Elektrik Hattı', 'Kule Askeri'),
  Region('Kum Denizi', 'Kum Hayaleti'),
  Region('Kayıp Kervansaray', 'Han Yağmacısı'),
  Region('Kara Tren', 'Tren Çetesi'),
  Region('Kuru Göl', 'Göl Avcısı'),
  Region('Fırtına Kapısı', 'Fırtına Çocuğu'),
  Region('Sessiz Köy', 'Sessiz Gölge'),
  Region('Kule Surları', 'Kule Muhafızı'),
  Region('Enerji Santrali', 'Kule Mühendisi'),
  Region('Kule Avlusu', 'Kule Seçkini'),
  Region('Kule Zirvesi', 'Kule Efendisi'),
];

class StageEnemy {
  const StageEnemy(this.slot, this.name, this.cls, this.stats);
  final int slot;
  final String name;
  final HeroClass cls;
  final StatBlock stats;
}

class Stage {
  const Stage({
    required this.number,
    required this.region,
    required this.power,
    required this.enemies,
    required this.reward,
  });

  final int number;
  final Region region;
  final int power;
  final List<StageEnemy> enemies;
  final Bag reward;

  bool get boss => number % 10 == 0;
  int get regionIndex => (number - 1) ~/ 10;
  int get indexInRegion => (number - 1) % 10 + 1;

  List<Unit> buildUnits() => [
        for (final e in enemies)
          Unit(side: Side.enemy, slot: e.slot, name: e.name, cls: e.cls, stats: e.stats),
      ];
}

/// Bölüm üreticisi: bütün bölümler deterministik olarak formülden üretilir.
abstract final class Campaign {
  /// Rakip toplam gücü: parçalı büyüme, patronlarda ×1.5.
  static int power(int n) {
    var p = 100.0;
    for (var k = 2; k <= n; k++) {
      p *= k <= 50 ? 1.05 : (k <= 150 ? 1.015 : 1.008);
    }
    if (n % 10 == 0) p *= 1.5;
    return p.round();
  }

  static int enemyCount(int n) => math.min(5, 1 + (n - 1) ~/ 7);

  static Bag reward(int n) {
    final g = math.pow(1.04, math.min(n, 60) - 1) * math.pow(1.012, math.max(0, n - 60));
    final base = 120 * g;
    final boss = n % 10 == 0;
    return Bag({
      Res.scrap: roundNice(base * (boss ? 3 : 1)),
      Res.water: roundNice(base * 0.8 * (boss ? 3 : 1)),
      Res.food: roundNice(base * 0.8 * (boss ? 3 : 1)),
      if (n >= 40) Res.fuel: roundNice(base * 0.3 * (boss ? 3 : 1)),
      Res.gems: boss ? 50 : 5,
      if (boss) Res.seals: 1,
    });
  }

  /// Geçilen en yüksek bölüme göre saatlik devriye geliri.
  static Bag patrolIncomePerHour(int highestStage) {
    if (highestStage <= 0) return Bag.empty;
    final v = 4 * math.pow(highestStage, 1.1);
    return Bag({
      Res.water: v.round(),
      Res.food: v.round(),
      Res.scrap: v.round(),
      if (highestStage >= 40) Res.fuel: (v * 0.3).round(),
    });
  }

  static Stage stage(int n) {
    assert(n >= 1 && n <= campaignStages);
    final region = regions[(n - 1) ~/ 10];
    final total = power(n);
    final count = enemyCount(n);
    final rng = Rng(7919 * n + 17);
    final boss = n % 10 == 0;
    // Patronda bir birim gücün %40'ını taşır.
    final shares = <int>[];
    if (boss && count > 1) {
      final bossShare = total * 40 ~/ 100;
      shares.add(bossShare);
      final rest = (total - bossShare) ~/ (count - 1);
      for (var i = 1; i < count; i++) {
        shares.add(rest);
      }
    } else {
      for (var i = 0; i < count; i++) {
        shares.add(total ~/ count);
      }
    }
    const frontPool = [HeroClass.guardian, HeroClass.raider, HeroClass.engineer];
    const backPool = [HeroClass.marksman, HeroClass.medic, HeroClass.marksman];
    final slots = _slotsFor(count);
    final enemies = <StageEnemy>[];
    for (var i = 0; i < count; i++) {
      final slot = slots[i];
      final pool = slot < 2 ? frontPool : backPool;
      // İlk bölümlerde hekim yok; savaş kısa ve anlaşılır kalsın.
      var cls = pool[rng.nextInt(pool.length)];
      if (n < 15 && cls == HeroClass.medic) cls = HeroClass.marksman;
      // İlk 5 bölümde tank yok: oyuncu ilk savaşlarını hızlı kazansın.
      if (n <= 5 && cls == HeroClass.guardian) cls = HeroClass.raider;
      final stats = cls.template.scaled(shares[i] * 10);
      final isBoss = boss && i == 0;
      final name = isBoss ? '${region.foe} Reisi' : region.foe;
      enemies.add(StageEnemy(slot, name, cls, stats));
    }
    return Stage(
      number: n,
      region: region,
      power: total,
      enemies: enemies,
      reward: reward(n),
    );
  }

  static List<int> _slotsFor(int count) => switch (count) {
        1 => [0],
        2 => [0, 2],
        3 => [0, 1, 2],
        4 => [0, 1, 2, 3],
        _ => [0, 1, 2, 3, 4],
      };
}
