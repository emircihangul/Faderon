// Profil + hedef formu: "Profil ve hedefler" ekranı ve ilk açılış ekranı
// aynı parçaları kullanır.
//
// [ProfileDraft] formdaki ham metni ve sayıları tutar; [ProfileDraft.parse]
// her şeyi doğrulayıp metrik değerlere çevirir, [ProfileDraft.save] yazar.
// Doğrulama yazmadan önce yapılır → yarım kayıt olmaz.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/enums.dart';
import '../../../core/utils/units.dart';
import '../../../core/widgets/konsol/konsol_widgets.dart';
import '../../../l10n/app_localizations.dart';
import '../../body/data/body_providers.dart';
import '../../habits/presentation/habit_format.dart';
import '../data/settings_models.dart';
import '../data/settings_providers.dart';

/// Formda hatalı olabilecek alanlar.
enum ProfileField { name, birthYear, height, currentWeight, targetWeight }

/// Hangi alanın hatalı olduğunu da taşıyan [FormatException].
class ProfileFieldError extends FormatException {
  const ProfileFieldError(this.field, String source)
      : super('invalid', source);

  final ProfileField field;
}

/// Hatalı alanın altında gösterilen geçerli aralık ("1900–2016 arası").
String profileFieldRange(AppLocalizations l10n, ProfileField field,
    UnitSystem units, String locale, {DateTime? now}) {
  switch (field) {
    case ProfileField.birthYear:
      return l10n.fieldRange('${ProfileLimits.minBirthYear}',
          '${ProfileLimits.maxBirthYear(now ?? DateTime.now())}');
    case ProfileField.height:
      final metric = units == UnitSystem.metric;
      int f(double cm) => (metric ? cm : cmToInch(cm)).round();
      return l10n.fieldRange('${f(ProfileLimits.minHeightCm)}',
          '${f(ProfileLimits.maxHeightCm)} ${metric ? 'cm' : 'in'}');
    case ProfileField.currentWeight:
    case ProfileField.targetWeight:
      final metric = units == UnitSystem.metric;
      int f(double kg) => (metric ? kg : kgToLb(kg)).round();
      return l10n.fieldRange('${f(ProfileLimits.minWeightKg)}',
          '${f(ProfileLimits.maxWeightKg)} ${metric ? 'kg' : 'lb'}');
    case ProfileField.name:
      return l10n.fieldRange('1', '${ProfileLimits.nameMaxLength}');
  }
}

/// Doğrulanmış, metrik değerler.
class ParsedProfile {
  const ParsedProfile({
    this.displayName,
    this.birthYear,
    this.heightCm,
    this.currentWeightKg,
    this.targetWeightKg,
    required this.waterMl,
    required this.sleepMinutes,
    required this.easyDayScale,
    required this.easyDaysPerMonth,
  });

  final String? displayName;
  final int? birthYear;
  final double? heightCm;
  final double? currentWeightKg;
  final double? targetWeightKg;
  final int waterMl;
  final int sleepMinutes;
  final double easyDayScale;
  final int easyDaysPerMonth;
}

class ProfileDraft {
  ProfileDraft({
    this.name = '',
    this.birthYear = '',
    this.height = '',
    this.currentWeight = '',
    this.targetWeight = '',
    this.waterMl = DailyGoals.defaultWaterMl,
    this.sleepMinutes = DailyGoals.defaultSleepMinutes,
    this.easyDayScale = 0.5,
    this.easyDaysPerMonth = 4,
  });

