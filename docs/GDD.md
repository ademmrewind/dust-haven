# Oyun Tasarım Dokümanı (GDD) — Faz 0 Taslağı

> Çalışma adı: **hayatta-kalma**. Ad kesinleşince klasör ve doküman güncellenecek.
> Durum: **taslak, onay bekliyor.** "Karar bekliyor" diye işaretli maddeler kullanıcının seçimine bağlı.
> Tür: inşa et-güçlen (4X-lite) mobil strateji, kıyamet sonrası hayatta kalma, asenkron PvP.

---

## 1. Özet (tek paragraf)

Felaketten yıllar sonra Anadolu'da hayatta kalanlar, yıkılmış şehirlerin arasında hâlâ ayakta duran eski taş yapılara sığınmıştır. Oyuncu bir **sığınağı** (önerilen ana tema A'da: yıkık bir **kervansaray**) yeniden ayağa kaldırır. Kaynak üretir, binaları yükseltir, hayatta kalanlardan oluşan bir ekip toplar, ekibini keşiflere ve PvE görevlerine gönderir. Diğer oyuncuların sığınaklarına onlar çevrimdışıyken baskın yapar ve kendi sığınağını korur. İttifaklarla birlikte ortak hedeflere çalışır. Oyunda gerçek zamanlı ortak bir dünya haritası yoktur. Bütün etkileşim asenkron olur, sunucu da her şeyi doğrular.

**Ayrışma noktaları:**
- Donmuş kıyamet yok, zombi istilası yok. Bunların yerine Anadolu coğrafyası ve kültürüne dayanan bir felaket ve estetik var.
- Kısa ve anlamlı oturumlar hedefleniyor: 3–5 dakikalık bir oturum tam bir döngü verebilmeli.
- Etik gelir modeli: oranlar şeffaf, merhamet sayacı (pity) var, harcama sınırı hatırlatıcısı var, ödeme yapmayan oyuncu oyunun her içeriğine erişebilir.

---

## 2. Dünya ve tema

### 2.1 Tema seçenekleri (karar bekliyor)

| | **A. Kızıl Toz — Kervan Yolu** (önerilen) | **B. Batık İstanbul** | **C. Yeraltı Şehirleri** |
|---|---|---|---|
| Felaket | Güneş fırtınası elektrik şebekesini çökertir, ardından gelen kuraklık ve **zehirli kızıl toz fırtınaları** bozkırı kaplar | Deniz seviyesi hızla yükselir, İstanbul'un alçak semtleri sular altında kalır | Bir güneş fırtınası ve radyasyon dalgası insanları yeraltına iter |
| Sığınak | Eski İpek Yolu üzerindeki **kervansaray (han)** | Yedi tepenin üstünde ayakta kalan bir külliye ya da yalı | Kapadokya'da bir yeraltı şehri |
| Hareket | Kervanlar, toz fırtınaları arasında sefer | Sandal ve salla mahalleler arası sefer | Tüneller ve yüzeye kısa çıkışlar |
| Kıt kaynak | Su, temiz hava (maske filtresi) | Tatlı su, kuru toprak | Işık, gıda |
| Görsel kimlik | Pas, okra, kızıl gökyüzü, turkuaz çini vurguları | Mavi-yeşil sular, ahşap, çatı bahçeleri | Tüf kayası, fener ışığı, sıcak turuncu |
| Artı | Haritası geniş, sezonlar (fırtına mevsimi) temaya doğal oturur, "kervan = keşif" metaforu döngüyle birebir örtüşür | İstanbul tanınır, pazarlaması güçlü | Çok özgün, sıcak ve kapalı bir atmosfer |
| Eksi | — | Gerçek kentsel risklere (deprem, sel) fazla yakın duruyor, hassas | Yeraltı, "üs görünümünü" yan kesit yapmaya zorluyor, daha zor bir sanat işi |

**Hassasiyet kuralı:** Deprem gerçek ve taze bir travma olduğu için felaket olarak kullanılmaz. Gerçek siyasi figür, parti ya da etnik grup çatışması da oyuna girmez. Düşman fraksiyonlar kurgusaldır.

### 2.2 Tema A ayrıntısı (önerilen)

- **Zaman:** "Kızıl Gün"den 23 yıl sonra.
- **Mekân:** Orta Anadolu bozkırı. Kervan yolu üzerinde birbirine birkaç günlük mesafede duran yıkık hanlar, kurumuş Tuz Gölü, terk edilmiş otoyollar, rüzgâr türbini mezarlıkları, yarı gömülü şehirler.
- **Fraksiyonlar (kurgusal):**
  - **Hancılar:** Oyuncunun tarafı. Hanları yeniden açıp yolları güvenli kılmaya çalışan topluluklar.
  - **Toz Akıncıları:** Göçebe yağmacılar. PvE düşmanı.
  - **Kule:** Eski bir enerji tesisini ele geçirmiş, teknolojiyi tekelinde tutan kapalı bir grup. Hikâyenin ilerleyen bölümlerinin düşmanı.
  - **Sessizler:** Tozun derinlerinde yaşayan, maskesiz hayatta kalabilen gizemli insanlar. Sezon hikâyelerinde gizem unsuru olarak kullanılır.
- **Mevsim döngüsü:** Her sezonun (6 hafta) son haftası "Büyük Fırtına" olur. Bu hafta keşif riskli ama ödülü yüksektir, toplu ittifak etkinliği de bu haftaya bağlanır.
- **Ton:** Umutlu hayatta kalma, yani "yeniden kurmak". Kan ve vahşet düşük tutulur, PEGI 12 hedeflenir.

---

## 3. Oyun adı önerileri (karar bekliyor)

**Karar (15.12.2026):** Oyun yalnızca Türkiye'de oynanmayacak, bu yüzden adın **uluslararası** olması gerekiyor. Türkçe adlar ileride TR mağaza alt başlığı olarak kullanılabilir.

### 3.1 Uluslararası adaylar

Çakışma kontrolü web aramasıyla yapıldı (15.12.2026). Yayından önce Play Console, App Store ve EUIPO/USPTO'da tekrar kontrol edilmeli.

| Ad | Neden | Çakışma kontrolü |
|---|---|---|
| **Dust Haven** | "Tozun içindeki sığınak". Kısa, anlamı açık, telaffuzu kolay | Tam eşleşme bulunmadı. Risk düşük. |
| **Rustwind** | "Pas rüzgârı". Tek kelime, marka olarak güçlü | Tam eşleşme yok. Yalnızca itch.io'da "Rustwing" adlı bir demo var. Risk düşük. |
| **Caravanserai** | Temanın özü, kültürel imza | Eşleşme yok. Yabancı oyuncu için yazımı zor. |
| **Ashen Road** | "Kül yolu" | Eşleşme yok. "Ashen Dungeon" adlı bir oyun var, ama uzak. |
| ~~Last Caravan~~ | — | Tam eşleşme yok, ama "Last ..." ile başlayan çok oyun var (Last War, Last Shelter, Last Fortress). Ayırt edici değil. |
| ~~Dustborne~~ | — | Quantic Dream'in "Dustborn" oyununa çok yakın. **Kullanılmaz.** |

**Öneri:** **Dust Haven**. Gerekirse alt başlık eklenebilir: "Dust Haven: Caravan Survival".

### 3.2 İlk Türkçe adaylar (yalnızca TR alt başlığı için)

Google Play'de 15.12.2026 tarihinde web aramasıyla çakışma kontrolü yapıldı.

