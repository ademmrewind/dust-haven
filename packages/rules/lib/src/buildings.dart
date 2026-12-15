import 'dart:math' as math;

import 'resources.dart';

/// Faz 1 binaları. Değerler GDD §5'teki formüllerden üretilir.
enum BuildingType {
  hq(
    'Ana Avlu',
    unlockHq: 0,
    produces: null,
    stationName: 'Kayıt Masası',
    stationRes: Res.scrap,
    baseCost: {Res.scrap: 200, Res.water: 150},
    fuelBase: 80,
    fuelFrom: 5,
    growth: 1.68,
    timeBase: 30,
    hasStations: false,
  ),
  well(
    'Kuyu',
    unlockHq: 1,
    produces: Res.water,
    stationName: 'Pompa',
    stationRes: Res.scrap,
    baseCost: {Res.scrap: 60},
    fuelBase: 20,
  ),
  garden(
    'Bostan',
    unlockHq: 1,
    produces: Res.food,
    stationName: 'Tarh',
    stationRes: Res.water,
    baseCost: {Res.scrap: 50, Res.water: 30},
    fuelBase: 20,
  ),
  scrapyard(
    'Hurdalık',
    unlockHq: 1,
    produces: Res.scrap,
    stationName: 'Söküm Tezgâhı',
    stationRes: Res.food,
    baseCost: {Res.water: 50, Res.food: 30},
    fuelBase: 20,
  ),
  warehouse(
    'Ambar',
    unlockHq: 1,
    produces: null,
    stationName: 'Raf',
    stationRes: Res.scrap,
    baseCost: {Res.scrap: 80, Res.food: 40},
    fuelBase: 25,
  ),
  barracks(
    'Muhafız Koğuşu',
    unlockHq: 2,
    produces: null,
    stationName: 'Talim Mankeni',
    stationRes: Res.food,
    baseCost: {Res.scrap: 100, Res.food: 60},
    fuelBase: 30,
  ),
  refinery(
    'Rafineri',
    unlockHq: 4,
    produces: Res.fuel,
    stationName: 'Kazan',
    stationRes: Res.scrap,
    baseCost: {Res.scrap: 120, Res.water: 80},
    fuelBase: 30,
    fuelFrom: 8,
  );

  const BuildingType(
    this.label, {
    required this.unlockHq,
    required this.produces,
    required this.stationName,
    required this.stationRes,
    required this.baseCost,
    required this.fuelBase,
    this.fuelFrom = 6,
    this.growth = 1.55,
    this.timeBase = 10,
    this.hasStations = true,
  });

  final String label;

  /// Binanın kurulabilmesi için gereken Ana Avlu seviyesi.
  final int unlockHq;
  final Res? produces;
  final String stationName;

  /// İstasyon yükseltmesinin harcadığı kaynak (binanın ürettiğinden farklı).
  final Res stationRes;
  final Map<Res, int> baseCost;
  final int fuelBase;

  /// Yakıt maliyetinin eklendiği ilk hedef seviye.
  final int fuelFrom;
  final double growth;
  final int timeBase;
  final bool hasStations;

  String get description => switch (this) {
        hq => 'Diğer binaların seviye tavanını belirler.',
        well => 'Derinden temiz su çeker.',
        garden => 'Toz geçirmez seralarda erzak yetiştirir.',
        scrapyard => 'Yıkıntılardan işe yarar hurda söker.',
        warehouse => 'Kaynak depolama kapasitesini artırır.',
        barracks => 'Asker eğitir; asker kapasitesini belirler.',
        refinery => 'Eski tanklardan yakıt arıtır.',
      };
}

const maxBuildingLevel = 20;

/// Çevrimdışı ve toplanmamış üretimin birikebileceği en uzun süre.
const offlineCapHours = 12;

/// Ekonomi formülleri (GDD §5.3).
abstract final class Economy {
  /// Temel kaynak üretimi (saatte, seviye 1, istasyonsuz).
  static const baseRate = {
    Res.water: 200,
    Res.food: 200,
    Res.scrap: 200,
    Res.fuel: 70,
  };

  /// [type] binasını [level] seviyesine yükseltmenin maliyeti.
  static Bag upgradeCost(BuildingType type, int level) {
    final g = math.pow(type.growth, level - 1);
    final m = <Res, int>{
      for (final e in type.baseCost.entries) e.key: roundNice(e.value * g),
    };
    if (level >= type.fuelFrom) {
      m[Res.fuel] = roundNice(type.fuelBase * g);
    }
    return Bag.of(m);
  }

  /// Yükseltme süresi (saniye).
  static int upgradeSeconds(BuildingType type, int level) {
    final t0 = type.timeBase;
    final s = level <= 8
        ? t0 * math.pow(1.75, level - 1)
        : t0 * math.pow(1.75, 7) * math.pow(1.55, level - 8);
    return s.round();
  }

  /// Saatlik üretim; [stationSum] binadaki istasyon seviyelerinin toplamı.
  static int ratePerHour(BuildingType type, int level, int stationSum) {
    final r = type.produces;
    if (r == null || level <= 0) return 0;
    final base = baseRate[r]! * level * math.pow(1.03, level - 1);
    return (base * (1 + 0.0025 * stationSum)).round();
  }

  /// Ambar kapasitesi (temel kaynak başına).
  static int storageCap(int warehouseLevel, int stationSum) {
    final l = math.max(1, warehouseLevel);
    return roundNice(8000 * math.pow(1.45, l - 1) * (1 + 0.01 * stationSum));
  }

  /// Muhafız Koğuşu asker kapasitesi (toplam).
  static int troopCap(int barracksLevel, int stationSum) {
    if (barracksLevel <= 0) return 0;
    return (20 * barracksLevel * (1 + 0.01 * stationSum)).round();
  }

  static int stationSlots(int level) =>
      level <= 0 ? 0 : math.min(10, 2 + level ~/ 2);

  static int stationCap(int level) => 2 * level;

  /// İstasyonu [target] seviyesine çıkarmanın maliyeti (ucuz, anında).
  static int stationCost(int target) =>
      (20 * math.pow(1.16, target - 1)).round();

  /// Kalan süreyi Akik ile bitirme bedeli.
  static int gemsToFinish(int remainingSeconds) {
    if (remainingSeconds <= 0) return 0;
    final minutes = remainingSeconds / 60;
    return math.max(1, (math.pow(minutes, 0.85) * 0.6).ceil());
  }

  /// Bu sürenin altında kalan işler ücretsiz bitirilebilir.
  static const freeFinishSeconds = 5 * 60;

  /// [level] hedefi için Ana Avlu gereklilikleri (bina → en az seviye).
  static Map<BuildingType, int> hqRequirements(int level) => {
        if (level >= 2) BuildingType.well: level - 1,
        if (level >= 3) BuildingType.warehouse: level - 1,
        if (level >= 5) BuildingType.barracks: level - 1,
      };
}
