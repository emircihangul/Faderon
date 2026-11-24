import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/db/database_provider.dart';
import '../../../core/db/enums.dart';
import 'body_models.dart';
import 'body_repository.dart';

part 'body_providers.g.dart';

@Riverpod(keepAlive: true)
BodyRepository bodyRepository(Ref ref) =>
    BodyRepository(ref.watch(appDatabaseProvider).bodyDao);

/// Her ölçü türünün son iki kaydı (ölçü seçme tuşları).
@riverpod
Stream<List<BodyMetricSummary>> bodySummaries(Ref ref) =>
    ref.watch(bodyRepositoryProvider).watchSummaries();

/// Seçili ölçünün son 10 kaydı, eskiden yeniye.
@riverpod
Stream<List<BodyEntry>> bodyHistory(Ref ref, BodyMetric metric) =>
    ref.watch(bodyRepositoryProvider).watchHistory(metric);
