import 'package:material_ui/material_ui.dart';

import 'brand_tokens.dart';

ThemeData buildAppTheme() {
  const scheme = ColorScheme.dark(
    primary: BrandTokens.yellow,
    onPrimary: BrandTokens.ink,
    secondary: BrandTokens.orange,
    onSecondary: BrandTokens.ink,
    surface: BrandTokens.ink2,
    onSurface: BrandTokens.white,
    error: BrandTokens.danger,
    onError: BrandTokens.white,
    outline: BrandTokens.ink3,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: BrandText.family);
  return base.copyWith(
    scaffoldBackgroundColor: BrandTokens.ink,
    canvasColor: BrandTokens.ink2,
    dividerColor: BrandTokens.ink3,
    extensions: const [BrandTokens()],
    textTheme: base.textTheme.apply(fontFamily: BrandText.family, bodyColor: BrandTokens.white, displayColor: BrandTokens.white),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: BrandTokens.yellow, selectionColor: Color(0x55FFF100)),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(BrandTokens.ink3),
      radius: const Radius.circular(BrandTokens.radiusPill),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: BrandTokens.inkDeep, borderRadius: BorderRadius.circular(BrandTokens.radiusPill)),
      textStyle: BrandText.caption(BrandTokens.white),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: BrandTokens.ink2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BrandTokens.radiusControl),
        side: const BorderSide(color: BrandTokens.ink3),
      ),
      textStyle: BrandText.body(),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: BrandTokens.ink2,
      headerBackgroundColor: BrandTokens.ink,
      headerForegroundColor: BrandTokens.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(BrandTokens.radiusCard)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: BrandTokens.ink3,
      contentTextStyle: BrandText.body(),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(BrandTokens.radiusControl)),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
    }),
  );
}
