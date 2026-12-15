import 'package:flame/game.dart' show GameWidget;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:haven_rules/haven_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../game/game_controller.dart';
import '../scene/base_game.dart';
import 'building_sheet.dart';
import 'home_shell.dart';
import 'kit.dart';
import 'theme.dart';

/// Hanın avlusu: Flame sahnesi ve üstünde kuyruk paneli.
class BaseScreen extends ConsumerStatefulWidget {
  const BaseScreen({super.key});

  @override
  ConsumerState<BaseScreen> createState() => _BaseScreenState();
}

class _BaseScreenState extends ConsumerState<BaseScreen> {
  late final BaseGame _scene;
  bool _queueOpen = false;

  @override
  void initState() {
    super.initState();
    final c = ref.read(gameProvider.notifier);
    _scene = BaseGame(
      logic: () => ref.read(gameProvider),
      now: c.now,
      onOpenBuilding: (t) => showBuildingSheet(context, t),
      onCollect: (t) => toast(context, c.run((g, n) => g.collect(t, n))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final g = ref.watch(gameProvider);
    final now = ref.read(gameProvider.notifier).now();
    final anyPending = BuildingType.values.any((t) => g.pending(t, now) > 0);
    return Stack(
      children: [
        Positioned.fill(child: GameWidget(game: _scene)),
        Positioned(
          left: 8,
          right: 8,
          top: 8,
          child: GestureDetector(
            onTap: () => setState(() => _queueOpen = !_queueOpen),
            child: _queueOpen ? const QueuePanel() : const QueueChip(),
          ),
        ),
        Positioned(
          right: 10,
          bottom: 10,
          child: GlossButton(
            label: 'Hepsini topla',
            icon: Icons.download,
            color: GlossColor.green,
            onPressed: anyPending
                ? () => toast(context, ref.read(gameProvider.notifier).run((g, t) => g.collectAll(t)))
                : null,
          ),
        ),
      ],
    );
  }
}

/// Kapalı kuyruk paneli: ilk inşaat ve toplam iş sayısı.
class QueueChip extends ConsumerWidget {
  const QueueChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gameProvider);
    final now = ref.read(gameProvider.notifier).now();
    final building = BuildingType.values.where((t) => g.state.b(t).upgrading).toList();
    final text = building.isEmpty
        ? 'İnşaat kuyruğu boşta'
        : '${building.first.label}  ${fmtDuration(g.remainingSeconds(building.first, now))}';
    return Align(
      alignment: Alignment.topLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Palette.shadow.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Palette.ink, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.construction, size: 16, color: Palette.brass),
            const SizedBox(width: 6),
            Text(
              text,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
            ),
            const Icon(Icons.expand_more, color: Colors.white, size: 18),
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
        rows.add(
          _row(
            icon: Icons.construction,
            title: '${t.label} → Sv. ${g.state.b(t).level + 1}',
            right: fmtDuration(g.remainingSeconds(t, now)),
            action: cost == 0 ? 'Bitir' : '$cost',
            actionIcon: cost == 0 ? null : Icons.diamond,
            onAction: () => toast(context, c.run((g, n) => g.finishNow(t, n))),
          ),
        );
      } else {
        rows.add(_row(icon: Icons.construction, title: 'İnşaat kuyruğu ${i + 1}', right: 'Boşta'));
      }
    }
    if (slots == 1 && !g.state.secondQueuePermanent) {
      rows.add(
        _row(
          icon: Icons.add_box,
          title: '2. inşaat kuyruğu (2 gün)',
          right: '',
          action: '${Game.rentQueueGems}',
          actionIcon: Icons.diamond,
          onAction: () => toast(context, c.run((g, n) => g.rentSecondQueue(n))),
        ),
      );
    } else if (g.state.secondQueueUntil > now && !g.state.secondQueuePermanent) {
      rows.add(
        _row(
          icon: Icons.timer,
          title: '2. kuyruk kalan süre',
          right: fmtDuration((g.state.secondQueueUntil - now) ~/ 1000),
        ),
      );
    }
    for (final t in TroopType.values) {
      final job = g.state.training[t];
      if (job == null) continue;
      rows.add(
        _row(
          icon: troopIcon(t),
          title: '${t.label} eğitimi (${job.count})',
          right: fmtDuration(((job.endsAt - now) / 1000).ceil().clamp(0, 1 << 30)),
          action: 'Bitir',
          onAction: () => toast(context, c.run((g, n) => g.finishTraining(t, n))),
        ),
      );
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
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Icon(icon, size: 18, color: Palette.rust),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          right,
          style: const TextStyle(fontWeight: FontWeight.w800, color: Palette.tile),
        ),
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
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (actionIcon != null) Icon(actionIcon, size: 14, color: Colors.white),
                  Text(
                    action,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
