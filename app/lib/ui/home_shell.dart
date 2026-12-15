import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:haven_rules/haven_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../game/game_controller.dart';
import 'base_screen.dart';
import 'heroes_screen.dart';
import 'patrol_screen.dart';
import 'summon_screen.dart';
import 'theme.dart';

void toast(BuildContext context, String? msg) {
  if (msg == null) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2)));
}

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _tab = 0;
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(
      onResume: () {
        final rep = ref.read(gameProvider.notifier).resume();
        if (rep != null && mounted) showOfflineReport(context, rep);
      },
      onPause: () => ref.read(gameProvider.notifier).pause(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = ref.read(gameProvider.notifier);
      ref.read(gameProvider);
      final rep = c.pendingReport;
      c.pendingReport = null;
      if (rep != null && mounted) showOfflineReport(context, rep);
    });
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const tabs = [BaseScreen(), HeroesScreen(), SummonScreen(), PatrolScreen()];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const TopBar(),
            Expanded(child: IndexedStack(index: _tab, children: tabs)),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        backgroundColor: Palette.sand,
        indicatorColor: Palette.brass,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.fort), label: 'Han'),
          NavigationDestination(icon: Icon(Icons.groups), label: 'Kahraman'),
          NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'Çağrı'),
          NavigationDestination(icon: Icon(Icons.map), label: 'Devriye'),
        ],
      ),
    );
  }
}

/// Üst şerit: kaynaklar, Akik, Ana Avlu seviyesi ve takım gücü.
class TopBar extends ConsumerWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gameProvider);
    final r = g.state.resources;
    final cap = g.storageCap();
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: const BoxDecoration(
        color: Palette.shadow,
        border: Border(bottom: BorderSide(color: Palette.ink, width: 2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _pill(Icons.fort, 'Avlu ${g.state.hqLevel}', Palette.brass),
              const SizedBox(width: 8),
              _pill(Icons.fitness_center, fmt(g.teamPower()), Palette.dust),
              const Spacer(),
              GestureDetector(
                onLongPress: () => _devMenu(context, ref),
                child: _pill(Icons.diamond, fmt(r[Res.gems]), Palette.agate),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final res in Res.basics)
                ResAmount(res, r[res], color: r[res] >= cap ? Palette.brass : Colors.white),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pill(IconData icon, String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Palette.ink, width: 1.5),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        ]),
      );

  /// Gizli test menüsü: Akik simgesine uzun bas.
  void _devMenu(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Test menüsü', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
            const SizedBox(height: 12),
            ChunkyButton(
              label: 'Kaynak ve Akik ekle',
              expand: true,
              onPressed: () {
                ref.read(gameProvider.notifier).devGrant();
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 8),
            ChunkyButton(
              label: 'Oyunu sıfırla',
              color: Palette.agate,
              expand: true,
              onPressed: () {
                ref.read(gameProvider.notifier).resetGame();
                Navigator.pop(ctx);
              },
            ),
          ]),
        ),
      ),
    );
  }
}

Future<void> showOfflineReport(BuildContext context, OfflineReport rep) {
  final capped = rep.awaySeconds >= offlineCapHours * 3600;
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Palette.bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Palette.ink, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Tekrar hoş geldin!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Text('Uzakta kaldığın süre: ${fmtDuration(rep.awaySeconds)}',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Bar(
            value: rep.awaySeconds / (offlineCapHours * 3600),
            color: capped ? Palette.brass : Palette.good,
            height: 12,
          ),
          const SizedBox(height: 4),
          Text('En fazla $offlineCapHours saatlik üretim birikir.',
              style: const TextStyle(color: Palette.textSoft, fontSize: 12)),
          const SizedBox(height: 14),
          const Text('Hancıların topladıkları', style: TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Wrap(spacing: 14, runSpacing: 8, children: [
            for (final e in rep.gained.entries) ResAmount(e.key, e.value, size: 18),
          ]),
          const SizedBox(height: 16),
          ChunkyButton(label: 'Tamam', expand: true, onPressed: () => Navigator.pop(ctx)),
        ]),
      ),
    ),
  );
}
