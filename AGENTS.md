# Dust Haven geliştirme kuralları

Dust Haven, kıyamet sonrası Anadolu'da geçen, "inşa et ve güçlen" türünde bir
mobil strateji oyunudur (Flutter/Dart). Geliştirme iletişimini Türkçe sürdür.
Tasarım kararlarında kullanıcıya sor. Bir sonraki faza kullanıcının açık
onayıyla geç. Tasarımın kaynağı `docs/GDD.md`'dir.

- Tür ortak mekaniklerini kullanır (bina, istasyon, kahraman, devriye). Bilinen
  oyunların adını, karakterlerini, temasını ve arayüz görünümünü kopyalama.
  Karakterler ve bölgeler özgündür.
- Kurallar `packages/rules` içindedir: saf Dart, Flutter'a bağımlılık yoktur.
  İleride sunucu da aynı paketi kullanacak. Bütün değişiklikler `Game`
  üzerinden geçer. Zaman (`now`, ms) her komuta dışarıdan verilir.
- Savaş ve çağrı deterministiktir (`Rng`, 32 bit xorshift). Savaşta tam sayı
  aritmetiği kullan; kayan nokta kullanma.
- Denge değişikliğinden sonra `dart run bin/simulate.dart 90 6` ile ilerleme
  hızını ölç ve GDD §5.3 / §6.4.1'i güncelle. Tablolar `bin/tables.dart` ile
  üretilir.
- Faz 1 tek oyunculu ve çevrimdışıdır. Durum Shared Preferences'ta JSON olarak
  tutulur (`GameController.storageKey`). Hesap, sunucu ve reklam yoktur.
- Test menüsü: üst şeritteki Akik simgesine uzun bas (kaynak ekle, sıfırla).
- Görünüm "Pas ve Çini" paletidir (`app/lib/ui/theme.dart`). Dokunulabilir
  yüzeyler `Chunky` / `ChunkyButton` kullanır.
- Değişiklikleri `dart test` (packages/rules), `flutter test` ve
  `flutter analyze` (app) ile doğrula.
- Commit'lere Co-Authored-By satırı ekleme.
