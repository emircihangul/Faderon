// Konsol tasarım dili — renk paleti, ölçüler, hareket ve ThemeExtension.
// Kaynak: claude/tasarim-dili.md (22.11.2026)
//
// Kullanım:
//   final k = context.konsol;            // KonsolTokens
//   k.channel(KonsolChannel.water)       // kanal rengi
//   KonsolRadii.key, KonsolSpacing.screen, KonsolMotion.spring ...

import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Kanallar
// ---------------------------------------------------------------------------

/// Konsoldaki beş kanal (CH1–CH5). Sıra = kanal numarası.
enum KonsolChannel {
  workout, // CH1 Antrenman
  nutrition, // CH2 Beslenme
  water, // CH3 Su
  habits, // CH4 Alışkanlık
  body; // CH5 Vücut

  /// "CH1" … "CH5" — LCD ve etiketlerde kullanılır (çevrilmez).
  String get code => 'CH${index + 1}';
}

// ---------------------------------------------------------------------------
// Ham palet (sadece bu dosya ve theme.dart kullanır; widget'lar token okur)
// ---------------------------------------------------------------------------

abstract final class KonsolPalette {
  // Açık — alüminyum
  static const lightBackground = Color(0xFFE4E2DD);
  static const lightPanel = Color(0xFFEFEEEA);
  static const lightKeySurface = Color(0xFFF8F7F4);
  static const lightLine = Color(0xFFCBC7BE);
  static const lightKeyShadow = Color(0xFFCBC7BE);
  static const lightInk = Color(0xFF1B1B1A);
  static const lightInkMuted = Color(0xFF6A675F);
  static const lightLedOff = Color(0xFFD8D5CE);
  static const lightLcdBackground = Color(0xFF161616);
  static const lightAccent = Color(0xFFFF5B1F);
  static const lightAccentEdge = Color(0xFFC2410C);

  // Koyu — gece konsolu
  static const darkBackground = Color(0xFF141414);
  static const darkPanel = Color(0xFF1C1C1C);
  static const darkKeySurface = Color(0xFF262626);
  static const darkLine = Color(0xFF2E2E2E);
  static const darkKeyShadow = Color(0xFF050505);
  static const darkInk = Color(0xFFECEAE5);
  static const darkInkMuted = Color(0xFF8F8B84);
  static const darkLedOff = Color(0xFF2A2A2A);
  static const darkLcdBackground = Color(0xFF0A0A0A);
  static const darkAccent = Color(0xFFFF6A33);
  // Dokümanda koyu kenar rengi yok; açık temadaki oranla türetildi.
  static const darkAccentEdge = Color(0xFFC2410C);

  // Ortak
  static const lcdForeground = Color(0xFFFF7A3D);

  // Kanallar (açık / koyu)
  static const lightWorkout = Color(0xFFFF5B1F);
  static const lightNutrition = Color(0xFF1F9D5A);
  static const lightWater = Color(0xFF2A62F5);
  static const lightHabits = Color(0xFFE8A800);
  static const lightBody = Color(0xFF7A5AF0);
  static const darkWorkout = Color(0xFFFF6A33);
  static const darkNutrition = Color(0xFF2FBF71);
  static const darkWater = Color(0xFF4C7DFF);
  static const darkHabits = Color(0xFFF2B91C);
  static const darkBody = Color(0xFF9479FF);

  // Hata rengi dokümanda tanımlı değil; konsol paletine uyan kırmızı seçildi.
  static const lightError = Color(0xFFD92D20);
  static const darkError = Color(0xFFFF6B5E);
}

// ---------------------------------------------------------------------------
// Ölçüler (temadan bağımsız sabitler)
// ---------------------------------------------------------------------------

/// 4 px ızgara.
abstract final class KonsolSpacing {
  static const double grid = 4;
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Ekran kenar boşluğu.
  static const double screen = 16;
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(horizontal: screen);
}

abstract final class KonsolRadii {
  static const double panel = 16;
  static const double channelCard = 14;
  static const double key = 10;
  static const double pad = 10;

  static const BorderRadius panelBr = BorderRadius.all(Radius.circular(panel));
  static const BorderRadius channelCardBr = BorderRadius.all(Radius.circular(channelCard));
  static const BorderRadius keyBr = BorderRadius.all(Radius.circular(key));
  static const BorderRadius padBr = BorderRadius.all(Radius.circular(pad));
}

abstract final class KonsolSizes {
  /// Tuşun görünen en küçük yüksekliği.
  static const double keyMinHeight = 40;

  /// Dokunma alanı.
  static const double tapTarget = 44;

  /// Tuş derinliği: alttaki düz gölge; basınca tuş bu kadar iner.
  static const double keyDepth = 3;

  static const double line = 1;
}

// ---------------------------------------------------------------------------
// Hareket dili
// ---------------------------------------------------------------------------

abstract final class KonsolMotion {
  /// Yay: sürgüler, doluluk, Master ibresi — cubic(.34,1.56,.64,1)
  static const Curve spring = Cubic(0.34, 1.56, 0.64, 1);
  static const Duration springDuration = Duration(milliseconds: 700);
  static const Duration needleDuration = Duration(milliseconds: 900);

