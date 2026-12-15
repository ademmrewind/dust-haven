import 'package:flutter/services.dart';
import 'package:haven_rules/haven_rules.dart';
import 'package:material_ui/material_ui.dart';

/// "Pas ve Çini" paleti (GDD §11.1).
abstract final class Palette {
  static const bg = Color(0xFFF4E6C8);
  static const sand = Color(0xFFE8D3A8);
  static const surface = Color(0xFFFFF8EA);
  static const dust = Color(0xFFC4633A);
  static const rust = Color(0xFF8A3B22);
  static const shadow = Color(0xFF3E2A35);
  static const tile = Color(0xFF1F9AA0);
  static const agate = Color(0xFFB5172E);
  static const brass = Color(0xFFC9A043);
  static const ink = Color(0xFF2A1D17);
  static const textSoft = Color(0xFF7A6552);
  static const good = Color(0xFF4E9F3D);
  static const hp = Color(0xFF4E9F3D);
  static const energy = Color(0xFFE0A526);
}

const chunkyBorder = 2.0;
const chunkyDepth = 4.0;

Color rarityColor(Rarity r) => switch (r) {
      Rarity.common => const Color(0xFF9A9182),
      Rarity.rare => Palette.tile,
      Rarity.epic => const Color(0xFF7B4BA8),
      Rarity.legendary => const Color(0xFFD9A21B),
    };

IconData resIcon(Res r) => switch (r) {
      Res.water => Icons.water_drop,
      Res.food => Icons.eco,
      Res.scrap => Icons.settings,
      Res.fuel => Icons.local_gas_station,
      Res.gems => Icons.diamond,
      Res.seals => Icons.approval,
    };

Color resColor(Res r) => switch (r) {
      Res.water => const Color(0xFF2B8FD6),
      Res.food => const Color(0xFF4E9F3D),
      Res.scrap => const Color(0xFF7D7468),
      Res.fuel => Palette.dust,
      Res.gems => Palette.agate,
      Res.seals => Palette.brass,
    };

IconData buildingIcon(BuildingType t) => switch (t) {
      BuildingType.hq => Icons.fort,
      BuildingType.well => Icons.water_drop,
      BuildingType.garden => Icons.grass,
      BuildingType.scrapyard => Icons.build,
      BuildingType.warehouse => Icons.inventory_2,
      BuildingType.barracks => Icons.shield,
      BuildingType.refinery => Icons.local_gas_station,
    };

IconData classIcon(HeroClass c) => switch (c) {
      HeroClass.guardian => Icons.shield,
      HeroClass.raider => Icons.two_wheeler,
      HeroClass.marksman => Icons.gps_fixed,
      HeroClass.medic => Icons.healing,
      HeroClass.engineer => Icons.handyman,
    };

IconData troopIcon(TroopType t) => switch (t) {
      TroopType.shield => Icons.shield,
      TroopType.bike => Icons.two_wheeler,
      TroopType.rifle => Icons.gps_fixed,
    };

/// 29.300.000 → "29,3M"; 8.400 → "8,4K".
String fmt(int v) {
  final neg = v < 0;
  final a = v.abs();
  String s;
  if (a >= 1000000) {
    s = '${(a / 1000000).toStringAsFixed(a >= 10000000 ? 1 : 2)}M';
  } else if (a >= 10000) {
    s = '${(a / 1000).toStringAsFixed(1)}K';
  } else {
    s = '$a';
  }
  s = s.replaceAll('.', ',').replaceAll(',0K', 'K').replaceAll(',0M', 'M');
  return neg ? '-$s' : s;
}

/// Saniye → "1g 05:48:06" / "12:07:38" / "04:12".
String fmtDuration(int seconds) {
  final d = seconds ~/ 86400;
  final h = (seconds % 86400) ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  String two(int x) => x.toString().padLeft(2, '0');
  final core = h > 0 || d > 0 ? '${two(h)}:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  return d > 0 ? '${d}g $core' : core;
}

