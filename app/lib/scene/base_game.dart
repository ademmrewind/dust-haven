import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/game.dart' hide Game;
import 'package:flame/events.dart';
import 'package:flame/input.dart';
import 'package:haven_rules/haven_rules.dart';
import 'package:flutter/painting.dart';
import 'package:material_ui/material_ui.dart' show Colors, IconData, Icons;

import '../ui/theme.dart';
import 'actor.dart';
import 'iso.dart';
import 'sprites.dart';

/// Hanın avlusu: bina odaları, istasyonlar, çalışan işçiler, üretim baloncukları.
class BaseGame extends FlameGame with ScaleDetector, TapDetector, ScrollDetector {
  BaseGame({required this.logic, required this.now, required this.onOpenBuilding, required this.onCollect});

  /// Güncel oyun durumu (her karede okunur).
  final Game Function() logic;
  final int Function() now;
  final void Function(BuildingType) onOpenBuilding;
  final void Function(BuildingType) onCollect;

  /// Odaların avludaki yerleri (dünya birimi; oda 4.2 birim, aralarında yol).
  static const layout = <BuildingType, (double, double)>{
    BuildingType.refinery: (-6, 6),
    BuildingType.barracks: (0, 6),
    BuildingType.warehouse: (-6, 0),
    BuildingType.hq: (0, 0),
    BuildingType.well: (6, 0),
    BuildingType.garden: (0, -6),
    BuildingType.scrapyard: (6, -6),
  };

  late final CharSprites chars;
  final Map<BuildingType, RoomComponent> rooms = {};
  double _fitZoom = 1;
  double _startZoom = 1;
  late Rect _bounds;

  @override
  Color backgroundColor() => const Color(0xFFE2C48E);

  @override
  Future<void> onLoad() async {
    chars = await CharSprites.load(images);
    final order = layout.keys.toList()
      ..sort((a, b) => Iso.depth(layout[a]!.$1, layout[a]!.$2).compareTo(Iso.depth(layout[b]!.$1, layout[b]!.$2)));
    for (var i = 0; i < order.length; i++) {
      final t = order[i];
      final room = RoomComponent(type: t, origin: layout[t]!, rank: i);
      rooms[t] = room;
      world.add(room);
    }
    world.add(_Courtyard()..priority = -1);
    // Avlunun ekran sınırları.
    var minX = double.infinity, maxX = -double.infinity, minY = double.infinity, maxY = -double.infinity;
    for (final (gx, gy) in layout.values) {
      for (final c in [(-2.2, -2.2, 0.0), (2.2, 2.2, 0.0), (-2.2, 2.2, 1.9), (2.2, -2.2, 0.0)]) {
        final p = Iso.project(gx + c.$1, gy + c.$2, c.$3);
        minX = math.min(minX, p.x);
        maxX = math.max(maxX, p.x);
        minY = math.min(minY, p.y);
        maxY = math.max(maxY, p.y);
      }
    }
    _bounds = Rect.fromLTRB(minX, minY - 40, maxX, maxY + 20);
    _fit();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (isLoaded) _fit();
  }

  void _fit() {
    if (size.x <= 0) return;
    _fitZoom = math.min(size.x / _bounds.width, size.y / _bounds.height) * 0.98;
    // Açılışta Ana Avlu ortada, yaklaşık iki oda genişliği ekranda.
    camera.viewfinder.zoom = size.x / (Iso.roomPpu * 4.2 * math.sqrt2 * 1.15);
    camera.viewfinder.position = Iso.project(0, 0, 0.6);
    _clamp();
  }

  void _clamp() {
    final z = camera.viewfinder.zoom;
    final halfW = size.x / 2 / z, halfH = size.y / 2 / z;
    final p = camera.viewfinder.position;
    double c(double v, double lo, double hi) => lo > hi ? (lo + hi) / 2 : v.clamp(lo, hi);
    camera.viewfinder.position = Vector2(
      c(p.x, _bounds.left + halfW - 60, _bounds.right - halfW + 60),
      c(p.y, _bounds.top + halfH - 60, _bounds.bottom - halfH + 60),
    );
  }

  @override
  void onScaleStart(ScaleStartInfo info) => _startZoom = camera.viewfinder.zoom;

  @override
  void onScaleUpdate(ScaleUpdateInfo info) {
    final s = info.scale.global;
    if ((s.x - 1).abs() > 0.01 || (s.y - 1).abs() > 0.01) {
      camera.viewfinder.zoom = (_startZoom * s.y).clamp(_fitZoom * 0.9, _fitZoom * 3.5);
    } else {
      camera.viewfinder.position -= info.delta.global / camera.viewfinder.zoom;
    }
    _clamp();
  }

