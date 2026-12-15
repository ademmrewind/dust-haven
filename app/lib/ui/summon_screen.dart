import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:haven_rules/haven_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../game/game_controller.dart';
import 'home_shell.dart';
import 'kit.dart';
import 'theme.dart';

/// Kahraman çağrısı: oranlar ve merhamet sayacı her zaman görünür.
class SummonScreen extends ConsumerWidget {
  const SummonScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gameProvider);
    final c = ref.read(gameProvider.notifier);
    final day = dayKey(c.now());
    final free = g.freeSummonAvailable(day);
    final seals = g.state.resources[Res.seals];

    Future<void> pull(int n) async {
      List<SummonResult>? res;
      final err = c.run((g, _) => res = g.summon(n, day: day));
      if (err != null) {
        toast(context, err);
        return;
      }
      await showGameDialog<void>(context, title: 'Sinyale cevap verenler', child: _Results(res!));
    }

    String payLabel(int n) {
      if (n == 1 && free) return 'Ücretsiz';
      if (seals >= n) return '$n mühür';
      return '${Game.summonGemCost * n} Akik';
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4B6E73), Color(0xFF2E3A40)],
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          // Afiş: telsizci ve iki efsanevi kahraman.
          SizedBox(
            height: 230,
            child: Stack(
              children: [
                Positioned(left: -10, bottom: 0, child: Image.asset(portraitAsset(HeroClass.engineer), height: 220)),
                Positioned(
                  right: -20,
                  bottom: 0,
                  child: Opacity(opacity: 0.95, child: Image.asset(portraitAsset(HeroClass.raider), height: 180)),
                ),
                const Positioned(
                  right: 8,
                  top: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      OutlinedText('Telsiz', size: 34, strokeWidth: 5),
                      OutlinedText('Çağrısı', size: 34, strokeWidth: 5),
                    ],
                  ),
                ),
                Positioned(
                  left: 8,
                  top: 8,
                  child: Row(
                    children: [
                      ResPill(icon: Icons.approval, iconColor: Palette.brass, text: '$seals'),
                      const SizedBox(width: 6),
                      ResPill(
                        icon: Icons.diamond,
                        iconColor: const Color(0xFFFF6B7A),
                        text: fmt(g.state.resources[Res.gems]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          GamePanel(
            title: 'Kahraman Çağrısı',
            child: Column(
              children: [
                Text(
                  free ? 'Bugünkü ücretsiz çağrı hakkı: 1' : 'Bugünkü ücretsiz çağrı kullanıldı',
                  style: const TextStyle(fontWeight: FontWeight.w800, color: Palette.textSoft),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: GlossButton(
                        label: 'Çağır x1',
                        color: GlossColor.green,
                        sub: OutlinedText(payLabel(1), size: 13, strokeWidth: 2.5),
                        onPressed: () => pull(1),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GlossButton(
                        label: 'Çağır x10',
                        color: GlossColor.yellow,
                        sub: OutlinedText(payLabel(10), size: 13, strokeWidth: 2.5),
                        onPressed: () => pull(10),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          GamePanel(
            title: 'Oranlar',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final r in Rarity.values.reversed)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: rarityGradient(r)),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Palette.ink, width: 1.5),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(r.label, style: const TextStyle(fontWeight: FontWeight.w800)),
                        const Spacer(),
                        Text(
                          '%${(Game.summonRates[r]! / 10).toStringAsFixed(1).replaceAll('.', ',')}',
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                InsetBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Merhamet sayacı: ${g.state.pity}/${Game.legendaryPity}',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 4),
                      Bar(value: g.state.pity / Game.legendaryPity, color: rarityColor(Rarity.legendary), height: 10),
                      const SizedBox(height: 4),
                      const Text(
                        '${Game.legendaryPity}. çağrıda Efsanevi garanti. 10\'lu çağrıda en az bir Destansı. '
                        'Kopya kahraman yıldız parçasına dönüşür.',
                        style: TextStyle(color: Palette.textSoft, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results(this.results);
  final List<SummonResult> results;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Wrap(
        spacing: 6,
        runSpacing: 6,
        alignment: WrapAlignment.center,
        children: [
          for (final r in results)
            SizedBox(
              width: results.length == 1 ? 140 : 58,
              height: results.length == 1 ? 196 : 84,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: HeroPortraitCard(
                      def: heroDef(r.heroId),
                      level: 1,
                      stars: heroDef(r.heroId).rarity.startStars,
                      compact: results.length > 1,
                    ),
                  ),
                  Positioned(
                    right: 2,
                    top: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: r.isNew ? Palette.agate : Palette.ink,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        r.isNew ? 'YENİ' : '+${r.shards}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      const SizedBox(height: 8),
      if (results.length == 1) OutlinedText(heroDef(results.first.heroId).name, size: 20, color: Colors.white),
      const SizedBox(height: 12),
      GlossButton(label: 'Tamam', expand: true, onPressed: () => Navigator.pop(context)),
    ],
  );
}
