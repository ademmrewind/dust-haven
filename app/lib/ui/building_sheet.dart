import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:haven_rules/haven_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../game/game_controller.dart';
import 'home_shell.dart';
import 'theme.dart';

Future<void> showBuildingSheet(BuildContext context, BuildingType type) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        builder: (ctx, scroll) => BuildingSheet(type, scroll: scroll),
      ),
    );

class BuildingSheet extends ConsumerWidget {
  const BuildingSheet(this.type, {super.key, required this.scroll});
  final BuildingType type;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gameProvider);
    final c = ref.read(gameProvider.notifier);
    final now = c.now();
    final b = g.state.b(type);
    final target = b.level + 1;
    final blocker = g.upgradeBlocker(type, now);
    final maxed = b.level >= maxBuildingLevel;

    return ListView(
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Row(children: [
          Icon(buildingIcon(type), color: Palette.dust, size: 30),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              b.built ? '${type.label} Sv. ${b.level}' : type.label,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
          ),
        ]),
        const SizedBox(height: 4),
        Text(type.description, style: const TextStyle(color: Palette.textSoft)),
        const SizedBox(height: 12),
        _effects(g, b),
        const SizedBox(height: 12),
        if (b.upgrading)
          _upgrading(context, g, c, now)
        else if (!maxed)
          Chunky(
            color: Palette.surface,
            child: Column(children: [
              Text(b.built ? 'Sv. $target\'e yükselt' : 'Kur',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              const SizedBox(height: 8),
              if (type == BuildingType.hq) ..._requirements(g, target),
              CostRow(Economy.upgradeCost(type, target), g.state.resources),
              const SizedBox(height: 6),
              Text('Süre: ${fmtDuration(Economy.upgradeSeconds(type, target))}',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: Palette.textSoft)),
              if (blocker != null) ...[
                const SizedBox(height: 6),
                Text(blocker,
                    style: const TextStyle(color: Palette.agate, fontWeight: FontWeight.w800)),
              ],
              const SizedBox(height: 10),
              ChunkyButton(
                label: b.built ? 'Yükselt' : 'Kur',
                icon: Icons.arrow_upward,
                color: Palette.good,
                expand: true,
                onPressed: blocker == null
                    ? () => toast(context, c.run((g, n) => g.startUpgrade(type, n)))
                    : null,
              ),
            ]),
          )
        else
          const Center(
            child: Text('En yüksek seviyede.', style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        if (type.hasStations && b.built) ...[
          const SizedBox(height: 16),
          _stations(context, g, c, now),
        ],
        if (type == BuildingType.barracks && b.built) ...[
          const SizedBox(height: 16),
          const TrainingPanel(),
        ],
      ],
    );
  }

  Widget _effects(Game g, BuildingState b) {
    final lines = <(String, String)>[];
    final next = b.level + 1;
    if (type.produces != null) {
      final now = g.rate(type);
      final after = Economy.ratePerHour(type, next, b.stationSum);
      lines.add(('Üretim (saatte)', next <= maxBuildingLevel ? '${fmt(now)} → ${fmt(after)}' : fmt(now)));
    }
    if (type == BuildingType.warehouse) {
      lines.add(('Kapasite', fmt(g.storageCap())));
    }
    if (type == BuildingType.barracks) {
      lines.add(('Asker kapasitesi', '${g.troopsTotal()} / ${g.troopCap()}'));
    }
    if (type == BuildingType.hq) {
      lines.add(('Kahraman seviye tavanı', '${g.levelCap()}'));
    }
    if (lines.isEmpty) return const SizedBox.shrink();
    return Chunky(
      color: Palette.sand,
      depth: 2,
      child: Column(children: [
        for (final (k, v) in lines)
          Row(children: [
            Text(k, style: const TextStyle(fontWeight: FontWeight.w700)),
            const Spacer(),
            Text(v, style: const TextStyle(fontWeight: FontWeight.w900, color: Palette.good)),
          ]),
      ]),
    );
  }

  List<Widget> _requirements(Game g, int target) {
    final req = Economy.hqRequirements(target);
    if (req.isEmpty) return const [];
    return [
      for (final e in req.entries)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(children: [
            Icon(buildingIcon(e.key), size: 18),
            const SizedBox(width: 6),
            Text('${e.key.label} Sv. ${e.value}', style: const TextStyle(fontWeight: FontWeight.w800)),
            const Spacer(),
            Icon(
              g.state.b(e.key).level >= e.value ? Icons.check_circle : Icons.cancel,
              color: g.state.b(e.key).level >= e.value ? Palette.good : Palette.agate,
            ),
          ]),
        ),
      const SizedBox(height: 6),
    ];
  }

  Widget _upgrading(BuildContext context, Game g, GameController c, int now) {
    final b = g.state.b(type);
    final total = Economy.upgradeSeconds(type, b.level + 1);
    final left = g.remainingSeconds(type, now);
    final cost = g.finishCost(type, now);
    return Chunky(
      color: Palette.surface,
      child: Column(children: [
        Text('Sv. ${b.level + 1}\'e yükseltiliyor',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        const SizedBox(height: 8),
        Bar(value: 1 - left / total, color: Palette.tile, height: 12),
        const SizedBox(height: 4),
        Text(fmtDuration(left), style: const TextStyle(fontWeight: FontWeight.w900, color: Palette.tile)),
        const SizedBox(height: 10),
        ChunkyButton(
          label: cost == 0 ? 'Ücretsiz bitir' : 'Hemen tamamla  $cost',
          icon: cost == 0 ? Icons.check : Icons.diamond,
          color: cost == 0 ? Palette.good : Palette.brass,
          expand: true,
          onPressed: () => toast(context, c.run((g, n) => g.finishNow(type, n))),
        ),
      ]),
    );
  }

  Widget _stations(BuildContext context, Game g, GameController c, int now) {
    final b = g.state.b(type);
    final cap = Economy.stationCap(b.level);
    final total = Economy.stationSlots(maxBuildingLevel);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${type.stationName} istasyonları',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        Text(
          'Anında ve ucuz yükselir. Seviye tavanı: $cap. '
          '${type.produces != null ? 'Her seviye üretimi %0,25 artırır.' : type == BuildingType.warehouse ? 'Her seviye kapasiteyi %1 artırır.' : 'Her seviye asker kapasitesini %1 artırır.'}',
          style: const TextStyle(color: Palette.textSoft, fontSize: 12),
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 5,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 2,
          crossAxisSpacing: 6,
          childAspectRatio: 0.62,
          children: [
            for (var i = 0; i < total; i++)
              if (i < b.stations.length)
                _station(context, g, c, now, i)
              else
                Opacity(
                  opacity: 0.4,
                  child: Chunky(
                    color: Palette.sand,
                    padding: const EdgeInsets.all(4),
                    child: const Center(child: Icon(Icons.lock, size: 18)),
                  ),
                ),
          ],
        ),
      ],
    );
  }

  Widget _station(BuildContext context, Game g, GameController c, int now, int i) {
    final b = g.state.b(type);
    final lvl = b.stations[i];
    final blocker = g.stationBlocker(type, i);
    final capped = lvl >= Economy.stationCap(b.level);
    final cost = Economy.stationCost(lvl + 1);
    return Chunky(
      color: blocker == null ? Palette.surface : Palette.sand,
      padding: const EdgeInsets.all(4),
      onTap: () => toast(context, c.run((g, n) => g.upgradeStation(type, i, n))),
      semanticLabel: '${type.stationName} ${i + 1}, seviye $lvl',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Icon(buildingIcon(type), size: 20, color: Palette.rust),
          Text('$lvl', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          if (capped)
            const Icon(Icons.lock_clock, size: 14, color: Palette.textSoft)
          else
            FittedBox(
              child: ResAmount(type.stationRes, cost,
                  size: 11, enough: g.state.resources[type.stationRes] >= cost),
            ),
        ],
      ),
    );
  }
}