/// Basınca aşağı gömülen, kalın kenarlı yüzey (Harfiyen'deki Chunky'nin
/// bu oyuna uyarlanmışı).
class Chunky extends StatefulWidget {
  const Chunky({
    super.key,
    required this.child,
    this.onTap,
    this.color = Palette.surface,
    this.radius = 16,
    this.padding = const EdgeInsets.all(12),
    this.depth = chunkyDepth,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double depth;
  final String? semanticLabel;

  @override
  State<Chunky> createState() => _ChunkyState();
}

class _ChunkyState extends State<Chunky> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap != null && _down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final sink = _down ? widget.depth : 0.0;
    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapCancel: () => _set(false),
        onTapUp: (_) => _set(false),
        onTap: widget.onTap == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                widget.onTap!();
              },
        child: Padding(
          padding: EdgeInsets.only(top: sink, bottom: widget.depth - sink),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 70),
            padding: widget.padding,
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(widget.radius),
              border: Border.all(color: Palette.ink, width: chunkyBorder),
              boxShadow: [
                BoxShadow(color: Palette.ink, offset: Offset(0, widget.depth - sink)),
              ],
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class ChunkyButton extends StatelessWidget {
  const ChunkyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = Palette.tile,
    this.foreground = Colors.white,
    this.expand = false,
    this.sub,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final Color foreground;
  final bool expand;

  /// Etiketin altındaki küçük satır (maliyet, süre).
  final Widget? sub;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, color: foreground, size: 20),
          const SizedBox(width: 6),
        ],
        Text(label,
            style: TextStyle(color: foreground, fontWeight: FontWeight.w900, fontSize: 16)),
      ],
    );
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: Chunky(
        onTap: onPressed,
        color: color,
        radius: 14,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        semanticLabel: label,
        child: sub == null
            ? row
            : Column(mainAxisSize: MainAxisSize.min, children: [row, const SizedBox(height: 2), sub!]),
      ),
    );
  }
}

/// Simge + miktar.
class ResAmount extends StatelessWidget {
  const ResAmount(this.res, this.amount, {super.key, this.enough = true, this.size = 14, this.color});
  final Res res;
  final int amount;
  final bool enough;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(resIcon(res), size: size + 2, color: resColor(res)),
          const SizedBox(width: 3),
          Text(
            fmt(amount),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: size,
              color: enough ? (color ?? Palette.ink) : Palette.agate,
            ),
          ),
        ],
      );
}

/// Maliyet satırı; eksik kaynaklar kırmızı görünür.
class CostRow extends StatelessWidget {
  const CostRow(this.cost, this.have, {super.key, this.color});
  final Bag cost;
  final Bag have;
  final Color? color;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 10,
        runSpacing: 4,
        alignment: WrapAlignment.center,
        children: [
          for (final e in cost.entries)
            ResAmount(e.key, e.value, enough: have[e.key] >= e.value, color: color),
        ],
      );
}

class Stars extends StatelessWidget {
  const Stars(this.count, {super.key, this.max = maxStars, this.size = 14});
  final int count;
  final int max;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < max; i++)
            Icon(i < count ? Icons.star : Icons.star_border,
                size: size, color: i < count ? Palette.brass : Palette.textSoft),
        ],
      );
}

class Bar extends StatelessWidget {
  const Bar({super.key, required this.value, required this.color, this.height = 8});
  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
        height: height,
        decoration: BoxDecoration(
          color: Palette.sand,
          borderRadius: BorderRadius.circular(height),
          border: Border.all(color: Palette.ink, width: 1.2),
        ),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: value.clamp(0, 1),
          child: Container(
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(height)),
          ),
        ),
      );
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: Palette.dust,
    brightness: Brightness.light,
    surface: Palette.bg,
  ).copyWith(primary: Palette.dust, onSurface: Palette.ink, outline: Palette.ink);
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: Palette.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: Palette.bg,
      foregroundColor: Palette.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(color: Palette.ink, fontWeight: FontWeight.w900, fontSize: 22),
    ),
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Palette.bg, showDragHandle: true),
    textTheme: const TextTheme().apply(bodyColor: Palette.ink, displayColor: Palette.ink),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Palette.ink,
      behavior: SnackBarBehavior.floating,
    ),
  );
}