  /// Basış: tüm tuşlar ve padler.
  static const Curve press = Curves.easeOut;
  static const Duration pressDuration = Duration(milliseconds: 80);

  /// Dolum: LED merdiveni.
  static const Duration fillStagger = Duration(milliseconds: 30);
  static const Duration fillColor = Duration(milliseconds: 220);

  /// Nabız: sıradaki adım, aktif LED (repeat(reverse: true) ile yarı süre).
  static const Duration pulseCycle = Duration(milliseconds: 1600);

  /// Damla: sekansa düşen set.
  static const Curve drop = Curves.easeOutBack;
  static const Duration dropDuration = Duration(milliseconds: 420);

  /// Akış: LCD şerit hızı (px / saniye).
  static const double tickerSpeed = 40;

  /// Flaş: pad'e dokununca.
  static const Duration flashDuration = Duration(milliseconds: 420);

  /// Sistem "azaltılmış hareket" açık mı? Açıksa yay, akış ve nabız kapanır;
  /// sadece renk geçişleri kalır.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Azaltılmış harekette yay eğrisini düz eğriye çevirir.
  static Curve springOr(BuildContext context) =>
      reduced(context) ? Curves.linear : spring;

  /// Azaltılmış harekette hareket süresini sıfırlar.
  static Duration motionOr(BuildContext context, Duration d) =>
      reduced(context) ? Duration.zero : d;
}

// ---------------------------------------------------------------------------
// ThemeExtension — temaya göre değişen tokenlar
// ---------------------------------------------------------------------------

@immutable
class KonsolTokens extends ThemeExtension<KonsolTokens> {
  const KonsolTokens({
    required this.background,
    required this.panel,
    required this.keySurface,
    required this.line,
    required this.keyShadow,
    required this.ink,
    required this.inkMuted,
    required this.ledOff,
    required this.lcdBackground,
    required this.lcdForeground,
    required this.accent,
    required this.accentEdge,
    required this.workout,
    required this.nutrition,
    required this.water,
    required this.habits,
    required this.body,
  });

  final Color background;
  final Color panel;
  final Color keySurface;
  final Color line;
  final Color keyShadow;
  final Color ink;
  final Color inkMuted;
  final Color ledOff;
  final Color lcdBackground;
  final Color lcdForeground;
  final Color accent;
  final Color accentEdge;

  final Color workout;
  final Color nutrition;
  final Color water;
  final Color habits;
  final Color body;

  static const light = KonsolTokens(
    background: KonsolPalette.lightBackground,
    panel: KonsolPalette.lightPanel,
    keySurface: KonsolPalette.lightKeySurface,
    line: KonsolPalette.lightLine,
    keyShadow: KonsolPalette.lightKeyShadow,
    ink: KonsolPalette.lightInk,
    inkMuted: KonsolPalette.lightInkMuted,
    ledOff: KonsolPalette.lightLedOff,
    lcdBackground: KonsolPalette.lightLcdBackground,
    lcdForeground: KonsolPalette.lcdForeground,
    accent: KonsolPalette.lightAccent,
    accentEdge: KonsolPalette.lightAccentEdge,
    workout: KonsolPalette.lightWorkout,
    nutrition: KonsolPalette.lightNutrition,
    water: KonsolPalette.lightWater,
    habits: KonsolPalette.lightHabits,
    body: KonsolPalette.lightBody,
  );

  static const dark = KonsolTokens(
    background: KonsolPalette.darkBackground,
    panel: KonsolPalette.darkPanel,
    keySurface: KonsolPalette.darkKeySurface,
    line: KonsolPalette.darkLine,
    keyShadow: KonsolPalette.darkKeyShadow,
    ink: KonsolPalette.darkInk,
    inkMuted: KonsolPalette.darkInkMuted,
    ledOff: KonsolPalette.darkLedOff,
    lcdBackground: KonsolPalette.darkLcdBackground,
    lcdForeground: KonsolPalette.lcdForeground,
    accent: KonsolPalette.darkAccent,
    accentEdge: KonsolPalette.darkAccentEdge,
    workout: KonsolPalette.darkWorkout,
    nutrition: KonsolPalette.darkNutrition,
    water: KonsolPalette.darkWater,
    habits: KonsolPalette.darkHabits,
    body: KonsolPalette.darkBody,
  );

  /// Kanal rengi.
  Color channel(KonsolChannel c) => switch (c) {
        KonsolChannel.workout => workout,
        KonsolChannel.nutrition => nutrition,
        KonsolChannel.water => water,
        KonsolChannel.habits => habits,
        KonsolChannel.body => body,
      };

  /// Tuşun alttaki 3 px düz gölgesi (bulanıklık yok).
  List<BoxShadow> keyDepthShadow({bool pressed = false}) => pressed
      ? const []
      : [
          BoxShadow(
            color: keyShadow,
            offset: const Offset(0, KonsolSizes.keyDepth),
            blurRadius: 0,
          ),
        ];

