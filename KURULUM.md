# Hafta 1 — Kurulum + iskelet

Tüm komutlar `C:\src\gym_app` içinde, VS Code terminalinde (PowerShell) çalıştırılır.

## 1. pubspec.yaml'ı elle düzenle
`dependencies:` altına `flutter_localizations` ekle, `flutter:` bölümüne de `generate: true` ekle:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  # (cupertino_icons vb. olduğu gibi kalsın)

flutter:
  generate: true
  uses-material-design: true
```

## 2. Paketleri ekle (en güncel uyumlu sürümleri kendisi seçer)
```powershell
flutter pub add flutter_riverpod riverpod_annotation go_router drift drift_flutter uuid intl:any
flutter pub add dev:build_runner dev:drift_dev dev:riverpod_generator
```
`intl:any` → flutter_localizations'ın istediği sürümle uyumlu olanı seçer.

## 3. Dosyaları kopyala
Zip'in içindekileri proje köküne çıkar (`lib/`, `test/`, `assets/`, `l10n.yaml`).
`lib/main.dart` üzerine yazılacak — sorun değil.
Varsayılan sayaç testini sil: `test/widget_test.dart`

## 4. Kod üret + kontrol et
```powershell
flutter gen-l10n
dart run build_runner build -d
flutter analyze
flutter test
flutter run
```
- `gen-l10n` → `lib/l10n/app_localizations*.dart`
- `build_runner` → `*.g.dart` dosyaları (Drift + Riverpod)
- Kod yazarken sürekli üretim için: `dart run build_runner watch -d`

## 5. Beklenen sonuç
- Alt menüde 5 sekme: Bugün, Antrenman, Beslenme, Vücut, Alışkanlıklar (hepsi "Yakında")
- Sağ üstteki dişli → Ayarlar: dil (Sistem / Türkçe / English) ve birim (Metrik / İngiliz)
- Dil değişince uygulama anında yeni dile geçer; uygulamayı kapatıp açınca seçim kalır (Drift'te saklanıyor)

## 6. Commit
```powershell
git add .
git commit -m "Hafta 1: Drift + Riverpod + go_router + TR/EN iskeleti"
git push
```

## Neler var
| Dosya | Ne yapar |
|---|---|
| `core/db/tables/common_tables.dart` | `user_profile`, `goals`, `easy_days` tabloları |
| `core/db/tables/common.dart` | Ortak sütunlar: UUID id, created/updated/deleted_at |
| `core/db/app_database.dart` | Veritabanı, `schemaVersion = 1`, ilk açılışta profil satırı |
| `core/db/daos/settings_dao.dart` | Profil okuma/güncelleme, güne göre geçerli hedefler |
| `core/utils/` | `dayKey` ('YYYY-MM-DD'), kg↔lb, dile göre sayı biçimi |
| `features/settings/` | Repository + provider'lar + Ayarlar ekranı |
| `app/router.dart` | go_router, `StatefulShellRoute` ile 5 sekme + /settings |
| `l10n/app_tr.arb`, `app_en.arb` | Tüm arayüz metinleri |

Yeni metin eklemek: iki ARB dosyasına aynı anahtarı ekle → `flutter gen-l10n` (veya `flutter run` kendisi üretir) → `AppLocalizations.of(context).anahtar`.