| Ad | Anlam / alt başlık önerisi | Çakışma kontrolü |
|---|---|---|
| **Son Kervan** | "Son Kervan: Kızıl Toz" | Tam eşleşme bulunmadı. Benzer adlı "Caravan War" (İngilizce, ticaret ve yağma) ve "Son Osmanlı" mevcut. Risk düşük. |
| **Kızıl Bozkır** | Tema A'ya birebir oturuyor | Bulunmadı. "Şehir Kuşatması: Kızıl Akın" yalnızca "Kızıl" kelimesini paylaşıyor. Risk düşük. |
| **Kervansaray: Son Sığınak** | Sığınağın adı oyunun adı oluyor | Play'de tam eşleşme yok. "Kervansaray" genel bir kelime olduğu için marka tescili zor olabilir. |
| **Kül Yolu** | Kısa, akılda kalıcı | Mağazada eşleşme bulunmadı. |
| **Tuz ve Kül** | Tuz Gölü göndermesi | Tam eşleşme yok, ama "Dust & Salt" (Toz ve Tuz) adlı bir oyun var. İsim çok yakın, **önerilmez**. |


---

## 4. Çekirdek oynanış döngüsü

```
   ┌──────────────► Kaynak üret (Kuyu, Bostan, Hurdalık, Rafineri)
   │                        │
   │                        ▼
   │              Bina kur / yükselt  ◄── Ana Avlu seviyesi kilidi
   │                        │
   │                        ▼
   │         Hayatta kalan / kahraman topla, güçlendir
   │                        │
   │                        ▼
   │        Keşif seferleri + PvE görev haritası (bölümler)
   │                        │
   │                        ▼
   └──── Ganimet ◄── Asenkron PvP baskın / savunma  ──► Sıralama, ittifak
```

**Oturum katmanları:**
- **Mikro (30 sn – 2 dk):** Üretimi topla, biten inşaatı başlat, ittifaka yardım et.
- **Oturum (3–10 dk):** 1–3 PvE bölümü oyna, 1–2 baskın yap, kahraman yükselt, sefer gönder.
- **Gün:** Günlük görevler, sefer dönüşleri, savunma kayıtlarını izle, intikam al.
- **Hafta / sezon:** İttifak Fırtına Etkinliği, sezon kartı, sıralama ödülleri.

---

## 5. Kaynaklar ve ekonomi

### 5.1 Kaynaklar

