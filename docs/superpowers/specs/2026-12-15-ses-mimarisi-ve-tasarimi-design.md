# TheShield — Ses Mimarisi ve Yeni Müzik/SFX Tasarımı

**Tarih:** 2026-12-15  
**Durum:** Onaylandı (2026-12-15)  
**İlgili beceriler:** `audio-design`, `godot-audio`, `ui-sound-design`

---

## 1. Amaç ve Neden

TheShield'in mevcut ses sistemi zamanla parça parça büyüdü ve bugün kulağa tutarsız gelen yapısal sorunlar taşıyor:

1. **Tek kanallı (Master) miksaj:** `default_bus_layout.tres` içinde yalnızca `Master` bus'ı var. Müzik, oyun içi SFX ve arayüz sesleri birbirinden ayrılmıyor; menü/mağaza/kırılma/kıl payı kısmaları `autoload/ses.gd` içinde manuel `volume_db` çarpımları ve tween'lerle yapılıyor.
2. **Çekirdek arka plan müzikleri:** Yalnızca `kalp` çekirdeği gerçek bir ritmik nabız ve sıcak analog armoniye sahip (ayrıca `ses.gd`'de yalnızca `kalp`'e `+9 dB` ek kazanç verilmiş). Diğer 6 çekirdek (`kristal`, `alev`, `reaktor`, `nova`, `hilal`, `inci`) müzikten çok statik ambiyans/gürültü gibi hissediliyor.
3. **Ok blok sesleri:** Bazı okların tınıları birbirine çok benziyor; özellikle **alev topu (`alev`)** oku tatmin edici, vurucu bir karaktere sahip değil.
4. **Kalkan hareketi sesi yok:** Hızlı kaydırmada dokunsal geri bildirim eksik; özellikle nadir/özel kalkanların kendi imza hareket sesine sahip olması isteniyor.
5. **Kıl payı ve seri sesleri:** `kil_payi` 250 ms ters zil kabarmasıyla başladığı için asıl darbe tepkiden 250 ms geç geliyor. `seri_basamak_*` sesleri her basamakta `+1 yarım ton` kromatik kaydığı için doğal La minör olan müzik ve blok notalarıyla ton dışı çatışma yaratıyor.
6. **Arayüz (UI) sesleri zayıf:** Görev toplama (`topla_*`) dışında neredeyse tüm buton ve etkileşimler tek bir `tik.ogg` dosyasını paylaşıyor.

**Hedefimiz:** TheShield'e özgü, tutarlı bir Godot 4.7 ses mimarisi kurmak; çekirdek müziklerini, ok seslerini, kalkan hareketini, kıl payı/seri efektlerini ve arayüz seslerini tarayıcıda dinleyip onaylayarak baştan tasarlamak.

---

## 2. Hedefler, Hedef Olmayanlar ve Anti-Hedefler

### Hedefler
- **Temiz bus mimarisi:** `Master ← MusicDuck ← Music`, `SFX`, `UI` kanallarıyla net ayrım; `Master`'da `-1.0 dBTP` `AudioEffectHardLimiter`.
- **Sıfır kaymalı dikey adaptif müzik:** Godot 4.7 `AudioStreamSynchronized` ile 4 hız kademesinin (Kademe 1→4) faz kayması olmadan yumuşak açılıp kapanması.
- **Tutarlı loudness (mobil hedefi):** Tüm çekirdek müzikleri, ok notaları ve efektlerin **-18 LUFS (±2 LUFS)** ve **≤ -1.0 dBTP** hedefine kalibre edilmesi (`kalp: +9 dB` gibi elle yamaların kaldırılması).
- **7 özgün, ritmik çekirdek müziği:** `kalp` referans alınarak her çekirdeğin kendi nabzı, bası ve armonik kimliği olan müzikal parçaya dönüşmesi.
- **Ayrıştırılmış ok sesleri + yeni `alev` oku:** 12+ ok ses ailesinin tınısal olarak net ayrışması ve `alev` topunun vurucu, sıcak bir karakter kazanması.
- **Kalkan hareket sesi:** Tüm kalkanlar için çok hafif, yormayan varsayılan dönüş fısıltısı + seçili nadir kalkanlara özgün hareket sesleri (`AudioStreamRandomizer` ile tekrar kırıcı varyasyon).
- **Anlık kıl payı ve ton içi seri sesleri:** 0 ms darbeli `kil_payi`, doğal La minör uyumlu `seri_basamak` ve temiz `katman`/`kirilma` sesleri.
- **Eksiksiz UI ses ailesi:** Buton, sekme, toggle, kaydırıcı, satın alma, kilitli/hata ve ekran geçişi için tutarlı ses dili.
- **Dinle-Onayla-Üret akışı:** Her yeni ses paketi oyuna girmeden önce tek sayfalık HTML Web Audio önizlemesinde canlı dinlenip onaylanır.

