import 'dart:math' as math;

import 'package:flame/components.dart';

/// Blender kamerasıyla aynı izometrik izdüşüm (art/blender/common.py):
/// 30° tepe açısı, 45° dönük, ortografik.
///
/// Dünya: x sağ-aşağı, y sağ-yukarı, z yukarı (ekranda). Birim: Blender metresi.
abstract final class Iso {
  static final double _r2 = math.sqrt2;
  static const double _sin30 = 0.5;
  static final double _cos30 = math.sqrt(3) / 2;

  /// Oda ve istasyon görselleri: 640 px / 6.6 birim.
  static const double roomPpu = 640 / 6.6;

  /// Karakter kareleri: 160 px / 1.9 birim.
  static const double charPpu = 160 / 1.9;

  /// Dünya noktasının, (0,0,0) noktasına göre ekran ofseti (px, y aşağı).
  static Vector2 project(double x, double y, double z, {double ppu = roomPpu}) {
    final right = (x + y) / _r2;
    final up = (-x + y) / _r2 * _sin30 + z * _cos30;
    return Vector2(right * ppu, -up * ppu);
  }

  /// Ekran ofsetinden zemindeki (z = 0) dünya noktası.
  static Vector2 unprojectGround(Vector2 p, {double ppu = roomPpu}) {
    final u = p.x / ppu; // (x + y) / √2
    final v = -p.y / ppu; // (-x + y) / (2√2)
    final sum = u * _r2;
    final diff = v * 2 * _r2;
    return Vector2((sum - diff) / 2, (sum + diff) / 2);
  }

  /// Önde olan sonra çizilir: x büyük, y küçük olan kameraya yakındır.
  static double depth(double x, double y) => x - y;
}
