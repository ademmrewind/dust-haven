import 'package:flutter/services.dart';
import 'package:haven_rules/haven_rules.dart';
import 'package:material_ui/material_ui.dart';

import '../scene/sprites.dart';
import 'theme.dart';

/// Oyun arayüzü bileşenleri: koyu başlıklı paneller, parlak tuşlar,
/// kenarlıklı yazılar, portreli kahraman kartları.
abstract final class Kit {
  static const header = Color(0xFF2E5F63);
  static const headerDark = Color(0xFF1E4245);
  static const body = Color(0xFFFFF8EA);
  static const bodyAlt = Color(0xFFF1E4C8);
  static const tileBlue = Color(0xFFDCEFEF);
  static const bar = Color(0xFF3E2A35);

  static Color lighten(Color c, double t) => Color.lerp(c, Colors.white, t)!;
  static Color darken(Color c, double t) => Color.lerp(c, Colors.black, t)!;
}

/// Kenarlıklı, oyunsu yazı (beyaz dolgu + koyu kontur).
class OutlinedText extends StatelessWidget {
  const OutlinedText(
    this.text, {
    super.key,
    this.size = 16,
    this.color = Colors.white,
    this.stroke = Palette.ink,
    this.strokeWidth = 3.5,
    this.align = TextAlign.center,
    this.maxLines,
  });

  final String text;
  final double size;
  final Color color;
  final Color stroke;
  final double strokeWidth;
  final TextAlign align;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(fontSize: size, fontWeight: FontWeight.w900, height: 1.1, letterSpacing: 0.2);
    return Stack(
      children: [
        Text(
          text,
          textAlign: align,
          maxLines: maxLines,
          overflow: maxLines == null ? null : TextOverflow.ellipsis,
          style: base.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth
              ..strokeJoin = StrokeJoin.round
              ..color = stroke,
          ),
        ),
        Text(
          text,
          textAlign: align,
          maxLines: maxLines,
          overflow: maxLines == null ? null : TextOverflow.ellipsis,
          style: base.copyWith(color: color),
        ),
      ],
    );
  }
}

enum GlossColor {
  blue(Palette.tile),
  green(Color(0xFF55B144)),
  yellow(Color(0xFFE7AE2C)),
  red(Color(0xFFC8392B)),
  gray(Color(0xFF9B9086)),
  light(Color(0xFFFFF8EA));

  const GlossColor(this.color);
  final Color color;
}

/// Parlak, basınca gömülen oyun tuşu.
class GlossButton extends StatefulWidget {
  const GlossButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = GlossColor.blue,
    this.icon,
    this.sub,
    this.expand = false,
    this.fontSize = 18,
    this.height,
  });

  final String label;
  final VoidCallback? onPressed;
  final GlossColor color;
  final IconData? icon;
  final Widget? sub;
  final bool expand;
  final double fontSize;
  final double? height;

  @override
  State<GlossButton> createState() => _GlossButtonState();
}

class _GlossButtonState extends State<GlossButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final base = enabled ? widget.color.color : GlossColor.gray.color;
    final light = widget.color == GlossColor.light;
    final fg = light ? Palette.ink : Colors.white;
    const depth = 5.0;
    final sink = _down ? depth - 1 : 0.0;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              Icon(
                widget.icon,
                color: fg,
                size: widget.fontSize + 2,
                shadows: light ? null : const [Shadow(color: Palette.ink, offset: Offset(1, 1.5))],
              ),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: light
                  ? Text(
                      widget.label,
                      style: TextStyle(color: fg, fontWeight: FontWeight.w900, fontSize: widget.fontSize),
                    )
                  : OutlinedText(widget.label, size: widget.fontSize, strokeWidth: 3, maxLines: 1),
            ),
          ],
        ),
        if (widget.sub != null) ...[const SizedBox(height: 2), widget.sub!],
      ],
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapCancel: () => setState(() => _down = false),
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTap: enabled
            ? () {
                HapticFeedback.lightImpact();
                widget.onPressed!();
              }
            : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.75,
          child: Padding(
            padding: EdgeInsets.only(top: sink, bottom: depth - sink),
            child: Container(
              height: widget.height,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Palette.ink, width: 2),
                boxShadow: [BoxShadow(color: Kit.darken(base, 0.45), offset: Offset(0, depth - sink))],
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Kit.lighten(base, 0.28), base, Kit.darken(base, 0.08)],
                  stops: const [0, 0.5, 1],
                ),
              ),
              child: Stack(
                children: [
                  // Üst parlama şeridi.
                  Positioned(
                    left: 6,
                    right: 6,
                    top: 3,
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: light ? 0.6 : 0.28),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    child: Center(widthFactor: 1, heightFactor: 1, child: content),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Koyu başlık şeritli panel (oyun penceresi).
class GamePanel extends StatelessWidget {
  const GamePanel({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.padding = const EdgeInsets.all(12),
    this.bodyColor = Kit.body,
  });

  final String title;
  final Widget child;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final Color bodyColor;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Palette.ink, width: 2.5),
      boxShadow: const [BoxShadow(color: Color(0x66000000), offset: Offset(0, 4), blurRadius: 4)],
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF3F7A7E), Kit.header],
            ),
            border: Border(bottom: BorderSide(color: Palette.ink, width: 2)),
          ),
          child: Row(
            children: [
              Expanded(child: OutlinedText(title, size: 18, align: TextAlign.left, maxLines: 1)),
              ?trailing,
            ],
          ),
        ),
        Container(color: bodyColor, padding: padding, child: child),
      ],
    ),
  );
}