### Hedef Olmayanlar
- Harici lisanslı/hazır `.wav`/`.mp3` kütüphanesi satın almak veya eklemek (tüm sesler kodla sentezlenip `.ogg` olarak üretilir).
- Konumsal 2D/3D ses (`AudioStreamPlayer2D`) — arena ekran merkezinde simetrik olduğu için tüm sesler konumsal olmayan `AudioStreamPlayer` olarak kalır.
- Bitiş ekranı müziklerinin (`kaybetme_dongusu`, `bitis_rekor`, `bitis_yakin`, `bitis_erken`) bestesini değiştirmek (yalnızca yeni `Music` bus'ına yönlendirilir ve loudness dengesi kontrol edilir).
- Oyun içi anların (`ayna_ac`, `ayna_kir`, `hak`, `olum`, `girdap`, `kart`, `kademe`, `rekor`, `ping`, `pong`, `sayim`, `sayim_son`) tamamını sıfırdan bestelemek (bus yönlendirmesi ve seviye dengesi yapılır; yalnızca gerekirse ince ayar).

### Anti-Hedefler
- Hızlı kaydırmada (saniyede 4–6 dönüş) kulağı yoran veya blok notalarını bastıran yüksek kalkan hareket sesi.
- Blok notalarının frekans bandını (500 Hz–2.5 kHz) doldurup melodiyi boğan kalabalık arka plan müziği.
- Müzikle ton dışı (kromatik) çatışan seri veya arayüz sesleri.
- `Music` bus'ına doğrudan ducking tween'i basarak oyuncunun ayarladığı müzik ses düzeyini ezmek.
- Mobil hoparlörde (Poco Pad ve telefon) kırpma (clipping) veya pompalama (pumping) yapan miks.

---

## 3. Kısıtlar

- **Motor:** Godot 4.7.2 (`GL Compatibility`), GDScript 2.0 (statik tipleme, Türkçe adlandırma).
- **Platform:** Android (ana test cihazı Poco Pad + telefonlar) ve Web export uyumluluğu.
- **Varlık üretimi:** Tüm oyun içi sesler `araclar/` altındaki deterministik Python sentez betikleriyle `.ogg` (44.1 kHz) olarak üretilir; yeni `.ogg` sonrası `--headless --path . --import` çalıştırılır.
- **Tonal birlik:** Doğal La minör (`A, B, C, D, E, F, G`; `Am–F–C–G` döngüsü) ve `KALKAN_MOTIFI = [64, 69, 71, 72]` (Mi–La–Si–Do) korunur.
- **Doğrulama:** `godot-audio` skill'indeki `check_audio_buses.gd`, `testler/calistir.gd`, `duman_oyun.gd`, `duman_durum.gd` ve `araclar/ses_uret.py --denetle` her pakette temiz geçmelidir.

---

## 4. Değerlendirilen Yaklaşımlar

| Yaklaşım | Özet | Artı | Eksi |
|---|---|---|---|
| **A) Önce Bus Mimarisi + HTML Dinleme Atölyesi, Sonra 4 Aşamalı Paket** ✅ *(Seçildi)* | Önce Godot bus ve oynatıcı altyapısı kurulur; her ses paketi tarayıcıda canlı dinlenip onaylandıktan sonra Python üreticisine ve oyuna aktarılır. | Körlemesine ses üretilmez; her paket kulağa göre rafine edilir; oyun her adımda çalışır ve testler yeşil kalır. | Paketler arasında 3–4 kısa dinleme/onay turu gerekir. |
| B) Tek Seferde Tam Yeniden Üretim (Big-Bang) | Mimari + tüm sesler tek planda üretilip oyuna gömülür, sonunda tablette topluca denenir. | Başta ara onay yok. | Beğenilmeyen sesleri büyük paketin içinden ayıklamak maliyetli. |
| C) Hibrit (OGG Müzik + Godot `AudioStreamGenerator` Gerçek Zamanlı SFX) | Müzik `.ogg`, UI/kalkan/kıl payı gerçek zamanlı sentezlenir. | Daha az `.ogg` dosyası. | Android/Web'de ek CPU/tampon gecikmesi riski; deterministik `.ogg` test hattıyla çelişir. |

