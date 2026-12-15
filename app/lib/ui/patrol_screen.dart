import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:haven_rules/haven_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../game/game_controller.dart';
import 'battle_screen.dart';
import 'heroes_screen.dart';
import 'home_shell.dart';
import 'kit.dart';
import 'theme.dart';

/// Devriye: 300 bölümlük PvE seferi.
class PatrolScreen extends ConsumerWidget {
  const PatrolScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gameProvider);
    final c = ref.read(gameProvider.notifier);
    final next = g.nextStage;
    final stage = Campaign.stage(next);
    final regionStart = stage.regionIndex * 10 + 1;
    final patrol = g.patrolPending(c.now());
    final power = g.teamPower();
    final allDone = g.state.highestStage >= campaignStages;

    return Container(
      color: const Color(0xFF2E3A40),
      child: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          GamePanel(
            title: 'Bölge ${stage.regionIndex + 1}/${regions.length} · ${stage.region.name}',
            bodyColor: Palette.shadow,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Geçilen en yüksek bölüm: ${g.state.highestStage}/$campaignStages',
                  style: const TextStyle(color: Palette.sand, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var n = regionStart; n < regionStart + 10; n++) Expanded(child: _stageDot(g, n, next)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          GamePanel(
            title: 'Devriye geliri',
            child: Row(
              children: [
                const Icon(Icons.local_shipping, color: Palette.rust, size: 30),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final e in patrol.entries) ResAmount(e.key, e.value, size: 12),
                          if (patrol.isEmpty)
                            const Text(
                              'Bölüm geçtikçe artar.',
                              style: TextStyle(color: Palette.textSoft, fontSize: 12),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                GlossButton(
                  label: 'Topla',
                  color: GlossColor.green,
                  onPressed: patrol.isEmpty ? null : () => toast(context, c.run((g, n) => g.collectPatrol(n))),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GamePanel(
            title: 'Diziliş',
            trailing: GlossButton(
              label: 'Hızlı diziliş',
              icon: Icons.bolt,
              color: GlossColor.yellow,
              fontSize: 14,
              onPressed: () => toast(context, c.run((g, _) => g.quickFormation())),
            ),
            child: const FormationEditor(),
          ),
          const SizedBox(height: 12),
          GamePanel(
            title: stage.boss ? 'Patron bölümü' : 'Sıradaki bölüm',
            child: Column(
              children: [
                Text(
                  allDone ? 'Bütün bölümler geçildi!' : 'Bölüm $next${stage.boss ? ' · PATRON' : ''}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: stage.boss ? Palette.agate : Palette.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    _powerChip('Senin gücün', power, Palette.tile),
                    _powerChip('Rakip', stage.power, power >= stage.power ? Palette.good : Palette.agate),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final e in stage.enemies)
                      Chip(
                        avatar: Icon(classIcon(e.cls), size: 16),
                        label: Text(e.name, style: const TextStyle(fontSize: 12)),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text('İlk geçiş ödülü', style: TextStyle(fontWeight: FontWeight.w800)),
                CostRow(stage.reward, _all),
                const SizedBox(height: 10),
                GlossButton(
                  label: 'Savaş',
                  icon: Icons.sports_mma,
                  color: GlossColor.red,
                  expand: true,
                  onPressed: () => openBattle(context, ref, next),
                ),
                const SizedBox(height: 4),
                Text(
                  next < speedUnlockStage
                      ? '2x hız $speedUnlockStage. bölümde açılır.'
                      : next < autoUnlockStage
                      ? 'Otomatik savaş $autoUnlockStage. bölümde açılır.'
                      : '2x hız ve otomatik savaş açık.',
                  style: const TextStyle(color: Palette.textSoft, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _all = Bag({
    Res.water: 1 << 40,
    Res.food: 1 << 40,
    Res.scrap: 1 << 40,
    Res.fuel: 1 << 40,
    Res.gems: 1 << 40,
    Res.seals: 1 << 40,
  });

  Widget _powerChip(String label, int v, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Palette.ink, width: 1.5),
    ),
    child: Text(
      '$label: ${fmt(v)}',
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
    ),
  );

  Widget _stageDot(Game g, int n, int next) {
    final stars = g.state.stageStars[n] ?? 0;
    final boss = n % 10 == 0;
    final current = n == next;
    final done = n <= g.state.highestStage;
    return Column(
      children: [
        Container(
          width: boss ? 30 : 24,
          height: boss ? 30 : 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: current ? Palette.brass : (done ? Palette.dust : Palette.sand),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: current ? 3 : 1.5),
          ),
          child: boss
              ? const Icon(Icons.dangerous, size: 16, color: Colors.white)
              : Text('${n % 10}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11)),
        ),
        const SizedBox(height: 2),
        if (done) Stars(stars, max: 3, size: 7),
      ],
    );
  }
}

void openBattle(BuildContext context, WidgetRef ref, int stage) {
  Battle? battle;
  final err = ref.read(gameProvider.notifier).run((g, _) => battle = g.startStage(stage));
  if (err != null) {
    toast(context, err);
    return;
  }
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BattleScreen(stage: stage, battle: battle!),
    ),
  );
}

/// 5 yuvalı diziliş (0–1 ön, 2–4 arka). Yuvaya dokun, kahraman seç.
class FormationEditor extends ConsumerWidget {
  const FormationEditor({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gameProvider);
    final f = g.state.formation;
    Widget slot(int i) {
      final id = f[i];
      final h = id == null ? null : g.state.hero(id);
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: SizedBox(
            height: 112,
            child: h == null
                ? Chunky(
                    color: Palette.sand,
                    padding: const EdgeInsets.all(4),
                    onTap: () => _pick(context, ref, i),
                    child: const Center(child: Icon(Icons.add, size: 28)),
                  )
                : HeroCard(def: h.def, hero: h, compact: true, onTap: () => _pick(context, ref, i)),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            const SizedBox(
              width: 44,
              child: Text('Arka', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
            for (var i = 2; i < 5; i++) slot(i),
          ],
        ),
        Row(
          children: [
            const SizedBox(
              width: 44,
              child: Text('Ön', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
            slot(0),
            slot(1),
            const Expanded(child: SizedBox()),
          ],
        ),
      ],
    );
  }

  void _pick(BuildContext context, WidgetRef ref, int index) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final g = ref.watch(gameProvider);
          final f = g.state.formation;
          final heroes = [...g.state.heroes]..sort((a, b) => g.heroPower(b) - g.heroPower(a));
          void set(String? id) {
            final nf = List<String?>.of(f);
            if (id != null) {
              final at = nf.indexOf(id);
              if (at >= 0) nf[at] = nf[index]; // yer değiştir
            }
            nf[index] = id;
            toast(context, ref.read(gameProvider.notifier).run((g, _) => g.setFormation(nf)));
            Navigator.pop(ctx);
          }

          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(12),
              children: [
                Text(
                  'Yuva ${index + 1} (${index < 2 ? 'ön' : 'arka'} sıra)',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                ),
                if (f[index] != null)
                  ListTile(
                    leading: const Icon(Icons.remove_circle, color: Palette.agate),
                    title: const Text('Yuvayı boşalt'),
                    onTap: () => set(null),
                  ),
                for (final h in heroes)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: rarityColor(h.def.rarity),
                      child: Icon(classIcon(h.def.cls), color: Colors.white, size: 18),
                    ),
                    title: Text(h.def.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(
                      '${h.def.cls.label} · Sv. ${h.level} · Güç ${g.heroPower(h)}'
                      '${f.contains(h.id) ? ' · dizilişte' : ''}',
                    ),
                    onTap: () => set(h.id),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
