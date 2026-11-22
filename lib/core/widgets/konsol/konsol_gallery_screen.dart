// Geliştirici ekranı: tüm Konsol bileşenlerini canlı dener.
// Sadece debug modda Ayarlar'ın altından açılır (/dev/konsol).
// Metinler bilerek çevrilmedi — kullanıcı bu ekranı görmez.

import 'package:flutter/material.dart';

import 'konsol_widgets.dart';

class KonsolGalleryScreen extends StatefulWidget {
  const KonsolGalleryScreen({super.key});

  @override
  State<KonsolGalleryScreen> createState() => _KonsolGalleryScreenState();
}

class _KonsolGalleryScreenState extends State<KonsolGalleryScreen> {
  final _faders = <KonsolChannel, double>{
    KonsolChannel.workout: 0.4,
    KonsolChannel.nutrition: 0.65,
    KonsolChannel.water: 0.3,
    KonsolChannel.habits: 0.8,
  };
  double _weight = 80;
  static const _pr = 85.0;
  int _reps = 8;
  int _meal = 1;
  bool _hardDay = false;
  double _kcal = 0.45;
  String _lcd = 'SERİ 12 GÜN · GÜNÜN SÖZÜ: KÜÇÜK ADIMLAR, BÜYÜK DENGE · '
      'BUGÜN 2 ANTRENMAN KALDI';

  late List<SequencerRow> _seq = _initialSeq();

  List<SequencerRow> _initialSeq() => const [
        SequencerRow(id: 'bench', label: 'Bench press', cells: [
          SeqCell.done('80×8'),
          SeqCell.done('80×8'),
          SeqCell.next(),
          SeqCell.planned(),
        ]),
        SequencerRow(id: 'row', label: 'Barbell row', cells: [
          SeqCell.planned(),
          SeqCell.planned(),
          SeqCell.planned(),
        ]),
        SequencerRow(id: 'plank', label: 'Plank', cells: [
          SeqCell.planned(),
          SeqCell.planned(),
        ]),
      ];

  void _logSet() {
    final text = '${Knob.defaultFormat(_weight, const Locale('tr'))}×$_reps';
    final rows = [for (final r in _seq) [...r.cells]];
    // "next" hücreyi tamamla, ardından ilk planlı hücreyi "next" yap.
    outer:
    for (final cells in rows) {
      for (var i = 0; i < cells.length; i++) {
        if (cells[i].state == SeqCellState.next) {
          cells[i] = SeqCell.done(text);
          break outer;
        }
      }
    }
    outer2:
    for (final cells in rows) {
      for (var i = 0; i < cells.length; i++) {
        if (cells[i].state == SeqCellState.planned) {
          cells[i] = const SeqCell.next();
          break outer2;
        }
      }
    }
    setState(() {
      _seq = [
        for (var r = 0; r < _seq.length; r++)
          SequencerRow(id: _seq[r].id, label: _seq[r].label, cells: rows[r]),
      ];
      _lcd = 'SET KAYDEDİLDİ · $text KG · DİNLENME 01:30';
    });
  }

