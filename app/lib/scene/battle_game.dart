import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart' hide Game;
import 'package:flutter/painting.dart';
import 'package:haven_rules/haven_rules.dart';
import 'package:material_ui/material_ui.dart' show Colors;

import '../ui/theme.dart';
import 'actor.dart';
import 'iso.dart';
import 'sprites.dart';

/// Savaş sahnesi: kural motorundaki [Battle] olaylarını görsel olarak oynatır.
/// Savaşın kendisi Flutter ekranında adım adım ilerletilir; sahne yalnızca
/// gelen olayları canlandırır.
class BattleGame extends FlameGame {
  BattleGame({required this.battle, required this.onUnitTap, required this.region});

  final Battle battle;
  final void Function(int index) onUnitTap;
  final String region;

  /// 1 ya da 2 (hızlı savaş).
  double speed = 1;

  late final CharSprites chars;
  final List<UnitView> views = [];

  static const double ppu = 110;

  /// Yuva → dünya konumu. Ekranda oyuncu aşağıda, düşman yukarıda; ön
  /// sıralar ortaya yakın. (r: ekranda sağ, v: ekranda yukarı; birim.)
  static (double, double) slotPos(Side side, int slot) {
    const rv = [(-0.6, 0.95), (0.6, 0.95), (-1.15, 1.75), (0.0, 1.85), (1.15, 1.75)];
    final (r, v0) = rv[slot];
    final v = side == Side.player ? -v0 : v0;
    final r2 = side == Side.player ? r : -r;
    return fromScreenAxes(r2, v);
  }

  /// Ekran eksenlerinden (sağ, zeminde yukarı) dünya konumuna.
  static (double, double) fromScreenAxes(double r, double v) {
    final sum = r * math.sqrt2;
    final diff = v * 2 * math.sqrt2;
    return ((sum - diff) / 2, (sum + diff) / 2);
  }

  static Vector2 toScreen(double x, double y, [double z = 0]) => Iso.project(x, y, z, ppu: ppu);

  @override
  Color backgroundColor() => const Color(0xFFC4633A);

  @override
  Future<void> onLoad() async {
    chars = await CharSprites.load(images);
    world.add(_Ground(region));
    for (var i = 0; i < battle.units.length; i++) {
      final u = battle.units[i];
      final outfit = u.side == Side.player ? Outfit.hero(u.cls) : Outfit.enemy(u.cls);
      final v = UnitView(index: i, unit: u, outfit: outfit);
      views.add(v);
      world.add(v);
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    // Bütün yuvalar ve üstlerindeki çubuklar sığsın.
    const w = 3.9 * ppu;
    const h = 5.8 * ppu;
    camera.viewfinder.zoom = math.min(size.x / w, (size.y - 230) / h);
    camera.viewfinder.position = toScreen(0, 0, 0.45) + Vector2(0, 40 / camera.viewfinder.zoom);
  }

  @override
  void update(double dt) => super.update(dt * speed);

  /// Bir adımın olaylarını canlandırır.
  void play(List<BattleEvent> events) {
    final deaths = {
      for (final e in events)
        if (e.kind == EventKind.death) e.actor,
    };
    for (final e in events) {
      switch (e.kind) {
        case EventKind.attack:
          _shot(e.actor, e.hits, deaths, heavy: false);
        case EventKind.ultimate:
          final a = views[e.actor];
          a.banner(a.unit.cls.ultimateName);
          if (e.hits.isNotEmpty && e.hits.every((h) => h.heal)) {
            for (final h in e.hits) {
              views[h.target].healed(h.amount);
            }
            a.actor.play(Anim.idle);
          } else {
            _shot(e.actor, e.hits, deaths, heavy: true);
          }
        case EventKind.heal:
          for (final h in e.hits) {
            views[h.target].healed(h.amount);
          }
        case EventKind.death || EventKind.round || EventKind.end:
          break;
      }
    }
  }

  void _shot(int actor, List<Hit> hits, Set<int> deaths, {required bool heavy}) {
    final a = views[actor];
    if (hits.isEmpty) return;
    final target = views[hits.first.target];
    a.aimAt(target);
    a.actor.play(Anim.shoot);
    for (var k = 0; k < hits.length; k++) {
      final h = hits[k];
      final t = views[h.target];
      final delay = 0.08 + k * 0.05;
      world.add(
        _Tracer(
          from: a.muzzle(),
          to: t.chest(),
          delay: delay,
          heavy: heavy,
          onHit: () => t.hit(h, dies: deaths.contains(h.target)),
        ),
      );
    }
  }
}

class _Ground extends Component {
  _Ground(this.region);
  final String region;