  @override
  void onScroll(PointerScrollInfo info) {
    final z = camera.viewfinder.zoom * (1 - info.scrollDelta.global.y.sign * 0.1);
    camera.viewfinder.zoom = z.clamp(_fitZoom * 0.9, _fitZoom * 3.5);
    _clamp();
  }

  @override
  void onTapUp(TapUpInfo info) {
    final worldPx = camera.globalToLocal(info.eventPosition.widget);
    // Önce baloncuklar (en öndekiler).
    for (final r in rooms.values) {
      if (r.bubbleHit(worldPx)) {
        onCollect(r.type);
        return;
      }
    }
    final ground = Iso.unprojectGround(worldPx);
    BuildingType? hit;
    var best = double.infinity;
    for (final e in layout.entries) {
      final dx = ground.x - e.value.$1, dy = ground.y - e.value.$2;
      if (dx.abs() <= 2.6 && dy.abs() <= 2.6) {
        final d = dx * dx + dy * dy;
        if (d < best) {
          best = d;
          hit = e.key;
        }
      }
    }
    if (hit != null) onOpenBuilding(hit);
  }
}

class _Courtyard extends Component {
  @override
  void render(Canvas canvas) {
    // Avlunun kum zemini: büyük eşkenar dörtgen.
    final pts = [
      Iso.project(-9.4, -9.4, 0),
      Iso.project(9.4, -9.4, 0),
      Iso.project(9.4, 9.4, 0),
      Iso.project(-9.4, 9.4, 0),
    ];
    final path = Path()..moveTo(pts[0].x, pts[0].y);
    for (final p in pts.skip(1)) {
      path.lineTo(p.x, p.y);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFE8D3A8));
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF8A3B22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    // Yürüme yolları.
    final road = Paint()..color = const Color(0xFFD8C29A);
    for (final y in [-3.0, 3.0]) {
      final a = Iso.project(-9, y - 0.4, 0), b = Iso.project(9, y - 0.4, 0);
      final c = Iso.project(9, y + 0.4, 0), d = Iso.project(-9, y + 0.4, 0);
      canvas.drawPath(Path()..addPolygon([a.toOffset(), b.toOffset(), c.toOffset(), d.toOffset()], true), road);
    }
    for (final x in [-3.0, 3.0]) {
      final a = Iso.project(x - 0.4, -9, 0), b = Iso.project(x + 0.4, -9, 0);
      final c = Iso.project(x + 0.4, 9, 0), d = Iso.project(x - 0.4, 9, 0);
      canvas.drawPath(Path()..addPolygon([a.toOffset(), b.toOffset(), c.toOffset(), d.toOffset()], true), road);
    }
  }
}

/// İstasyon yuvalarının oda içindeki yerleri (oda merkezine göre).
const stationSlots = <(double, double)>[
  (0.1, 1.05),
  (-0.95, 1.05),
  (1.15, 1.05),
  (0.1, 0.0),
  (-0.95, 0.0),
  (1.15, 0.0),
  (0.1, -1.05),
  (-0.95, -1.05),
  (1.15, -1.05),
  (-0.4, -1.75),
];

class RoomComponent extends PositionComponent with HasGameReference<BaseGame> {
  RoomComponent({required this.type, required this.origin, required this.rank}) : super(priority: rank * 1000);

  final BuildingType type;
  final (double, double) origin;
  final int rank;

  late final SpriteComponent _shell;
  late final Sprite _built;
  late final Sprite _ruin;
  Sprite? _stationSprite;
  final List<StationSprite> _stations = [];
  final List<_Worker> _workers = [];
  late final _RoomOverlay _overlay;
  String _sig = '';
  double _sinceSync = 99;

  double get gx => origin.$1;
  double get gy => origin.$2;

  Vector2 at(double x, double y, [double z = 0]) => Iso.project(gx + x, gy + y, z);

  int prio(double x, double y) => rank * 1000 + 100 + ((Iso.depth(x, y) + 5) * 60).round();

  @override
  Future<void> onLoad() async {
    _built = Sprite(await game.images.load('rooms/${type.name}.png'));
    _ruin = Sprite(await game.images.load('rooms/ruin.png'));
    if (type.hasStations) {
      _stationSprite = Sprite(await game.images.load('stations/${type.name}.png'));
    }
    _shell = SpriteComponent(
      sprite: _ruin,
      size: Vector2.all(640),
      anchor: Anchor.center,
      position: at(0, 0, 0.55),
      priority: rank * 1000,
    );
    game.world.add(_shell);
    _overlay = _RoomOverlay(this)..priority = 100000 + rank;
    game.world.add(_overlay);
  }

  bool bubbleHit(Vector2 worldPx) => _overlay.bubbleRect?.contains(worldPx.toOffset()) ?? false;

