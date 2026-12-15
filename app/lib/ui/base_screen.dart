import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:haven_rules/haven_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../game/game_controller.dart';
import 'building_sheet.dart';
import 'home_shell.dart';
import 'theme.dart';

/// Hanın avlusu: kuyruklar ve binalar.
class BaseScreen extends ConsumerWidget {
  const BaseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gameProvider);
    final now = ref.read(gameProvider.notifier).now();
    final anyPending = BuildingType.values.any((t) => g.pending(t, now) > 0);
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const QueuePanel(),
        const SizedBox(height: 8),
        Row(children: [
          const Text('Avlu', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const Spacer(),
          ChunkyButton(
            label: 'Hepsini topla',
            icon: Icons.download,
            color: Palette.good,
            onPressed: anyPending
                ? () => toast(context, ref.read(gameProvider.notifier).run((g, t) => g.collectAll(t)))
                : null,
          ),
        ]),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 4,
          crossAxisSpacing: 8,
          childAspectRatio: 1.05,
          children: [for (final t in BuildingType.values) BuildingCard(t)],
        ),
      ],
    );
  }
}

class BuildingCard extends ConsumerWidget {
  const BuildingCard(this.type, {super.key});
  final BuildingType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gameProvider);
    final c = ref.read(gameProvider.notifier);
    final now = c.now();
    final b = g.state.b(type);
    final locked = !b.built && g.state.hqLevel < type.unlockHq;
    final pending = g.pending(type, now);
    final canUpgrade = g.upgradeBlocker(type, now) == null;
    return Opacity(
      opacity: locked ? 0.55 : 1,
      child: Chunky(
        color: b.built ? Palette.surface : Palette.sand,
        onTap: () => showBuildingSheet(context, type),
        padding: const EdgeInsets.all(10),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Palette.dust,
                      shape: BoxShape.circle,
                      border: Border.all(color: Palette.ink, width: 2),
                    ),
                    child: Icon(buildingIcon(type), color: Colors.white, size: 22),
                  ),
                  const Spacer(),
                  if (b.built)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Palette.shadow,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('Sv. ${b.level}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                    ),
                ]),
                const SizedBox(height: 8),
                Text(type.label,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const Spacer(),
                if (locked)
                  Text('Avlu ${type.unlockHq}\'te açılır',
                      style: const TextStyle(color: Palette.textSoft, fontWeight: FontWeight.w700))
                else if (b.upgrading) ...[
                  Bar(
                    value: 1 -
                        g.remainingSeconds(type, now) /
                            Economy.upgradeSeconds(type, b.level + 1).clamp(1, 1 << 30),
                    color: Palette.tile,
                  ),
                  const SizedBox(height: 2),
                  Text(fmtDuration(g.remainingSeconds(type, now)),
                      style: const TextStyle(fontWeight: FontWeight.w800, color: Palette.tile)),
                ] else if (!b.built)
                  const Text('Kurulabilir', style: TextStyle(fontWeight: FontWeight.w800, color: Palette.good))
                else if (type.produces != null)
                  Text('${fmt(g.rate(type))}/sa',
                      style: const TextStyle(fontWeight: FontWeight.w700, color: Palette.textSoft))
                else
                  Text(type.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: Palette.textSoft)),
              ],
            ),
            if (pending > 0 && type.produces != null)
              Positioned(
                right: 0,
                top: 40,
                child: GestureDetector(
                  onTap: () => toast(context, c.run((g, t) => g.collect(type, t))),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Palette.ink, width: 2),
                    ),
                    child: ResAmount(type.produces!, pending),
                  ),
                ),
              ),
            if (canUpgrade && !b.upgrading)
              const Positioned(
                left: 30,
                top: 0,
                child: Icon(Icons.arrow_circle_up, color: Palette.good, size: 20),
              ),
          ],
        ),
      ),
    );
  }
}

/// Bina, eğitim kuyruklarını tek listede gösterir.
class QueuePanel extends ConsumerWidget {
  const QueuePanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gameProvider);
    final c = ref.read(gameProvider.notifier);
    final now = c.now();
    final building = BuildingType.values.where((t) => g.state.b(t).upgrading).toList();
    final slots = g.buildSlots(now);
    final rows = <Widget>[];
    for (var i = 0; i < slots; i++) {
      if (i < building.length) {
        final t = building[i];
        final cost = g.finishCost(t, now);
        rows.add(_row(
          icon: Icons.construction,
          title: '${t.label} → Sv. ${g.state.b(t).level + 1}',
          right: fmtDuration(g.remainingSeconds(t, now)),
          action: cost == 0 ? 'Bitir' : '$cost',
          actionIcon: cost == 0 ? null : Icons.diamond,
          onAction: () => toast(context, c.run((g, n) => g.finishNow(t, n))),
        ));
      } else {
        rows.add(_row(icon: Icons.construction, title: 'İnşaat kuyruğu ${i + 1}', right: 'Boşta'));
      }
    }
    if (slots == 1 && !g.state.secondQueuePermanent) {
      rows.add(_row(
        icon: Icons.add_box,
        title: '2. inşaat kuyruğu (2 gün)',
        right: '',
        action: '${Game.rentQueueGems}',
        actionIcon: Icons.diamond,
        onAction: () => toast(context, c.run((g, n) => g.rentSecondQueue(n))),
      ));
    } else if (g.state.secondQueueUntil > now && !g.state.secondQueuePermanent) {
      rows.add(_row(
        icon: Icons.timer,
        title: '2. kuyruk kalan süre',
        right: fmtDuration((g.state.secondQueueUntil - now) ~/ 1000),
      ));
    }
    for (final t in TroopType.values) {
      final job = g.state.training[t];
      if (job == null) continue;
      rows.add(_row(
        icon: troopIcon(t),
        title: '${t.label} eğitimi (${job.count})',
        right: fmtDuration(((job.endsAt - now) / 1000).ceil().clamp(0, 1 << 30)),
        action: 'Bitir',
        onAction: () => toast(context, c.run((g, n) => g.finishTraining(t, n))),
      ));
    }
    return Chunky(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      color: Palette.surface,
      child: Column(children: rows),
    );
  }

  Widget _row({
    required IconData icon,
    required String title,
    required String right,
    String? action,
    IconData? actionIcon,
    VoidCallback? onAction,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Icon(icon, size: 18, color: Palette.rust),
          const SizedBox(width: 8),
          Expanded(
            child: Text(title,
                style: const TextStyle(fontWeight: FontWeight.w800),
                overflow: TextOverflow.ellipsis),
          ),
          Text(right, style: const TextStyle(fontWeight: FontWeight.w800, color: Palette.tile)),
          if (action != null) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onAction,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Palette.brass,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Palette.ink, width: 1.5),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (actionIcon != null) Icon(actionIcon, size: 14, color: Colors.white),
                  Text(action,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                ]),
              ),
            ),
          ],
        ]),
      );
}
