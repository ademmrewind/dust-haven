// ignore_for_file: prefer_initializing_formals
import 'package:flame/components.dart';

import 'sprites.dart';

/// Animasyonlu karakter: ayak noktasından konumlanır, yöne göre çevrilir.
class Actor extends SpriteAnimationComponent {
  Actor({
    required this.sprites,
    required this.outfit,
    required Vector2 position,
    double scaleFactor = 1,
    Facing facing = Facing.dl,
    bool flipped = false,
  })  : _facing = facing,
        _flipped = flipped,
        _scaleFactor = scaleFactor,
        super(
          position: position,
          size: Vector2.all(charFrame),
          anchor: Anchor(charFoot.x / charFrame, charFoot.y / charFrame),
        );

  final CharSprites sprites;
  String outfit;
  final double _scaleFactor;
  Facing _facing;
  bool _flipped;
  Anim current = Anim.idle;
  void Function()? _onDone;

  Facing get facing => _facing;

  @override
  Future<void> onLoad() async {
    play(Anim.idle);
  }

  void face(Facing f, {bool flipped = false}) {
    if (f == _facing && flipped == _flipped) return;
    _facing = f;
    _flipped = flipped;
    play(current, restart: false);
  }

  /// Animasyonu başlatır; tek seferlik animasyon bitince [then] çalışır ve
  /// [returnTo] animasyonuna dönülür (ölüm hariç).
  void play(Anim a, {bool restart = true, void Function()? then, Anim? returnTo}) {
    final prevTicker = animationTicker;
    final keepIndex = !restart && a == current && prevTicker != null ? prevTicker.currentIndex : 0;
    current = a;
    animation = sprites.anim(outfit, a, _facing);
    animationTicker!.currentIndex = keepIndex.clamp(0, a.frames - 1);
    scale = Vector2(_flipped ? -_scaleFactor : _scaleFactor, _scaleFactor);
    _onDone = then;
    if (!a.loop) {
      animationTicker!.onComplete = () {
        final cb = _onDone;
        _onDone = null;
        cb?.call();
        if (a != Anim.death) play(returnTo ?? Anim.idle);
      };
    }
  }
}
