# Dust Haven

Kıyamet sonrası Anadolu'da, yıkık bir kervansarayı yeniden ayağa kaldırdığın
mobil strateji oyunu. Çalışma adı: hayatta-kalma.

- Tasarım: [docs/GDD.md](docs/GDD.md)
- Durum: Faz 1, tek oyunculu prototip (çevrimdışı, yalnızca test için).

## Yapı

- `packages/rules`: saf Dart oyun kuralları (ekonomi, istasyonlar, kuyruklar,
  kahramanlar, çağrı, savaş, 300 bölümlük Devriye) ve denge simülatörü.
- `app`: Flutter istemcisi (Android, web).

## Komutlar

```
dart pub get
cd packages/rules && dart test && dart run bin/simulate.dart 90 6
cd app && flutter test && flutter build apk --release
```