/// Muhafız Koğuşu: üç asker tipinin eğitimi.
class TrainingPanel extends ConsumerStatefulWidget {
  const TrainingPanel({super.key});

  @override
  ConsumerState<TrainingPanel> createState() => _TrainingPanelState();
}

class _TrainingPanelState extends ConsumerState<TrainingPanel> {
  final Map<TroopType, double> _amount = {for (final t in TroopType.values) t: 0};

  @override
  Widget build(BuildContext context) {
    final g = ref.watch(gameProvider);
    final c = ref.read(gameProvider.notifier);
    final now = c.now();
    final room = (g.troopCap() - g.troopsTotal()).clamp(0, 1 << 30);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Asker eğitimi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        Text('Askerler dizilişteki kahramanlara sınıfına göre dağılır ve can/saldırı ekler. '
            'Boş kapasite: $room',
            style: const TextStyle(color: Palette.textSoft, fontSize: 12)),
        const SizedBox(height: 8),
        for (final t in TroopType.values) ...[
          Chunky(
            color: Palette.surface,
            child: Column(children: [
              Row(children: [
                Icon(troopIcon(t), color: Palette.rust),
                const SizedBox(width: 6),
                Text(t.label, style: const TextStyle(fontWeight: FontWeight.w900)),
                const Spacer(),
                Text('Mevcut: ${g.state.troops[t]}', style: const TextStyle(fontWeight: FontWeight.w700)),
              ]),
              if (g.state.training[t] case final job?)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '${job.count} asker eğitimde · ${fmtDuration(((job.endsAt - now) / 1000).ceil().clamp(0, 1 << 30))}',
                    style: const TextStyle(fontWeight: FontWeight.w800, color: Palette.tile),
                  ),
                )
              else if (room > 0) ...[
                Slider(
                  value: _amount[t]!.clamp(0, room.toDouble()),
                  max: room.toDouble(),
                  divisions: room,
                  activeColor: Palette.dust,
                  label: '${_amount[t]!.round()}',
                  onChanged: (v) => setState(() => _amount[t] = v),
                ),
                Row(children: [
                  Expanded(
                    child: CostRow(t.unitCost.scale(_amount[t]!.round()), g.state.resources),
                  ),
                  ChunkyButton(
                    label: 'Eğit ${_amount[t]!.round()}',
                    onPressed: _amount[t]!.round() > 0
                        ? () {
                            final n = _amount[t]!.round();
                            toast(context, c.run((g, now) => g.train(t, n, now)));
                            setState(() => _amount[t] = 0);
                          }
                        : null,
                  ),
                ]),
              ],
            ]),
          ),
          const SizedBox(height: 6),
        ],
      ],
    );
  }
}
