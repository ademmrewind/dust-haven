import 'dart:math' as math;

import 'resources.dart';

/// Kahraman sınıfları (GDD §6.1).
enum HeroClass {
  guardian('Muhafız', melee: true),
  raider('Akıncı', melee: true),
  marksman('Nişancı', melee: false),
  medic('Hekim', melee: false),
  engineer('Usta', melee: true);

  const HeroClass(this.label, {required this.melee});
  final String label;

  /// Yakın dövüşçüler önce ön sıraya vurur; uzaktakiler en zayıf hedefe.
  final bool melee;

  /// Sınıf üstünlüğü: Muhafız > Akıncı > Nişancı > Muhafız.
  HeroClass? get beats => switch (this) {
        guardian => raider,
        raider => marksman,
        marksman => guardian,
        _ => null,
      };

  /// Sınıfın eşleştiği asker tipi.
  TroopType get troop => switch (this) {
        guardian || medic => TroopType.shield,
        raider || engineer => TroopType.bike,
        marksman => TroopType.rifle,
      };

  /// 100 güçlük temel statlar: can, saldırı, savunma, hız.
  StatBlock get template => switch (this) {
        guardian => const StatBlock(hp: 350, atk: 30, def: 35, spd: 80),
        raider => const StatBlock(hp: 250, atk: 55, def: 20, spd: 110),
        marksman => const StatBlock(hp: 200, atk: 65, def: 15, spd: 100),
        medic => const StatBlock(hp: 300, atk: 50, def: 20, spd: 95),
        engineer => const StatBlock(hp: 300, atk: 48, def: 22, spd: 90),
      };

  String get ultimateName => switch (this) {
        guardian => 'Siper',
        raider => 'Toz Hücumu',
        marksman => 'Saçma Yağmuru',
        medic => 'Sargı Bezi',
        engineer => 'Zırh Delici',
      };

  String get ultimateText => switch (this) {
        guardian => 'Canının %12\'sini yeniler, 2 tur boyunca düşmanları üstüne çeker.',
        raider => 'Hedefe saldırısının %250\'si kadar hasar verir.',
        marksman => 'Bütün düşmanlara saldırısının %120\'si kadar hasar verir.',
        medic => 'Bütün dostlarını saldırısının %150\'si kadar iyileştirir.',
        engineer => 'Hedefe %150 hasar verir, 2 tur boyunca savunmasını %30 düşürür.',
      };
}

enum Rarity {
  common('Sıradan', startStars: 1, permille: 1000, dupShards: 5),
  rare('Nadir', startStars: 2, permille: 1100, dupShards: 10),
  epic('Destansı', startStars: 3, permille: 1250, dupShards: 20),
  legendary('Efsanevi', startStars: 4, permille: 1400, dupShards: 40);

  const Rarity(
    this.label, {
    required this.startStars,
    required this.permille,
    required this.dupShards,
  });
  final String label;
  final int startStars;

  /// Statlara nadirlik çarpanı (binde).
  final int permille;

  /// Kopya çıkınca verilen parça.
  final int dupShards;
}

enum TroopType {
  shield('Kalkanlı'),
  bike('Motorlu'),
  rifle('Nişancı Tüfekli');

  const TroopType(this.label);
  final String label;

  /// Bir askerin eğitim maliyeti ve süresi.
  Bag get unitCost => const Bag({Res.water: 4, Res.food: 4});
  int get unitSeconds => 3;
}

class StatBlock {
  const StatBlock({
    required this.hp,
    required this.atk,
    required this.def,
    required this.spd,
  });
  final int hp, atk, def, spd;

  /// Güç: can/10 + saldırı + savunma (hız dahil değil).
  int get power => hp ~/ 10 + atk + def;

  StatBlock scaled(int permille) => StatBlock(
        hp: hp * permille ~/ 1000,
        atk: atk * permille ~/ 1000,
        def: def * permille ~/ 1000,
        spd: spd,
      );

