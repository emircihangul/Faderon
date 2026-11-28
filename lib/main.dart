import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/db/database_provider.dart';
import 'core/db/seed/exercise_seed.dart';
import 'core/db/seed/food_seed.dart';
import 'features/settings/data/settings_providers.dart';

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

  // Hazır besinleri yükle (ilk açılışta ~500 besin; sonra sürüm aynıysa geçer).
  try {
    final json = await rootBundle.loadString(FoodSeed.assetPath);
    await seedFoods(
      container.read(appDatabaseProvider),
      FoodSeed.fromJsonString(json),
    );
  } catch (e, st) {
    debugPrint('Besin seed hatası: $e\n$st');
  }

  // Profil yüklensin: router ilk açılışta karşılama ekranını göstermeli mi
  // diye buna bakar. Riverpod 3 dinleyicisi olmayan sağlayıcıyı duraklatır;
  // `read(...future)` bu yüzden hiç tamamlanmaz → önce dinleyici ekle.
  final profileSub = container.listen(profileProvider.future, (_, _) {});
  try {
    await profileSub.read().timeout(const Duration(seconds: 5));
  } catch (e, st) {
    debugPrint('Profil okunamadı: $e\n$st');
  } finally {
    profileSub.close();
  }

  // Gömülü yazı tipinin lisansı (Ayarlar → Hakkında → Lisanslar).
  LicenseRegistry.addLicense(() async* {
    final ofl = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Geist', 'Geist Mono'], ofl);
  });

  runApp(UncontrolledProviderScope(container: container, child: const App()));
}
