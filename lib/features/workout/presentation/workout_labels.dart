import '../../../core/db/enums.dart';
import '../../../l10n/app_localizations.dart';

String muscleLabel(AppLocalizations l10n, MuscleGroup m) => switch (m) {
      MuscleGroup.chest => l10n.muscleChest,
      MuscleGroup.back => l10n.muscleBack,
      MuscleGroup.shoulders => l10n.muscleShoulders,
      MuscleGroup.biceps => l10n.muscleBiceps,
      MuscleGroup.triceps => l10n.muscleTriceps,
      MuscleGroup.forearms => l10n.muscleForearms,
      MuscleGroup.abs => l10n.muscleAbs,
      MuscleGroup.quads => l10n.muscleQuads,
      MuscleGroup.hamstrings => l10n.muscleHamstrings,
      MuscleGroup.glutes => l10n.muscleGlutes,
      MuscleGroup.adductors => l10n.muscleAdductors,
      MuscleGroup.calves => l10n.muscleCalves,
      MuscleGroup.fullBody => l10n.muscleFullBody,
      MuscleGroup.cardio => l10n.muscleCardio,
    };

String equipmentLabel(AppLocalizations l10n, Equipment e) => switch (e) {
      Equipment.barbell => l10n.equipmentBarbell,
      Equipment.dumbbell => l10n.equipmentDumbbell,
      Equipment.machine => l10n.equipmentMachine,
      Equipment.cable => l10n.equipmentCable,
      Equipment.kettlebell => l10n.equipmentKettlebell,
      Equipment.ezBar => l10n.equipmentEzBar,
      Equipment.smithMachine => l10n.equipmentSmithMachine,
      Equipment.band => l10n.equipmentBand,
      Equipment.none => l10n.equipmentNone,
      Equipment.other => l10n.equipmentOther,
    };

String trackingLabel(AppLocalizations l10n, ExerciseTracking t) => switch (t) {
      ExerciseTracking.weightReps => l10n.trackingWeightReps,
      ExerciseTracking.reps => l10n.trackingReps,
      ExerciseTracking.duration => l10n.trackingDuration,
      ExerciseTracking.distanceDuration => l10n.trackingDistanceDuration,
    };
