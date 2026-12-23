import 'package:flutter/material.dart';

import '../tokens/ds_brand.dart';
import '../tokens/ds_colors.dart';
import '../tokens/ds_metrics.dart';
import '../tokens/ds_typography.dart';

/// Tokens resolvidos para o tema ativo.
///
/// ```dart
/// final ds = DsTheme.of(context);
/// Container(color: ds.colors.bgSurface);
/// ```
@immutable
class DsTheme extends ThemeExtension<DsTheme> {
  DsTheme({required this.brand, required this.colors})
    : text = DsTypography(brand);

  final DsBrand brand;
  final DsColors colors;
  final DsTypography text;

  static DsTheme of(BuildContext context) {
    final ds = Theme.of(context).extension<DsTheme>();
    assert(
      ds != null,
      'Use DsThemes(marca) no theme/darkTheme do MaterialApp.',
    );
    return ds!;
  }

  BorderRadius get radiusIndicator =>
      BorderRadius.circular(brand.radiusIndicator);
  BorderRadius get radiusControl => BorderRadius.circular(brand.radiusControl);
  BorderRadius get radiusContainer =>
      BorderRadius.circular(brand.radiusContainer);

  /// Menu e popover. Exige borda `borderFloating` no mesmo elemento.
  List<BoxShadow> get shadowRaised => [
    BoxShadow(color: colors.borderFloating, offset: brand.shadowRaisedOffset),
  ];

  /// Dialog, bottom sheet e toast. Exige borda `borderFloating`.
  List<BoxShadow> get shadowOverlay => [
    BoxShadow(color: colors.borderFloating, offset: brand.shadowOverlayOffset),
  ];

  @override
  DsTheme copyWith({DsBrand? brand, DsColors? colors}) =>
      DsTheme(brand: brand ?? this.brand, colors: colors ?? this.colors);

  @override
  DsTheme lerp(DsTheme? other, double t) => other == null
      ? this
      : DsTheme(
          brand: t < 0.5 ? brand : other.brand,
          colors: DsColors.lerp(colors, other.colors, t),
        );
}

/// Os quatro temas do `MaterialApp`, gerados a partir da marca.
///
/// Passe **os quatro**: os de alto contraste atendem ao ajuste do aparelho
/// (NBR 17060, 5.1.2.1).
///
/// ```dart
/// final temas = DsThemes(minhaMarca);
/// MaterialApp(
///   theme: temas.light,
///   darkTheme: temas.dark,
///   highContrastTheme: temas.highContrastLight,
///   highContrastDarkTheme: temas.highContrastDark,
/// );
/// ```
class DsThemes {
  DsThemes([this.brand = const DsBrand()]);

  final DsBrand brand;

  late final ThemeData light = _build(Brightness.light, false);
  late final ThemeData dark = _build(Brightness.dark, false);
  late final ThemeData highContrastLight = _build(Brightness.light, true);
  late final ThemeData highContrastDark = _build(Brightness.dark, true);

  ThemeData _build(Brightness brightness, bool highContrast) {
    final c = DsColors.resolve(brand, brightness, highContrast: highContrast);
    final ds = DsTheme(brand: brand, colors: c);
    final t = ds.text;

    // Montado à mão: `ColorScheme.fromSeed` geraria outra paleta, fora dos
    // contratos de contraste.
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.accent,
      onPrimary: c.onAccent,
      primaryContainer: c.accentSubtle,
      onPrimaryContainer: c.accentText,
      secondary: c.accent,
      onSecondary: c.onAccent,
      secondaryContainer: c.accentSubtle,
      onSecondaryContainer: c.accentText,
      tertiary: c.accent,
      onTertiary: c.onAccent,
      tertiaryContainer: c.accentSubtle,
      onTertiaryContainer: c.accentText,
      error: c.statusDanger,
      onError: c.onStatusDanger,
      errorContainer: c.statusDangerSubtle,
      onErrorContainer: c.statusDangerText,
      surface: c.bgSurface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceDim: c.bgMuted,
      surfaceBright: c.bgSurface,
      surfaceContainerLowest: c.bgSurface,
      surfaceContainerLow: c.bgSurface,
      surfaceContainer: c.bgRaised,
      surfaceContainerHigh: c.bgRaised,
      surfaceContainerHighest: c.bgMuted,
      outline: c.borderControl,
      outlineVariant: c.borderSubtle,
      inverseSurface: c.bgInverse,
      onInverseSurface: c.textInverse,
      inversePrimary: c.textInverse,
      scrim: c.bgScrim,
      shadow: c.borderFloating,
      surfaceTint: Colors.transparent,
    );

    final textTheme = TextTheme(
      displayLarge: t.xl4,
      displayMedium: t.xl4,
      displaySmall: t.xl3,
      headlineLarge: t.xl3,
      headlineMedium: t.xl3,
      headlineSmall: t.xl2,
      titleLarge: t.xl.semibold,
      titleMedium: t.base.semibold,
      titleSmall: t.sm.semibold,
      bodyLarge: t.base,
      bodyMedium: t.base,
      bodySmall: t.sm,
      labelLarge: t.base.medium,
      labelMedium: t.sm.medium,
      labelSmall: t.xs.medium,
    ).apply(bodyColor: c.textPrimary, displayColor: c.textPrimary);

    return ThemeData(
      colorScheme: scheme,
      textTheme: textTheme,
      extensions: [ds],
      scaffoldBackgroundColor: c.bgCanvas,
      canvasColor: c.bgSurface,
      dividerColor: c.borderSubtle,
      disabledColor: c.textDisabled,
      hintColor: c.textPlaceholder,
      // Alvo de 48 e densidade igual em todo aparelho.
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      splashFactory: NoSplash.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: c.bgSurface,
        foregroundColor: c.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: t.lg.semibold.copyWith(color: c.textPrimary),
        shape: Border(bottom: BorderSide(color: c.borderSubtle)),
      ),
      cardTheme: CardThemeData(
        color: c.bgSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: ds.radiusContainer,
          side: BorderSide(color: c.borderSubtle),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: c.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      iconTheme: IconThemeData(
        color: c.textPrimary,
        size: DsSize.iconMd,
        applyTextScaling: true,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.bgInverse,
          borderRadius: ds.radiusIndicator,
        ),
        textStyle: t.sm.copyWith(color: c.textInverse),
        padding: const EdgeInsets.symmetric(
          horizontal: DsSpace.s2,
          vertical: DsSpace.s1,
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.textPrimary,
        selectionColor: c.accent.withValues(alpha: 0.3),
        selectionHandleColor: c.accent,
      ),
    );
  }
}
