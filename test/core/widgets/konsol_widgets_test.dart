import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/app/theme.dart';
import 'package:gym_app/core/widgets/konsol/konsol_gallery_screen.dart';
import 'package:gym_app/core/widgets/konsol/konsol_widgets.dart';

Widget _wrap(Widget child, {ThemeData? theme, bool reduced = false}) =>
    MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
          child: Scaffold(body: Center(child: child)),
        ),
      ),
    );

void main() {
  group('saf hesaplar', () {
    test('LedLadder.litCount', () {
      expect(LedLadder.litCount(0, 10), 0);
      expect(LedLadder.litCount(0.01, 10), 1); // değer varsa en az 1
      expect(LedLadder.litCount(0.5, 10), 5);
      expect(LedLadder.litCount(1, 10), 10);
      expect(LedLadder.litCount(1.7, 10), 10);
      expect(LedLadder.litCount(double.nan, 10), 0);
      expect(LedLadder.litCount(0.45, 24), 11);
    });

    test('Fader.valueFromDy', () {
      const h = 160.0;
      const pad = Fader.thumbHeight / 2;
      expect(Fader.valueFromDy(pad, h), 1);
      expect(Fader.valueFromDy(h - pad, h), 0);
      expect(Fader.valueFromDy(-50, h), 1);
      expect(Fader.valueFromDy(h / 2, h), closeTo(0.5, 1e-9));
      expect(Fader.valueFromDy(h / 2 + 3, h, divisions: 10), 0.5);
    });

    test('Knob.snap', () {
      expect(Knob.snap(81.2, step: 2.5, min: 0, max: 400), 80);
      expect(Knob.snap(81.3, step: 2.5, min: 0, max: 400), 82.5);
      expect(Knob.snap(-4, step: 2.5, min: 0, max: 400), 0);
      expect(Knob.snap(999, step: 2.5, min: 0, max: 400), 400);
      // 0.1 + 0.2 türü artıklar temizlenir.
      expect(Knob.snap(2.5 * 33 + 1e-9, step: 2.5, min: 0, max: 400), 82.5);
    });

    test('Knob.defaultFormat', () {
      expect(Knob.defaultFormat(80, const Locale('tr')), '80');
      expect(Knob.defaultFormat(82.5, const Locale('tr')), '82,5');
      expect(Knob.defaultFormat(82.5, const Locale('en')), '82.5');
    });
  });

  group('KonsolKey', () {
    testWidgets('dokununca çalışır, pasifken çalışmaz', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_wrap(Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          KonsolKey(label: 'Kaydet', onPressed: () => taps++),
          const KonsolKey(label: 'Kapalı'),
        ],
      )));
      await tester.tap(find.text('KAYDET'));
      await tester.tap(find.text('KAPALI'), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 100));
      expect(taps, 1);
    });

    testWidgets('dokunma alanı en az 44 px', (tester) async {
      await tester.pumpWidget(_wrap(KonsolKey(label: 'A', onPressed: () {})));
      final size = tester.getSize(find.byType(KonsolKey));
      expect(size.height, greaterThanOrEqualTo(KonsolSizes.tapTarget));
      expect(size.width, greaterThanOrEqualTo(KonsolSizes.tapTarget));
    });
  });

  group('Fader', () {
    testWidgets('yukarı sürükleyince değer artar', (tester) async {
      double? last;
      await tester.pumpWidget(_wrap(Fader(
        value: 0,
        onChanged: (v) => last = v,
      )));
      await tester.drag(find.byType(Fader), const Offset(0, -200));
      await tester.pump();
      expect(last, 1);
    });

    testWidgets('dışarıdan değer değişince yaylanır ve yerine oturur',
        (tester) async {
      Widget build(double v) => _wrap(Fader(value: v));
      await tester.pumpWidget(build(0.2));
      await tester.pumpWidget(build(0.9));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('Knob', () {
    testWidgets('düğme çevrilince çentik çentik değişir', (tester) async {
      final values = <double>[];
      await tester.pumpWidget(_wrap(Knob(
        value: 80,
        step: 2.5,
        degreesPerStep: 15,
        onChanged: values.add,
      )));
      final center = tester.getCenter(find
          .descendant(of: find.byType(Knob), matching: find.byType(CustomPaint))
          .first);
      // Saat yönünde çeyrek tur (90°) → 6 çentik.
      final g = await tester.startGesture(center + const Offset(0, -60));
      for (var deg = 10; deg <= 90; deg += 10) {
        final rad = (deg - 90) * math.pi / 180;
        await g.moveTo(center + Offset(60 * math.cos(rad), 60 * math.sin(rad)));
      }
      await g.up();
      await tester.pump();
      expect(values, isNotEmpty);
      expect(values.last, greaterThan(80));
      expect(values.every((v) => v % 2.5 == 0), isTrue);
    });

    testWidgets('rekor bölgesinde LED yanar', (tester) async {
      await tester.pumpWidget(_wrap(Knob(
        value: 90,
        recordFrom: 85,
        onChanged: (_) {},
      )));
      final led = tester.widget<KonsolLed>(find.byType(KonsolLed));
      expect(led.on, isTrue);
    });
  });

  group('LedLadder', () {
    testWidgets('değer değişince kademeli dolar, hata yok', (tester) async {
      Widget build(double v) => _wrap(LedLadder(value: v, length: 120));
      await tester.pumpWidget(build(0.1));
      await tester.pumpWidget(build(0.9));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(build(0.3)); // yarıda yön değiştir
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('LcdTicker', () {
    testWidgets('kısa metin sabit, uzun metin akar', (tester) async {
      await tester.pumpWidget(_wrap(const SizedBox(
        width: 300,
        child: LcdTicker(text: 'KISA'),
      )));
      expect(find.text('KISA'), findsOneWidget);

      await tester.pumpWidget(_wrap(SizedBox(
        width: 300,
        child: LcdTicker(text: List.filled(20, 'UZUN METİN').join(' · ')),
      )));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      // Uzun metin Text değil, çizimle akar.
      expect(find.textContaining('UZUN'), findsNothing);
    });

    testWidgets('azaltılmış harekette akmaz', (tester) async {
      await tester.pumpWidget(_wrap(
        SizedBox(
          width: 200,
          child: LcdTicker(text: List.filled(20, 'UZUN').join(' ')),
        ),
        reduced: true,
      ));
      await tester.pump();
      expect(find.textContaining('UZUN'), findsOneWidget);
      await tester.pumpAndSettle(); // ticker çalışsaydı burada takılırdı
    });
  });

  group('Pad', () {
    testWidgets('dokununca çağırır ve parlar', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_wrap(SizedBox(
        width: 120,
        child: Pad(label: 'Simit', detail: '1 ADET', onPressed: () => taps++),
      )));
      await tester.tap(find.text('Simit'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });
  });

  group('SequencerGrid', () {
    testWidgets('hücreye dokununca satır/sütun döner, damla animasyonu çalışır',
        (tester) async {
      (int, int)? tapped;
      List<SequencerRow> rows(SeqCell second) => [
            SequencerRow(
                label: 'Bench', cells: [const SeqCell.done('80×8'), second]),
          ];
      Widget build(SeqCell second) => _wrap(SequencerGrid(
            rows: rows(second),
            onCellTap: (r, c) => tapped = (r, c),
          ));

      await tester.pumpWidget(build(const SeqCell.next()));
      await tester.pump(const Duration(milliseconds: 500)); // nabız
      await tester.pumpWidget(build(const SeqCell.done('80×8')));
      await tester.pumpAndSettle(); // nabız durdu, damla bitti
      expect(find.text('80×8'), findsNWidgets(2));

      await tester.tap(find.text('80×8').last);
      expect(tapped, (0, 1));
    });
  });

  testWidgets('galeri ekranı açık ve koyu temada hatasız çizilir',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      await tester.pumpWidget(MaterialApp(
        theme: theme,
        home: const KonsolGalleryScreen(),
      ));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
    }
  });
}