  void _toggleHardDay() {
    setState(() {
      _hardDay = !_hardDay;
      for (final ch in [KonsolChannel.workout, KonsolChannel.habits]) {
        // Zor gün: hedef yarıya iner → doluluk oranı iki katına çıkar.
        final v = _faders[ch]!;
        _faders[ch] = (_hardDay ? v * 2 : v / 2).clamp(0.0, 1.0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final k = context.konsol;
    Widget section(String title, Widget child) => Padding(
          padding: const EdgeInsets.only(bottom: KonsolSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: KonsolText.label.copyWith(color: k.inkMuted)),
              const SizedBox(height: KonsolSpacing.s),
              child,
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Konsol bileşenleri')),
      body: ListView(
        padding: const EdgeInsets.all(KonsolSpacing.screen),
        children: [
          section('LCD ŞERİT', Column(children: [
            LcdTicker(text: _lcd, leading: 'LCD'),
            const SizedBox(height: KonsolSpacing.s),
            const LcdTicker(text: 'DİNLENME', leading: 'CH1', trailing: '01:30'),
          ])),
          section(
            'KANALLAR · FADER + LED',
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final e in _faders.entries)
                  Column(
                    children: [
                      Text(e.key.code,
                          style: KonsolText.label.copyWith(color: k.inkMuted)),
                      const SizedBox(height: KonsolSpacing.s),
                      Row(
                        children: [
                          LedLadder(
                            value: e.value,
                            color: k.channel(e.key),
                            length: 160,
                            pulseLast: true,
                          ),
                          Fader(
                            value: e.value,
                            target: 1,
                            divisions: e.key == KonsolChannel.water ? 10 : null,
                            color: k.channel(e.key),
                            onChanged: (v) => setState(() => _faders[e.key] = v),
                          ),
                        ],
                      ),
                      const SizedBox(height: KonsolSpacing.s),
                      Text('${(e.value * 100).round()}',
                          style: KonsolText.valueSmall.copyWith(color: k.ink)),
                    ],
                  ),
              ],
            ),
          ),
          section('TUŞLAR', Wrap(
            spacing: KonsolSpacing.s,
            runSpacing: KonsolSpacing.s,
            children: [
              KonsolKey(
                label: 'Zor gün',
                selected: _hardDay,
                showLed: true,
                onPressed: _toggleHardDay,
              ),
              const KonsolKey(label: 'Pasif', onPressed: null),
              KonsolKey(icon: Icons.undo, label: 'Geri al', onPressed: () {}),
              KonsolKey(
                label: 'Günü kapat',
                style: KonsolKeyStyle.accent,
                onPressed: () => setState(() => _lcd = 'GÜN KAPANDI · DENGE 82'),
              ),
            ],
          )),
          section('ÖĞÜN SEÇİCİ', Row(children: [
            for (final (i, m) in const ['Kahv', 'Öğle', 'Ara', 'Akşam'].indexed) ...[
              if (i > 0) const SizedBox(width: KonsolSpacing.s),
              Expanded(
                child: KonsolKey(
                  label: m,
                  expand: true,
                  selected: _meal == i,
                  showLed: true,
                  ledColor: k.nutrition,
                  onPressed: () => setState(() => _meal = i),
                ),
              ),
            ],
          ])),
          section('KALORİ ÇUBUĞU · 24 SEGMENT', Column(children: [
            LedLadder(
              value: _kcal,
              count: 24,
              axis: Axis.horizontal,
              thickness: 14,
              color: k.nutrition,
              hotFrom: 1,
            ),
            Slider(value: _kcal, onChanged: (v) => setState(() => _kcal = v)),
          ])),
          section('PADLER', GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: KonsolSpacing.s,
            crossAxisSpacing: KonsolSpacing.s,
            childAspectRatio: 1.35,
            children: [
              for (final (name, d, kcal) in const [
                ('Mercimek çorbası', '1 KEPÇE', 90),
                ('Simit', '1 ADET', 280),
                ('Yumurta', '1 ADET', 75),
                ('Yoğurt', '1 KASE', 120),
                ('Muz', '1 ADET', 105),
                ('Tavuk göğsü', '100 G', 165),
              ])
                Pad(
                  label: name,
                  detail: '$d · $kcal KCAL',
                  color: k.nutrition,
                  onPressed: () => setState(() {
                    _kcal = (_kcal + kcal / 2200).clamp(0.0, 1.2);
                    _lcd = '+ ${konsolUpper(name, const Locale('tr'))} · $d · $kcal KCAL';
                  }),
                ),
            ],
          )),
          section('AĞIRLIK DÜĞMESİ · REKOR 85 KG', Center(
            child: Column(children: [
              Knob(
                value: _weight,
                step: 2.5,
                max: 400,
                unit: 'kg',
                recordFrom: _pr,
                color: k.workout,
                onChanged: (v) => setState(() => _weight = v),
              ),
              const SizedBox(height: KonsolSpacing.m),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final r in const [5, 6, 8, 10, 12]) ...[
                    KonsolKey(
                      label: '$r',
                      selected: _reps == r,
                      onPressed: () => setState(() => _reps = r),
                    ),
                    const SizedBox(width: KonsolSpacing.xs),
                  ],
                ],
              ),
              const SizedBox(height: KonsolSpacing.m),
              KonsolKey(
                label: 'Seti kaydet',
                style: KonsolKeyStyle.accent,
                onPressed: _logSet,
              ),
            ]),
          )),
          section('SEKANS', Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SequencerGrid(rows: _seq, color: k.workout),
              const SizedBox(height: KonsolSpacing.s),
              KonsolKey(
                label: 'Sıfırla',
                onPressed: () => setState(() => _seq = _initialSeq()),
              ),
            ],
          )),
        ],
      ),
    );
  }
}