  /// Ana (turuncu) tuşun gölgesi: kenar rengiyle.
  List<BoxShadow> accentKeyDepthShadow({bool pressed = false}) => pressed
      ? const []
      : [
          BoxShadow(
            color: accentEdge,
            offset: const Offset(0, KonsolSizes.keyDepth),
            blurRadius: 0,
          ),
        ];

  @override
  KonsolTokens copyWith({
    Color? background,
    Color? panel,
    Color? keySurface,
    Color? line,
    Color? keyShadow,
    Color? ink,
    Color? inkMuted,
    Color? ledOff,
    Color? lcdBackground,
    Color? lcdForeground,
    Color? accent,
    Color? accentEdge,
    Color? workout,
    Color? nutrition,
    Color? water,
    Color? habits,
    Color? body,
  }) {
    return KonsolTokens(
      background: background ?? this.background,
      panel: panel ?? this.panel,
      keySurface: keySurface ?? this.keySurface,
      line: line ?? this.line,
      keyShadow: keyShadow ?? this.keyShadow,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      ledOff: ledOff ?? this.ledOff,
      lcdBackground: lcdBackground ?? this.lcdBackground,
      lcdForeground: lcdForeground ?? this.lcdForeground,
      accent: accent ?? this.accent,
      accentEdge: accentEdge ?? this.accentEdge,
      workout: workout ?? this.workout,
      nutrition: nutrition ?? this.nutrition,
      water: water ?? this.water,
      habits: habits ?? this.habits,
      body: body ?? this.body,
    );
  }

  @override
  KonsolTokens lerp(ThemeExtension<KonsolTokens>? other, double t) {
    if (other is! KonsolTokens) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return KonsolTokens(
      background: l(background, other.background),
      panel: l(panel, other.panel),
      keySurface: l(keySurface, other.keySurface),
      line: l(line, other.line),
      keyShadow: l(keyShadow, other.keyShadow),
      ink: l(ink, other.ink),
      inkMuted: l(inkMuted, other.inkMuted),
      ledOff: l(ledOff, other.ledOff),
      lcdBackground: l(lcdBackground, other.lcdBackground),
      lcdForeground: l(lcdForeground, other.lcdForeground),
      accent: l(accent, other.accent),
      accentEdge: l(accentEdge, other.accentEdge),
      workout: l(workout, other.workout),
      nutrition: l(nutrition, other.nutrition),
      water: l(water, other.water),
      habits: l(habits, other.habits),
      body: l(body, other.body),
    );
  }
}

// ---------------------------------------------------------------------------
// Yazı stilleri
// ---------------------------------------------------------------------------

abstract final class KonsolFonts {
  /// pubspec.yaml'daki `family` adlarıyla aynı olmalı.
  static const sans = 'Geist';
  static const mono = 'GeistMono';
}

/// Geist Mono stilleri: sayılar, etiketler, LCD.
/// Renk verilmez; bulunduğu yerden (DefaultTextStyle / tema) gelir.
abstract final class KonsolText {
  static const _tabular = [FontFeature.tabularFigures()];

  /// Etiket: 11 px, büyük harf (metni [konsolUpper] ile ver), +1 aralık.
  static const label = TextStyle(
    fontFamily: KonsolFonts.mono,
    fontSize: 11,
    height: 16 / 11,
    letterSpacing: 1,
    fontWeight: FontWeight.w500,
  );

  /// LCD şerit yazısı.
  static const lcd = TextStyle(
    fontFamily: KonsolFonts.mono,
    fontSize: 13,
    height: 16 / 13,
    letterSpacing: 0.5,
    fontWeight: FontWeight.w500,
    fontFeatures: _tabular,
  );

  /// Büyük değer (kanal değeri, ağırlık düğmesi).
  static const valueLarge = TextStyle(
    fontFamily: KonsolFonts.mono,
    fontSize: 30,
    height: 36 / 30,
    fontWeight: FontWeight.w600,
    fontFeatures: _tabular,
  );

  static const valueMedium = TextStyle(
    fontFamily: KonsolFonts.mono,
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w600,
    fontFeatures: _tabular,
  );

  static const valueSmall = TextStyle(
    fontFamily: KonsolFonts.mono,
    fontSize: 13,
    height: 16 / 13,
    fontWeight: FontWeight.w500,
    fontFeatures: _tabular,
  );
}

// ---------------------------------------------------------------------------
// Kısa yol
// ---------------------------------------------------------------------------

/// Etiketler için büyük harf. Dart'ın `toUpperCase()`'i Türkçede
/// "i" → "I" yapar; burada "i" → "İ", "ı" → "I" düzeltilir.
/// ("Kahvaltı" → "KAHVALTI", "Bugün" → "BUGÜN", "Su içimi" → "SU İÇİMİ")
String konsolUpper(String text, Locale locale) {
  if (locale.languageCode == 'tr' || locale.languageCode == 'az') {
    return text.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();
  }
  return text.toUpperCase();
}

extension KonsolContext on BuildContext {
  /// Etkin temanın Konsol tokenları. Tema kurulmamışsa açık tema döner.
  KonsolTokens get konsol =>
      Theme.of(this).extension<KonsolTokens>() ?? KonsolTokens.light;
}