  /// Kayıtlı değerlerden; sayılar seçili birimde ve dilde yazılır.
  factory ProfileDraft.from(
    UserProfileRow p,
    DailyGoals g,
    UnitSystem units,
    String locale,
  ) {
    final f = NumberFormat('0.#', locale);
    final draft = ProfileDraft(
      name: p.displayName ?? '',
      birthYear: p.birthYear?.toString() ?? '',
      height: p.heightCm == null
          ? ''
          : f.format(units == UnitSystem.metric
              ? p.heightCm!
              : cmToInch(p.heightCm!)),
      targetWeight: g.targetWeightKg == null
          ? ''
          : f.format(units == UnitSystem.metric
              ? g.targetWeightKg!
              : kgToLb(g.targetWeightKg!)),
      waterMl: g.waterMl,
      sleepMinutes: g.sleepMinutes,
      easyDayScale: p.easyDayScale,
      easyDaysPerMonth: p.easyDaysPerMonth,
    );
    // Dokunulmayan alan kayıtlı metrik değeri korusun: imperial'de
    // kg → lb → kg dönüşümü yuvarlama yüzünden değeri kaydırır
    // (75 kg → "165,3 lb" → 74,98 kg).
    draft._loadedHeight = (draft.height, p.heightCm);
    draft._loadedTarget = (draft.targetWeight, g.targetWeightKg);
    return draft;
  }

  (String, double?)? _loadedHeight;
  (String, double?)? _loadedTarget;

  String name;
  String birthYear;

  /// Seçili birimde (cm / in).
  String height;

  /// Seçili birimde (kg / lb). Sadece ilk açılışta kullanılır.
  String currentWeight;

  /// Seçili birimde (kg / lb). Boş → hedef kilo yok.
  String targetWeight;
  int waterMl;
  int sleepMinutes;
  double easyDayScale;
  int easyDaysPerMonth;

  /// Son [parse]'ta hatalı bulunan alan (yoksa null). Form alanları bunu
  /// dinleyip kendini kırmızı işaretler; alan düzenlenince temizlenir.
  final invalid = ValueNotifier<ProfileField?>(null);

  /// Doğrular ve metriğe çevirir. Hatalı değerde [ProfileFieldError]
  /// (bir [FormatException]) fırlatır ve [invalid]'i ayarlar.
  ParsedProfile parse(UnitSystem units, {DateTime? now}) {
    try {
      final p = _parse(units, now ?? DateTime.now());
      invalid.value = null;
      return p;
    } on ProfileFieldError catch (e) {
      invalid.value = e.field;
      rethrow;
    }
  }

  ParsedProfile _parse(UnitSystem units, DateTime today) {
    double? number(String text, ProfileField field) {
      final t = text.trim();
      if (t.isEmpty) return null;
      final v = double.tryParse(t.replaceAll(',', '.'));
      if (v == null || !v.isFinite) throw ProfileFieldError(field, text);
      return v;
    }

    double? weightKg(String text, ProfileField field) {
      final v = number(text, field);
      if (v == null) return null;
      final kg = double.parse(weightToKg(v, units).toStringAsFixed(2));
      if (kg < ProfileLimits.minWeightKg || kg > ProfileLimits.maxWeightKg) {
        throw ProfileFieldError(field, text);
      }
      return kg;
    }

    final nameText = name.trim();
    if (nameText.length > ProfileLimits.nameMaxLength) {
      throw ProfileFieldError(ProfileField.name, name);
    }

    int? year;
    if (birthYear.trim().isNotEmpty) {
      year = int.tryParse(birthYear.trim());
      if (year == null ||
          year < ProfileLimits.minBirthYear ||
          year > ProfileLimits.maxBirthYear(today)) {
        throw ProfileFieldError(ProfileField.birthYear, birthYear);
      }
    }

    final h = number(height, ProfileField.height);
    double? heightCm;
    if (_loadedHeight != null && height.trim() == _loadedHeight!.$1) {
      heightCm = _loadedHeight!.$2;
    } else if (h != null) {
      heightCm = double.parse(lengthToCm(h, units).toStringAsFixed(1));
      if (heightCm < ProfileLimits.minHeightCm ||
          heightCm > ProfileLimits.maxHeightCm) {
        throw ProfileFieldError(ProfileField.height, height);
      }
    }

    return ParsedProfile(
      displayName: nameText.isEmpty ? null : nameText,
      birthYear: year,
      heightCm: heightCm,
      currentWeightKg: weightKg(currentWeight, ProfileField.currentWeight),
      targetWeightKg:
          _loadedTarget != null && targetWeight.trim() == _loadedTarget!.$1
              ? _loadedTarget!.$2
              : weightKg(targetWeight, ProfileField.targetWeight),
      waterMl: waterMl.clamp(ProfileLimits.minWaterMl, ProfileLimits.maxWaterMl),
      sleepMinutes: sleepMinutes.clamp(
          ProfileLimits.minSleepMinutes, ProfileLimits.maxSleepMinutes),
      easyDayScale: easyDayScale,
      easyDaysPerMonth: easyDaysPerMonth,
    );
  }

