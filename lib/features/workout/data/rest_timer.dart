import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'rest_timer.g.dart';

/// Setler arası dinlenme sayacının durumu.
@immutable
class RestState {
  const RestState({this.endsAt, this.total = Duration.zero});

  /// null → sayaç çalışmıyor.
  final DateTime? endsAt;
  final Duration total;

  bool get isActive => endsAt != null;

  Duration remaining([DateTime? now]) {
    if (endsAt == null) return Duration.zero;
    final r = endsAt!.difference(now ?? DateTime.now());
    return r.isNegative ? Duration.zero : r;
  }
}

/// Dinlenme sayacı. Uygulama içinde ekrandan çıkılsa da çalışmaya devam eder
/// (bitiş anını tutar, saymaz). Son ayarlanan süre bir sonraki sete taşınır.
@Riverpod(keepAlive: true)
class RestTimer extends _$RestTimer {
  static const defaultDuration = Duration(seconds: 90);
  static const minDuration = Duration(seconds: 15);
  static const maxDuration = Duration(minutes: 10);

  Duration _preferred = defaultDuration;

  /// Bir sonraki dinlenmenin süresi.
  Duration get preferred => _preferred;

  @override
  RestState build() => const RestState();

  void start([Duration? duration]) {
    final d = duration ?? _preferred;
    state = RestState(endsAt: DateTime.now().add(d), total: d);
  }

  /// Çalışan sayaca süre ekler/çıkarır; yeni süre sonraki setlere de geçer.
  void adjust(Duration delta) {
    final end = state.endsAt;
    if (end == null) return;
    final total = _clamp(state.total + delta);
    _preferred = total;
    final newEnd = end.add(total - state.total);
    if (!newEnd.isAfter(DateTime.now())) {
      stop();
      return;
    }
    state = RestState(endsAt: newEnd, total: total);
  }

  void stop() => state = const RestState();

  static Duration _clamp(Duration d) => d < minDuration
      ? minDuration
      : (d > maxDuration ? maxDuration : d);
}