  @override
  void update(double dt) {
    super.update(dt);
    _sinceSync += dt;
    if (_sinceSync < 0.5) return;
    _sinceSync = 0;
    final b = game.logic().state.b(type);
    final sig = '${b.level}|${b.stations.length}';
    if (sig == _sig) return;
    _sig = sig;
    _shell.sprite = b.built ? _built : _ruin;
    _rebuildStations(b);
  }

  void _rebuildStations(BuildingState b) {
    for (final s in _stations) {
      s.removeFromParent();
    }
    for (final w in _workers) {
      w.removeFromParent();
    }
    _stations.clear();
    _workers.clear();
    if (!b.built || _stationSprite == null) return;
    final n = math.min(b.stations.length, stationSlots.length);
    for (var i = 0; i < n; i++) {
      final (x, y) = stationSlots[i];
      final s = StationSprite(i, x, y)
        ..sprite = _stationSprite
        ..size = Vector2.all(200)
        ..anchor = Anchor.center
        ..position = at(x, y, 0.55)
        ..priority = prio(x, y);
      _stations.add(s);
      game.world.add(s);
    }
    final workers = type == BuildingType.warehouse ? 1 : math.min(3, (n + 1) ~/ 2);
    for (var k = 0; k < workers; k++) {
      final w = _Worker(this, k);
      _workers.add(w);
      game.world.add(w);
    }
  }

  List<StationSprite> get stations => _stations;
}

class StationSprite extends SpriteComponent {
  StationSprite(this.index, this.sx, this.sy);
  final int index;

  /// Oda içi dünya konumu.
  final double sx, sy;
}

/// İstasyonlar arasında yürüyüp çalışan işçi.
class _Worker extends Actor {
  _Worker(this.room, this.seed)
    : super(
        sprites: room.game.chars,
        outfit: Outfit.worker,
        position: Vector2.zero(),
        scaleFactor: Iso.roomPpu / Iso.charPpu * 0.78,
      );

  final RoomComponent room;
  final int seed;
  late double wx, wy; // oda içi dünya konumu
  double tx = 0, ty = 0;
  double _wait = 0;
  int _target = 0;
  bool _walking = false;
  final _rng = math.Random();

  bool get _trainer => room.type == BuildingType.barracks;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final st = room.stations;
    _target = st.isEmpty ? 0 : (seed * 2) % st.length;
    final (sx, sy) = _workPoint(_target);
    wx = sx;
    wy = sy;
    _place();
    _arrive();
    animationTicker?.currentIndex = seed % 4;
  }

  (double, double) _workPoint(int i) {
    final st = room.stations;
    if (st.isEmpty) return (0, -1.4);
    final s = st[i % st.length];
    return (s.sx, s.sy - 0.55);
  }

  void _place() {
    position = room.at(wx, wy);
    priority = room.prio(wx, wy) + 1;
  }

  void _arrive() {
    _walking = false;
    // İstasyona dönük: istasyon +y yönünde → ekranda yukarı-sağ.
    face(Facing.ur);
    if (_trainer) {
      _shootLoop();
    } else {
      play(Anim.idle);
    }
    _wait = 2.5 + _rng.nextDouble() * 3;
  }

  void _shootLoop() {
    if (_walking || !isMounted) return;
    play(Anim.shoot, then: () {}, returnTo: Anim.idle);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_walking) {
      final dx = tx - wx, dy = ty - wy;
      final d = math.sqrt(dx * dx + dy * dy);
      const speed = 0.7;
      if (d < 0.03) {
        wx = tx;
        wy = ty;
        _place();
        _arrive();
        return;
      }
      final step = math.min(d, speed * dt);
      wx += dx / d * step;
      wy += dy / d * step;
      _place();
      return;
    }
    _wait -= dt;
    if (_trainer && current == Anim.idle && _wait > 0.6 && _rng.nextDouble() < dt * 0.9) {
      _shootLoop();
    }
    if (_wait <= 0 && room.stations.length > 1) {
      _target = (_target + 1 + _rng.nextInt(room.stations.length - 1)) % room.stations.length;
      final (x, y) = _workPoint(_target);
      tx = x;
      ty = y;
      _walking = true;
      final screen = Iso.project(tx - wx, ty - wy, 0);
      final (f, flip) = facingFor(screen);
      face(f, flipped: flip);
      play(Anim.walk);
    } else if (_wait <= 0) {
      _wait = 3;
    }
  }
}

/// Oda adı, seviye, inşaat süresi ve üretim baloncuğu.
class _RoomOverlay extends Component {
  _RoomOverlay(this.room);
  final RoomComponent room;
  Rect? bubbleRect;

  static final _iconCache = <IconData, TextPainter>{};

