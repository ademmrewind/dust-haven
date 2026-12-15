import 'dart:async';

import 'package:flame/game.dart' show GameWidget;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:haven_rules/haven_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../game/game_controller.dart';
import '../scene/battle_game.dart';
import 'patrol_screen.dart';
import 'kit.dart';
import 'theme.dart';

/// Oyuncunun hız ve otomatik tercihleri (oturum boyunca).
bool _prefFast = false;
bool _prefAuto = false;

class BattleScreen extends ConsumerStatefulWidget {
  const BattleScreen({super.key, required this.stage, required this.battle});
  final int stage;
  final Battle battle;

  @override
  ConsumerState<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends ConsumerState<BattleScreen> {
  Timer? _timer;
  String _log = 'Mevziler alınıyor…';
  bool _done = false;
  late final BattleGame _scene;

  Battle get b => widget.battle;
  bool get speedOk => widget.stage >= speedUnlockStage;
  bool get autoOk => widget.stage >= autoUnlockStage;
  bool get fast => speedOk && _prefFast;
  bool get auto => autoOk && _prefAuto;

  @override
  void initState() {
    super.initState();
    b.autoPlayer = auto;
    _scene = BattleGame(battle: b, region: Campaign.stage(widget.stage).region.name, onUnitTap: _requestUlt)
      ..speed = fast ? 2 : 1;
    // Giriş yürüyüşünden sonra savaş başlar.
    Future<void>.delayed(const Duration(milliseconds: 1300), () {
      if (mounted) _schedule();
    });
  }

  void _schedule() {
    _timer?.cancel();
    _scene.speed = fast ? 2 : 1;
    _timer = Timer.periodic(Duration(milliseconds: fast ? 330 : 660), (_) => _step());
  }

  void _requestUlt(int i) {
    final u = b.units[i];
    if (auto || u.side != Side.player || !u.alive || !u.ultReady) return;
    setState(() => b.requestUltimate(i));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _step() {
    if (b.finished) return;
    final events = b.step();
    _scene.play(events);
    setState(() {
      for (final e in events) {
        switch (e.kind) {
          case EventKind.round:
            _log = 'Tur ${e.round}/${Battle.maxRounds}';
          case EventKind.attack || EventKind.heal || EventKind.ultimate:
            final u = b.units[e.actor];
            _log = e.kind == EventKind.ultimate
                ? '${u.name}: ${u.cls.ultimateName}!'
                : e.kind == EventKind.heal
                ? '${u.name} sargı yaptı'
                : '${u.name} saldırdı';
          case EventKind.death:
            _log = '${b.units[e.actor].name} düştü';
          case EventKind.end:
            break;
        }
      }
    });
    if (b.finished && !_done) {
      _done = true;
      _timer?.cancel();
      Future<void>.delayed(const Duration(milliseconds: 1400), _finish);
    }
  }

  Future<void> _finish() async {
    StageOutcome? out;
    final c = ref.read(gameProvider.notifier);
    c.run((g, now) => out = g.finishStage(widget.stage, b.result!, now));
    if (!mounted || out == null) return;
    final o = out!;
    final g = ref.read(gameProvider);
    final again = await showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Palette.bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Palette.ink, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                o.result.won ? 'Zafer!' : 'Yenilgi',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: o.result.won ? Palette.good : Palette.agate,
                ),
              ),
              if (o.result.won) Stars(o.result.stars, max: 3, size: 34),
              const SizedBox(height: 6),
              Text(
                o.result.won
                    ? '${o.result.rounds} turda kazandın.'
                    : o.result.rounds >= Battle.maxRounds
                    ? 'Süre doldu: ${Battle.maxRounds} turda bitiremeyen kaybeder.'
                    : 'Kahramanlarını güçlendirip tekrar dene: seviye, yıldız, asker.',
                textAlign: TextAlign.center,
              ),
              if (!o.reward.isEmpty) ...[
                const SizedBox(height: 10),
                const Text('Ödül', style: TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [for (final e in o.reward.entries) ResAmount(e.key, e.value, size: 16)],
                ),
              ],
              if (o.firstClear && widget.stage + 1 == speedUnlockStage ||
                  o.firstClear && widget.stage + 1 == autoUnlockStage) ...[
                const SizedBox(height: 8),
                Text(
                  widget.stage + 1 == speedUnlockStage ? 'Yeni: 2x hız açıldı!' : 'Yeni: Otomatik savaş açıldı!',
                  style: const TextStyle(fontWeight: FontWeight.w900, color: Palette.tile),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: GlossButton(label: 'Geri', color: GlossColor.light, onPressed: () => Navigator.pop(ctx, 0)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GlossButton(
                      label: o.result.won ? 'Sıradaki' : 'Tekrar',
                      color: GlossColor.red,
                      onPressed: o.result.won && g.state.highestStage >= campaignStages
                          ? null
                          : () => Navigator.pop(ctx, 1),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    final nav = Navigator.of(context);
    nav.pop();
    if (again == 1) {
      openBattle(nav.context, ref, ref.read(gameProvider).nextStage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final player = [
      for (var i = 0; i < b.units.length; i++)
        if (b.units[i].side == Side.player) i,
    ];
    final stage = Campaign.stage(widget.stage);
    return Scaffold(
      backgroundColor: Palette.dust,
      body: Stack(
        children: [
          Positioned.fill(child: GameWidget(game: _scene)),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                  child: Row(
                    children: [
                      Chunky(
                        padding: const EdgeInsets.all(6),
                        color: Palette.surface,
                        onTap: () => Navigator.of(context).maybePop(),
                        child: const Icon(Icons.arrow_back, size: 22),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Palette.shadow.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Palette.ink, width: 2),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bölüm ${widget.stage}${stage.boss ? ' · Patron' : ''} · ${stage.region.name}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                              ),
                              Text(
                                _log,
                                style: const TextStyle(color: Palette.sand, fontWeight: FontWeight.w700, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                // Kahraman şeridi: enerjisi dolan karta dokun → ultimate.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(children: [for (final i in player) Expanded(child: _heroCard(i))]),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: GlossButton(
                          label: fast ? '2x' : '1x',
                          icon: speedOk ? Icons.fast_forward : Icons.lock,
                          color: fast ? GlossColor.yellow : GlossColor.light,
                          onPressed: speedOk
                              ? () => setState(() {
                                  _prefFast = !_prefFast;
                                  if (!_done && _timer != null) _schedule();
                                  _scene.speed = fast ? 2 : 1;
                                })
                              : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GlossButton(
                          label: 'Otomatik',
                          icon: autoOk ? Icons.smart_toy : Icons.lock,
                          color: auto ? GlossColor.blue : GlossColor.light,
                          onPressed: autoOk
                              ? () => setState(() {
                                  _prefAuto = !_prefAuto;
                                  b.autoPlayer = auto;
                                })
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!speedOk || !autoOk)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      !speedOk
                          ? '2x hız $speedUnlockStage. bölümde açılır'
                          : 'Otomatik $autoUnlockStage. bölümde açılır',
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroCard(int i) {
    final u = b.units[i];
    final ready = u.alive && u.ultReady && !auto;
    final requested = b.isUltRequested(i);
    final color = u.heroId == null ? Palette.tile : rarityColor(heroDef(u.heroId!).rarity);
    return GestureDetector(
      onTap: () => _requestUlt(i),
      child: Opacity(
        opacity: u.alive ? 1 : 0.4,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: requested ? Colors.white : (ready ? Palette.energy : Palette.ink),
              width: ready || requested ? 3.5 : 2,
            ),
            boxShadow: const [BoxShadow(color: Palette.ink, offset: Offset(0, 3))],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(u.alive ? classIcon(u.cls) : Icons.close, color: Colors.white, size: 22),
              Text(
                u.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11),
              ),
              const SizedBox(height: 3),
              Bar(value: u.hp / u.maxHp, color: Palette.hp, height: 6),
              const SizedBox(height: 2),
              Bar(value: u.energy / Battle.energyMax, color: Palette.energy, height: 6),
              if (ready)
                const Text(
                  'ULTİ!',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 10),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
