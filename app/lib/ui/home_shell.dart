import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:haven_rules/haven_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../game/game_controller.dart';
import 'base_screen.dart';
import 'heroes_screen.dart';
import 'kit.dart';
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
            Expanded(
              child: IndexedStack(index: _tab, children: tabs),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomBar(index: _tab, onSelect: (i) => setState(() => _tab = i)),
    );
  }
}

/// Alt menü: koyu şerit, seçili sekme yükselir; sağda büyük Devriye tuşu.
class BottomBar extends StatelessWidget {
  const BottomBar({super.key, required this.index, required this.onSelect});
  final int index;
  final void Function(int) onSelect;

  static const _tabs = [(Icons.fort, 'Han'), (Icons.groups, 'Kahraman'), (Icons.auto_awesome, 'Çağrı')];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(6, 6, 6, 6 + bottom),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF55404B), Kit.bar],
        ),
        border: Border(top: BorderSide(color: Palette.ink, width: 2.5)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < _tabs.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  transform: Matrix4.translationValues(0, index == i ? -4 : 0, 0),
                  decoration: BoxDecoration(
                    color: index == i ? Kit.header : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: index == i ? Palette.ink : Colors.transparent, width: 2),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _tabs[i].$1,
                        color: Colors.white,
                        size: 28,
                        shadows: const [Shadow(color: Palette.ink, offset: Offset(1.5, 1.5))],
                      ),
                      OutlinedText(_tabs[i].$2, size: 13, strokeWidth: 2.5),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(width: 4),
          SizedBox(
            width: 108,
            child: GestureDetector(
              onTap: () => onSelect(3),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: index == 3 ? Colors.white : Palette.ink, width: 2.5),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFE88A55), Palette.dust, Palette.rust],
                  ),
                  boxShadow: const [BoxShadow(color: Palette.ink, offset: Offset(0, 3))],
                ),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.map,
                      color: Colors.white,
                      size: 30,
                      shadows: [Shadow(color: Palette.ink, offset: Offset(1.5, 1.5))],
                    ),
                    OutlinedText('Devriye', size: 15, strokeWidth: 3),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Üst şerit: avatar ve Ana Avlu seviyesi, güç, Akik, kaynaklar.
class TopBar extends ConsumerWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(gameProvider);
    final r = g.state.resources;
    final cap = g.storageCap();
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF55404B), Kit.bar],
        ),
        border: Border(bottom: BorderSide(color: Palette.ink, width: 2.5)),
      ),
      child: Row(
        children: [
          // Avatar: Hancı portresi ve Ana Avlu seviyesi.
          GestureDetector(
            onLongPress: () => _devMenu(context, ref),
            child: SizedBox(
              width: 62,
              height: 62,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white, width: 2.5),
                      gradient: LinearGradient(colors: rarityGradient(Rarity.rare)),
                      boxShadow: const [BoxShadow(color: Palette.ink, offset: Offset(0, 2))],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset('assets/images/portraits/hanci.png', fit: BoxFit.cover),
                  ),
                  Positioned(
                    right: -6,
                    bottom: -6,
                    child: Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Kit.header,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: OutlinedText('${g.state.hqLevel}', size: 14, strokeWidth: 2.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ResPill(icon: Icons.sports_mma, iconColor: const Color(0xFF7FD3F7), text: fmt(g.teamPower())),
                    const Spacer(),
                    ResPill(
                      icon: Icons.diamond,
                      iconColor: const Color(0xFFFF6B7A),
                      text: fmt(r[Res.gems]),
                      onPlus: () => toast(context, 'Mağaza henüz yok (Faz 4).'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final res in Res.basics)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            resIcon(res),
                            size: 17,
                            color: Kit.lighten(resColor(res), 0.25),
                            shadows: const [Shadow(color: Colors.black, offset: Offset(1, 1))],
                          ),
                          const SizedBox(width: 2),
                          OutlinedText(
                            fmt(r[res]),
                            size: 13,
                            strokeWidth: 2.5,
                            color: r[res] >= cap ? const Color(0xFFFFD66B) : Colors.white,
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Gizli test menüsü: avatara uzun bas.
  void _devMenu(BuildContext context, WidgetRef ref) {
    showGameDialog<void>(
      context,
      title: 'Test menüsü',
      child: Builder(
        builder: (ctx) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlossButton(
              label: 'Kaynak ve Akik ekle',
              color: GlossColor.green,
              expand: true,
              onPressed: () {
                ref.read(gameProvider.notifier).devGrant();
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 8),
            GlossButton(
              label: 'Oyunu sıfırla',
              color: GlossColor.red,
              expand: true,
              onPressed: () {
                ref.read(gameProvider.notifier).resetGame();
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showOfflineReport(BuildContext context, OfflineReport rep) {
  final capped = rep.awaySeconds >= offlineCapHours * 3600;
  return showGameDialog<void>(
    context,
    title: 'Tekrar hoş geldin!',
    child: Builder(
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InsetBox(
            child: Column(
              children: [
                const Text('Çevrimdışı süre', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                const SizedBox(height: 6),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Bar(
                      value: rep.awaySeconds / (offlineCapHours * 3600),
                      color: capped ? Palette.brass : const Color(0xFF55B144),
                      height: 22,
                    ),
                    OutlinedText(fmtDuration(rep.awaySeconds), size: 14, strokeWidth: 2.5),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'En fazla $offlineCapHours saatlik üretim birikir.',
                  style: TextStyle(color: Palette.textSoft, fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          InsetBox(
            color: const Color(0xFFF6E2A8),
            child: Column(
              children: [
                const Text('Hancıların topladıkları', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [for (final e in rep.gained.entries) RewardTile(res: e.key, amount: e.value)],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GlossButton(label: 'Tamam', expand: true, onPressed: () => Navigator.pop(ctx)),
        ],
      ),
    ),
  );
}

/// Ödül kutucuğu: yeşil kare içinde simge ve miktar.
class RewardTile extends StatelessWidget {
  const RewardTile({super.key, required this.res, required this.amount});
  final Res res;
  final int amount;

  @override
  Widget build(BuildContext context) => Container(
    width: 66,
    height: 66,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: Palette.ink, width: 2),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF7CC765), Color(0xFF3E8A35)],
      ),
    ),
    child: Stack(
      children: [
        Center(
          child: Icon(
            resIcon(res),
            size: 34,
            color: Kit.lighten(resColor(res), 0.2),
            shadows: const [Shadow(color: Palette.ink, offset: Offset(1.5, 1.5))],
          ),
        ),
        Positioned(right: 4, bottom: 2, child: OutlinedText(fmt(amount), size: 14, strokeWidth: 3)),
      ],
    ),
  );
}
