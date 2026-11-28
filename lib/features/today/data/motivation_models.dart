import '../../../core/db/enums.dart';
import '../../../core/services/motivation_picker.dart';

/// Ekranda gösterilecek günün kartı (seçili dilde).
class MotivationCard {
  const MotivationCard({
    required this.day,
    required this.type,
    required this.contentId,
    this.quote,
    this.challenge,
    this.fact,
    this.template,
    this.params = const {},
    this.exerciseNames = const {},
    this.challengeCompletedAt,
  });

  final String day;
  final MotivationCardType type;
  final String contentId;

  final MotivationQuote? quote;
  final MotivationChallenge? challenge;
  final MotivationFact? fact;

  /// Veri / geçmişe bakış / kutlama kartlarında.
  final MotivationTemplate? template;
  final Map<String, MotivationParam> params;

  /// Şablondaki egzersiz id'si → seçili dildeki adı.
  final Map<String, String> exerciseNames;
  final DateTime? challengeCompletedAt;

  bool get challengeDone => challengeCompletedAt != null;
}