  StatBlock plus({int hp = 0, int atk = 0, int def = 0}) => StatBlock(
        hp: this.hp + hp,
        atk: this.atk + atk,
        def: this.def + def,
        spd: spd,
      );
}

class HeroDef {
  const HeroDef(this.id, this.name, this.cls, this.rarity, this.bio);
  final String id;
  final String name;
  final HeroClass cls;
  final Rarity rarity;
  final String bio;
}

/// Özgün kahraman kadrosu (Faz 1).
const heroDefs = <HeroDef>[
  HeroDef('kazim', 'Kâzım', HeroClass.guardian, Rarity.common,
      'Eski bir otobüs şoförü; hanın kapısını gövdesiyle tutar.'),
  HeroDef('nazli', 'Nazlı', HeroClass.marksman, Rarity.common,
      'Sapanla başladı, şimdi av tüfeğiyle nişan alıyor.'),
  HeroDef('ferit', 'Ferit', HeroClass.raider, Rarity.common,
      'Motosikletiyle toz bulutlarının içinden geçen ulak.'),
  HeroDef('gul', 'Gül Ebe', HeroClass.medic, Rarity.common,
      'Köyün ebesi; artık hanın bütün yaralarını o sarar.'),
  HeroDef('ayten', 'Ayten "Bekçi"', HeroClass.guardian, Rarity.rare,
      'Eski itfaiyeci, hanın kapı bekçisi.'),
  HeroDef('selim', 'Selim Kuyucu', HeroClass.engineer, Rarity.rare,
      'Kuruyan kuyuları yeniden açan su ustası.'),
  HeroDef('zeynep', 'Zeynep', HeroClass.raider, Rarity.rare,
      'Otoyol yağmacılarından kaçıp Hancılara katıldı.'),
  HeroDef('defne', 'Defne', HeroClass.marksman, Rarity.epic,
      'Tuz Gölü\'nün avcısı; tuzun parıltısında bile ıskalamaz.'),
  HeroDef('haluk', 'Doktor Haluk', HeroClass.medic, Rarity.epic,
      'Bozkır kliniğinin son hekimi.'),
  HeroDef('ali', 'Rüzgâr Ali', HeroClass.engineer, Rarity.epic,
      'Yıkık rüzgâr türbinlerinden elektrik çıkaran tamirci.'),
  HeroDef('mert', 'Toz Kartalı Mert', HeroClass.raider, Rarity.legendary,
      'Eskiden akıncıların başıydı, şimdi hanı koruyor.'),
  HeroDef('sema', 'Sessiz Sema', HeroClass.marksman, Rarity.legendary,
      'Maskesiz dolaşan Sessizlerden; neden yardım ettiği bilinmiyor.'),
];

HeroDef heroDef(String id) => heroDefs.firstWhere((h) => h.id == id);

const maxStars = 6;
const starShardCost = [10, 20, 40, 80, 120]; // 1→2 … 5→6

/// Kahraman formülleri (GDD §6.3).
abstract final class HeroMath {
  static int levelCap(int hqLevel) => 10 + hqLevel * 5 ~/ 2;

  static StatBlock stats(HeroDef def, int level, int stars) {
    final lvl = 1000 + 60 * (level - 1);
    final st = 1000 + 150 * (stars - 1);
    final permille = def.rarity.permille * lvl ~/ 1000 * st ~/ 1000;
    return def.cls.template.scaled(permille);
  }

  /// Bir sonraki seviyeye çıkma bedeli.
  static Bag levelUpCost(int level) =>
      Bag({Res.food: roundNice(40 * math.pow(1.13, level - 1))});

  static int? shardsForNextStar(int stars) =>
      stars >= maxStars ? null : starShardCost[stars - 1];

  /// Bir askerin kahramana eklediği stat.
  static StatBlock troopBonus(StatBlock base, int troops) =>
      base.plus(hp: troops * 5, atk: troops ~/ 2);
}
