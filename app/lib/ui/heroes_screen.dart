import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:haven_rules/haven_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../game/game_controller.dart';
import 'home_shell.dart';
import 'kit.dart';
import 'theme.dart';

class HeroesScreen extends ConsumerWidget {
  const HeroesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gameProvider);
    final owned = [...g.state.heroes]..sort((a, b) => g.heroPower(b) - g.heroPower(a));
    final missing = heroDefs.where((d) => g.state.hero(d.id) == null).toList()
      ..sort((a, b) => b.rarity.index - a.rarity.index);
    return Container(
      color: const Color(0xFF2E3A40),
      child: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          GamePanel(
            title: 'Kahramanlar  ${owned.length}/${heroDefs.length}',
            padding: const EdgeInsets.all(8),
            bodyColor: const Color(0xFFE6EEF0),
            child: GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
              childAspectRatio: 0.7,
              children: [
                for (final h in owned)
                  HeroPortraitCard(
                    def: h.def,
                    level: h.level,
                    stars: h.stars,
                    onTap: () => showHeroSheet(context, h.id),
                  ),
                for (final d in missing) HeroPortraitCard(def: d, shardsNeeded: null),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dizilişte kullanılan küçük kart.
class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.def, this.hero, this.onTap, this.compact = false});
  final HeroDef def;
  final HeroState? hero;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) =>
      HeroPortraitCard(def: def, level: hero?.level, stars: hero?.stars, compact: compact, onTap: onTap);
}

Future<void> showHeroSheet(BuildContext context, String id) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  showDragHandle: false,
  builder: (_) => HeroSheet(id),
);

class HeroSheet extends ConsumerWidget {
  const HeroSheet(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gameProvider);
    final c = ref.read(gameProvider.notifier);
    final h = g.state.hero(id)!;
    final d = h.def;
    final st = g.heroStats(h);
    final next = HeroMath.stats(d, h.level + 1, h.stars);
    final levelBlock = g.levelUpBlocker(id);
    final needShards = HeroMath.shardsForNextStar(h.stars);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: GamePanel(
          title: d.name,
          trailing: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.close,
              color: Colors.white,
              size: 28,
              shadows: [Shadow(color: Palette.ink, offset: Offset(1.5, 1.5))],
            ),
          ),
          padding: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Büyük portre, nadirlik zemininde.
              Container(
                height: 210,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: rarityGradient(d.rarity),
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(0, -0.2),
                            radius: 0.7,
                            colors: [Colors.white.withValues(alpha: 0.4), Colors.transparent],
                          ),
                        ),
                      ),
                    ),
                    Center(child: Image.asset(portraitAsset(d.cls), height: 210, fit: BoxFit.contain)),
                    Positioned(
                      left: 10,
                      top: 10,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          OutlinedText('${d.rarity.label} ${d.cls.label}', size: 15),
                          const SizedBox(height: 4),
                          Stars(h.stars, size: 18),
                        ],
                      ),
                    ),
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [const OutlinedText('Güç', size: 13), OutlinedText(fmt(st.power), size: 22)],
                      ),
                    ),
                    Positioned(left: 10, bottom: 8, child: OutlinedText('Sv. ${h.level}/${g.levelCap()}', size: 22)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      d.bio,
                      style: const TextStyle(color: Palette.textSoft, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    InsetBox(
                      child: Column(
                        children: [
                          _stat(Icons.favorite, 'Can', st.hp, next.hp),
                          _stat(Icons.gps_fixed, 'Saldırı', st.atk, next.atk),
                          _stat(Icons.shield, 'Savunma', st.def, next.def),
                          _stat(Icons.speed, 'Hız', st.spd, next.spd),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    InsetBox(
                      color: const Color(0xFFF6E2A8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.bolt, color: Palette.dust),
                              Text(
                                'Ultimate: ${d.cls.ultimateName}',
                                style: const TextStyle(fontWeight: FontWeight.w900),
                              ),
                            ],
                          ),
                          Text(d.cls.ultimateText, style: const TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(
                            'Sınıf üstünlüğü: ${d.cls.beats == null ? 'yok' : '${d.cls.beats!.label} sınıfına +%20 hasar'}',
                            style: const TextStyle(color: Palette.textSoft, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: GlossButton(
                            label: 'Seviye atla',
                            color: GlossColor.green,
                            sub: CostRow(HeroMath.levelUpCost(h.level), g.state.resources, color: Colors.white),
                            onPressed: levelBlock == null ? () => toast(context, c.run((g, _) => g.levelUp(id))) : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GlossButton(
                            label: 'Yıldız',
                            icon: Icons.star,
                            color: GlossColor.yellow,
                            sub: Text(
                              needShards == null ? 'En yüksek' : 'Parça ${h.shards}/$needShards',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12),
                            ),
                            onPressed: needShards != null && h.shards >= needShards
                                ? () => toast(context, c.run((g, _) => g.starUp(id)))
                                : null,
                          ),
                        ),
                      ],
                    ),
                    if (levelBlock != null && levelBlock != 'Erzak yetersiz.')
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          levelBlock,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Palette.agate, fontWeight: FontWeight.w800),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(IconData icon, String name, int v, int next) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Icon(icon, size: 18, color: Palette.rust),
        const SizedBox(width: 6),
        Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
        const Spacer(),
        Text('$v', style: const TextStyle(fontWeight: FontWeight.w900)),
        if (next > v)
          Text(
            '  +${next - v}',
            style: const TextStyle(color: Palette.good, fontWeight: FontWeight.w900),
          ),
      ],
    ),
  );
}
