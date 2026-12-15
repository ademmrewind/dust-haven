import 'buildings.dart';
import 'heroes.dart';
import 'resources.dart';

/// Bir binanın durumu.
class BuildingState {
  BuildingState({
    this.level = 0,
    List<int>? stations,
    this.upgradeEndsAt,
    this.stored = 0,
    this.since = 0,
  }) : stations = stations ?? [];

  int level;
  List<int> stations;

  /// Sürmekte olan yükseltmenin bitiş anı (ms), yoksa `null`.
  int? upgradeEndsAt;

  /// Toplanmamış üretim (son [since] anına kadar).
  int stored;
  int since;

  bool get built => level > 0;
  bool get upgrading => upgradeEndsAt != null;
  int get stationSum => stations.fold(0, (a, b) => a + b);

  Map<String, dynamic> toJson() => {
        'level': level,
        'stations': stations,
        'upgradeEndsAt': upgradeEndsAt,
        'stored': stored,
        'since': since,
      };

  factory BuildingState.fromJson(Map<String, dynamic> j) => BuildingState(
        level: j['level'] as int,
        stations: (j['stations'] as List).cast<int>().toList(),
        upgradeEndsAt: j['upgradeEndsAt'] as int?,
        stored: j['stored'] as int,
        since: j['since'] as int,
      );
}

class HeroState {
  HeroState({required this.id, this.level = 1, int? stars, this.shards = 0})
      : stars = stars ?? heroDef(id).rarity.startStars;

  final String id;
  int level;
  int stars;
  int shards;

  HeroDef get def => heroDef(id);

  Map<String, dynamic> toJson() =>
      {'id': id, 'level': level, 'stars': stars, 'shards': shards};

  factory HeroState.fromJson(Map<String, dynamic> j) => HeroState(
        id: j['id'] as String,
        level: j['level'] as int,
        stars: j['stars'] as int,
        shards: j['shards'] as int,
      );
}

class TrainingJob {
  TrainingJob({required this.count, required this.endsAt});
  final int count;
  final int endsAt;

  Map<String, dynamic> toJson() => {'count': count, 'endsAt': endsAt};
  factory TrainingJob.fromJson(Map<String, dynamic> j) =>
      TrainingJob(count: j['count'] as int, endsAt: j['endsAt'] as int);
}

/// Oyuncunun bütün kalıcı durumu. JSON'a çevrilip cihazda saklanır;
/// ileride aynı yapı sunucuda tutulacak.
class GameState {
  GameState({
    required this.buildings,
    required this.resources,
    required this.heroes,
    required this.troops,
    required this.training,
    required this.formation,
    required this.createdAt,
    required this.lastSeenAt,
    required this.patrolSince,
    this.highestStage = 0,
    this.stageStars = const {},
    this.pity = 0,
    this.rngState = 0x2545F491,
    this.lastFreeSummonDay = '',
    this.secondQueueUntil = 0,
    this.secondQueuePermanent = false,
    this.thirdQueue = false,
  });

  static const schemaVersion = 1;

  final Map<BuildingType, BuildingState> buildings;
  Bag resources;
  final List<HeroState> heroes;
  final Map<TroopType, int> troops;
  final Map<TroopType, TrainingJob?> training;

  /// Diziliş: 5 yuva (0–1 ön, 2–4 arka); boş yuva `null`.
  List<String?> formation;
  final int createdAt;
  int lastSeenAt;
  int patrolSince;
  int highestStage;
  Map<int, int> stageStars;

  /// Efsanevi gelmeden yapılan çağrı sayısı (merhamet sayacı).
  int pity;
  int rngState;
  String lastFreeSummonDay;

  /// 2. inşaat kuyruğu: süreli kiralama bitişi (ms) ya da kalıcı.
  int secondQueueUntil;
  bool secondQueuePermanent;
  bool thirdQueue;

  BuildingState b(BuildingType t) => buildings[t]!;
  int get hqLevel => b(BuildingType.hq).level;

  HeroState? hero(String id) {
    for (final h in heroes) {
      if (h.id == id) return h;
    }
    return null;
  }

