// ignore_for_file: prefer_interpolation_to_compose_strings
// Denge simülatörü: ödeme yapmayan, günde birkaç kez giren açgözlü bir
// oyuncunun günler içinde nereye vardığını yazdırır.
//
// Kullanım: dart run bin/simulate.dart [gün] [günlük oturum]
import 'package:haven_rules/haven_rules.dart';

const hour = 3600 * 1000;

void main(List<String> args) {
  final days = args.isNotEmpty ? int.parse(args[0]) : 30;
  final sessions = args.length > 1 ? int.parse(args[1]) : 6;
  final verbose = args.contains('-v');
  final start = DateTime.utc(2027, 1, 1, 8).millisecondsSinceEpoch;
  final g = Game(GameState.initial(start));

  print('gün | Ana Avlu | bölüm | takım gücü | sıradaki bölüm gücü | kahraman | asker');
  for (var day = 0; day < days; day++) {
    for (var s = 0; s < sessions; s++) {
      // Oturumlar 08:00'den başlayıp gün içine yayılır.
      final now = start + day * 24 * hour + s * (14 * hour ~/ sessions);
      _session(g, now, 'd$day');
    }
    final st = g.state;
    final next = g.nextStage;
    print('${day + 1}'.padLeft(3) +
        ' | ${st.hqLevel}'.padRight(10) +
        ' | ${st.highestStage}'.padRight(7) +
        ' | ${g.teamPower()}'.padRight(12) +
        ' | ${Campaign.power(next)}'.padRight(21) +
        ' | ${st.heroes.length}'.padRight(10) +
        ' | ${g.troopsTotal()}' +
        (verbose ? ' | ${BuildingType.values.map((t) => '${t.name}${g.state.b(t).level}').join(' ')} scrapRate ${g.rate(BuildingType.scrapyard)}' : ''));
  }
}

void _session(Game g, int now, String day) {
  g.openSession(now);
  // Kısa kalan inşaatları ücretsiz bitir.
  for (final t in BuildingType.values) {
    if (g.state.b(t).upgrading && g.finishCost(t, now) == 0) g.finishNow(t, now);
  }
  // İnşaat: önce Ana Avlu, sonra en ucuz bina.
  for (var guard = 0; guard < 5; guard++) {
    final options = BuildingType.values
        .where((t) => g.upgradeBlocker(t, now) == null)
        .toList()
      ..sort((a, b) {
        if (a == BuildingType.hq) return -1;
        if (b == BuildingType.hq) return 1;
        return Economy.upgradeSeconds(a, g.state.b(a).level + 1) -
            Economy.upgradeSeconds(b, g.state.b(b).level + 1);
      });
    if (options.isEmpty) break;
    g.startUpgrade(options.first, now);
    if (g.finishCost(options.first, now) == 0) g.finishNow(options.first, now);
  }
  // İstasyonlar: kaynağın en fazla %20'sini harca.
  for (final t in BuildingType.values) {
    final b = g.state.b(t);
    for (var i = 0; i < b.stations.length; i++) {
      while (g.stationBlocker(t, i) == null &&
          Economy.stationCost(b.stations[i] + 1) < g.state.resources[t.stationRes] * 0.2) {
        g.upgradeStation(t, i, now);
      }
    }
  }
  // Çağrı.
  if (g.freeSummonAvailable(day)) g.summon(1, day: day);
  while (g.state.resources[Res.seals] >= 1) {
    g.summon(1, day: day);
  }
  // Yıldız ve seviye.
  for (final h in g.state.heroes) {
    try {
      while (true) {
        g.starUp(h.id);
      }
    } on RuleError {
      // devam
    }
  }
  g.quickFormation();
  for (final id in g.state.formation.whereType<String>()) {
    while (g.levelUpBlocker(id) == null &&
        HeroMath.levelUpCost(g.state.hero(id)!.level)[Res.food] < g.state.resources[Res.food] * 0.5) {
      g.levelUp(id);
    }
  }
  // Asker.
  for (final t in TroopType.values) {
    final room = g.troopCap() - g.troopsTotal();
    if (room > 0 && g.trainBlocker(t, room ~/ 3 + 1, now) == null) g.train(t, room ~/ 3 + 1, now);
  }
  // Devriye: kaybedene kadar oyna.
  for (var tries = 0; tries < 10; tries++) {
    final n = g.nextStage;
    final battle = g.startStage(n)..autoPlayer = true;
    final r = battle.runToEnd();
    g.finishStage(n, r, now);
    if (!r.won) break;
  }
  g.touch(now);
}
