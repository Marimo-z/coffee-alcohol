import 'package:flutter/material.dart';

Color caHex(int hex) => Color(hex);

/// 日咖夜酒主题扩展：卡片阴影、雷达网格等非 ColorScheme 色。
class CaColors extends ThemeExtension<CaColors> {
  const CaColors({
    required this.cardShadow,
    required this.radarFill,
    required this.heroScrim,
  });

  final BoxShadow cardShadow;
  final Color radarFill;
  final Color heroScrim;

  static const light = CaColors(
    cardShadow: BoxShadow(color: Color(0x142C1810), offset: Offset(0, 1), blurRadius: 2),
    radarFill: Color(0x3D6F4E37),
    heroScrim: Color(0x662C1810),
  );

  static const dark = CaColors(
    cardShadow: BoxShadow(color: Color(0x00000000), blurRadius: 0),
    radarFill: Color(0x3DC9A227),
    heroScrim: Color(0x80000000),
  );

  @override
  CaColors copyWith({BoxShadow? cardShadow, Color? radarFill, Color? heroScrim}) {
    return CaColors(
      cardShadow: cardShadow ?? this.cardShadow,
      radarFill: radarFill ?? this.radarFill,
      heroScrim: heroScrim ?? this.heroScrim,
    );
  }

  @override
  CaColors lerp(ThemeExtension<CaColors>? other, double t) {
    if (other is! CaColors) return this;
    return CaColors(
      cardShadow: BoxShadow.lerp(cardShadow, other.cardShadow, t) ?? cardShadow,
      radarFill: Color.lerp(radarFill, other.radarFill, t) ?? radarFill,
      heroScrim: Color.lerp(heroScrim, other.heroScrim, t) ?? heroScrim,
    );
  }
}

extension CaColorsOnContext on BuildContext {
  CaColors get caColors => Theme.of(this).extension<CaColors>() ?? CaColors.light;
}