  /// Yeni oyunun başlangıç durumu.
  factory GameState.initial(int now) {
    BuildingState lvl(int l, BuildingType t) => BuildingState(
          level: l,
          since: now,
          stations: t.hasStations ? List.filled(Economy.stationSlots(l), 0, growable: true) : [],
        );
    return GameState(
      buildings: {
        BuildingType.hq: lvl(1, BuildingType.hq),
        BuildingType.well: lvl(1, BuildingType.well),
        BuildingType.garden: lvl(1, BuildingType.garden),
        BuildingType.scrapyard: lvl(1, BuildingType.scrapyard),
        BuildingType.warehouse: lvl(1, BuildingType.warehouse),
        BuildingType.barracks: lvl(0, BuildingType.barracks),
        BuildingType.refinery: lvl(0, BuildingType.refinery),
      },
      resources: const Bag({
        Res.scrap: 1500,
        Res.water: 1200,
        Res.food: 1200,
        Res.gems: 500,
        Res.seals: 3,
      }),
      heroes: [HeroState(id: 'ayten'), HeroState(id: 'ferit')],
      troops: {for (final t in TroopType.values) t: 0},
      training: {for (final t in TroopType.values) t: null},
      formation: ['ayten', 'ferit', null, null, null],
      createdAt: now,
      lastSeenAt: now,
      patrolSince: now,
    );
  }

  Map<String, dynamic> toJson() => {
        'schema': schemaVersion,
        'buildings': {for (final e in buildings.entries) e.key.name: e.value.toJson()},
        'resources': resources.toJson(),
        'heroes': [for (final h in heroes) h.toJson()],
        'troops': {for (final e in troops.entries) e.key.name: e.value},
        'training': {
          for (final e in training.entries) e.key.name: e.value?.toJson(),
        },
        'formation': formation,
        'createdAt': createdAt,
        'lastSeenAt': lastSeenAt,
        'patrolSince': patrolSince,
        'highestStage': highestStage,
        'stageStars': {for (final e in stageStars.entries) '${e.key}': e.value},
        'pity': pity,
        'rngState': rngState,
        'lastFreeSummonDay': lastFreeSummonDay,
        'secondQueueUntil': secondQueueUntil,
        'secondQueuePermanent': secondQueuePermanent,
        'thirdQueue': thirdQueue,
      };

  factory GameState.fromJson(Map<String, dynamic> j) {
    final bj = (j['buildings'] as Map).cast<String, dynamic>();
    final tj = (j['troops'] as Map).cast<String, dynamic>();
    final trj = (j['training'] as Map).cast<String, dynamic>();
    final sj = (j['stageStars'] as Map).cast<String, dynamic>();
    final createdAt = j['createdAt'] as int;
    return GameState(
      buildings: {
        for (final t in BuildingType.values)
          t: bj[t.name] == null
              ? BuildingState(since: createdAt)
              : BuildingState.fromJson((bj[t.name] as Map).cast<String, dynamic>()),
      },
      resources: Bag.fromJson((j['resources'] as Map).cast<String, dynamic>()),
      heroes: [
        for (final h in j['heroes'] as List)
          HeroState.fromJson((h as Map).cast<String, dynamic>()),
      ],
      troops: {for (final t in TroopType.values) t: (tj[t.name] as int?) ?? 0},
      training: {
        for (final t in TroopType.values)
          t: trj[t.name] == null
              ? null
              : TrainingJob.fromJson((trj[t.name] as Map).cast<String, dynamic>()),
      },
      formation: (j['formation'] as List).cast<String?>().toList(),
      createdAt: createdAt,
      lastSeenAt: j['lastSeenAt'] as int,
      patrolSince: j['patrolSince'] as int,
      highestStage: j['highestStage'] as int,
      stageStars: {for (final e in sj.entries) int.parse(e.key): e.value as int},
      pity: j['pity'] as int,
      rngState: j['rngState'] as int,
      lastFreeSummonDay: j['lastFreeSummonDay'] as String,
      secondQueueUntil: j['secondQueueUntil'] as int,
      secondQueuePermanent: j['secondQueuePermanent'] as bool,
      thirdQueue: j['thirdQueue'] as bool,
    );
  }
}
