import 'package:material_ui/material_ui.dart';

/// Brand palette (MRJ_PLAN.md 4.1) and the layout metrics read from the Figma file.
/// Colours follow the plan where Figma differs (Figma uses #111011 for ink-on-yellow; plan says ink).
@immutable
class BrandTokens extends ThemeExtension<BrandTokens> {
  const BrandTokens();

  // Colours — plan 4.1
  static const Color ink = Color(0xFF231F20);
  static const Color yellow = Color(0xFFFFF100);
  static const Color orange = Color(0xFFF6921E);
  static const Color white = Color(0xFFFFFFFF);
  static const Color ink2 = Color(0xFF2E2A2B);
  static const Color ink3 = Color(0xFF3D393A);
  static const Color mute = Color(0xFFC9C8C8);
  static const Color success = Color(0xFF2FBF71);
  static const Color danger = Color(0xFFE5484D);

  // Extra neutrals present in Figma (table header band, map canvas, dim labels).
  static const Color inkDeep = Color(0xFF111011);
  static const Color mapCanvas = Color(0xFF282526);
  static const Color dim = Color(0xFF817B7D);
  static const Color scrim = Color(0xB8000000);

  // Phone (Stitch design system): black outlines, a darker base and a lighter raised surface.
  static const Color line = Color(0xFF000000);
  static const Color inkDim = Color(0xFF1A1718);
  static const Color ink4 = Color(0xFF4B4647);
  static const Color outline = Color(0xFF555051);

  // Radii — Figma
  static const double radiusCard = 14;
  static const double radiusControl = 12;
  static const double radiusField = 10;
  static const double radiusPill = 8;

  // Layout metrics — Figma frames at 1440×900
  static const double sidebarWidth = 232;
  static const double sidebarPadH = 16;
  static const double navItemWidth = 200;
  static const double navItemHeight = 46;
  static const double navGap = 6;
  static const double topBarHeight = 80;
  static const double pagePadH = 28;
  static const double pagePadTop = 22;
  static const double pagePadBottom = 24;
  static const double sectionGap = 18;
  static const double cardGap = 20;
  static const double cardPadH = 20;
  static const double cardPadV = 16;
  static const double controlHeight = 44;
  static const double chipHeight = 36;
  static const double pillHeight = 30;
  static const double tableHeaderHeight = 42;
  static const double tableRowHeight = 58;
  static const double tableCellPadH = 16;
  static const double kpiHeight = 132;
  static const double hardShadowOffset = 3;
  static const double borderWidth = 1;

  // Spacing scale used across the Figma frames.
  static const double s4 = 4;
  static const double s6 = 6;
  static const double s8 = 8;
  static const double s10 = 10;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s28 = 28;

  static const Duration motion = Duration(milliseconds: 180);

  @override
  BrandTokens copyWith() => this;

  @override
  BrandTokens lerp(ThemeExtension<BrandTokens>? other, double t) => this;
}

/// Cairo text styles from the Figma file (size / line-height / weight).
abstract final class BrandText {
  static const String family = 'Cairo';

  static TextStyle _s(double size, double height, FontWeight w, Color c) => TextStyle(
        fontFamily: family,
        fontSize: size,
        height: height / size,
        fontWeight: w,
        fontVariations: [FontVariation.weight(w.value.toDouble())],
        color: c,
      );

  static TextStyle pageTitle([Color c = BrandTokens.white]) => _s(28, 45, FontWeight.w900, c);
  static TextStyle modalTitle([Color c = BrandTokens.white]) => _s(24, 38, FontWeight.w900, c);
  static TextStyle kpiValue([Color c = BrandTokens.yellow]) => _s(36, 59, FontWeight.w900, c);
  static TextStyle bigNumber([Color c = BrandTokens.yellow]) => _s(30, 48, FontWeight.w900, c);
  static TextStyle rank([Color c = BrandTokens.yellow]) => _s(22, 35, FontWeight.w900, c);
  static TextStyle panelTitle([Color c = BrandTokens.white]) => _s(19, 30, FontWeight.w900, c);
  static TextStyle cardTitle([Color c = BrandTokens.white]) => _s(16, 26, FontWeight.w900, c);
  static TextStyle sectionTitle([Color c = BrandTokens.white]) => _s(14, 22, FontWeight.w900, c);
  static TextStyle button([Color c = BrandTokens.ink]) => _s(14, 23, FontWeight.w600, c);
  static TextStyle nav([Color c = BrandTokens.mute]) => _s(14, 23, FontWeight.w600, c);
  static TextStyle label([Color c = BrandTokens.mute]) => _s(13, 21, FontWeight.w600, c);
  static TextStyle body([Color c = BrandTokens.white]) => _s(13, 21, FontWeight.w400, c);
  static TextStyle bodyStrong([Color c = BrandTokens.white]) => _s(13, 21, FontWeight.w600, c);
  static TextStyle cell([Color c = BrandTokens.white]) => _s(12, 20, FontWeight.w400, c);
  static TextStyle cellStrong([Color c = BrandTokens.white]) => _s(12, 19, FontWeight.w600, c);
  static TextStyle caption([Color c = BrandTokens.mute]) => _s(11, 18, FontWeight.w400, c);
  static TextStyle captionStrong([Color c = BrandTokens.mute]) => _s(11, 18, FontWeight.w600, c);
  static TextStyle micro([Color c = BrandTokens.mute]) => _s(10, 16, FontWeight.w400, c);
  static TextStyle microStrong([Color c = BrandTokens.mute]) => _s(10, 16, FontWeight.w600, c);
}