/// Panel içi açık kutu (satır grubu).
class InsetBox extends StatelessWidget {
  const InsetBox({super.key, required this.child, this.color = Kit.bodyAlt, this.padding = const EdgeInsets.all(10)});
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Kit.darken(color, 0.25), width: 1.5),
    ),
    child: child,
  );
}

/// Üst şeritteki koyu kaynak hapı.
class ResPill extends StatelessWidget {
  const ResPill({super.key, required this.icon, required this.iconColor, required this.text, this.onPlus});
  final IconData icon;
  final Color iconColor;
  final String text;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) => Container(
    height: 28,
    padding: EdgeInsets.only(left: 4, right: onPlus == null ? 10 : 2),
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Colors.black.withValues(alpha: 0.6), width: 1.5),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: iconColor,
          size: 20,
          shadows: const [Shadow(color: Colors.black, offset: Offset(1, 1))],
        ),
        const SizedBox(width: 4),
        OutlinedText(text, size: 14, strokeWidth: 2.5),
        if (onPlus != null) ...[
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onPlus,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: const Color(0xFF55B144),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Palette.ink, width: 1.5),
              ),
              child: const Icon(Icons.add, size: 16, color: Colors.white),
            ),
          ),
        ],
      ],
    ),
  );
}

String portraitAsset(HeroClass c) => 'assets/images/portraits/${Outfit.hero(c)}.png';

List<Color> rarityGradient(Rarity r) => switch (r) {
  Rarity.common => const [Color(0xFFB9B2A6), Color(0xFF7E776C)],
  Rarity.rare => const [Color(0xFF5CC3C2), Color(0xFF1F7F84)],
  Rarity.epic => const [Color(0xFFB98BE0), Color(0xFF6A3E9A)],
  Rarity.legendary => const [Color(0xFFFFCF5A), Color(0xFFD47A1C)],
};

/// Portreli kahraman kartı: nadirlik renginde zemin, sınıf rozeti, seviye, yıldızlar.
class HeroPortraitCard extends StatelessWidget {
  const HeroPortraitCard({
    super.key,
    required this.def,
    this.level,
    this.stars,
    this.shards,
    this.shardsNeeded,
    this.onTap,
    this.compact = false,
    this.selected = false,
  });

  final HeroDef def;
  final int? level;
  final int? stars;
  final int? shards;
  final int? shardsNeeded;
  final VoidCallback? onTap;
  final bool compact;
  final bool selected;

  bool get owned => level != null;

  @override
  Widget build(BuildContext context) {
    final g = rarityGradient(def.rarity);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? Colors.white : Palette.ink, width: selected ? 3 : 2),
          boxShadow: const [BoxShadow(color: Color(0x66000000), offset: Offset(0, 3), blurRadius: 2)],
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: g),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Arkada hafif ışık halkası.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.3),
                    radius: 0.8,
                    colors: [Colors.white.withValues(alpha: 0.35), Colors.transparent],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              top: compact ? 2 : 6,
              bottom: compact ? 16 : 24,
              child: ColorFiltered(
                colorFilter: owned
                    ? const ColorFilter.mode(Colors.transparent, BlendMode.dst)
                    : const ColorFilter.matrix([
                        0.2, 0.2, 0.2, 0, 0, //
                        0.2, 0.2, 0.2, 0, 0, //
                        0.2, 0.2, 0.2, 0, 0, //
                        0, 0, 0, 1, 0,
                      ]),
                child: Image.asset(portraitAsset(def.cls), fit: BoxFit.cover, alignment: const Alignment(0, -0.4)),
              ),
            ),
            Positioned(
              left: 3,
              top: 3,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Kit.header,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Icon(classIcon(def.cls), color: Colors.white, size: compact ? 11 : 14),
              ),
            ),
            // Alt şerit: seviye ve yıldızlar ya da parça.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(4, compact ? 1 : 3, 4, compact ? 2 : 4),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withValues(alpha: 0.55)],
                  ),
                ),
                child: owned
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedText('Sv. $level', size: compact ? 12 : 16, strokeWidth: 3),
                          ),
                          if (!compact) Stars(stars ?? 1, size: 12),
                        ],
                      )
                    : Container(
                        margin: const EdgeInsets.all(2),
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          shardsNeeded == null ? 'Kilitli' : '${shards ?? 0}/$shardsNeeded',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Başlık şeritli oyun penceresi.
Future<T?> showGameDialog<T>(
  BuildContext context, {
  required String title,
  required Widget child,
  bool closable = true,
}) => showDialog<T>(
  context: context,
  barrierDismissible: closable,
  builder: (ctx) => Dialog(
    backgroundColor: Colors.transparent,
    insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 40),
    child: GamePanel(
      title: title,
      trailing: closable
          ? GestureDetector(
              onTap: () => Navigator.pop(ctx),
              child: const Icon(
                Icons.close,
                color: Colors.white,
                size: 28,
                shadows: [Shadow(color: Palette.ink, offset: Offset(1.5, 1.5))],
              ),
            )
          : null,
      padding: const EdgeInsets.all(14),
      child: child,
    ),
  ),
);