---

## 5. Ses Mimarisi (`audio-design` + `godot-audio`)

### 5.1 Bus Düzeni (`default_bus_layout.tres`)

```
Music ──► MusicDuck ──► Master [AudioEffectHardLimiter: -1.0 dB]
SFX   ────────────────► Master
UI    ────────────────► Master
```

- **`Master` (index 0):** Son çıkış. Üzerinde yalnızca güvenlik ağı olarak `AudioEffectHardLimiter` (`ceiling_db = -1.0`) bulunur. Eski agresif `AudioEffectCompressor` kaldırılır (miks headroom'u doğru kurulunca kompresöre gerek kalmaz; gereksiz pompalama engellenir).
- **`MusicDuck` → `Master`:** Menü kısılması (`MENU_PAD_DB`), mağaza sekme seviyesi (`MAGAZA_CEKIRDEK_DB` / `MAGAZA_OK_DB`), seri kırılması (`-10 dB`, 0.7 sn dönüş) ve kıl payı (`-9 dB`, 0.51 sn dönüş) yalnızca bu bus'ta tween'lenir. Oyuncunun `Music` kaydırıcısına asla dokunmaz.
- **`Music` → `MusicDuck`:** Çekirdek arka plan müziği oynatıcıları ve bitiş ekranı müziği (`_kaybetme`).
- **`SFX` → `Master`:** Blok notaları, seri katman/basamak/kırılma/kıl payı, kalkan hareketi, oyun içi anlar (`ANLAR`).
- **`UI` → `Master`:** Tüm arayüz sesleri (`tik_*`, `sekme`, `toggle_*`, `kaydirici`, `onay_satin_al`, `hata_kilit`, `gecis`, `bolum_sonu`, `topla_*`, `cubuk_tiki`).

### 5.2 Kaydırıcı → Desibel ve Ayarlar Ekranı

- Tüm bus seviyeleri şu standart fonksiyonla ayarlanır:
  ```gdscript
  func _bus_duzeyi_uygula(bus_adi: StringName, deger01: float) -> void:
      var idx: int = AudioServer.get_bus_index(bus_adi)
      if idx == -1:
          push_error("Ses bus'ı bulunamadı: %s" % bus_adi)
          return
      var g: float = clampf(deger01, 0.0, 1.0)
      AudioServer.set_bus_mute(idx, g <= 0.0)
      if g > 0.0:
          AudioServer.set_bus_volume_linear(idx, g * g)
  ```
- **Ayarlar ekranı (Kullanıcı kararı):** Mevcut tek `Ses Düzeyi` + `Arka Tını` yerine iki ayrı kaydırıcı sunulur: **Müzik** (`Music` bus'ı) ve **Efekt** (`SFX` + `UI` bus'ları). Mevcut **Ses Açık/Kapalı** düğmesi tüm sesi susturan ana düğme (`Master` mute) olarak kalır. Eski `ayarlar.cfg` kayıtları geriye dönük uyumlu okunur (`muzik_duzeyi` yoksa `ses_duzeyi` × (`1.0` if `arka_tini` else `0.0`); `efekt_duzeyi` yoksa `ses_duzeyi`).

### 5.3 Adaptif Çekirdek Müziği (`AudioStreamSynchronized`)

- Her çekirdeğin 4 hız kademesi, 16.000 sn (120 BPM, 8 ölçü × 4 vuruş) uzunluğunda 4 dikey katman (stem) olarak üretilir:
  - Katman 0 (`katman_1.ogg`): Temel ritmik nabız + sıcak armoni tabanı (Kademe 1).
  - Katman 1 (`katman_2.ogg`): Bas çizgisi + hafif perküsyon dokusu (Kademe 2'de eklenir).
  - Katman 2 (`katman_3.ogg`): Armonik hareket / arpej / dinamik filtre enerjisi (Kademe 3'te eklenir).
  - Katman 3 (`katman_4.ogg`): Üst enerji + ritmik vurgu katmanı (Kademe 4'te eklenir).
- Tek bir `AudioStreamPlayer` içindeki `AudioStreamSynchronized` 4 akışı aynı örnekte (sample-aligned) başlatır; hız kademesi değiştiğinde `set_sync_stream_volume(i, hedef_db)` 0.8 sn'de tween'lenir.
- **Toplamsal (additive) ve tamamlayıcı katman modeli *(Ajanın kararı)*:** Kademe `k` iken `0..k-1` katmanları `0.0 dB`, diğerleri `-80.0 dB` olur. Üst katmanlar alt katmanla ritmik çakışma yapmaz, onu tamamlar (ör. `kalp` Kademe 1'de `0.0 sn` vuruşları varken Kademe 3 ara `0.5 sn` vuruşlarını ekler; üst üste binince temiz çift tempo oluşur). Birleşik loudness Kademe 1'de `-24 LUFS`'tan Kademe 4'te `-20 LUFS`'a kontrollü yükselir (ortalama ~`-22 LUFS`).
- Çekirdek değişiminde (ör. Mağaza önizlemesi) 2 `AudioStreamPlayer` arasında 1.0 sn çapraz geçiş yapılır.
- *Not:* Ogg Vorbis dosyalarının `.import` dosyalarında `loop=true` ayarlıdır; ayrıca `AudioStreamOggVorbis.bpm = 120.0`, `bar_beats = 4` meta verisi set edilebilir (ileride vuruş senkronlu görsel efektler için hazır temel).

### 5.4 Tekrarlı SFX Varyasyonu (`AudioStreamRandomizer`)

- Kalkan hareketi oynatıcısı (`bus = &"SFX"`, `max_polyphony = 4`) ve UI buton/kaydırıcı oynatıcısı (`bus = &"UI"`, `max_polyphony = 4`) `AudioStreamRandomizer` kullanır:
  - Kalkan hareketi *(Ajanın kararı)*: Her kalkan sesi için **3 mikro varyasyon** (`<ad>_1..3.ogg`) üretilip `AudioStreamRandomizer`'a eklenir (`random_pitch_semitones = 0.6`, `random_volume_offset_db = 1.2`, ardışık tekrar engelli).
  - UI tıkı: `random_pitch_semitones = 0.35`, `random_volume_offset_db = 0.8`.
- `MENU_NOTA_DB` (`-8 dB`) kısıklığı *(Ajanın kararı)* yalnızca menü demosundaki blok notalarına uygulanır; kendi `-22..-20 LUFS` hedefine kalibre edilen `UI` bus'ına uygulanmaz.
- Blok notaları müzikal perdeyi korumak zorunda olduğu için `AudioStreamRandomizer` pitch kaydırması blok notalarına **uygulanmaz** (yalnızca mevcut 24'lü havuz `SFX` bus'ına yönlendirilir).

### 5.5 Loudness ve Headroom Kalibrasyonu

- Hedef: Oyun içi ortalama **-18 LUFS (±2 LUFS)**, True Peak **≤ -1.0 dBTP**.
- Bağıl seviye bütçesi (referans: tam ses düzeyinde):
  - `Music` (çekirdek döngüsü): yaklaşık **-22 LUFS** (blok notalarına net alan bırakır).
  - `SFX` — Blok notaları: **-16 LUFS** (ana odak, net ve müzikal).
  - `SFX` — Kıl payı / Seri / Anlar: **-15 .. -17 LUFS** (kısa, vurgulu).
  - `SFX` — Kalkan hareketi: **-32 .. -30 LUFS** (~`-16..-18 dB` göreceli, hissedilir ama asla bastırmaz).
  - `UI`: **-22 .. -20 LUFS** (nazik, temiz, baskın değil).

---

## 6. Yeni Müzik ve SFX Tasarım Planı (4 Aşamalı Paket)

Her ses paketi, `ui-sound-design` akışına uygun olarak **Tarifle → HTML Önizleme Üret → Dinle & Rafine Et → Python Üreticiye Aktar → Oyunda Doğrula** döngüsüyle uygulanır.

### Paket 1 — Bus Mimarisi + UI Ses Ailesi + Kalkan Hareketi + Kıl Payı & Seri

#### 1A. UI Ses Ailesi (`sesler/arayuz/`, `bus = &"UI"`)
| Ses Adı | Tetikleyici | Süre | Karakter & Sentez Özeti |
|---|---|---|---|
| `tik_ana` | Oyna, Devam, Yeniden Başla | 35–45 ms | Doygun, temiz dokunsal tık (kısa bandpass gürültü + 650→280 Hz yumuşak sinüs gövde) |
| `tik_ikincil` | Geri, Ayarlar, küçük butonlar | 20–30 ms | Daha hafif, ince tık (yüksek bandpass + kısa 900 Hz sinüs) |
| `sekme` | Mağaza / Bölümler sekme değişimi | 60–80 ms | Yumuşak hava-kayma + hafif ton dokunuşu |
| `toggle_ac` | Ayar açma | 90–110 ms | Yükselen perde süpürmesi (La minör uyumlu: E5→A5, yumuşak üçgen/sinüs) |
| `toggle_kapa` | Ayar kapatma | 90–110 ms | Alçalan perde süpürmesi (A5→E5, daha koyu filtre) |
| `kaydirici` | Ses kaydırıcısı adımı | 15–20 ms | Mikro ahşap/cam tık, çok kısık (`0.08` kazanç) |
| `onay_satin_al` | Skin satın alma / başarı onayı | 260–340 ms | Parlak yükselen La majör/minör çift nota + hafif çan parıltısı |
| `hata_kilit` | Yetersiz bakiye / kilitli bölüm | 180–240 ms | İki kısa alçalan mat darbe (rahatsız edici buzzer değil, tok "kapalı" hissi) |
| `panel_gecis` | Ayarlar / Mağaza / Bölümler açılış-kapanış | 180–240 ms | Yumuşak bant-geçirenli gürültü süpürmesi (whoosh) |

*(Mevcut `topla_1..8`, `topla_son`, `topla_patla`, `topla_firlat` ve `bolum_sonu` korunup `UI` bus'ına yönlendirilir. Koşu başlangıcındaki 1.6 sn'lik müzikal `gecis` kabarması *(Ajanın kararı)* `oyun.gd` içinde aynen korunur ve `SFX` bus'ında çalar.)*

#### 1B. Kalkan Hareketi Sesleri (`sesler/kalkan/`, `bus = &"SFX"`)
Kalkan **yalnızca oyuncu yön değiştirdiğinde** çalar *(Ajanın kararı: ana menü demosunda sessizdir; Mağaza → Kalkanlar sekmesinde karta dokununca `Ses.kalkan_onizle(skin)` ile dinlenebilir)*. Aynı yöne tekrar kaydırmada çalmaz. Her biri `AudioStreamRandomizer` için 3 mikro varyasyon (`_1..3.ogg`) olarak üretilir:
- **Varsayılan (`varsayilan_1..3.ogg`):** 35 ms yumuşak yüksek-geçirenli hava fısıltısı + mikro mekanik tık. (`kalp`, `tel`, `sarmasik`, `reaktor`, `nova`, `hilal`, `kanat` kullanır.)
- **Nadir / Özel Kalkanlar (5 adet — Kullanıcı kararı):**
  - `katana_1..3.ogg`: 45 ms ince metalik kılıç çekme/kesme ıslığı (dar bant 3.2–5.5 kHz metalik sürtünme).
  - `simsek_1..3.ogg`: 30 ms tiz mikro statik kıvılcım çıtırtısı.
  - `alev_1..3.ogg`: 45 ms sıcak, kısa alev savurma nefesi (alt-orta 350–1100 Hz bant süpürme).
  - `kristal_1..3.ogg`: 40 ms ince cam/kristal tınlama fısıltısı (yüksek saf sinüs harmonik dokunuşu).
  - `patron_1..3.ogg`: 45 ms tok, ağır, prestijli mekanik kilit/dönüş sesi.

#### 1C. Kıl Payı ve Seri Sesleri (`sesler/katman/`, `bus = &"SFX"`)
- **`kil_payi.ogg` (Yeniden Tasarım):** 250 ms gecikmeli ters zil kaldırılır. **0. milisaniyede** keskin bir parry/kalkan darbesi (85→40 Hz tok alt vuruş + berrak metalik C7/A6 çınlama) vurur; ardından 0.45 sn slow-mo boyunca nefes gibi uzayan parlak, kontrollü bir kuyruk bırakır. Eş zamanlı `MusicDuck` `-9 dB` kısılıp 0.51 sn'de geri açılır.
- **`seri_basamak_1..5.ogg` (Yeniden Tasarım):** Kromatik `+1 yarım ton` kayma kaldırılır. Doğal La minör pentatonik basamaklarla (`A4 → C5 → D5 → E5 → G5`) yükselen, `KALKAN_MOTIFI` karakterini taşıyan temiz 2 notalı motif + tablette duyulan 65 Hz tok gövde darbesi.
- **`katman_1..3.ogg` ve `kirilma.ogg`:** Aynı sıcak ve berrak ses dilinde cilalanır; `kirilma` kaba testere çatlaması yerine temiz, anlaşılır bir enerji düşüşü (alçalan filtreli synth + kısa cam/hava boşalması) olur + `MusicDuck` `-10 dB` kısılma.

### Paket 2 — 7 Çekirdek Arka Plan Müziği (`sesler/cekirdek/<ad>/katman_1..4.ogg`, `bus = &"Music"`)

Her çekirdek 120 BPM, 16.000 sn (8 ölçü × 4/4), doğal La minör, 4 dikey katmanlı (`AudioStreamSynchronized`) ve blok notalarına orta-üst bantta alan bırakan gerçek enstrümantal parçadır:

| Çekirdek | Müzikal Kimlik | Kademe 1 (Nabız) | Kademe 2 (+Bas/Ritim) | Kademe 3 (+Hareket) | Kademe 4 (+Enerji) |
|---|---|---|---|---|---|
| **`kalp`** *(Referans)* | Organik nabız + kadife analog | Sıcak analog pad + 1 sn lub-dub | Derin 55 Hz alt bas + yumuşak darbe | Çift tempo kalp atışı + filtre açılımı | Dolgun analog parlaklık + ince ritmik vurgu |
| **`kristal`** | Cam marimba / buz arpeji | Berrak cam-çan akor nabzı | Yuvarlak sub-sinüs bas + ince buz klik | 8'lik cam marimba arpeji | Üst oktav kristal parıltısı + keskin nabız |
| **`alev`** | Kabile / taiko ritmi + sıcak bas | Derin sıcak davul nabzı + koyu beşli | Doyumlu analog bas yürüyüşü | Ritmik orta vurmalı + sıcak armonik açılım | Çift darbeli ateş enerjisi + hafif köz dokusu |
| **`reaktor`** | Synthwave / endüstriyel pulse | Temiz elektronik kick nabzı + karanlık drone | 16'lık analog synth bas çizgisi | Rezonanslı filtre hareketi + beşli synth | Enerjik 16'lık hi-hat/pulse + parlak plazma |
| **`nova`** | Sidechain uzay-synth korosu | Nefes alan (pompalı) kozmik koro pad | Derin uzay sub-bas + yumuşak nabız | Yavaş yükselen yıldız arpeji | Parlak üst koro formantı + geniş ritmik atış |
| **`hilal`** | Gece lo-fi / dingin elektronika | Yumuşak gece nabzı + sıcak Rhodes akor | Derin, dingin bas çizgisi | Minimalist gece arpeji + hafif fırça ritim | Dolgun armonik nefes + berrak üst vurgu |
| **`inci`** | Zarif arp / çelesta nabzı | İnce arp akor nabzı + sıcak yaylı taban | Yumuşak bas + su-damlası perküsyon | Akıcı 8'lik arp/çelesta hareketi | Parlak inci harmonikleri + zarif ritmik hız |

*(Not: `prizma → kristal`, `gozcu → hilal`, `karadelik → nova` eşlemeleri şimdilik korunur.)*

### Paket 3 — Ok Blok Sesleri (`sesler/oklar/<ad>/`, `bus = &"SFX"`)

- Tüm 12 ok ses ailesinin (`kalp`, `su`, `sonik`, `glitch`, `karadelik`, `gunes`, `diken`, `alev`, `kristal`, `reaktor`, `nova`, `hilal`) atak, gövde ve harmonik profilleri birbirinden net ayrılacak şekilde yeniden dengelenir (birbirine benzeyen çiftler ayrıştırılır; `igne` için gerekirse `kalp`'ten ayrı keskin metalik iğne tınısı açılır).
- **`alev` (Alev Topu — Öncelikli Yeniden Tasarım):**
  - 0–15 ms: Sıcak, tok köz/ateş patlaması atağı (alt-orta gürültü darbesi + hızlı aşağı inen 180→90 Hz gövde darbesi).
  - Gövde: Doyumlu, hafif sıcak overdrive'lı analog pirinç/üçgen-testere karışımı (notası tertemiz duyulur, kademe 1→4'te parlaklık ve tokluk artar).
  - Kuyruk: Çok kısa (60–90 ms) sıcak alev nefesi — boğuk veya ince cılız değil, "ateş topunu kalkanla söndürüp sektirme" hissi verir.

### Paket 4 — Mobil Miksaj Kalibrasyonu ve Doğrulama

- `araclar/ses_olc.py` güncellenir: tüm `.ogg` dosyaları ve simüle edilen tam koşu miksi (müzik + blok + kalkan + kıl payı) için **BS.1770 integrated loudness (-18 LUFS ±2)** ve **True Peak (≤ -1.0 dBTP)** ölçümü raporlar.
- `godot-audio` skill'indeki `assets/check_audio_buses.gd` headless çalıştırılarak tüm `bus = ...` ve `get_bus_index(...)` referanslarının `default_bus_layout.tres` ile birebir uyuştuğu doğrulanır.
- `testler/calistir.gd`, `duman_oyun.gd`, `duman_durum.gd` ve Poco Pad üzerinde gerçek dinleme testi yapılır.

---

## 7. HTML Dinleme Atölyesi (`ui-sound-design`)

Her ses paketi için `build/ses_deneme/` altında sıfır bağımlılıklı, tarayıcıda açılan tek sayfalık önizleme araçları hazırlanır:
1. `build/ses_deneme/paket1_ui_kalkan_seri.html` — UI ailesi, varsayılan + 5 nadir kalkan hareketi, yeni `kil_payi` ve La minör `seri_basamak`/`katman`/`kirilma`.
2. `build/ses_deneme/paket2_cekirdek_muzikleri.html` — 7 çekirdeğin Kademe 1↔4 canlı katman açma/kapama geçişi + üzerine tıklayarak blok notası çalma testi.
3. `build/ses_deneme/paket3_ok_sesleri.html` — `alev` topu varyasyonları + 12 okun yan yana melodi ve tek nota karşılaştırması.

Her önizleme `AudioContext` tekil (singleton) örneği, kullanıcı etkileşimiyle başlatma, `0.001` üstel sönüm kuralı ve WAV indirme desteğini taşır.

---

## 8. Uygulayıcıya Kalanlar

- `araclar/` altındaki Python sentez modüllerinin iç fonksiyon ve dosya düzeni (ör. mevcut 5 betiği koruyup sadeleştirmek veya ortak bir `araclar/ses_motoru.py` etrafında toplamak).
- `test_ses.gd` ve `test_ayarlar` testlerinin yeni bus ve kaydırıcı yapısına göre genişletilmesi.
- `ceviri/metinler.csv` içine yeni ayarlar etiketlerinin (ör. `MUZIK_DUZEYI`, `EFEKT_DUZEYI` — eğer ayrı kaydırıcı onaylanırsa) TR + EN eklenmesi ve `--import`.
- Uygulama bittiğinde `docs/PLAN.md` ilerleme bölümünün güncellenmesi.
