TheShield (Godot 4.7) projesindesin. Önce CLAUDE.md'yi ve docs/superpowers/plans/2026-12-14-uzun-oyun-taslak.md
(madde 2, Bumerang) dosyalarını oku. `uzun-oyun` dalındasın (`git branch --show-current` ile doğrula);
dal değiştirme, commit atma, push yapma.

## Görev: BUMERANG saldırısının kalıbını baştan yaz (kullanıcı tabletde oynadı, beğenmedi)

Kullanıcı geri bildirimi (2026-12-15): "Durmaması lazım, kesintisiz bir bumerang deneyimi olmalı. Geriye
gidişi güzel, duruşu hoş değil. Arkadan 2 tane hızlı gelme olayı da hoş değil."

Kalanlar (dokunma): 5a ok döngüsü, 5c rüzgar görüntüsü, soluk sarı görünümü, saldırı adı/çevirisi, `"giris": 250.0`.

### 1. Ok: bekleme yok
- Bumerang kalkana çarpınca geri seker, **yavaşlayarak kavis/ivmeyle döner ve kesintisiz geri gelir.**
  Görünür duraklama yok. Sekme + dönüş noktası **tek bir sabit süre** (`Bumerang.DONUS_GECIKMESI`, şimdiki
  ~1 sn civarı; gerekirse ayarla) ve **her bumerang için aynı**: ritim bu doğal süreye göre kurulur.
- Bir önceki adımdaki **ok başına dönüş gecikmesi** (`donus_gecikmesi`, `SEKME_AZAMI_SURE` ve bekleme) ile
  **hızlı düz oklar** (`HIZLI_SURE_CARPANI`, `HIZLI_ARASI`, `TUR1/TUR2` sabitleri) kaldırılır; artık
  kullanılmayan kod ve testleri temizle.
- Hareket kare hızından bağımsız ve kesin (5a kuralı aynen).
- Dönüş yavaşlığı (`DONUS_SURE_CARPANI` 1.35) "birazcık" olsun; okunabilirlik için gerekirse 1.1–1.25.

### 2. Sarı dürüst
Sollayan ok kalmadığı için **yalancı sarı kapatılır** (BUMERANG tanımında `"yalanci_sari"` yok). Sarı her
zaman gerçekten önce varacak oktadır. 5b'deki soluk sarı (SEKIYOR durumundaki bumeranglar) aynen kalır.

### 3. Üç figür
Saldırı her gelişinde figürlerden oluşur (B = bumerang, düz = normal ok; kenarlar başlangıç kenarına göre
göreli, saat/ters yönü rastgele):
- **A – Çağrı/cevap:** `yan1(B) → yan2(düz) → yan1(B döner)`, sonra sıradaki kenarda tekrar. Bumerang
  yoldayken araya başka kenardan bir normal ok girer. (ör. sağ B → alt → sağ dönüş → sol B → üst → sol dönüş)
- **B – Örgü:** karşılıklı iki bumerang: `X(B1) → karşı(B2) → X(B1 döner) → karşı(B2 döner)`, sonra eksen
  değişir (diğer iki kenar). Biri giderken öbürü gelir; kalkan iki yan arasında sallanır.
- **C – Yankı:** aynı kenardan peş peşe iki bumerang: `X(B1) → X(B2) → X(B1 döner) → X(B2 döner)`.

Kurallar:
- **250–500:** her gelişte A, B ya da C'den **biri** (rastgele), tek figür.
- **500+:** 2–3 figür art arda zincirlenir (sıra, başlangıç kenarları rastgele); `"cesitli_den"` /
  `Saldiri.varyant()` yapısıyla.
- Zamanlama bumerangın sabit dönüş süresinden hesaplanır: dönüş, aradaki okla adillik sınırlarını
  (`Saldiri.ASGARI_FARKLI_YON`, `ASGARI_AYNI_YON`, `gereken_gecikme`) **asla** ihlal etmemeli. Gerekirse
  figürün ara okunu/ikinci bumerangını kaydır; çakışan varışlar olmasın. Figürler arası kısa nefes payı.
- Ritim öğrenilebilir olmalı: aynı figür aynı hızda hep aynı hissi versin.
- Tüm ritim sayıları (`bumerang.gd` ya da `saldirilar.gd` başında) okunur sabitler.
- Bekleyen/dönen bumerang varken saldırı bitmiş sayılmaz (mevcut düzenek).

### Testler (önce kırmızı; eski 5d kalıp testlerini yenileriyle değiştir)
- Hiçbir bumerangda görünür duraklama yok: SEKIYOR'dan DONUYOR'a geçiş, sabit süre içinde; arada hızın sıfır
  kaldığı bir zaman aralığı yok (birkaç fps'te).
- 250–500: bir gelişte tek figür; çok tohumda A, B, C'nin üçü de görülür; her figürün kenar sırası tarife uyar.
- 500+: 2–3 figür zincir; kurallar yine geçerli.
- Hiçbir iki varış adillik sınırını ihlal etmez (çok tohum, 30/60 fps).
- Sarı dürüst: her an sarı, gerçekten ilk varacak okta.
- Kusursuz bot saldırıyı ölmeden bitirir; skor = 2 × bumerang + düz ok sayısı.
- Mevcut testler (5a/5b/5c, diğer saldırılar) geçer.

Doğrulama (godot = `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`):
- Çalışırken: `"<godot>" --headless --path . --script res://testler/calistir.gd -- test_bumerang test_saldiri test_akis`
- Sonda bir kez: tam koşu → `TUMU GECTI`; sırayla `duman_oyun.gd` → `DUMAN GECTI`, `duman_durum.gd` → `DUMAN DURUM GECTI`.

Bitince: kısa özet, her figürün zaman çizelgesi (saniye saniye), `docs/PLAN.md` → "İlerleme"ye bir satır,
ve `docs/superpowers/plans/2026-12-14-uzun-oyun-taslak.md` madde 2'deki kalıp tablosunu yeni figürlerle güncelle
(eski "2 hızlı ok" kalıbının üstünü çiz).