  @override
  void render(Canvas canvas) {
    const n = 7;
    for (var i = -n; i < n; i++) {
      for (var j = -n; j < n; j++) {
        final x = i * 0.8, y = j * 0.8;
        final pts = [
          BattleGame.toScreen(x, y),
          BattleGame.toScreen(x + 0.8, y),
          BattleGame.toScreen(x + 0.8, y + 0.8),
          BattleGame.toScreen(x, y + 0.8),
        ];
        final color = (i + j) % 3 == 0 ? const Color(0xFFD8C29A) : const Color(0xFFE8D3A8);
        final path = Path()..addPolygon([for (final p in pts) p.toOffset()], true);
        canvas.drawPath(path, Paint()..color = color);
        canvas.drawPath(
          path,
          Paint()
            ..color = const Color(0xFFC9AE7E)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
      }
    }
    // Ortadaki çizgi: iki tarafın arası.
    final (ax, ay) = BattleGame.fromScreenAxes(-3, 0);
    final (bx, by) = BattleGame.fromScreenAxes(3, 0);
    final a = BattleGame.toScreen(ax, ay), b = BattleGame.toScreen(bx, by);
    canvas.drawLine(
      a.toOffset(),
      b.toOffset(),
      Paint()
        ..color = const Color(0x553E2A35)
        ..strokeWidth = 3,
    );
  }
}

/// Tek bir birim: karakter, can ve enerji çubukları, ad, ultimate ışığı.
class UnitView extends PositionComponent with HasGameReference<BattleGame>, TapCallbacks {
  UnitView({required this.index, required this.unit, required this.outfit})
    : super(anchor: Anchor.bottomCenter, size: Vector2(110, 150));

  final int index;
  final Unit unit;
  final String outfit;
  late final Actor actor;
  late Vector2 home;
  double _shownHp = 1;
  bool _dead = false;
  double _glow = 0;

  bool get mine => unit.side == Side.player;

  @override
  Future<void> onLoad() async {
    final (x, y) = BattleGame.slotPos(unit.side, unit.slot);
    home = BattleGame.toScreen(x, y);
    priority = ((Iso.depth(x, y) + 5) * 100).round();
    // Giriş: kendi tarafının arkasından yürüyerek gelir.
    final (bx, by) = BattleGame.fromScreenAxes(0, mine ? -1.4 : 1.4);
    final back = BattleGame.toScreen(x + bx, y + by);
    position = back.clone();
    actor = Actor(
      sprites: game.chars,
      outfit: outfit,
      position: Vector2(size.x / 2, size.y - 6),
      scaleFactor: BattleGame.ppu / Iso.charPpu * 1.15,
      facing: mine ? Facing.ur : Facing.dl,
    );
    add(actor);
    final (f, flip) = facingFor(home - back);
    actor.face(f, flipped: flip);
    actor.play(Anim.walk);
    add(
      MoveToEffect(
        home,
        EffectController(duration: 0.9, startDelay: unit.slot * 0.08),
        onComplete: () {
          actor.face(mine ? Facing.ur : Facing.dl);
          actor.play(Anim.idle);
        },
      ),
    );
  }

  Vector2 chest() => position + Vector2(0, -BattleGame.ppu * 0.65);

  /// Namlu ucu: karakterin baktığı yöne göre (çevrilmişse ayna).
  Vector2 muzzle() {
    final up = actor.facing == Facing.ur;
    final flip = actor.scale.x < 0;
    var dx = (up ? 0.42 : -0.5) * BattleGame.ppu;
    if (flip) dx = -dx;
    return position + Vector2(dx, -BattleGame.ppu * (up ? 0.85 : 0.55));
  }

  void aimAt(UnitView t) {
    final (f, flip) = facingFor(t.position - position);
    actor.face(f, flipped: flip);
  }

  void hit(Hit h, {required bool dies}) {
    if (_dead) return;
    _popup(h.crit ? '-${h.amount}!' : '-${h.amount}', h.crit ? const Color(0xFFFFE08A) : Colors.white, big: h.crit);
    add(_Spark(Vector2(size.x / 2, size.y - BattleGame.ppu * 0.55)));
    if (dies) {
      _dead = true;
      actor.play(Anim.death);
      add(OpacityEffect.to(0.35, EffectController(duration: 0.6, startDelay: 0.7)));
    } else if (actor.current != Anim.shoot) {
      actor.play(Anim.hurt);
    }
  }

  void healed(int amount) {
    if (_dead) return;
    _popup('+$amount', const Color(0xFF9BFF8A));
    add(_Ring(Vector2(size.x / 2, size.y - 10), const Color(0xFF9BFF8A)));
  }

  void banner(String text) {
    _popup('$text!', Palette.brass, big: true, rise: 70);
    add(_Ring(Vector2(size.x / 2, size.y - 10), Palette.brass));
  }