| Kaynak | Simge fikri | Kaynağı | Kullanım alanı | Yağmalanır mı? |
|---|---|---|---|---|
| **Su** | Bakır güğüm | Kuyu | Asker eğitimi, iyileştirme, bina | Evet |
| **Erzak** | Konserve ve kuru meyve | Bostan | Kahraman seviyesi, asker eğitimi | Evet |
| **Hurda** | Paslı dişli | Hurdalık | Bina, ekipman | Evet |
| **Yakıt** | Bidon | Rafineri (Ana Avlu 4'te açılır) | Üst seviye bina, sefer, baskın maliyeti | Evet |
| **Akik** | Kızıl taş | Görev, başarım, satın alma | Hızlandırma, paketler, kahraman çağrısı | **Hayır** (premium) |
| **Kervan Akçesi** | Delikli sikke | İttifak etkinliği, yardım | İttifak dükkânı | Hayır |
| **Çağrı Mührü** | Mühür | Görev, etkinlik, mağaza | Kahraman çağrısı | Hayır |

### 5.2 Bina listesi (MVP: 14 bina)

| Bina | Görevi | Açılış | Maks. seviye (MVP) |
|---|---|---|---|
| **Ana Avlu** (merkez) | Diğer binaların seviye tavanını belirler | Başlangıç | 20 |
| **Kuyu** | Su üretir | Başlangıç | 20 |
| **Bostan** | Erzak üretir | Başlangıç | 20 |
| **Hurdalık** | Hurda üretir | Başlangıç | 20 |
| **Rafineri** | Yakıt üretir | Ana Avlu 4 | 20 |
| **Ambar** | Kaynak kapasitesi + **yağmadan korunan miktar** | Başlangıç | 20 |
| **Muhafız Koğuşu** | Asker eğitimi ve kapasitesi | Ana Avlu 2 | 20 |
| **Revir** | Yaralı askerleri iyileştirir. Savunmada ölen askerlerin %X'i yaralı sayılır | Ana Avlu 3 | 20 |
| **Atölye** | Araştırma (ekonomi ve savaş ağacı) | Ana Avlu 5 | 20 |
| **Demirci** | Ekipman üretir ve yükseltir | Ana Avlu 6 | 20 |
| **Sur** | Savunma bonusu (can, zırh) | Ana Avlu 3 | 20 |
| **Gözcü Kulesi** | Savunmada otomatik saldıran kule, baskın öncesi keşif | Ana Avlu 4 | 20 |
| **Kervan Durağı** | Zamanlı keşif seferleri (idle PvE) | Ana Avlu 2 | 20 |
| **Telsiz Odası** | İttifak üyeliği, yardım sayısı | Ana Avlu 5 | 20 |
| *(Sonra)* Hamam | İyileştirme hızı ve moral bonusu | Faz 4+ | — |

**Kural:** Hiçbir bina Ana Avlu seviyesini geçemez. Ana Avlu L seviyesine yükseltilirken önce belirli binaların L−1 seviyesine gelmiş olması istenir (örneğin Ambar ve Sur). Gereklilik ekranında eksik olan binanın yanında "Git" butonu bulunur.

### 5.2.1 Bina içi istasyonlar (karar: evet)

Her bina, içinde ayrı ayrı yükseltilen **istasyonlardan** oluşur. Örnekler: Kuyu'da pompalar, Bostan'da tarhlar, Hurdalık'ta söküm tezgâhları, Muhafız Koğuşu'nda talim mankenleri.

- **Bina seviyesi** büyük ve yavaş adımdır. Binanın yükseltilmesi zamanlayıcı ve inşaat kuyruğu gerektirir. Bina seviyesi yükseldikçe yeni istasyon yuvaları açılır ve istasyonların seviye tavanı yükselir.
- **İstasyon seviyesi** küçük ve hızlı adımdır. **Ucuzdur, anında biter ve kuyruk kullanmaz.** Oyuncu her oturumda "birkaç istasyon yükselttim" hissini yaşar.
- **Karar:** İstasyon yükseltmeleri **çok kaynak harcatmayacak**. Asıl kaynak tüketen yer bina seviyeleridir.

```
istasyon_yuvası(L) = min(10, 2 + floor(L / 2))           # L1: 2 yuva, L16: 10 yuva
istasyon_tavanı(L) = 2 × L                               # bina 16 → istasyon en fazla 32
istasyon_maliyeti(s) = 20 × 1.16^(s−1)   (tek kaynak, binanın ürettiği değil, ondan farklı bir kaynak)
bina_üretimi = üretim(L) × (1 + 0.005 × Σ istasyon_seviyeleri)
```

| İstasyon sv. | 1 | 5 | 10 | 20 | 30 | 40 |
|---|---|---|---|---|---|---|
| Maliyet | 20 | 36 | 76 | 336 | 1.480 | 6.530 |

Karşılaştırma için: Kuyu'nun 20. bina seviyesi 46.900 hurdaya mal oluyor. En pahalı istasyon yükseltmesi bile bunun yaklaşık %14'ü kadar.

- Dolu istasyonlar etkisini hemen gösterir: bina ekranında "Üretim 40,01 **+0,39**" gibi bir önizleme ve tamamlanma yüzdesi görünür.

### 5.2.2 Çevrimdışı kazanç

Oyuncu oyuna dönünce bir "Tekrar hoş geldin" penceresi çıkar. Pencere ne kadar süre çevrimdışı kalındığını ve her kaynaktan ne kadar üretildiğini gösterir. Çevrimdışı üretim **en fazla 12 saat** birikir.

### 5.3 Formüller

Bütün değerler `rules` paketinde, veri tablolarından (JSON) ve aşağıdaki fonksiyonlardan üretilir. Tasarımcı tabloyu ezerek (override) belli seviyelerin değerlerini elle düzeltebilir.

**Maliyet:**
```
maliyet(L) = taban × g^(L−1)
g = 1.42  (üretim binaları)     g = 1.48  (Ana Avlu)
Yakıt maliyeti Ana Avlu 4'ten itibaren eklenir.
Sonuçlar okunabilirlik için yuvarlanır: <1000 → 10'a, <100k → 100'e, sonra 1000'e.
```

**Süre (saniye):**
```
süre(L) = T0 × 1.75^(L−1)                  L ≤ 8
süre(L) = T0 × 1.75^7 × 1.45^(L−8)         L > 8
T0 = 10 sn (üretim binası), 30 sn (Ana Avlu)
İlk 5 dakikada biten yükseltmeler ücretsiz anında tamamlanır (yeni oyuncu dostu).
```

**Üretim (saatlik):**
```
üretim(L) = P0 × L × 1.10^(L−1)     P0 = 100/sa
Tembel hesap: miktar = depodaki + üretim × (şimdi − son_toplama), üst sınır = bina deposu (8 saatlik üretim).
```

**Ambar koruması:**
```
korunan(L) = 500 × 1.38^(L−1)  (kaynak türü başına)
```

**Hedef tempo:** Ana Avlu 10 seviyesine yaklaşık 1. haftada, 15'e yaklaşık 1. ayda, 20'ye 3–4 ayda ulaşılmalı (ödeme yapmayan aktif oyuncu için). Ana Avlu 1→20 yükseltmelerinin toplam saf süresi ≈ 4 gün 20 saat. Asıl darboğaz kaynaklar olduğu için kuyruk süresinin kendisi yük olmaz.

### 5.4 Örnek tablolar

**Kuyu** (taban maliyet 60 hurda; yakıt tabanı 20, L3'ten itibaren eklenir)

| Sv | Hurda | Yakıt | Süre | Su/saat |
|---|---|---|---|---|
| 1 | 60 | — | 10 sn | 100 |
| 2 | 85 | — | 18 sn | 220 |
| 3 | 120 | 40 | 31 sn | 360 |
| 4 | 170 | 57 | 54 sn | 530 |
| 5 | 240 | 81 | 1 dk 34 sn | 730 |
| 6 | 350 | 120 | 2 dk 44 sn | 970 |
| 8 | 700 | 230 | 8 dk 23 sn | 1.600 |
| 10 | 1.400 | 470 | 17 dk 37 sn | 2.400 |
| 12 | 2.800 | 950 | 37 dk | 3.400 |
| 15 | 8.100 | 2.700 | 1 sa 52 dk | 5.700 |
| 20 | 46.900 | 15.600 | 12 sa 3 dk | 12.200 |

> Not: Erken seviyelerde Rafineri henüz açık olmadığı için Kuyu, Bostan ve Hurdalık L3–L5 arasındaki yakıt maliyeti **görev ödülleriyle** karşılanır ya da bu seviyelerde yakıt maliyeti sıfırlanır (bu tabloda override yapılacak). Prototipte dengelenecek.

**Ana Avlu** (tabanlar: hurda 200, su 150; yakıt 80, L4'ten itibaren)

| Sv | Hurda | Su | Yakıt | Süre |
|---|---|---|---|---|
| 1 | 200 | 150 | — | 30 sn |
| 2 | 300 | 220 | — | 52 sn |
| 3 | 440 | 330 | — | 1 dk 32 sn |
| 4 | 650 | 490 | 260 | 2 dk 41 sn |
| 5 | 960 | 720 | 380 | 4 dk 41 sn |
| 6 | 1.400 | 1.100 | 570 | 8 dk 12 sn |
| 8 | 3.100 | 2.300 | 1.200 | 25 dk |
| 10 | 6.800 | 5.100 | 2.700 | 53 dk |
| 12 | 14.900 | 11.200 | 6.000 | 1 sa 51 dk |
| 15 | 48.400 | 36.300 | 19.400 | 5 sa 38 dk |
| 20 | 344.000 | 258.000 | 137.000 | 1 g 12 sa |

### 5.5 Kuyruklar ve hızlandırma

- **İnşaat kuyruğu (karar):**
  - **1. kuyruk** ücretsizdir. Oyuncu başlangıçta tek bir inşaat kuyruğuyla oynar.
  - **2. kuyruk** belli bir ücretle alınır. İki seçenek prototipte denenecek: (a) Akik ile süreli kiralama (örneğin 2 gün), (b) gerçek parayla tek seferlik kalıcı paket.
  - **3. kuyruk** belli başlı koşullara bağlanır. Taslak koşul: Ana Avlu 15 + Devriye 150. bölüm + özel bir paket. Kesin koşul sonra belirlenecek.
- **Eğitim kuyrukları:** Üç asker tipinin her biri için ayrı bir eğitim kuyruğu vardır. Asker tipleri: **Kalkanlı** (tank), **Motorlu** (hızlı) ve **Nişancı** (uzak). Bunlara ek olarak 1 araştırma kuyruğu bulunur. Ana ekrandaki kuyruk paneli bütün kuyrukları tek listede gösterir.
- **Hızlandırıcılar:** 1 dk, 5 dk, 15 dk, 1 sa, 3 sa, 8 sa. Görev ve etkinliklerden bol miktarda gelir.
- **Akik ile anında bitirme:** `akik = ceil(kalan_dakika^0.85 × 0.6)`. 1 saat ≈ 20 akik, 8 saat ≈ 120 akik.
- **İttifak yardımı:** Her yardım kalan sürenin %1'ini ya da en az 1 dakikasını keser. En fazla 10 yardım alınır (Telsiz Odası ile 20'ye çıkar).

### 5.6 Kaynak akışı ve enflasyon kontrolü

- **Musluklar (kaynağın girdiği yerler):** Bina üretimi (%55), PvE (%20), görev ve etkinlik (%15), PvP ganimeti (%10).
- **Lavabolar (kaynağın çıktığı yerler):** Bina, araştırma, asker eğitimi ve iyileştirme, ekipman, baskın yakıt maliyeti.
- **Depo tavanları:** Bina deposu 8 saatlik üretim tutar, Ambar kapasitesi ise Ana Avlu yükseltme maliyetinin ~1.5 katı kadardır. Böylece kaynak biriktirme sınırlı kalır ve oyuncuyu harcamaya iter.
- Haftalık telemetri hedefi: Ödeme yapmayan oyuncunun "beklemesi gereken süre" günde en fazla 2 kez olmalı.

---

## 6. Kahraman sistemi

### 6.1 Sınıflar (5)

| Sınıf | Rol | Tipik yetenek | Güçlü olduğu | Zayıf olduğu |
|---|---|---|---|---|
| **Muhafız** | Tank, ön sıra | Kalkan, alay (taunt) | Akıncı | Nişancı |
| **Akıncı** | Yakın dövüş hasarı | Atılma, kanama | Nişancı | Muhafız |
| **Nişancı** | Uzak hasar, arka sıra | Delici atış, alan hasarı | Muhafız | Akıncı |
| **Hekim** | İyileştirme ve temizleme | Sargı, moral | — | — |
| **Usta** | Destek, zayıflatma, tuzak | Tuzak kurar, zırh kırar; ekonomide kuyruk ve üretim bonusu verir | — | — |

Sınıf üstünlüğü: Güçlü olunan sınıfa **+%20 hasar**, zayıf olunan sınıfa −%10 hasar.

### 6.2 Nadirlik

| Nadirlik | Renk | Başlangıç yıldızı | Çağrı oranı | Not |
|---|---|---|---|---|
| Sıradan | Gri | 1★ | %60 | Erken oyun ve malzeme olarak kullanılır |
| Nadir | Mavi | 2★ | %30 | — |
| Destansı | Mor | 3★ | %8,5 | — |
| Efsanevi | Altın | 4★ | %1,5 | **Merhamet sayacı:** 60. çağrıda garanti |

- Bir çağrı 1 Çağrı Mührü ya da 150 Akik. 10'lu çağrı 1 kez en az Destansı garanti eder.
- **Oranlar oyunda her çağrı ekranında ve mağazada görünür.** Merhamet sayacının ilerleyişi de ekranda gösterilir.
- **Parça (shard) sistemi:** Kopya kahraman parçaya dönüşür. Her kahraman PvE bölümlerinden ya da etkinlik dükkânından da parça olarak elde edilebilir. Yani hiçbir kahraman yalnızca parayla alınamaz.

### 6.3 Güçlenme eksenleri

1. **Seviye (1–60):** Erzak ve "Tecrübe Kitabı" ile yükselir. Tavanı Ana Avlu seviyesine bağlıdır: `tavan = 10 + Ana Avlu × 2.5`.
2. **Yıldız (1★–6★):** Parça harcayarak yükselir. Gereken parça: 10 / 20 / 40 / 80 / 120. Her yıldız tüm statları +%15 artırır ve yeteneğin bir seviyesini açar.
3. **Ekipman (4 yuva):** Silah, zırh, maske, alet. Demirci'de hurda ve plan ile üretilir. Kalite basamakları: Sıradan → Efsanevi, +0 → +10 güçlendirme. Güçlendirme başarısız olamaz, oyunda ekipman kırılması yoktur.
4. **Yetenekler:** 1 aktif (ultimate) yetenek, 2 pasif yetenek, 1 "Han bonusu" (ekonomi pasifi; örnek: "Kuyu üretimi +%5" veya "inşaat süresi −%3").

**Stat formülü:**
```
stat = taban_stat × (1 + 0.06 × (seviye − 1)) × (1 + 0.15 × (yıldız − 1)) + ekipman
Güç (power) = ATK×1.0 + DEF×0.8 + HP×0.1 + SPD×2   (gösterim ve eşleştirme için)
```

### 6.4 Otomatik savaş kuralları (deterministik)

- **Diziliş:** 5 kahraman, 2 ön ve 3 arka sıra. Ayrıca askerler, kahraman başına "bölük" bonusu olarak savaşa girer: kahramanın canına ve saldırısına `asker_sayısı × birim_çarpanı` kadar ekleme yapılır. Askerler ayrı birim olarak simüle edilmez.
- **Simülasyon:** Tur tabanlıdır. Her turda birimler hız (SPD) sırasına göre hareket eder. En fazla 20 tur oynanır. 20. turun sonunda savaş bitmezse **savunan kazanır**.
- **Enerji:** Her vuruş +25 enerji, hasar almak +10 enerji kazandırır. Enerji 100'e ulaşınca birim otomatik olarak ultimate yeteneğini kullanır. PvE'de oyuncu ultimate'i elle de tetikleyebilir. PvP saldırısında da elle tetikleme olabilir (karar Faz 1'de verilecek). Savunma her zaman otomatik oynar.
- **Hedef seçimi:** Yakın dövüşçüler karşı ön sıradaki en yakın canlı birime vurur. Ön sıra boşsa arka sıraya geçer. Nişancı en düşük canlı birimi hedefler. Muhafızın alay yeteneği hedef seçimini zorlar.
- **Hasar formülü:**
  ```
  hasar = ATK × yetenek_çarpanı × 100/(100 + DEF_etkin) × sınıf_çarpanı × kritik × varyans
  kritik: %10 temel şans, ×1.5
  varyans: [0.95, 1.05]
  ```
- **Rastgelelik:** Savaşa özgü bir `seed` ile çalışan bir PRNG (örneğin xorshift128+) kullanılır. Aynı seed ve aynı girdi her zaman aynı sonucu verir. Sunucu savaşı simüle edip sonucu kaydeder, istemci aynı simülasyonu çalıştırarak tekrarı (replay) oynatır.
- **Sonuç:** 3 yıldız sistemi kullanılır. ★ kazandın, ★★ hiç kahraman kaybetmedin, ★★★ 10 turdan önce bitirdin. Yıldızlar PvE ödüllerini ve PvP puanını belirler.

### 6.4.1 Devriye: 300 bölümlük PvE seferi (karar)

Devriye, oyunun ana PvE içeriğidir ve tek oyunculu sürümün omurgasını oluşturur. İlk sürümde **300 bölüm** olacak. Bölümler 10'arlı **30 bölgeye** ayrılır ve her 10. bölüm bir patron bölümüdür.

**Zorluk eğrisi (parçalı):**
```
rakip_gücü(1) = 100
büyüme: 2–50. bölüm ×1.045 | 51–150. bölüm ×1.03 | 151–300. bölüm ×1.02 (her bölümde)
patron (n % 10 == 0): ×1.5
```

| Bölüm | 1 | 9 | 10 (patron) | 25 | 50 (patron) | 100 (patron) | 150 (patron) | 200 (patron) | 250 (patron) | 299 | 300 (patron) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Rakip gücü | 100 | 142 | 223 | 288 | 1.297 | 5.684 | 24.918 | 67.069 | 180.522 | 317.575 | 485.890 |

İlk 50 bölüm hızlı akar ve oyuncu hızlı güçlendiğini hisseder. Sonrasında eğri yavaşlar, ama patron bölümleri birer "duvar" gibi çalışır: oyuncu bunları aşmak için bina, kahraman ve araştırma tarafında ilerlemek zorunda kalır. Eğrinin oyuncunun güç artışına göre dengelenmesi denge simülatörüyle yapılacak.

**Rakip kompozisyonu:** Her bölgenin bir teması vardır (örneğin Tuz Gölü akıncıları ya da otoyol yağmacıları). Rakip dizilişi 1–5 birimden oluşur ve bölüm ilerledikçe sınıf karışımı zorlaşır. Bölüm verileri elle yazılmaz, `rules` paketindeki bir üretici tarafından **deterministik** olarak üretilir. Tasarımcı istediği bölümü elle de düzeltebilir.

**Diziliş ve savaş kontrolleri (karar):**
- **Hızlı diziliş:** Tek tuşla en güçlü 5 kahraman dizilir. Oyuncunun yalnızca 2 kahramanı varsa 2'si dizilir. Oyuncu dizilişi elle de değiştirebilir.
- **1–9. bölümler:** Savaş 1x hızda oynanır ve oyuncu her şeyi elle yapar (yetenekleri kendisi basar).
- **10. bölümden itibaren:** **2x hız** düğmesi açılır.
- **25. bölümden itibaren:** **Otomatik** düğmesi açılır. Düğmeye basıldığında kahramanlar yeteneklerini kendileri kullanır ve savaş kendi kendine oynanır.
- Ödüller: İlk geçişte kaynak, Tecrübe Kitabı, kahraman parçası ve Akik verilir. Patron bölümlerinde ödül daha büyüktür. Geçilen bölümler, zamana bağlı pasif bir "devriye geliri" üretir. Bu gelir, geçilen en yüksek bölüme göre artar ve çevrimdışı kazanca dahil edilir.

### 6.5 Başlangıç kadrosu (özgün karakter örnekleri)

| Ad | Sınıf | Nadirlik | Kısa hikâye |
|---|---|---|---|
| Ayten "Bekçi" | Muhafız | Nadir | Eski itfaiyeci, kapı bekçisi |
| Selim Kuyucu | Usta | Nadir | Kuyuları açan su ustası |
| Defne | Nişancı | Destansı | Tuz Gölü'nün avcısı |
| Doktor Haluk | Hekim | Destansı | Bozkır kliniğinin son hekimi |
| Toz Kartalı Mert | Akıncı | Efsanevi | Eskiden akıncılardandı, şimdi Hancılarla birlikte |

---

## 7. Asenkron PvP

### 7.1 Akış

1. Oyuncu "Baskın" ekranını açar. Sunucu ona **3 rakip** önerir. Yenileme 1 dakika bekleme süresiyle ücretsizdir.
2. Her rakip kartında rakibin gücü, Ana Avlu seviyesi, tahmini ganimeti (Gözcü Kulesi seviyesine göre yaklaşık değer) ve kupa sayısı görünür.
3. Oyuncu saldırı dizilişini seçer ve **yakıt** öder: `10 × Ana Avlu seviyesi`. Günlük 10 ücretsiz baskın hakkı vardır, sonrası için yakıt maliyeti 2 katına çıkar.
4. Sunucu, savunanın **savunma anlık görüntüsünü** (diziliş, Sur, Gözcü Kulesi, araştırma bonusları) kullanarak savaşı simüle eder. Sonucu ve seed'i saklar.
5. İstemci tekrarı oynatır. Ganimet aktarılır, kupalar güncellenir.
6. Savunan oyuncuya bildirim gider. Oyuncu tekrarı izleyebilir ve **intikam** alabilir: intikam ücretsizdir, 24 saat geçerlidir ve hedefin kalkanını yok sayar.

### 7.2 Eşleştirme

- Önce rakibin gücü ±%15 ve Ana Avlu seviyesi ±1 aralığında aranır. Yeterli aday yoksa aralık önce ±%25'e, ardından ±2 seviyeye genişler.
- Hedefler son 72 saatte aktif olmuş oyunculardan seçilir. Ayrıca çok uzun süredir gelmeyen oyuncuların küçük bir "terk edilmiş han" havuzu tutulur. Bunlar iyi ganimet verir ama savunması zayıftır, kupa ödülü de yoktur.
- **Bot havuzu:** Oyuncu sayısı az olduğunda, gerçek oyuncu verisinden üretilmiş bot üsleri eşleştirmeye dahil edilir. Bot üsleri kupa ve sıralama etkisi yaratmaz ya da azaltılmış etki yaratır.

### 7.3 Kalkan ve koruma

| Durum | Kalkan süresi |
|---|---|
| Yeni oyuncu | 3 gün **ya da** Ana Avlu 6'ya ulaşana kadar (hangisi önce gelirse) |
| Baskına uğradı, 1★ kaybetti | 4 saat |
| Baskına uğradı, 2★ kaybetti | 8 saat |
| Baskına uğradı, 3★ kaybetti | 12 saat |
| Satın alınan ya da görevden kazanılan kalkan | 8 saat / 1 gün (bekleme süresi var, ardışık en fazla 3 gün) |

- **Oyuncu kendisi saldırırsa kalkanı düşer.** İntikam saldırısı bu kurala dahil değildir.
- Bir hedef 24 saatte en fazla **5 kez** baskına uğrayabilir. 5. baskından sonra otomatik olarak 12 saatlik kalkan alır.
- Aynı saldırgan aynı hedefe 24 saatte en fazla 2 kez saldırabilir.

### 7.4 Ganimet kuralları

```
yağmalanabilir = max(0, mevcut − korunan(Ambar))       (kaynak türü başına)
ganimet = yağmalanabilir × oran(yıldız) × seviye_çarpanı
oran: 1★ %8, 2★ %14, 3★ %20
seviye_çarpanı: saldırganın Ana Avlu seviyesi hedefinkinden 2+ yüksekse 0.5; hedefinkinden 2+ düşükse 1.2
toplam ganimet ≤ saldırganın taşıma kapasitesi (askerlerden gelir)
```

- Bina deposunda toplanmamış üretim için ayrı kural: yağmalanabilir kısmın %50'si alınabilir. Bu kural "üretimini düzenli topla" alışkanlığını ödüllendirir.
- **Yanma payı:** Savunanın kaybettiği miktarın yalnızca %70'i saldırgana geçer, %30'u yok olur. Böylece baskınlar ekonomiye net kaynak eklemez ve alt hesaptan ana hesaba kaynak taşımak (besleme) kârsız olur.
- **Kupa puanı:** Elo benzeri. `Δ = K × (sonuç − beklenen)` ile hesaplanır, K = 30. Savunma kaybı yarım puanla cezalandırılır. Kupa kademeleri (Bronz, Gümüş, Altın, Yakut, Akik) sezon sonunda ödül verir.

### 7.5 Savunma

- Ayrı bir **savunma dizilişi** kaydedilir. Sur ve Gözcü Kulesi seviyeleri savunma bonusu ve otomatik kule hasarı ekler.
- Savunmayı kazanmak kupa ve küçük bir "Kahraman Nişanı" ödülü verir. Bu, saldırılan oyuncu için de olumlu bir deneyim sağlar.
- Savunmada ölen askerlerin %70'i ölmez, Revir'e yaralı olarak gider. Revir kapasitesini aşan kısım ölür.

---

## 8. İttifak ve sıralama

### 8.1 İttifak

- **Üye sayısı:** Başlangıçta 20. İttifak seviyesiyle 30'a çıkar. Roller: Önder, Kethüda (yardımcı), üye.
- **Özellikler (MVP):**
  - **Yardım:** Kalan inşaat ve araştırma süresini kısaltır.
  - **İttifak sohbeti:** Metin ve hazır mesajlar. Moderasyon: küfür filtresi, raporlama, susturma.
  - **İttifak Hediyesi:** Bir üye paket satın aldığında bütün üyelere küçük bir hediye sandığı düşer.
  - **İttifak Teknolojisi:** Bağışlarla açılır, tüm üyelere küçük ekonomik bonuslar verir.
  - **Haftalık "Fırtına Canavarı" (asenkron ortak boss):** Boss'un canı bütün ittifak için ortaktır. Her üyenin günde 3 saldırı hakkı vardır. Verilen hasara göre kişisel ödül ve ittifak ödülü dağıtılır.
- **Sonraki fazlar:** İttifaklar arası asenkron "Han Kuşatması" (haftalık skor yarışı). Ortak haritada gerçek zamanlı savaş yoktur.

### 8.2 Sıralamalar

| Tablo | Ölçüt | Sıfırlanma | Ödül |
|---|---|---|---|
| Kupa (bireysel) | Kupa puanı | Sezon (6 hafta) | Akik, çağrı mührü, profil çerçevesi |
| Güç (bireysel) | Toplam güç | Hiçbir zaman | Yalnızca prestij |
| İttifak | Üyelerin kupa toplamı + boss hasarı | Sezon | Kervan Akçesi |
| Etkinlik | Etkinlik puanı | Etkinlik sonunda | Etkinliğe özel |

- Sıralamalar **sunucu dilimlerine** ayrılır, her dilimde ~5.000 oyuncu bulunur. Ayrıca bölgesel tablolar olur (TR / global).

---

## 9. İlk 30 dakika ve günlük döngü

### 9.1 Öğretici akışı (ilk 30 dakika)

| Dakika | Olay | Öğretilen |
|---|---|---|
| 0:00 | Sinematik (5 kare çizgi roman): Kızıl toz fırtınası, bir kervan yıkık bir hana sığınır | Ton |
| 0:45 | Ayten kapıyı açar, ilk görev "Kuyuyu temizle" | Dokun, inşa et |
| 1:30 | Kuyu L1 → su akar → "Topla" | Üretim |
| 2:30 | Toz Akıncıları kapıya dayanır: ilk otomatik savaş (kazanılması garanti) | Savaş, ultimate |
| 4:00 | Bostan ve Hurdalık açılır, Ana Avlu L2 | Yükseltme, kilitler |
| 6:00 | İlk ücretsiz kahraman çağrısı (senaryolu: Selim Kuyucu) | Çağrı ekranı, oranlar |
| 8:00 | Kahraman seviye atlar, diziliş ekranı | Güçlenme |
| 10:00 | PvE Bölüm 1-1, 1-2, 1-3 | Görev haritası, yıldızlar |
| 15:00 | Kervan Durağı: ilk sefer (5 dk) | Zamanlı keşif |
| 18:00 | Muhafız Koğuşu, asker eğitimi | Asker ve bölük |
| 22:00 | **Bot hedefe ilk baskın** (garanti kazanç) | PvP, ganimet |
| 26:00 | Sefer döner, ödül sandığı açılır | Döngünün kapanması |
| 28:00 | Günlük görevler ekranı + "7 gün giriş ödülü" | Geri dönme sebebi |
| 30:00 | Ana Avlu L4 hedefi verilir, yeni oyuncu kalkanı açıklanır | Uzun hedef |

İlk 30 dakikada hiçbir zamanlayıcı 5 dakikayı geçmez (§5.3'teki ücretsiz anında bitirme kuralı geçerli).

### 9.2 Günlük döngü

- **Günlük görevler (sabit 6 görev + 1 sandık):** Örnekler: 3 kaynak topla, 2 PvE oyna, 1 baskın yap, 1 ittifak yardımı ver, 1 sefer gönder, 1 kahraman yükselt. Puan eşikleri (20/40/60/80/100) sandık açar.
- **Giriş ödülü:** 7 günlük döngü. 7. gün bir Destansı kahraman parçası paketi verir.
- **Sefer:** 4 sefer yuvası vardır, süreler 1, 4, 8 ve 12 saat. Uyumadan önce gönderilip sabah toplanır.
- **Rekabet:** Günlük 10 ücretsiz baskın.
- **Haftalık:** Fırtına Canavarı (ittifak), haftalık görevler, mağazada dönen ürünler.

### 9.3 Etkinlik takvimi (6 haftalık sezon)

| Hafta | Etkinlik |
|---|---|
| 1 | "Hanı Onar" inşa etkinliği: yükseltmelerden puan |
| 2 | "Avcı Haftası": PvE puanı, yeni kahraman tanıtımı |
| 3 | "Kervan Yarışı": seferlerden puan |
| 4 | "Akıncı Baskını": PvP puanı |
| 5 | "Ustanın Haftası": araştırma ve ekipman puanı |
| 6 | **Büyük Fırtına**: ittifak etkinliği + sezon sonu sıralama ödülleri |

---

## 10. Gelir modeli

### 10.1 Ürünler

| Ürün | İçerik | Not |
|---|---|---|
| **Sezon Kartı** (ücretsiz ve premium yol) | 50 kademe, kozmetik + kaynak + çağrı mührü | Ana gelir kalemi. Fiyatı en düşük fiyat basamaklarından biri olacak. |
| **Aylık Kart** | 30 gün boyunca her gün Akik | Değer/fiyat oranı en yüksek ürün |
| **Kahraman paketleri** | Belirli bir kahramanın parçaları + kaynak | Belirli bir kahramanın parçaları satılır, kör kutu yerine öncelikli ürün budur |
| **Başlangıç paketi** | Tek seferlik, Ana Avlu 5'te teklif edilir | — |
| **Hızlandırıcı / kaynak paketleri** | — | — |
| **Kozmetik** | Han görünümü, kahraman kıyafeti, profil çerçevesi | Güç vermez |
| **İnşaat kuyruğu** | 2. kuyruk (süreli ya da kalıcı) | Bkz. §5.5 |

**Karar: Oyunda hiç reklam yok.** Ödüllü reklam da yok.

### 10.2 Etik sınırlar (bağlayıcı)

1. **Şans kutusu oranları** her çağrı ekranında, mağazada ve web sitesinde görünür. Merhamet sayacı vardır ve ilerleyişi ekranda gösterilir.
2. **İçerik kilitlenmez:** Satılan her kahraman ve eşya oyun içinde makul bir sürede kazanılabilir olmalıdır. Hedef: ödeme yapmayan aktif oyuncu ayda 1 Efsanevi kahramanı tamamlayabilmeli.
3. **Güç tavanı:** PvP eşleştirmesi güce dayalıdır ve kupa ödülleri harcamadan bağımsızdır. Satın alma, bir oyuncunun birkaç hafta ilerisine geçmesini sağlayabilir, ama kalıcı ve aşılmaz bir üstünlük vermez.
4. **Harcama hatırlatıcısı:** Aylık harcama belirli bir eşiği geçince nazik bir uyarı gösterilir. Kullanıcı kendine harcama sınırı koyabilir.
5. **Karanlık örüntü yasak:** Sahte geri sayım yok. "Sadece şimdi" baskısı oyuncuya her gün dayatılmaz. Paket fiyatları Akik yerine gerçek parayla gösterilir.
6. **Yaş:** Çocuklara yönelik reklam ve teklif yapılmaz. Mağaza politikalarına (Google Play loot box kuralları, Apple 3.1.1) ve Türkiye mevzuatına (tüketici ve KVKK) uyulur.

### 10.3 Hedef metrikler (soft launch)

- D1 ≥ %40, D7 ≥ %15, D30 ≥ %5
- Ödeme yapan oyuncu oranı %2–4; ARPDAU, soft launch'ta ölçülecek (temel çizgi o zaman belirlenecek).

---

## 11. Görsel stil rehberi

### 11.1 Stil tarifi: "Pas ve Çini"

- **Kamera:** Üs ekranı 3/4 izometrik (yaklaşık 30° tepe açısı). Kahraman portreleri bel üstü, 3/4 profil.
- **Teknik:** **Elle boyanmış hissi veren stilize 2D**. Kalın, okunaklı siluetler, hafif dış çizgi (koyu kahve, siyah değil), yumuşak cel-shading, gerçekçi doku yok.
- **Oranlar:** Hafif tıknaz (chunky), Harfiyen'in "sade-oyunsu" UI çizgisiyle uyumlu. Kahramanlar 1:6 baş-gövde oranında, çocuksu değil.
- **Motifler:** Kilim desenleri (kenar süsleri), çini turkuazı vurgular, bakır ve pirinç eşya, eski Türk tabelaları (silik). Kızıl toz, sahnelerin arka planında bir sis katmanı olarak durur.
- **Işık:** Alçak güneş, sıcak gün batımı turuncusu. Gölgeler mor-kahve tonunda.

**Palet:**

| Rol | Renk | Hex |
|---|---|---|
| Toz (ana zemin) | Kızıl okra | `#C4633A` |
| Pas | Koyu pas | `#8A3B22` |
| Kum | Açık bej | `#E8D3A8` |
| Gölge | Mor-kahve | `#3E2A35` |
| Vurgu 1 | Çini turkuazı | `#1F9AA0` |
| Vurgu 2 | Akik kızılı | `#B5172E` |
| Metal | Pirinç | `#C9A043` |
| UI metin zemini | Koyu kahve | `#2A1D17` |

**UI:** Kalın yuvarlak köşeli paneller, kilim deseni çerçeve, büyük dokunma alanları (en az 48 dp). Font: Türkçe karakterleri tam destekleyen kalın bir başlık fontu (örneğin Baloo 2 ya da Fredoka; OFL lisanslı) + gövde fontu (Nunito).

### 11.2 Yapay zekâ ile üretim için prompt şablonları

Bütün görseller **aynı stil önekiyle** ve aynı negatif listeyle üretilir. Tutarlılık için bir stil referans görsel seti (5–8 onaylı görsel) seçilir ve her üretimde referans olarak verilir (style reference / IP-adapter).

**Stil öneki (sabit):**
```
stylized hand-painted 2D mobile game art, chunky readable silhouettes, soft cel shading,
thin dark-brown outlines, warm low sun, rust and ochre palette with turquoise tile accents,
Anatolian post-apocalyptic setting, red dust haze, clean background, high detail, no text
```

**Negatif (sabit):**
```
photorealistic, 3d render, gore, blood, text, watermark, logo, signature, modern brand,
snow, zombies, anime, chibi, extra fingers, blurry
```

**Şablon — bina (izometrik):**
```
{STIL}, isometric 3/4 view building asset, {BİNA_TANIMI} built inside ruined Seljuk-style caravanserai stonework,
patched with scrap metal and old road signs, level {SEVİYE} — {SEVİYE_DETAYI},
centered, transparent/plain background, game sprite
```
Örnek `{BİNA_TANIMI}`: "a stone well with hand pump and copper pipes".
Örnek `{SEVİYE_DETAYI}`: "L1: crude and broken / L10: repaired with turquoise tiles / L20: grand with brass machinery".

**Şablon — kahraman portresi:**
```
{STIL}, character portrait, waist-up, 3/4 view, {YAŞ} {CİNSİYET} {MESLEK} survivor from Anatolia,
wearing {KIYAFET} and a dust mask around the neck, holding {SİLAH/ALET},
{NADİRLİK_ÇERÇEVESİ} rim light, expressive confident face, plain warm background
```

**Şablon — ikon:**
```
{STIL}, single game icon of {NESNE}, bold shape, centered, plain background, 512x512, no text
```

**Şablon — arka plan (PvE haritası):**
```
{STIL}, wide landscape background, dried salt lake with abandoned highway and broken wind turbines,
red dust storm on horizon, caravan trail, parallax layers, no characters
```

**İş akışı:** Üret → seç → elle düzelt (Krita / Photoshop: palet eşleme, siluet temizliği, bilinen yapay zekâ hatalarını giderme) → paletle sınırla (renk eşleme) → dışa aktar (WebP, @1x/@2x/@3x).

### 11.3 Hazır paketler için kullanım kuralı

Hazır paketler en çok UI çerçeveleri, efekt (VFX) sprite'ları, ses ve müzik için kullanılır. Karakter ve binalar özgün olmalıdır (yapay zekâ ile üretilip elle düzeltilir).

### 11.4 Ticari lisans kontrol listesi

Her görsel ve ses için `docs/ASSET_LICENSES.md` dosyasına bir satır eklenir: dosya, kaynak, lisans, URL, tarih, fatura/indirme kaydı.

- [ ] **Yapay zekâ aracı:** Ücretli plan, kullanım şartları ticari kullanıma izin veriyor (Midjourney, Leonardo, Adobe Firefly, SDXL tabanlı açık modeller vb.). Şartların ekran görüntüsü arşivlenir.
- [ ] **Açık model kullanılıyorsa:** Model lisansı ticari kullanıma izin veriyor mu (örn. SDXL OpenRAIL++)? LoRA/checkpoint lisansları ayrıca kontrol edilir.
- [ ] Prompt'larda **gerçek sanatçı adı, marka ya da başka bir oyunun adı yok**.
- [ ] Üretilen görsel, bilinen bir karakteri ya da logoyu andırmıyor (tersine görsel aramayla kontrol edilir).
- [ ] **Hazır paket:** Lisans "oyunda ticari kullanım, mobil dağıtım"a izin veriyor. Bazı lisanslarda "yeniden satış yasak" maddesi var; oyun içinde kullanım buna takılmaz, ama ham dosyalar dağıtılmamalı.
- [ ] Atıf (attribution) gerekiyorsa jeneriğe ve hakkında ekranına eklendi.
- [ ] **Font:** OFL ya da ticari lisans. Uygulama içine gömmeye izin veriyor.
- [ ] **Ses ve müzik:** Telifsiz ve ticari kullanıma uygun (örn. Sonniss GDC paketi). Content ID sorunu çıkaracak bir müzik yok.
- [ ] **Mağaza görselleri:** Mağaza ekran görüntüleri gerçek oyundan alınıyor (yanıltıcı reklam yok).
- [ ] Yapay zekâ kullanımı mağaza politikalarına uygun ve gerekiyorsa beyan edildi.

---

## 12. Teknik mimari

### 12.1 Depo yapısı (monorepo)

```
hayatta-kalma/
  packages/
    rules/          # saf Dart: veri modelleri, formüller, savaş simülasyonu, komut doğrulama (Flutter bağımlılığı yok)
    protocol/       # istemci-sunucu mesaj tipleri (JSON, json_serializable)
  apps/
    client/         # Flutter + Flame + Riverpod
    server/         # Dart (shelf veya dart_frog) + PostgreSQL
  data/             # dengeleme tabloları (JSON/CSV): binalar, kahramanlar, PvE bölümleri
  tools/            # denge simülatörü (CLI): "ödeme yapmayan oyuncu 30 günde nereye varır?"
  docs/
```

Monorepo `melos` ya da Dart pub workspaces ile yönetilir.

### 12.2 Ortak kurallar paketi (`rules`)

- **Saf fonksiyonlar:** `apply(state, command, now) → (newState, events)` biçiminde. Komutlar: `BuildStart`, `BuildSpeedup`, `Collect`, `TrainTroops`, `HeroLevelUp`, `StartExpedition`, `StartRaid` ve benzerleri.
- **Savaş simülatörü:** `simulateBattle(attacker, defender, seed) → BattleResult + log`. Deterministiktir. Kayan nokta farkı oluşmaması için sabit noktalı tam sayı aritmetiği kullanılır (örneğin bütün statlar ×1000). Böylece istemci, sunucu ve web aynı sonucu üretir.
- **Veri tabloları** JSON'dan yüklenir. Tablonun sürüm numarası (`dataVersion`) istemcinin ve sunucunun kullandığı sürümle eşleşmezse istemci güncelleme ister.
- **Test kapsamı:** Formüller, savaş determinizmi (altın kayıt testleri / golden), komut doğrulamaları (yetersiz kaynak, kilit vb.) test edilir. Hedef: %90+.

### 12.3 Sunucu yetkili (server-authoritative) zaman ve ekonomi

- **Tek gerçek saat sunucu saatidir.** İstemci, her yanıtta `serverNow` değerini alır ve bir saat farkı (offset) hesaplar. Bu fark yalnızca **gösterim** için kullanılır.
- Zamanlayıcılar sunucuda `endsAt` (UTC) olarak saklanır. İstemci bir zamanlayıcının bittiğini iddia edebilir, ama sunucu `now ≥ endsAt` değilse komutu reddeder. **Telefon saatini ileri almak hiçbir şey kazandırmaz.**
- **Tembel değerlendirme:** Üretim, her komut geldiğinde `lastCollectedAt` ve sunucu zamanı üzerinden yeniden hesaplanır. Arka planda sürekli çalışan bir işçi gerekmez.
- **İyimser istemci:** İstemci aynı `rules` paketiyle komutu yerelde uygular ve anında gösterir. Sunucu yanıtı gelince durumu onaylar ya da geri alıp düzeltir (rollback). Çoğu durumda iki taraf aynı sonuca varır çünkü aynı kodu çalıştırırlar.
- **Komut kimliği (idempotency):** Her komut bir `clientCommandId` taşır, böylece yeniden gönderildiğinde ikinci kez işlenmez. Oyuncu durumu bir `version` sayacıyla iyimser kilitleme (optimistic locking) altında güncellenir.
- **Satın alma:** Mağaza makbuzu sunucuda doğrulanır (Google Play Developer API, App Store Server API). Doğrulama için RevenueCat düşünülebilir (Ownora'da kullanılmıştı) ama oyun için webhook'larla sunucuya bağlanması gerekir. Akik yalnızca sunucuda verilir.

### 12.4 Veri modeli (PostgreSQL, özet)

```sql
players(id, auth_provider, auth_sub, display_name, created_at, last_seen_at, region, flags)
player_state(player_id PK, version, data JSONB, updated_at)
  -- data: kaynaklar, binalar[{type, level, slot, upgrade_ends_at}], kahramanlar, envanter, araştırma, kuyruklar
defense_snapshots(player_id PK, version, formation JSONB, base_bonuses JSONB, power, hq_level, trophies, updated_at)
  -- savunma dizilişi her değiştiğinde ya da her yükseltmede güncellenir; eşleştirme bu tablodan yapılır
shields(player_id PK, ends_at, reason)
raids(id, attacker_id, defender_id, seed, attacker_snapshot JSONB, defender_snapshot JSONB,
      result JSONB, stars, loot JSONB, trophy_delta_att, trophy_delta_def, created_at, revenge_of NULL)
raid_daily_counters(defender_id, day, count)
alliances(id, name, tag, level, created_at, settings JSONB)
alliance_members(alliance_id, player_id, role, joined_at)
alliance_help_requests(id, alliance_id, player_id, target_ref, helps, max_helps, created_at)
alliance_boss(alliance_id, week, hp_left, data JSONB)
leaderboard_entries(board, season, shard, player_id, score)   -- veya Redis sorted set
purchases(id, player_id, store, product_id, receipt_hash, status, granted JSONB, created_at)
command_log(player_id, client_command_id, type, payload JSONB, server_ts, result)  -- denetim ve hile analizi
```

**Baskının atomikliği:** Ganimet transferi tek bir veritabanı işlemi (transaction) içinde yapılır: savunanın durumunu `SELECT … FOR UPDATE` ile kilitle → savaşı çalıştır → iki tarafın durumunu ve kupalarını güncelle → kalkanı yaz → baskını kaydet. Savunan oyuncu o sırada çevrimiçiyse, onun son komutu baskından önce ya da sonra sırayla işlenir (version çakışmasında yeniden denenir).

### 12.5 Altyapı (başlangıç)

- **Kimlik doğrulama:** Misafir hesap (cihaz anahtarı) + Google Play Games / Sign in with Apple ile hesap bağlama. Oturum JWT ile tutulur, kısa ömürlü erişim jetonu + yenileme jetonu.
- **Barındırma:** Başlangıçta tek bir VPS yeterli: Dart sunucu + PostgreSQL + Caddy (TLS). Docker Compose ile kurulur. Günlük yedek alınır. Ölçek büyüdükçe sunucu yatayda çoğaltılır; sunucu durumsuz (stateless) tasarlandığı için kolaydır.
- **Bildirim:** Firebase Cloud Messaging ("İnşaat bitti", "Baskına uğradın", "Sefer döndü"). Yerel bildirimler zamanlayıcılar için kullanılır.
- **Gözlemlenebilirlik:** Yapılandırılmış loglar + Sentry (istemci çöküşleri) + temel metrikler.
- **Güvenlik (siber güvenlik geçmişinden):** Hız sınırlama (rate limit), komut boyutu limiti, sunucu tarafında giriş doğrulama, olağan dışı ilerleme için anomali uyarısı (örneğin "1 saatte imkânsız miktarda kaynak"), makbuz tekrar kullanımı engeli (receipt_hash UNIQUE), yönetim paneli erişimi yalnızca VPN üzerinden.

### 12.6 İstemci

- **Flutter + Riverpod:** Menüler, paneller, mağaza (Ownora ve Harfiyen konvansiyonları).
- **Flame:** Üs sahnesi (izometrik ızgara, bina sprite'ları, dokun-seç), savaş tekrarı sahnesi, PvE harita kaydırma.
- **Çevrimdışı:** Bağlantı yoksa oyun salt-okunur moda geçer ve son durumu gösterir. Komutlar kuyruğa alınmaz, bağlantı gelince yeniden denenir. Bu sayede hile yüzeyi küçük kalır.
- **Yerelleştirme:** İlk dil TR, ikinci dil EN (Faz 4). Metinler ARB dosyalarında tutulur.

---

## 13. Faz planı

| Faz | Süre | Çıktı | Bitti sayılması için |
|---|---|---|---|
| **0 — GDD** | 1–2 hafta | Bu doküman, ad ve tema kararı | Kullanıcı onayı |
| **1 — Tek oyunculu oyun (yalnızca kullanıcının testi için)** | 6–8 hafta | `rules` paketi (ekonomi, istasyonlar, kahraman, savaş, 300 bölüm üretici) + Flutter/Flame istemcisi. **Tamamen çevrimdışı**, durum cihazda saklanıyor. Binalar ve istasyonlar, kuyruklar, çevrimdışı kazanç, kahraman çağrısı, Devriye, araştırma. Android APK. | Kullanıcı kendi telefonunda günlerce oynayıp ilerleyebiliyor. Denge simülatörü çalışıyor. |
| **2 — Oyun hissi** | 4 hafta | Animasyon, ses, VFX, öğretici, görsel stil uygulaması, ilk 30 dakika akışı | 5 test oyuncusunun 4'ü öğreticiyi yardımsız bitiriyor |
| **3 — Online** | 6 hafta | Dart sunucu, kimlik doğrulama, sunucu yetkili ekonomi, asenkron PvP, ittifak (yardım, sohbet, boss), sıralama, bildirimler | Kapalı beta (20–50 kişi). Hile denemeleri (saat değiştirme, komut tekrarı) başarısız oluyor. |
| **4 — Gelir modeli + TR soft launch** | 3–4 hafta | Mağaza, sezon kartı, makbuz doğrulama, analitik, mağaza sayfası | Google Play TR'de yayın. D1/D7 ölçülüyor. |

**Faz 1'in kapsamı (ilk iş):** `packages/rules` ile başlanacak (formüller + testler + denge simülatörü). Ardından istemcideki üs sahnesi ve savaş tekrarı gelecek.

---

## 14. Kapsam dışı (bilinçli olarak)

- **Gerçek zamanlı ortak dünya haritası** (yürüyen ordular, toplanma noktaları, bölge savaşı): yok.
- Gerçek zamanlı PvP, sesli sohbet.
- Oyuncular arası ticaret ve pazar (kaynak transferi ve alt hesap istismarı riski).
- Web ve masaüstü istemci (ileride düşünülebilir).
- Klan kuşatma savaşının gerçek zamanlı sürümü.
- Lansmanda iOS: Faz 4'te önce Android TR. iOS, soft launch metriklerine göre gelir.
- NFT, kripto, gerçek parayla ödül.

---

## 15. Kararlar ve açık sorular

**Verilen kararlar (15.12.2026):**
- Devriye: 300 bölüm, hızlı diziliş, 10. bölümde 2x hız, 25. bölümde otomatik savaş (§6.4.1).
- İnşaat: 1 ücretsiz kuyruk, 2. kuyruk ücretli, 3. kuyruk özel koşullarla (§5.5).
- Reklam yok.
- Bina içi istasyonlar var. İstasyon yükseltmeleri ucuz (§5.2.1).
- İlk sürüm tek oyunculu ve çevrimdışı, yalnızca test için. Online kısım sonra gelecek.
- Oyunun adı uluslararası olacak.
- Repo: GitHub'da private.

**Açık sorular:**
1. Tema A, B ya da C mi? (Öneri: A, Kızıl Toz — Kervan Yolu)
2. Uluslararası ad ne olacak? (Öneri: Dust Haven)
3. 3. inşaat kuyruğunun kesin koşulu ne olacak?
