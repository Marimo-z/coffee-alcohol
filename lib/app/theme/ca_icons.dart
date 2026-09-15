import 'package:flutter/widgets.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

/// 全 App Phosphor 映射；Fill 仅用于选中与已收藏。
abstract final class CaIcons {
  static const IconData atlas = PhosphorIconsRegular.bookOpen;
  static const IconData atlasFill = PhosphorIconsFill.bookOpen;
  static const IconData menu = PhosphorIconsRegular.notebook;
  static const IconData menuFill = PhosphorIconsFill.notebook;
  static const IconData favorites = PhosphorIconsRegular.heart;
  static const IconData favoritesFill = PhosphorIconsFill.heart;
  static const IconData home = PhosphorIconsRegular.house;
  static const IconData homeFill = PhosphorIconsFill.house;

  static const IconData search = PhosphorIconsRegular.magnifyingGlass;
  static const IconData category = PhosphorIconsRegular.squaresFour;
  static const IconData bar = PhosphorIconsRegular.coffee;
  static const IconData warning = PhosphorIconsRegular.warningCircle;
  static const IconData caretRight = PhosphorIconsRegular.caretRight;
  static const IconData dragHandle = PhosphorIconsRegular.dotsSixVertical;
  static const IconData palette = PhosphorIconsRegular.palette;
  static const IconData export = PhosphorIconsRegular.export;
  static const IconData download = PhosphorIconsRegular.downloadSimple;
  static const IconData info = PhosphorIconsRegular.info;
  static const IconData coffee = PhosphorIconsRegular.coffee;
  static const IconData heart = PhosphorIconsRegular.heart;
  static const IconData heartFill = PhosphorIconsFill.heart;

  static const IconData emptyAtlas = PhosphorIconsRegular.bookOpen;
  static const IconData emptyMenu = PhosphorIconsRegular.notebook;
  static const IconData emptyFavorites = PhosphorIconsRegular.heart;
  static const IconData emptySearch = PhosphorIconsRegular.magnifyingGlass;
  static const IconData emptyRecent = PhosphorIconsRegular.clockCounterClockwise;
}
