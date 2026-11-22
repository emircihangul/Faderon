// Konsol teması — açık (alüminyum) ve koyu (gece konsolu) ThemeData.
// Tokenlar: konsol_tokens.dart. Material You (dinamik renk) kullanılmaz.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'konsol_tokens.dart';

export 'konsol_tokens.dart';

abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light, KonsolTokens.light);
  static ThemeData get dark => _build(Brightness.dark, KonsolTokens.dark);

  static ThemeData _build(Brightness brightness, KonsolTokens k) {
    final isDark = brightness == Brightness.dark;

    final scheme = ColorScheme(
      brightness: brightness,
      // Ana vurgu = turuncu ana tuş. Turuncu üstünde koyu mürekkep
      // beyazdan daha okunaklı (~6.8:1 vs ~3:1).
      primary: k.accent,
      onPrimary: KonsolPalette.lightInk,
      primaryContainer: Color.alphaBlend(k.accent.withValues(alpha: 0.16), k.panel),
      onPrimaryContainer: k.ink,
      // İkincil = nötr mürekkep (konsolda ikinci bir marka rengi yok).
      secondary: k.ink,
      onSecondary: k.background,
      secondaryContainer: k.keySurface,
      onSecondaryContainer: k.ink,
      tertiary: k.water,
      onTertiary: Colors.white,
      error: isDark ? KonsolPalette.darkError : KonsolPalette.lightError,
      onError: Colors.white,
      surface: k.panel,
      onSurface: k.ink,
      onSurfaceVariant: k.inkMuted,
      surfaceContainerLowest: k.keySurface,
      surfaceContainerLow: k.panel,
      surfaceContainer: k.panel,
      surfaceContainerHigh: k.keySurface,
      surfaceContainerHighest: k.ledOff,
      outline: k.line,
      outlineVariant: k.ledOff,
      shadow: k.keyShadow,
      scrim: Colors.black,
      // LCD şerit = ters yüzey.
      inverseSurface: k.lcdBackground,
      onInverseSurface: k.lcdForeground,
      inversePrimary: k.lcdForeground,
      // M3'ün yüzeye renk karıştırmasını kapat.
      surfaceTint: Colors.transparent,
    );

    final text = _textTheme(k);

    const keyShape = RoundedRectangleBorder(borderRadius: KonsolRadii.keyBr);
    const keyMinSize = Size(KonsolSizes.tapTarget, KonsolSizes.tapTarget);
    final keyPadding = const EdgeInsets.symmetric(horizontal: KonsolSpacing.l);
    final buttonLabel = KonsolText.label.copyWith(fontSize: 13, letterSpacing: 0.5);
    final lineSide = BorderSide(color: k.line, width: KonsolSizes.line);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      extensions: [k],
      fontFamily: KonsolFonts.sans,
      textTheme: text,
      primaryTextTheme: text,
      scaffoldBackgroundColor: k.background,
      canvasColor: k.background,
      dividerColor: k.line,
      // Fiziksel cihaz hissi: mürekkep dalgası yok, basış animasyonu
      // KonsolKey içinde yapılır.
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: k.ink.withValues(alpha: 0.04),
      hoverColor: k.ink.withValues(alpha: 0.04),
      focusColor: k.accent.withValues(alpha: 0.24),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,

      appBarTheme: AppBarTheme(
        backgroundColor: k.background,
        foregroundColor: k.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: KonsolSpacing.screen,
        titleTextStyle: text.titleMedium,
        iconTheme: IconThemeData(color: k.ink, size: 22),
        systemOverlayStyle: (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
            .copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: k.panel,
          systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: k.panel,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor: k.keySurface,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: KonsolRadii.keyBr,
          side: lineSide,
        ),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        // Mono + harf aralığı 5 sekmeye sığmıyor ("Alışkanlıklar" bölünüyordu);
        // alt menü etiketleri bu yüzden Geist (orantılı), aralıksız.
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontFamily: KonsolFonts.sans,
            fontSize: 11,
            height: 14 / 11,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? k.ink : k.inkMuted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 22,
            color: s.contains(WidgetState.selected) ? k.accent : k.inkMuted,
          ),
        ),
      ),

      cardTheme: CardThemeData(
        color: k.panel,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: KonsolRadii.channelCardBr, side: lineSide),
      ),

      dividerTheme: DividerThemeData(color: k.line, thickness: KonsolSizes.line, space: 1),

      // Standart Material butonları da konsol görünümüne yakın dursun diye.
      // Gerçek 3 px derinlikli tuş = core/widgets/KonsolKey.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: k.accent,
          foregroundColor: KonsolPalette.lightInk,
          disabledBackgroundColor: k.ledOff,
          disabledForegroundColor: k.inkMuted,
          minimumSize: keyMinSize,
          padding: keyPadding,
          shape: keyShape,
          elevation: 0,
          textStyle: buttonLabel,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: k.keySurface,
          foregroundColor: k.ink,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
          minimumSize: keyMinSize,
          padding: keyPadding,
          shape: RoundedRectangleBorder(borderRadius: KonsolRadii.keyBr, side: lineSide),
          elevation: 0,
          textStyle: buttonLabel,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: k.ink,
          side: lineSide,
          minimumSize: keyMinSize,
          padding: keyPadding,
          shape: keyShape,
          textStyle: buttonLabel,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: k.ink,
          minimumSize: keyMinSize,
          padding: const EdgeInsets.symmetric(horizontal: KonsolSpacing.m),
          shape: keyShape,
          textStyle: buttonLabel,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: k.ink,
          minimumSize: keyMinSize,
          shape: keyShape,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: k.accent,
        foregroundColor: KonsolPalette.lightInk,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: KonsolRadii.panelBr),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: k.keySurface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: KonsolSpacing.m,
          vertical: KonsolSpacing.m,
        ),
        labelStyle: text.bodyMedium?.copyWith(color: k.inkMuted),
        floatingLabelStyle: KonsolText.label.copyWith(color: k.inkMuted),
        hintStyle: text.bodyMedium?.copyWith(color: k.inkMuted),
        helperStyle: text.bodySmall?.copyWith(color: k.inkMuted),
        border: OutlineInputBorder(borderRadius: KonsolRadii.keyBr, borderSide: lineSide),
        enabledBorder: OutlineInputBorder(borderRadius: KonsolRadii.keyBr, borderSide: lineSide),
        focusedBorder: OutlineInputBorder(
          borderRadius: KonsolRadii.keyBr,
          borderSide: BorderSide(color: k.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: KonsolRadii.keyBr,
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: KonsolRadii.keyBr,
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),

      textSelectionTheme: TextSelectionThemeData(
        cursorColor: k.accent,
        selectionColor: k.accent.withValues(alpha: 0.28),
        selectionHandleColor: k.accent,
      ),

      sliderTheme: SliderThemeData(
        activeTrackColor: k.accent,
        inactiveTrackColor: k.ledOff,
        thumbColor: k.keySurface,
        overlayColor: k.accent.withValues(alpha: 0.12),
        trackHeight: 6,
        valueIndicatorColor: k.lcdBackground,
        valueIndicatorTextStyle: KonsolText.lcd.copyWith(color: k.lcdForeground),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? k.keySurface : k.inkMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? k.accent : k.ledOff,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? k.accent : Colors.transparent,
        ),
        checkColor: WidgetStateProperty.all(KonsolPalette.lightInk),
        side: BorderSide(color: k.inkMuted, width: 1.5),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? k.accent : k.inkMuted,
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: k.keySurface,
        selectedColor: k.accent,
        disabledColor: k.ledOff,
        labelStyle: KonsolText.label.copyWith(color: k.ink),
        secondaryLabelStyle: KonsolText.label.copyWith(color: KonsolPalette.lightInk),
        side: lineSide,
        shape: const RoundedRectangleBorder(borderRadius: KonsolRadii.keyBr),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: KonsolSpacing.s, vertical: KonsolSpacing.xs),
      ),

      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? k.accent : k.keySurface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? KonsolPalette.lightInk : k.ink,
          ),
          side: WidgetStateProperty.all(lineSide),
          shape: WidgetStateProperty.all(keyShape),
          textStyle: WidgetStateProperty.all(KonsolText.label),
          minimumSize: WidgetStateProperty.all(const Size(0, KonsolSizes.tapTarget)),
        ),
      ),

      listTileTheme: ListTileThemeData(
        tileColor: Colors.transparent,
        iconColor: k.inkMuted,
        textColor: k.ink,
        titleTextStyle: text.bodyLarge,
        subtitleTextStyle: text.bodySmall?.copyWith(color: k.inkMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: KonsolSpacing.screen),
        minVerticalPadding: KonsolSpacing.m,
        shape: const RoundedRectangleBorder(borderRadius: KonsolRadii.keyBr),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: k.panel,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: KonsolRadii.panelBr, side: lineSide),
        titleTextStyle: text.titleMedium,
        contentTextStyle: text.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: k.panel,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: k.panel,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: true,
        dragHandleColor: k.line,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(KonsolRadii.panel)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: k.panel,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: KonsolRadii.keyBr, side: lineSide),
        textStyle: text.bodyMedium,
      ),

      // Snackbar = küçük LCD.
      snackBarTheme: SnackBarThemeData(
        backgroundColor: k.lcdBackground,
        contentTextStyle: KonsolText.lcd.copyWith(color: k.lcdForeground),
        actionTextColor: k.lcdForeground,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: KonsolRadii.keyBr),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: k.lcdBackground, borderRadius: KonsolRadii.keyBr),
        textStyle: KonsolText.lcd.copyWith(color: k.lcdForeground, fontSize: 11),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: k.accent,
        linearTrackColor: k.ledOff,
        circularTrackColor: k.ledOff,
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: k.ink,
        unselectedLabelColor: k.inkMuted,
        labelStyle: KonsolText.label,
        unselectedLabelStyle: KonsolText.label,
        indicatorColor: k.accent,
        dividerColor: k.line,
        indicatorSize: TabBarIndicatorSize.label,
      ),

      iconTheme: IconThemeData(color: k.ink, size: 22),
    );
  }

  /// Geist: başlık + gövde (30 / 17 / 15 / 13). Sayılar için KonsolText (mono).
  static TextTheme _textTheme(KonsolTokens k) {
    TextStyle s(double size, double height, FontWeight w, {Color? color}) => TextStyle(
          fontFamily: KonsolFonts.sans,
          fontSize: size,
          height: height / size,
          fontWeight: w,
          letterSpacing: size >= 30 ? -0.5 : 0,
          color: color ?? k.ink,
        );

    return TextTheme(
      // 30 — ekran başlığı
      displaySmall: s(30, 36, FontWeight.w700),
      headlineLarge: s(30, 36, FontWeight.w700),
      headlineMedium: s(30, 36, FontWeight.w600),
      headlineSmall: s(17, 24, FontWeight.w700),
      // 17 — bölüm / kart başlığı
      titleLarge: s(17, 24, FontWeight.w700),
      titleMedium: s(17, 24, FontWeight.w600),
      titleSmall: s(15, 20, FontWeight.w600),
      // 15 / 13 — gövde
      bodyLarge: s(15, 22, FontWeight.w400),
      bodyMedium: s(15, 22, FontWeight.w400),
      bodySmall: s(13, 18, FontWeight.w400, color: k.inkMuted),
      // Etiketler mono: 11 px, +1 aralık (metni büyük harfle ver)
      labelLarge: KonsolText.label.copyWith(fontSize: 13, letterSpacing: 0.5, color: k.ink),
      labelMedium: KonsolText.label.copyWith(color: k.ink),
      labelSmall: KonsolText.label.copyWith(fontSize: 10, color: k.inkMuted),
    );
  }
}