  TextPainter _text(String s, double size, Color color, {FontWeight w = FontWeight.w900, Color? stroke}) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontSize: size,
          fontWeight: w,
          color: color,
          shadows: stroke == null
              ? null
              : [
                  for (final o in const [Offset(1.5, 1.5), Offset(-1.5, 1.5), Offset(1.5, -1.5), Offset(-1.5, -1.5)])
                    Shadow(color: stroke, offset: o),
                ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    return tp;
  }

  TextPainter _icon(IconData icon, double size, Color color) => _iconCache.putIfAbsent(
    icon,
    () => TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(fontFamily: icon.fontFamily, package: icon.fontPackage, fontSize: size, color: color),
      ),
      textDirection: TextDirection.ltr,
    )..layout(),
  );

  @override
  void render(Canvas canvas) {
    final g = room.game.logic();
    final now = room.game.now();
    final t = room.type;
    final b = g.state.b(t);

    // Ad ve seviye: odanın ortasında, zemine yakın.
    final label = room.at(0.4, -0.4, 0);
    final name = _text(t.label, 26, Colors.white.withValues(alpha: 0.92), stroke: Palette.ink);
    name.paint(canvas, Offset(label.x - name.width / 2, label.y - 4));
    if (b.built) {
      final lv = _text('Sv. ${b.level}', 15, Colors.white);
      final r = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(label.x, label.y + 32), width: lv.width + 16, height: 22),
        const Radius.circular(11),
      );
      canvas.drawRRect(r, Paint()..color = Palette.shadow);
      lv.paint(canvas, Offset(label.x - lv.width / 2, label.y + 32 - lv.height / 2));
    } else {
      final locked = g.state.hqLevel < t.unlockHq;
      final s = _text(
        locked ? 'Avlu ${t.unlockHq}\'te açılır' : 'Kurmak için dokun',
        15,
        locked ? Palette.sand : const Color(0xFFB8F5A0),
        stroke: Palette.ink,
      );
      s.paint(canvas, Offset(label.x - s.width / 2, label.y + 22));
    }

    // İnşaat: ilerleme çubuğu ve kalan süre.
    final top = room.at(0.9, -0.9, 2.5);
    if (b.upgrading) {
      final left = g.remainingSeconds(t, now);
      final total = Economy.upgradeSeconds(t, b.level + 1);
      final w = 150.0;
      final rect = Rect.fromCenter(center: Offset(top.x, top.y), width: w, height: 16);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.inflate(3), const Radius.circular(10)),
        Paint()..color = Palette.ink,
      );
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)), Paint()..color = Palette.sand);
      final done = (1 - left / math.max(1, total)).clamp(0.0, 1.0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(rect.left, rect.top, w * done, 16), const Radius.circular(8)),
        Paint()..color = Palette.tile,
      );
      final tt = _text(fmtDuration(left), 15, Colors.white, stroke: Palette.ink);
      tt.paint(canvas, Offset(top.x - tt.width / 2, top.y - 34));
      final hammer = _icon(Icons.construction, 22, Colors.white);
      hammer.paint(canvas, Offset(rect.left - 28, top.y - 12));
    }

    // Üretim baloncuğu.
    bubbleRect = null;
    final r = t.produces;
    if (r != null && b.built) {
      final p = g.pending(t, now);
      if (p > 0) {
        final c = room.at(-1.1, 1.1, 2.2);
        final full = p >= g.rate(t) * offlineCapHours;
        final amount = _text(fmt(p), 18, Palette.ink);
        final w = amount.width + 50;
        final rect = Rect.fromCenter(center: Offset(c.x, c.y), width: w, height: 38);
        final rr = RRect.fromRectAndRadius(rect, const Radius.circular(19));
        canvas.drawRRect(rr.shift(const Offset(0, 4)), Paint()..color = Palette.ink);
        canvas.drawRRect(rr, Paint()..color = full ? const Color(0xFFFFE08A) : Colors.white);
        canvas.drawRRect(
          rr,
          Paint()
            ..color = Palette.ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
        canvas.drawCircle(Offset(rect.left + 19, c.y), 13, Paint()..color = resColor(r));
        final ic = _icon(resIcon(r), 18, Colors.white);
        ic.paint(canvas, Offset(rect.left + 19 - ic.width / 2, c.y - ic.height / 2));
        amount.paint(canvas, Offset(rect.left + 38, c.y - amount.height / 2));
        // Küçük sivri uç.
        final tip = Path()
          ..moveTo(c.x - 8, rect.bottom - 1)
          ..lineTo(c.x, rect.bottom + 10)
          ..lineTo(c.x + 8, rect.bottom - 1)
          ..close();
        canvas.drawPath(tip, Paint()..color = full ? const Color(0xFFFFE08A) : Colors.white);
        bubbleRect = rect.inflate(10);
      }
    }
  }
}