  void _popup(String text, Color color, {bool big = false, double rise = 50}) {
    final t = TextComponent(
      text: text,
      anchor: Anchor.center,
      position: Vector2(size.x / 2 + (math.Random().nextDouble() - 0.5) * 20, 10),
      textRenderer: TextPaint(
        style: TextStyle(
          fontSize: big ? 26 : 20,
          fontWeight: FontWeight.w900,
          color: color,
          shadows: const [
            Shadow(color: Color(0xFF2A1D17), offset: Offset(2, 2)),
            Shadow(color: Color(0xFF2A1D17), offset: Offset(-1.5, -1.5)),
          ],
        ),
      ),
      priority: 10,
    );
    t.add(MoveByEffect(Vector2(0, -rise), EffectController(duration: 0.8)));
    t.add(RemoveEffect(delay: 0.8));
    add(t);
  }

  @override
  void onTapUp(TapUpEvent event) => game.onUnitTap(index);

  @override
  void update(double dt) {
    super.update(dt);
    final target = unit.maxHp == 0 ? 0.0 : unit.hp / unit.maxHp;
    _shownHp += (target - _shownHp) * math.min(1, dt * 6);
    _glow += dt * 4;
  }

  @override
  void render(Canvas canvas) {
    if (_dead) return;
    final ready = mine && unit.ultReady && unit.alive;
    final requested = game.battle.isUltRequested(index);
    // Ayak altı halkası.
    final foot = Offset(size.x / 2, size.y - 6);
    final ringColor = mine ? const Color(0x661F9AA0) : const Color(0x66B5172E);
    canvas.drawOval(Rect.fromCenter(center: foot, width: 80, height: 34), Paint()..color = ringColor);
    if (ready || requested) {
      final a = requested ? 1.0 : 0.55 + 0.45 * math.sin(_glow);
      canvas.drawOval(
        Rect.fromCenter(center: foot, width: 84, height: 38),
        Paint()
          ..color = Palette.energy.withValues(alpha: a)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    }
    // Can ve enerji çubukları başın üstünde.
    const w = 70.0;
    final top = size.y - BattleGame.ppu * 1.55;
    final x0 = size.x / 2 - w / 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x0 - 2, top - 2, w + 4, 14), const Radius.circular(5)),
      Paint()..color = Palette.ink,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x0, top, w * _shownHp.clamp(0, 1), 6), const Radius.circular(3)),
      Paint()..color = mine ? const Color(0xFF6BD35A) : const Color(0xFFE8503A),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x0, top + 7, w * (unit.energy / Battle.energyMax).clamp(0, 1), 3),
        const Radius.circular(2),
      ),
      Paint()..color = Palette.energy,
    );
  }
}

/// Namludan hedefe uçan mermi izi.
class _Tracer extends Component {
  _Tracer({required this.from, required this.to, required this.delay, required this.heavy, required this.onHit})
    : super(priority: 5000);

  final Vector2 from, to;
  final double delay;
  final bool heavy;
  final void Function() onHit;
  double _t = 0;
  static const flight = 0.14;

  @override
  void update(double dt) {
    _t += dt;
    if (_t >= delay + flight) {
      onHit();
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    if (_t < delay) return;
    final p = ((_t - delay) / flight).clamp(0.0, 1.0);
    final head = from + (to - from) * p;
    final tail = from + (to - from) * math.max(0, p - 0.25);
    canvas.drawLine(
      tail.toOffset(),
      head.toOffset(),
      Paint()
        ..color = heavy ? const Color(0xFFFF8A3D) : const Color(0xFFFFE08A)
        ..strokeWidth = heavy ? 6 : 3.5
        ..strokeCap = StrokeCap.round,
    );
    if (p < 0.3) {
      canvas.drawCircle(from.toOffset(), heavy ? 12 : 8, Paint()..color = const Color(0xCCFFC23D));
    }
  }
}

class _Spark extends PositionComponent {
  _Spark(Vector2 at) : super(position: at, priority: 20);
  double _t = 0;

  @override
  void update(double dt) {
    _t += dt;
    if (_t > 0.25) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final r = 6 + _t * 60;
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..color = const Color(0xFFFFF1B8).withValues(alpha: (1 - _t * 4).clamp(0, 1))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }
}

class _Ring extends PositionComponent {
  _Ring(Vector2 at, this.color) : super(position: at, priority: -1);
  final Color color;
  double _t = 0;

  @override
  void update(double dt) {
    _t += dt;
    if (_t > 0.6) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final k = _t / 0.6;
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 60 + 80 * k, height: 26 + 34 * k),
      Paint()
        ..color = color.withValues(alpha: 1 - k)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
  }
}
