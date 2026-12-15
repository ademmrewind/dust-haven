import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:haven_rules/haven_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../game/game_controller.dart';
import 'patrol_screen.dart';
import 'theme.dart';

/// Oyuncunun hız ve otomatik tercihleri (oturum boyunca).
bool _prefFast = false;
bool _prefAuto = false;

class _Popup {
  _Popup(this.hit, this.at);
  final Hit hit;
  final int at;
}

class BattleScreen extends ConsumerStatefulWidget {
  const BattleScreen({super.key, required this.stage, required this.battle});
  final int stage;
  final Battle battle;

  @override
  ConsumerState<BattleScreen> createState() => _BattleScreenState();
}

class _BattleScreenState extends ConsumerState<BattleScreen> {
  Timer? _timer;
  int _tick = 0;
  int? _actor;
  String _log = 'Savaş başlıyor…';
  final Map<int, _Popup> _popups = {};
  bool _done = false;

  Battle get b => widget.battle;
  bool get speedOk => widget.stage >= speedUnlockStage;
  bool get autoOk => widget.stage >= autoUnlockStage;
  bool get fast => speedOk && _prefFast;
  bool get auto => autoOk && _prefAuto;

  @override
  void initState() {
    super.initState();
    b.autoPlayer = auto;
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: fast ? 350 : 700), (_) => _step());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _step() {
    if (b.finished) return;
    final events = b.step();
    _tick++;
    setState(() {
      for (final e in events) {
        switch (e.kind) {
          case EventKind.round:
            _log = 'Tur ${e.round}/${Battle.maxRounds}';
          case EventKind.attack || EventKind.heal || EventKind.ultimate:
            _actor = e.actor;
            for (final h in e.hits) {
              _popups[h.target] = _Popup(h, _tick);
            }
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
      Future<void>.delayed(const Duration(milliseconds: 600), _finish);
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
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(o.result.won ? 'Zafer!' : 'Yenilgi',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: o.result.won ? Palette.good : Palette.agate,
                )),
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
              Wrap(spacing: 10, runSpacing: 6, alignment: WrapAlignment.center, children: [
                for (final e in o.reward.entries) ResAmount(e.key, e.value, size: 16),
              ]),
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
            Row(children: [
              Expanded(
                child: ChunkyButton(
                  label: 'Geri',
                  color: Palette.surface,
                  foreground: Palette.ink,
                  onPressed: () => Navigator.pop(ctx, 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChunkyButton(
                  label: o.result.won ? 'Sıradaki' : 'Tekrar',
                  color: Palette.agate,
                  onPressed: o.result.won && g.state.highestStage >= campaignStages
                      ? null
                      : () => Navigator.pop(ctx, 1),
                ),
              ),
            ]),
          ]),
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
    final enemy = b.units.where((u) => u.side == Side.enemy).toList();
    final player = b.units.where((u) => u.side == Side.player).toList();
    final stage = Campaign.stage(widget.stage);
    return Scaffold(
      backgroundColor: const Color(0xFF6E3B24),
      appBar: AppBar(
        backgroundColor: Palette.shadow,
        foregroundColor: Colors.white,
        title: Text('Bölüm ${widget.stage}${stage.boss ? ' · Patron' : ''}',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
      ),
      body: SafeArea(
        child: Column(children: [
          const SizedBox(height: 8),
          Text(stage.region.name,
              style: const TextStyle(color: Palette.sand, fontWeight: FontWeight.w800)),
          _row(enemy.where((u) => !u.front).toList()),
          _row(enemy.where((u) => u.front).toList()),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: Palette.ink, borderRadius: BorderRadius.circular(12)),
            child: Text(_log, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
          ),
          const Spacer(),
          _row(player.where((u) => u.front).toList()),
          _row(player.where((u) => !u.front).toList()),
          const SizedBox(height: 8),
          if (!auto)
            const Text('Enerjisi dolan kahramana dokun: ultimate!',
                style: TextStyle(color: Palette.sand, fontSize: 12)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(
                child: ChunkyButton(
                  label: fast ? '2x' : '1x',
                  icon: speedOk ? Icons.fast_forward : Icons.lock,
                  color: fast ? Palette.brass : Palette.surface,
                  foreground: fast ? Colors.white : Palette.ink,
                  onPressed: speedOk
                      ? () => setState(() {
                            _prefFast = !_prefFast;
                            _schedule();
                          })
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChunkyButton(
                  label: 'Otomatik',
                  icon: autoOk ? Icons.smart_toy : Icons.lock,
                  color: auto ? Palette.tile : Palette.surface,
                  foreground: auto ? Colors.white : Palette.ink,
                  onPressed: autoOk
                      ? () => setState(() {
                            _prefAuto = !_prefAuto;
                            b.autoPlayer = auto;
                          })
                      : null,
                ),
              ),
            ]),
          ),
          if (!speedOk || !autoOk)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                !speedOk ? '2x hız $speedUnlockStage. bölümde açılır' : 'Otomatik $autoUnlockStage. bölümde açılır',
                style: const TextStyle(color: Palette.sand, fontSize: 12),
              ),
            ),
        ]),
      ),
    );
  }

  Widget _row(List<Unit> units) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [for (final u in units) _unit(u)],
        ),
      );

  Widget _unit(Unit u) {
    final idx = b.units.indexOf(u);
    final popup = _popups[idx];
    final showPopup = popup != null && _tick - popup.at <= 1;
    final acting = _actor == idx && !b.finished;
    final mine = u.side == Side.player;
    final canUlt = mine && u.alive && u.ultReady && !auto;
    final requested = b.isUltRequested(idx);
    return GestureDetector(
      onTap: canUlt ? () => setState(() => b.requestUltimate(idx)) : null,
      child: AnimatedScale(
        scale: acting ? 1.08 : 1,
        duration: const Duration(milliseconds: 150),
        child: Opacity(
          opacity: u.alive ? 1 : 0.3,
          child: Container(
            width: 96,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: mine
                  ? (u.heroId == null ? Palette.tile : rarityColor(heroDef(u.heroId!).rarity))
                  : Palette.rust,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: requested ? Colors.white : (canUlt ? Palette.energy : Palette.ink),
                width: canUlt || requested ? 3 : 2,
              ),
            ),
            child: Stack(clipBehavior: Clip.none, children: [
              Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(u.alive ? classIcon(u.cls) : Icons.close, color: Colors.white, size: 34),
                Text(u.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
                Text('${u.hp}', style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Bar(value: u.hp / u.maxHp, color: Palette.hp, height: 8),
                const SizedBox(height: 2),
                Bar(value: u.energy / Battle.energyMax, color: Palette.energy, height: 6),
              ]),
              if (showPopup)
                Positioned(
                  top: -14,
                  right: -6,
                  child: Text(
                    '${popup.hit.heal ? '+' : '-'}${popup.hit.amount}${popup.hit.crit ? '!' : ''}',
                    style: TextStyle(
                      color: popup.hit.heal ? const Color(0xFF9BFF8A) : Colors.white,
                      fontSize: popup.hit.crit ? 18 : 14,
                      fontWeight: FontWeight.w900,
                      shadows: const [Shadow(blurRadius: 3, color: Colors.black)],
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
