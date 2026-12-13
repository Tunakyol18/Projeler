# Rush E modu — tasarım (2026-12-13)

Dal: `rush-e` (paket-2'den). **Yalnızca kullanıcıya özel**: mağazaya/web'e gitmez, `main`'e birleşmez.

## Niyet
Kalkan bir piyano olsun: oklar *Rush E*'nin melodisine göre gelir, ok kalkana çarpınca o notanın sesi
çalar. Kaçırılan ok = şarkıda eksik nota. Oyuncu şarkıyı blokladıkça kendisi çalar. Saldırı kalıpları
şarkının bölümlerine göre dizilir.

## Hedefler / hedef olmayanlar / anti-hedefler
- Hedef: bloklanan her ok, melodinin o notasını blok anında çalar; şarkı baştan sona (~136 sn) tek parça oynanır.
- Hedef: oklar şarkı saatine bağlı (kare düşse bile kaymaz; bkz. BeatShield `RitimAkisi`).
- Hedef olmayan: Rush E'deki her notayı ok yapmak (insan hızını aşar), mağaza/yayın, çekirdek skin'leri.
- Anti-hedef: ana oyunun/modların bozulması; telifli ses/MIDI dosyalarının depoya ya da yayına girmesi.

## Kaynak veri (rush_e_real.mid, 240 PPQ, 2159 tempo değişimi, ~136,5 sn)
| Kanal (parça) | Rol |
|---|---|
| 2 | **Ana melodi** (ok kaynağı); 0. sn'den, Mi 64 tekrarı → hızlanma → oktavlar |
| 1 | Sol el / bas, 14. sn'den |
| 3–7 | Eşlik katmanları (60–90. sn'den) |
| 8–10 | velocity ≤ 17 hayalet notalar (100. sn'den) → atlanır |
| 11–12 | Kaos katmanı (120–140. sn'de 10 sn'de 8–12 bin nota) → yalnızca kısık arka plan |
Kanal 2'deki 0–127 uç notalar (süpürmeler) okla eşlenmez, hayalet melodide kalır.

## Yaklaşımlar
1. **Notalar yalnız blokta çalar (seçildi).** Eşlik sürekli çalar; ok olan melodi notası blokla çalar;
   ok olmayan melodi notaları kısık "hayalet" akışta çalar. Bedel: önceden ses üretmek gerekir.
2. Şarkı kayıttan çalar, oklar yalnız işaret. Elendi: blok bir şey çalmaz, istek bu değil.
3. Mevcut `Muzik.blok_notasi()` listesini MIDI'yle değiştirmek. Elendi: ok zamanı ile nota uyumsuz.

## Tasarım (kullanıcının kararları + benim kararlarım)
**Veri hattı (benim kararım):** `araclar/rush_e_uret.py` (numpy/scipy/soundfile; MIDI'yi standart
kütüphaneyle ayrıştırır) şunları üretir, hepsi **gitignore'da**:
- `rush_e/harita.json`: ok olayları `{zaman, nota, yon, bolum}` + bölüm sınırları.
- `rush_e/eslik.ogg` (kanal 1, 3–7, 11 kısık), `rush_e/hayalet.ogg` (kanal 2'nin ok olmayan notaları, kısık),
  `rush_e/nota_<midi>.ogg` (ok olan perdeler, yaklaşık 40 dosya; basit piyano sentezi: toplamsal tonlar +
  üstel sönüm).
Oyun yalnızca dosyaları çalar (`pitch_scale` yok), ses her cihazda aynı kalır.

**Ok seçimi (builder ayarlar):** kanal 2 notalarından vurgular seçilir; en kısa ok aralığı bölüme göre
(ilk bölüm ≈ 0,3 sn → finalde daha sıkı), aynı perde art arda gelirse seyreltilir. Yön, melodinin perde
hareketine göre (yukarı/aşağı/aynı → ± adım) kalıbından türer; ani yön sıçraması ters yön kuralıyla sınırlı.

**Bölümler → saldırı (benim önerim, builder oturtur):** 0–60 sn tek tek oklar (Mi tekrarı = tek yöne
seri); 60–90 sn mevcut kalıplardan Kuşatma / Ping-Pong benzeri çiftler; 90–136 sn Fırtına-yoğunluğu,
kaos katmanı arka plan olur, ok yok. Bölüm adı kart olarak görünür (mevcut `saldiri_basladi`).

**Akış:** yeni `RushEAkisi` (`ilerle(delta, t) → olaylar`), `OkUretici`'nin arayüzüyle uyumlu; zaman
şarkı oynatıcısının duyulan konumundan (gecikme telafili) gelir. Haritaya başta 2 sn boşluk eklenir:
şarkı gecikmeli başlar, ilk okun uçuş süresi taşmaz. Ölüm → müzik durur, mevcut bitiş ekranı; şarkı
sonu → zafer akışı; Tekrar → baştan.

**Giriş (benim kararım):** ana menüde yalnızca bu dalda görünen "Rush E" düğmesi; metinler `tr()` ile.
Ayar sayıları tek yerde (`RushE` sabitleri). Renkler tema'dan.

## Yapılmayacak
- `main`'e birleştirme, web/Play yayını, dosyaların commit'e girmesi. Commit/push yalnızca kullanıcı isterse.

## Builder'a kalanlar
Piyano tınısı, vurgu seçim eşikleri, yön kalıbının tam kuralı, bölüm→saldırı eşlemesi, zafer/bitiş ekranı
metinleri, testler (`test_rush_e`: harita sıralı, asgari boşluk, geçerli yön; duman testi).