  /// Hepsini kaydeder. [withCurrentWeight] → şimdiki kilo girildiyse vücut
  /// ölçülerine ilk kilo kaydı olarak eklenir (ilk açılış).
  /// Hatalı değerde hiçbir şey yazmadan [FormatException] fırlatır.
  Future<void> save(
    WidgetRef ref,
    UnitSystem units, {
    bool withCurrentWeight = false,
  }) async {
    final p = parse(units);
    final repo = ref.read(settingsRepositoryProvider);
    await repo.saveProfile(
      displayName: p.displayName,
      birthYear: p.birthYear,
      heightCm: p.heightCm,
    );
    await repo.setDailyGoals(
      waterMl: p.waterMl,
      sleepMinutes: p.sleepMinutes,
      targetWeightKg: p.targetWeightKg,
    );
    await repo.setEasyDaySettings(
      scale: p.easyDayScale,
      perMonth: p.easyDaysPerMonth,
    );
    if (withCurrentWeight && p.currentWeightKg != null) {
      await ref
          .read(bodyRepositoryProvider)
          .addMeasurement(BodyMetric.weight, p.currentWeightKg!);
    }
  }
}

final _decimal = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];
final _digits = [FilteringTextInputFormatter.digitsOnly];
const _decimalKeyboard = TextInputType.numberWithOptions(decimal: true);

/// Ad, doğum yılı, boy (+ ilk açılışta şimdiki kilo).
class ProfileFields extends StatefulWidget {
  const ProfileFields({
    super.key,
    required this.draft,
    required this.units,
    this.showCurrentWeight = false,
  });

  final ProfileDraft draft;
  final UnitSystem units;
  final bool showCurrentWeight;

  @override
  State<ProfileFields> createState() => _ProfileFieldsState();
}

class _ProfileFieldsState extends State<ProfileFields> {
  late final _name = TextEditingController(text: widget.draft.name);
  late final _year = TextEditingController(text: widget.draft.birthYear);
  late final _height = TextEditingController(text: widget.draft.height);
  late final _weight = TextEditingController(text: widget.draft.currentWeight);

