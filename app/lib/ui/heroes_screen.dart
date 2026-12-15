import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:haven_rules/haven_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../game/game_controller.dart';
import 'home_shell.dart';
import 'theme.dart';

class HeroesScreen extends ConsumerWidget {
  const HeroesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gameProvider);
    final owned = [...g.state.heroes]..sort((a, b) => g.heroPower(b) - g.heroPower(a));
    final missing = heroDefs.where((d) => g.state.hero(d.id) == null).toList();
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text('Kahramanlar (${owned.length}/${heroDefs.length})',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 8,
          mainAxisSpacing: 4,
          childAspectRatio: 0.66,
          children: [
            for (final h in owned) HeroCard(def: h.def, hero: h),
            for (final d in missing) HeroCard(def: d),
          ],
        ),
      ],
    );
  }
}

/// Kahraman portresi yerine geçici kart: sınıf simgesi, nadirlik rengi.
class HeroCard extends ConsumerWidget {
  const HeroCard({super.key, required this.def, this.hero, this.onTap, this.compact = false});
  final HeroDef def;
  final HeroState? hero;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owned = hero != null;
    final color = rarityColor(def.rarity);
    return Opacity(
      opacity: owned ? 1 : 0.45,
      child: Chunky(
        color: color,
        padding: const EdgeInsets.all(6),
        onTap: onTap ?? (owned ? () => showHeroSheet(context, def.id) : null),
        child: Column(
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: Icon(classIcon(def.cls), size: 16, color: Colors.white),
            ),
            Expanded(
              child: Center(
                child: CircleAvatar(
                  radius: compact ? 16 : 24,
                  backgroundColor: Colors.white.withValues(alpha: 0.85),
                  child: Text(
                    def.name.characters.first,
                    style: TextStyle(fontSize: compact ? 16 : 24, fontWeight: FontWeight.w900, color: Palette.ink),
                  ),
                ),
              ),
            ),
            Text(def.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
            if (owned) ...[
              Text('Sv. ${hero!.level}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
              Stars(hero!.stars, size: compact ? 8 : 11),
            ] else if (!compact)
              const Text('Kilitli', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

Future<void> showHeroSheet(BuildContext context, String id) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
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
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: rarityColor(d.rarity),
                child: Icon(classIcon(d.cls), color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(d.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                  Text('${d.rarity.label} ${d.cls.label} · Sv. ${h.level}/${g.levelCap()}',
                      style: TextStyle(color: rarityColor(d.rarity), fontWeight: FontWeight.w800)),
                  Stars(h.stars),
                ]),
              ),
              Column(children: [
                const Icon(Icons.fitness_center, color: Palette.dust),
                Text(fmt(st.power), style: const TextStyle(fontWeight: FontWeight.w900)),
              ]),
            ]),
            const SizedBox(height: 8),
            Text(d.bio, style: const TextStyle(color: Palette.textSoft)),
            const SizedBox(height: 10),
            Chunky(
              color: Palette.sand,
              depth: 2,
              child: Column(children: [
                _stat('Can', st.hp, next.hp),
                _stat('Saldırı', st.atk, next.atk),
                _stat('Savunma', st.def, next.def),
                _stat('Hız', st.spd, next.spd),
              ]),
            ),
            const SizedBox(height: 10),
            Chunky(
              color: Palette.surface,
              depth: 2,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Ultimate: ${d.cls.ultimateName}', style: const TextStyle(fontWeight: FontWeight.w900)),
                Text(d.cls.ultimateText),
                const SizedBox(height: 4),
                Text('Sınıf üstünlüğü: ${d.cls.beats == null ? 'yok' : '${d.cls.beats!.label} sınıfına +%20 hasar'}',
                    style: const TextStyle(color: Palette.textSoft, fontSize: 12)),
              ]),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: ChunkyButton(
                  label: 'Seviye atla',
                  color: Palette.good,
                  sub: CostRow(HeroMath.levelUpCost(h.level), g.state.resources, color: Colors.white),
                  onPressed: levelBlock == null ? () => toast(context, c.run((g, _) => g.levelUp(id))) : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChunkyButton(
                  label: 'Yıldız',
                  icon: Icons.star,
                  color: Palette.brass,
                  sub: Text(needShards == null ? 'En yüksek' : 'Parça ${h.shards}/$needShards',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
                  onPressed: needShards != null && h.shards >= needShards
                      ? () => toast(context, c.run((g, _) => g.starUp(id)))
                      : null,
                ),
              ),
            ]),
            if (levelBlock != null && levelBlock != 'Erzak yetersiz.')
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(levelBlock,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Palette.agate, fontWeight: FontWeight.w700)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String name, int v, int next) => Row(children: [
        Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
        const Spacer(),
        Text('$v', style: const TextStyle(fontWeight: FontWeight.w900)),
        if (next > v)
          Text('  +${next - v}', style: const TextStyle(color: Palette.good, fontWeight: FontWeight.w900)),
      ]);
}
