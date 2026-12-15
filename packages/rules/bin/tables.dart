// GDD için örnek ekonomi tablolarını yazdırır.
import 'package:haven_rules/haven_rules.dart';

String t(int s) {
  if (s < 60) return '$s sn';
  if (s < 3600) return '${s ~/ 60} dk${s % 60 == 0 ? '' : ' ${s % 60} sn'}';
  if (s < 86400) return '${s ~/ 3600} sa ${(s % 3600) ~/ 60} dk';
  return '${s ~/ 86400} g ${(s % 86400) ~/ 3600} sa';
}

void main() {
  const levels = [1, 2, 3, 4, 5, 6, 8, 10, 12, 15, 20];
  for (final b in [BuildingType.well, BuildingType.hq]) {
    print('\n${b.label}');
    print('| Sv | Maliyet | Süre | Üretim/sa (istasyonsuz) |');
    print('|---|---|---|---|');
    for (final l in levels) {
      final c = Economy.upgradeCost(b, l);
      print('| $l | ${c.entries.map((e) => '${e.value} ${e.key.label}').join(', ')} | ${t(Economy.upgradeSeconds(b, l))} | ${Economy.ratePerHour(b, l, 0)} |');
    }
  }
  print('\nDevriye');
  for (final n in [1, 9, 10, 25, 50, 100, 150, 200, 250, 299, 300]) {
    print('$n: ${Campaign.power(n)}');
  }
}
