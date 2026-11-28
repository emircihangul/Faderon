import 'package:flutter/services.dart' show rootBundle;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/db/database_provider.dart';
import 'motivation_models.dart';
import 'motivation_repository.dart';

part 'today_providers.g.dart';

@Riverpod(keepAlive: true)
MotivationRepository motivationRepository(Ref ref) => MotivationRepository(
      ref.watch(appDatabaseProvider),
      loadContent: assetMotivationLoader(rootBundle),
    );

/// Günün kartı. [day]: 'YYYY-MM-DD'; [locale]: 'tr' / 'en'.
@riverpod
Stream<MotivationCard?> todayMotivation(Ref ref, String day, String locale) =>
    ref.watch(motivationRepositoryProvider).watchCard(day, locale);
