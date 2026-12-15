import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:haven_rules/haven_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../game/game_controller.dart';
import 'home_shell.dart';
import 'kit.dart';
import 'theme.dart';

Future<void> showBuildingSheet(BuildContext context, BuildingType type) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  showDragHandle: false,
  builder: (_) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.72,
    maxChildSize: 0.95,
    builder: (ctx, scroll) => BuildingSheet(type, scroll: scroll),
  ),
);

class BuildingSheet extends ConsumerStatefulWidget {
  const BuildingSheet(this.type, {super.key, required this.scroll});
  final BuildingType type;
  final ScrollController scroll;

  @override
  ConsumerState<BuildingSheet> createState() => _BuildingSheetState();
}

class _BuildingSheetState extends ConsumerState<BuildingSheet> {
  int _selected = 0;
  bool _showUpgrade = false;

  BuildingType get type => widget.type;

  @override
  Widget build(BuildContext context) {
    final g = ref.watch(gameProvider);
    final c = ref.read(gameProvider.notifier);
    final now = c.now();
    final b = g.state.b(type);
    final maxed = b.level >= maxBuildingLevel;
    final showUpgrade = _showUpgrade || !b.built || !type.hasStations || b.upgrading;

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFE6EEF0),
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        border: Border(top: BorderSide(color: Palette.ink, width: 2.5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView(
        controller: widget.scroll,
        padding: EdgeInsets.zero,
        children: [
          // Başlık: bina adı, seviye ve yükselt tuşu.
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF3F7A7E), Kit.header],
              ),
              border: Border(bottom: BorderSide(color: Palette.ink, width: 2)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedText(
                    b.built ? '${type.label} Sv. ${b.level}' : type.label,
                    size: 22,
                    align: TextAlign.left,
                    maxLines: 1,
                  ),
                ),
                if (b.built && !maxed && type.hasStations && !b.upgrading)
                  GlossButton(
                    label: _showUpgrade ? 'Geri dön' : 'Yükselt',
                    onPressed: () => setState(() => _showUpgrade = !_showUpgrade),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  type.description,
                  style: const TextStyle(color: Palette.textSoft, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                if (showUpgrade)
                  _upgradePanel(g, c, now)
                else ...[
                  _stationDetail(g, c, now),
                  const SizedBox(height: 10),
                  _stationGrid(g),
                ],
                if (type == BuildingType.barracks && b.built) ...[const SizedBox(height: 14), const TrainingPanel()],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------- yükseltme

  Widget _upgradePanel(Game g, GameController c, int now) {
    final b = g.state.b(type);
    if (b.upgrading) return _upgrading(g, c, now);
    if (b.level >= maxBuildingLevel) {
      return const InsetBox(
        child: Center(
          child: Text('En yüksek seviyede.', style: TextStyle(fontWeight: FontWeight.w900)),
        ),
      );
    }
    final target = b.level + 1;
    final blocker = g.upgradeBlocker(type, now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _effects(g, b),
        const SizedBox(height: 10),
        GamePanel(
          title: 'Gereklilikler',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final e
                  in (type == BuildingType.hq ? Economy.hqRequirements(target) : const <BuildingType, int>{}).entries)
                _reqRow(
                  icon: buildingIcon(e.key),
                  text: '${e.key.label} Sv. ${e.value}',
                  ok: g.state.b(e.key).level >= e.value,
                ),
              if (type != BuildingType.hq && b.built)
                _reqRow(icon: Icons.fort, text: '${BuildingType.hq.label} Sv. $target', ok: g.state.hqLevel >= target),
              if (!b.built && g.state.hqLevel < type.unlockHq)
                _reqRow(icon: Icons.fort, text: '${BuildingType.hq.label} Sv. ${type.unlockHq}', ok: false),
              for (final e in Economy.upgradeCost(type, target).entries)
                _reqRow(
                  res: e.key,
                  text: '${fmt(g.state.resources[e.key])}/${fmt(e.value)}',
                  ok: g.state.resources[e.key] >= e.value,
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Süre: ${fmtDuration(Economy.upgradeSeconds(type, target))}',
          textAlign: TextAlign.right,
          style: const TextStyle(fontWeight: FontWeight.w800, color: Palette.textSoft),
        ),
        if (blocker != null && blocker != 'Kaynak yetersiz.')
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              blocker,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Palette.agate, fontWeight: FontWeight.w800),
            ),
          ),
        const SizedBox(height: 8),
        GlossButton(
          label: b.built ? 'Yükselt' : 'Kur',
          icon: Icons.arrow_upward,
          color: GlossColor.green,
          expand: true,
          sub: OutlinedText(fmtDuration(Economy.upgradeSeconds(type, target)), size: 13, strokeWidth: 2.5),
          onPressed: blocker == null
              ? () {
                  toast(context, c.run((g, n) => g.startUpgrade(type, n)));
                  setState(() => _showUpgrade = false);
                }
              : null,
        ),
      ],
    );
  }

  Widget _reqRow({IconData? icon, Res? res, required String text, required bool ok}) => Container(
    margin: const EdgeInsets.symmetric(vertical: 3),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(color: Kit.tileBlue, borderRadius: BorderRadius.circular(10)),
    child: Row(
      children: [
        if (res != null)
          Icon(resIcon(res), color: resColor(res), size: 24)
        else
          Icon(icon, color: Palette.rust, size: 24),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: ok ? Palette.ink : Palette.agate),
          ),
        ),
        Icon(ok ? Icons.check_circle : Icons.cancel, color: ok ? const Color(0xFF55B144) : Palette.agate, size: 26),
      ],
    ),
  );

  Widget _effects(Game g, BuildingState b) {
    final lines = <(String, String)>[];
    final next = b.level + 1;
    if (type.produces != null) {
      final now = g.rate(type);
      final after = Economy.ratePerHour(type, next, b.stationSum);
      lines.add(('Üretim (saatte)', '${fmt(now)} → ${fmt(after)}'));
    }
    if (type == BuildingType.warehouse) lines.add(('Kapasite', fmt(g.storageCap())));
    if (type == BuildingType.barracks) lines.add(('Asker kapasitesi', '${g.troopsTotal()} / ${g.troopCap()}'));
    if (type == BuildingType.hq) lines.add(('Kahraman seviye tavanı', '${g.levelCap()} → ${HeroMath.levelCap(next)}'));
    if (type.hasStations) {
      lines.add(('İstasyon yuvası', '${Economy.stationSlots(b.level)} → ${Economy.stationSlots(next)}'));
    }
    if (lines.isEmpty) return const SizedBox.shrink();
    return GamePanel(
      title: 'Yükseltme etkisi',
      child: Column(
        children: [
          for (final (k, v) in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Text(k, style: const TextStyle(fontWeight: FontWeight.w800)),
                  const Spacer(),
                  Text(
                    v,
                    style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF3E8A35)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _upgrading(Game g, GameController c, int now) {
    final b = g.state.b(type);
    final total = Economy.upgradeSeconds(type, b.level + 1);
    final left = g.remainingSeconds(type, now);
    final cost = g.finishCost(type, now);
    return GamePanel(
      title: 'Sv. ${b.level + 1} yükseltiliyor',
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Bar(value: 1 - left / total, color: Palette.tile, height: 24),
              OutlinedText(fmtDuration(left), size: 15, strokeWidth: 2.5),
            ],
          ),
          const SizedBox(height: 10),
          GlossButton(
            label: cost == 0 ? 'Ücretsiz bitir' : 'Hemen tamamla',
            icon: cost == 0 ? Icons.check : Icons.diamond,
            color: cost == 0 ? GlossColor.green : GlossColor.yellow,
            expand: true,
            sub: cost == 0 ? null : OutlinedText('$cost Akik', size: 13, strokeWidth: 2.5),
            onPressed: () => toast(context, c.run((g, n) => g.finishNow(type, n))),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ istasyon

  Widget _stationDetail(Game g, GameController c, int now) {
    final b = g.state.b(type);
    final i = _selected.clamp(0, b.stations.length - 1);
    final lvl = b.stations[i];
    final cap = Economy.stationCap(b.level);
    final cost = Economy.stationCost(lvl + 1);
    final blocker = g.stationBlocker(type, i);
    final effect = type.produces != null
        ? 'Her seviye üretimi %0,25 artırır.'
        : type == BuildingType.warehouse
        ? 'Her seviye kapasiteyi %1 artırır.'
        : 'Her seviye asker kapasitesini %1 artırır.';
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Kit.body,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Palette.ink, width: 2),
        boxShadow: const [BoxShadow(color: Color(0x44000000), offset: Offset(0, 3))],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 86,
                height: 86,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Kit.tileBlue,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Palette.ink, width: 2),
                ),
                child: Transform.scale(
                  scale: 1.7,
                  child: Image.asset('assets/images/stations/${type.name}.png', fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${type.stationName} ${i + 1}',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                    ),
                    Text(
                      effect,
                      style: const TextStyle(color: Palette.textSoft, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              GlossButton(
                label: 'Yükselt',
                color: lvl >= cap ? GlossColor.gray : GlossColor.blue,
                sub: lvl >= cap
                    ? const OutlinedText('Tavan', size: 12, strokeWidth: 2.5)
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(resIcon(type.stationRes), size: 14, color: Colors.white),
                          const SizedBox(width: 2),
                          OutlinedText(
                            fmt(cost),
                            size: 13,
                            strokeWidth: 2.5,
                            color: g.state.resources[type.stationRes] >= cost ? Colors.white : const Color(0xFFFFB0A8),
                          ),
                        ],
                      ),
                onPressed: blocker == null ? () => toast(context, c.run((g, n) => g.upgradeStation(type, i, n))) : null,
              ),
            ],
          ),
          const SizedBox(height: 10),
          _infoBar('Seviye', '$lvl / $cap', lvl / (cap == 0 ? 1 : cap)),
          if (type.produces != null) ...[
            const SizedBox(height: 6),
            _infoBar('Üretim', '${fmt(g.rate(type))}/sa', null),
          ],
        ],
      ),
    );
  }

  Widget _infoBar(String label, String value, double? fill) => Row(
    children: [
      Container(
        width: 80,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFE6EEF0),
          borderRadius: const BorderRadius.horizontal(left: Radius.circular(10)),
          border: Border.all(color: const Color(0xFFB6C8CB)),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900, color: Palette.textSoft),
        ),
      ),
      Expanded(
        child: Container(
          height: 32,
          decoration: BoxDecoration(
            color: const Color(0xFF7E9CA3),
            borderRadius: const BorderRadius.horizontal(right: Radius.circular(10)),
            border: Border.all(color: const Color(0xFF5E7A80)),
          ),
          child: Stack(
            children: [
              if (fill != null)
                FractionallySizedBox(
                  widthFactor: fill.clamp(0, 1),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFFA9D8E0),
                      borderRadius: BorderRadius.horizontal(right: Radius.circular(10)),
                    ),
                  ),
                ),
              Center(child: OutlinedText(value, size: 15, strokeWidth: 2.5)),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _stationGrid(Game g) {
    final b = g.state.b(type);
    final total = Economy.stationSlots(maxBuildingLevel);
    return GridView.count(
      crossAxisCount: 5,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: [
        for (var i = 0; i < total; i++)
          if (i < b.stations.length)
            GestureDetector(
              onTap: () => setState(() => _selected = i),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: i == _selected ? Palette.brass : Palette.ink,
                    width: i == _selected ? 3.5 : 2,
                  ),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFBFE4EA), Color(0xFF7FB8C2)],
                  ),
                  boxShadow: const [BoxShadow(color: Color(0x55000000), offset: Offset(0, 3))],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Transform.scale(
                        scale: 1.7,
                        child: Image.asset('assets/images/stations/${type.name}.png', fit: BoxFit.cover),
                      ),
                    ),
                    Positioned(right: 4, bottom: 2, child: OutlinedText('${b.stations[i]}', size: 18)),
                    if (g.stationBlocker(type, i) == null)
                      const Positioned(
                        left: 3,
                        top: 3,
                        child: Icon(Icons.arrow_circle_up, color: Color(0xFF55B144), size: 18),
                      ),
                  ],
                ),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF9FB3B7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF6E8488), width: 2),
              ),
              child: const Icon(Icons.lock, color: Colors.white),
            ),
      ],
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
    return GamePanel(
      title: 'Ekip eğitimi',
      trailing: OutlinedText('${g.troopsTotal()}/${g.troopCap()}', size: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Askerler dizilişteki kahramanlara sınıfına göre dağılır; can ve saldırı ekler.',
            style: TextStyle(color: Palette.textSoft, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          for (final t in TroopType.values) ...[
            InsetBox(
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(troopIcon(t), color: Palette.rust),
                      const SizedBox(width: 6),
                      Text(t.label, style: const TextStyle(fontWeight: FontWeight.w900)),
                      const Spacer(),
                      Text('Mevcut: ${g.state.troops[t]}', style: const TextStyle(fontWeight: FontWeight.w800)),
                    ],
                  ),
                  if (g.state.training[t] case final job?)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        '${job.count} asker eğitimde · ${fmtDuration(((job.endsAt - now) / 1000).ceil().clamp(0, 1 << 30))}',
                        style: const TextStyle(fontWeight: FontWeight.w900, color: Palette.tile),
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
                    Row(
                      children: [
                        Expanded(child: CostRow(t.unitCost.scale(_amount[t]!.round()), g.state.resources)),
                        GlossButton(
                          label: 'Eğit ${_amount[t]!.round()}',
                          color: GlossColor.green,
                          fontSize: 15,
                          onPressed: _amount[t]!.round() > 0
                              ? () {
                                  final n = _amount[t]!.round();
                                  toast(context, c.run((g, now) => g.train(t, n, now)));
                                  setState(() => _amount[t] = 0);
                                }
                              : null,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}
