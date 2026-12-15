import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:haven_rules/haven_rules.dart';

/// Karakter animasyonları (art/tools/pack.py ile aynı satır düzeni).
enum Anim {
  idle(6, 0.16, true),
  walk(8, 0.09, true),
  shoot(6, 0.07, false),
  hurt(4, 0.08, false),
  death(5, 0.12, false);

  const Anim(this.frames, this.step, this.loop);
  final int frames;
  final double step;
  final bool loop;
}

/// ur: ekranda yukarı-sağa bakar; dl: aşağı-sola. Yatay çevirme ile
/// yukarı-sol ve aşağı-sağ da elde edilir.
enum Facing { ur, dl }

/// Kıyafet adları (`app/assets/images/chars/<ad>.png`).
abstract final class Outfit {
  static const worker = 'hanci';

  static String hero(HeroClass c) => switch (c) {
        HeroClass.guardian => 'guardian',
        HeroClass.raider => 'raider',
        HeroClass.marksman => 'marksman',
        HeroClass.medic => 'medic',
        HeroClass.engineer => 'engineer',
      };

  static String enemy(HeroClass c) => switch (c) {
        HeroClass.guardian || HeroClass.engineer => 'akinci_heavy',
        HeroClass.marksman || HeroClass.medic => 'akinci_sniper',
        HeroClass.raider => 'akinci',
      };

  static const all = [
    'hanci', 'guardian', 'raider', 'marksman', 'medic', 'engineer',
    'akinci', 'akinci_heavy', 'akinci_sniper',
  ];
}

const charFrame = 160.0;

/// Karakterin ayak noktası karede: Blender hedefi (z = 0.55) karenin ortası.
final charFoot = Vector2(80, 80 + 0.55 * 0.8660254 * (160 / 1.9));

class CharSprites {
  CharSprites._(this._sheets);
  final Map<String, SpriteSheet> _sheets;

  static Future<CharSprites> load(Images images) async {
    final sheets = <String, SpriteSheet>{};
    for (final o in Outfit.all) {
      final img = await images.load('chars/$o.png');
      sheets[o] = SpriteSheet(image: img, srcSize: Vector2.all(charFrame));
    }
    return CharSprites._(sheets);
  }

  SpriteAnimation anim(String outfit, Anim a, Facing f) {
    final row = a.index * 2 + f.index;
    return _sheets[outfit]!.createAnimation(
      row: row,
      stepTime: a.step,
      loop: a.loop,
      to: a.frames,
    );
  }
}

/// Hareket yönünden (ekran ofseti) sprite yönü ve çevirme.
(Facing, bool) facingFor(Vector2 screenDelta) {
  final up = screenDelta.y < 0;
  if (up) return (Facing.ur, screenDelta.x < 0);
  return (Facing.dl, screenDelta.x > 0);
}
