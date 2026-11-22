import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/db/database_provider.dart';
import 'core/db/seed/exercise_seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer();

  // Hazır egzersizleri yükle (sürüm aynıysa anında geçer).
  try {
    final json = await rootBundle.loadString(ExerciseSeed.assetPath);
    await seedExercises(
      container.read(appDatabaseProvider),
      ExerciseSeed.fromJsonString(json),
    );
  } catch (e, st) {
    // Yükleme başarısız olsa da uygulama açılsın.
    debugPrint('Egzersiz seed hatası: $e\n$st');
  }

  runApp(UncontrolledProviderScope(container: container, child: const App()));
}