  @override
  void dispose() {
    for (final c in [_name, _year, _height, _weight]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: widget.draft.invalid,
        builder: (context, invalid, _) => _build(context, invalid),
      );

  Widget _build(BuildContext context, ProfileField? invalid) {
    final l10n = AppLocalizations.of(context);
    final code = Localizations.localeOf(context).languageCode;
    final metric = widget.units == UnitSystem.metric;
    final d = widget.draft;
    String? error(ProfileField f) => invalid == f
        ? profileFieldRange(l10n, f, widget.units, code)
        : null;
    void edited(ProfileField f) {
      if (d.invalid.value == f) d.invalid.value = null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('profile-name'),
          controller: _name,
          textCapitalization: TextCapitalization.words,
          maxLength: ProfileLimits.nameMaxLength,
          decoration: InputDecoration(
            labelText: l10n.profileName,
            helperText: l10n.profileOptional,
            errorText: error(ProfileField.name),
            counterText: '',
          ),
          onChanged: (v) {
            d.name = v;
            edited(ProfileField.name);
          },
        ),
        const SizedBox(height: KonsolSpacing.s),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: const Key('profile-birth-year'),
                controller: _year,
                keyboardType: TextInputType.number,
                inputFormatters: _digits,
                maxLength: 4,
                decoration: InputDecoration(
                  labelText: l10n.profileBirthYear,
                  errorText: error(ProfileField.birthYear),
                  errorMaxLines: 2,
                  counterText: '',
                ),
                onChanged: (v) {
                  d.birthYear = v;
                  edited(ProfileField.birthYear);
                },
              ),
            ),
            const SizedBox(width: KonsolSpacing.s),
            Expanded(
              child: TextField(
                key: const Key('profile-height'),
                controller: _height,
                keyboardType: _decimalKeyboard,
                inputFormatters: _decimal,
                decoration: InputDecoration(
                  labelText: l10n.profileHeight,
                  suffixText: metric ? 'cm' : 'in',
                  errorText: error(ProfileField.height),
                  errorMaxLines: 2,
                ),
                onChanged: (v) {
                  d.height = v;
                  edited(ProfileField.height);
                },
              ),
            ),
          ],
        ),
        if (widget.showCurrentWeight) ...[
          const SizedBox(height: KonsolSpacing.s),
          TextField(
            key: const Key('profile-current-weight'),
            controller: _weight,
            keyboardType: _decimalKeyboard,
            inputFormatters: _decimal,
            decoration: InputDecoration(
              labelText: l10n.profileCurrentWeight,
              helperText: l10n.profileCurrentWeightHint,
              suffixText: metric ? 'kg' : 'lb',
              errorText: error(ProfileField.currentWeight),
            ),
            onChanged: (v) {
              d.currentWeight = v;
              edited(ProfileField.currentWeight);
            },
          ),
        ],
      ],
    );
  }
}

/// Su, uyku, hedef kilo.
class GoalFields extends StatefulWidget {
  const GoalFields({
    super.key,
    required this.draft,
    required this.units,
    required this.onChanged,
  });

  final ProfileDraft draft;
  final UnitSystem units;
  final VoidCallback onChanged;

  @override
  State<GoalFields> createState() => _GoalFieldsState();
}

class _GoalFieldsState extends State<GoalFields> {
  late final _target = TextEditingController(text: widget.draft.targetWeight);

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  void _water(int delta) {
    final d = widget.draft;
    d.waterMl = (d.waterMl + delta)
        .clamp(ProfileLimits.minWaterMl, ProfileLimits.maxWaterMl);
    HapticFeedback.selectionClick();
    widget.onChanged();
  }

