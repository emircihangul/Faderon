import '../../../core/db/enums.dart';
import '../../../core/utils/search.dart';

/// Arayüzde kullanılan egzersiz: adı seçili dile göre çözülmüş.
/// (Drift'in ürettiği tip yerine elle yazılmış sınıf — Riverpod üreticisi
/// için, bkz. UserProfileRow notu.)
class ExerciseItem {
  ExerciseItem({
    required this.id,
    required this.name,
    this.searchAliases,
    required this.muscle,
    required this.equipment,
    required this.tracking,
    required this.isCustom,
  }) : searchText = foldForSearch('$name ${searchAliases ?? ''}');

  final String id;
  final String name;
  final String? searchAliases;
  final MuscleGroup muscle;
  final Equipment equipment;
  final ExerciseTracking tracking;
  final bool isCustom;

  /// Ad + takma adlar, aramaya hazır.
  final String searchText;
}

/// Kütüphane ekranındaki arama + kas grubu filtresi.
List<ExerciseItem> filterExercises(
  List<ExerciseItem> all, {
  String query = '',
  MuscleGroup? muscle,
}) {
  final q = foldForSearch(query.trim());
  return [
    for (final e in all)
      if ((muscle == null || e.muscle == muscle) &&
          matchesAllWords(e.searchText, q))
        e,
  ];
}