  Widget _targetField(
      AppLocalizations l10n, String code, bool metric, bool hasError) {
    final d = widget.draft;
    return TextField(
      key: const Key('goal-target-weight'),
      controller: _target,
      keyboardType: _decimalKeyboard,
      inputFormatters: _decimal,
      decoration: InputDecoration(
        labelText:
            '${KonsolChannel.body.code} · ${l10n.goalTargetWeight}',
        helperText: l10n.goalTargetWeightHint,
        suffixText: metric ? 'kg' : 'lb',
        errorText: hasError
            ? profileFieldRange(
                l10n, ProfileField.targetWeight, widget.units, code)
            : null,
        suffixIcon: _target.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                tooltip: l10n.remove,
                onPressed: () {
                  _target.clear();
                  d.targetWeight = '';
                  if (hasError) d.invalid.value = null;
                  setState(() {});
                  widget.onChanged();
                },
              ),
      ),
      onChanged: (v) {
        d.targetWeight = v;
        if (hasError) d.invalid.value = null;
        setState(() {});
      },
    );
  }

  void _sleep(int delta) {
    final d = widget.draft;
    d.sleepMinutes = (d.sleepMinutes + delta)
        .clamp(ProfileLimits.minSleepMinutes, ProfileLimits.maxSleepMinutes);
    HapticFeedback.selectionClick();
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final code = Localizations.localeOf(context).languageCode;
    final k = context.konsol;
    final d = widget.draft;
    final metric = widget.units == UnitSystem.metric;
    const ws = ProfileLimits.waterStepMl;
    const ss = ProfileLimits.sleepStepMinutes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KonsolStepper(
          key: const Key('goal-water'),
          label: '${KonsolChannel.water.code} · ${l10n.water}',
          ledColor: k.water,
          value: '${formatMl(d.waterMl, code)} ml',
          decreaseLabel: l10n.decreaseBy('$ws ml'),
          increaseLabel: l10n.increaseBy('$ws ml'),
          onDecrease: d.waterMl > ProfileLimits.minWaterMl
              ? () => _water(-ws)
              : null,
          onIncrease: d.waterMl < ProfileLimits.maxWaterMl
              ? () => _water(ws)
              : null,
        ),
        const KonsolDivider(),
        KonsolStepper(
          key: const Key('goal-sleep'),
          label: '${KonsolChannel.habits.code} · ${l10n.sleep}',
          ledColor: k.habits,
          value: formatDuration(l10n, d.sleepMinutes),
          decreaseLabel: l10n.decreaseBy(formatDuration(l10n, ss)),
          increaseLabel: l10n.increaseBy(formatDuration(l10n, ss)),
          onDecrease: d.sleepMinutes > ProfileLimits.minSleepMinutes
              ? () => _sleep(-ss)
              : null,
          onIncrease: d.sleepMinutes < ProfileLimits.maxSleepMinutes
              ? () => _sleep(ss)
              : null,
        ),
        const KonsolDivider(),
        ValueListenableBuilder(
          valueListenable: d.invalid,
          builder: (context, invalid, _) => _targetField(
              l10n, code, metric, invalid == ProfileField.targetWeight),
        ),
      ],
    );
  }
}

/// Zor gün: hedeflerin ineceği oran + aylık hak.
class EasyDayFields extends StatelessWidget {
  const EasyDayFields({
    super.key,
    required this.draft,
    required this.onChanged,
  });

  final ProfileDraft draft;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final code = Localizations.localeOf(context).languageCode;
    final k = context.konsol;
    final percent = NumberFormat.percentPattern(code);
    final scale = ProfileLimits.easyDayScales.firstWhere(
      (s) => (s - draft.easyDayScale).abs() < 1e-9,
      orElse: () => 0.5,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          konsolUpper(l10n.easyDayScaleLabel, Localizations.localeOf(context)),
          style: KonsolText.label.copyWith(color: k.inkMuted),
        ),
        const SizedBox(height: KonsolSpacing.s),
        KonsolSelectRow<double>(
          key: const Key('easy-day-scale'),
          options: [
            for (final s in ProfileLimits.easyDayScales) (s, percent.format(s)),
          ],
          selected: scale,
          ledColor: k.habits,
          onSelected: (s) {
            draft.easyDayScale = s;
            onChanged();
          },
        ),
        const KonsolDivider(),
        KonsolStepper(
          key: const Key('easy-day-per-month'),
          label: l10n.easyDayPerMonthLabel,
          value: l10n.easyDaysPerMonthValue(draft.easyDaysPerMonth),
          decreaseLabel: l10n.decreaseBy('1'),
          increaseLabel: l10n.increaseBy('1'),
          onDecrease: draft.easyDaysPerMonth > 0
              ? () {
                  draft.easyDaysPerMonth--;
                  HapticFeedback.selectionClick();
                  onChanged();
                }
              : null,
          onIncrease:
              draft.easyDaysPerMonth < ProfileLimits.maxEasyDaysPerMonth
                  ? () {
                      draft.easyDaysPerMonth++;
                      HapticFeedback.selectionClick();
                      onChanged();
                    }
                  : null,
        ),
      ],
    );
  }
}
