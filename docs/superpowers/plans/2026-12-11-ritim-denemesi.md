# Ritim Modu Denemesi (prototip) — Uygulama Planı (2026-12-11)

> **Uygulayıcı için:** Görevleri sırayla uygula; adımlar `- [ ]` kutularıyla izlenir. Commit yapma (Claude inceleyip commit'ler).

**Amaç:** Oyuncunun seçtiği bir şarkıdan (MP3/OGG/WAV) otomatik ok haritası çıkarıp, oklar vuruşun **duyulduğu anda**
çekirdeğe varacak şekilde oynatan, asıl oyuna dokunmayan bir **deneme sahnesi**. Soru: "Bu his tutuyor mu?"

**Mimari:** Şarkı önce baştan sona PCM'e çözülür (`AudioStreamPlayback.mix_audio`; Claude denedi: 16 sn'lik ogg 46 ms'de
çözüldü). Üç bantta (bas / orta / tiz) vuruş başlangıçları (onset) bulunur, tempo tahmin edilip vuruşlar ızgaraya oturtulur,
vuruşlar adillik kurallarıyla yönlü oklara çevrilir. Oyun sahnesi (`oyun.tscn`) olduğu gibi kullanılır: bölüm yolu açılır
ve `uretici.baslat(RitimAkisi)` ile ok kaynağı ritim akışıyla değiştirilir. Akış, müziğin **ses saatine** bakar.

**Teknoloji:** Godot 4.7 GDScript; `AudioStreamMP3/OggVorbis/WAV.load_from_file`, `AudioServer.get_time_since_last_mix()`,
`AudioServer.get_output_latency()`, `AudioStreamWAV.save_to_wav`.

**Kaynak:** Bu plan kendi tasarımını taşır (ayrı spec yok). Arka plan: kullanıcıyla sohbet, 2026-12-11.

## Global Constraints
- Asıl oyuna dokunma: tek istisna Görev 4'teki `oyun.gd` deneme kancası (birkaç satır).
- Yeni dosyalar `deneme/ritim/` altında; test `testler/test_ritim.gd` (TestTemel kalıbı, `calistir.gd` bulur).
- Renkler yalnızca `Tema.renk(...)`; sabit piksel yok (kısa kenara oranla); adlar ve yorumlar Türkçe; LF + UTF-8.
- Deneme sahnesindeki geliştirici yazıları (`Çözümleniyor…`, sayaçlar) **geçicidir, oyuncuya gitmez**: `tr()` kuralından
  muaf, ama sayısı az olsun. Sahne menüden açılmaz.
- Şarkılar **repoya girmez**: `build/ritim/sarkilar/` (`build/` gitignore'da ve `.gdignore`'lu, APK'ya da girmez).
- Tüm deneme sayıları her dosyanın başında tek `const` bloğunda.
- Tam test koşusu yapma: yalnızca `test_ritim` + sonda `duman_oyun` bir kez (oyun.gd kancası bozmadı mı diye).
- Commit yapma.

## Review Focus (Claude sonda bunlara bakacak)
1. **Senkron:** Ok, vuruş zamanında çekirdeğe varıyor mu? Kare gecikmesiyle geç yayılan olayda `sure` düzeltilmiş mi
   (Görev 3 testi `test_akis_gec_kare_varis_kaymaz`).
2. **Duraklat / geri tuşu:** Oyun duraklayınca şarkı da duruyor, devamda kaldığı yerden sürüyor; saat geri gitmiyor.
3. **İlk vuruşlar:** Şarkının ilk 2 saniyesindeki vuruşlar kaybolmuyor (öndeki boşluk saati), oklar ekranda "yarıdan" doğmuyor.
4. **Sessiz / çok kısa / bozuk dosya:** Çökme yok; ekranda anlaşılır hata, `vuruslari_bul` boş dizi döner (`test_sessizlik_vurus_vermez`).
5. **Uzun şarkıda süre:** 4 dakikalık şarkının çözümleme süresi yazdırılıyor; PC'de makul (hedef < 15 sn).

---

### Görev 1: Vuruş bulucu (çözme + onset + tempo)

**Dosyalar:**
- Oluştur: `deneme/ritim/vurus_bulucu.gd` (`class_name VurusBulucu`, yalnızca `static func`)
- Test: `testler/test_ritim.gd`

**Arayüz (sonraki görevler bunları kullanır):**
- `static func dosya_yukle(yol: String) -> AudioStream`: uzantıya göre MP3/OGG/WAV; olmazsa `null`.
- `static func pcm_coz(akis: AudioStream) -> Dictionary`: `{ "ornekler": PackedFloat32Array (mono, -1..1), "hiz": int }`.
  Önce akışta döngüyü kapat (`loop = false`). `instantiate_playback()` + `start(0.0)` + `mix_audio(1.0, 4096)` döngüsü;
  stereo ortalaması alınır. **Kaynak örnek hızı `AudioServer.get_mix_rate()`** (dosyanın hızı değil; başsızda 44100,
  Windows/tablette 48000 olabilir; sabit yazma). Döngü `ceil(get_length() · mix_rate)` karede **veya** boş parça gelince durur
  (döngüsüz akış sonsuza dek sessizlik döndürebilir). Sonra oranla 22050'ye indir (doğrusal ara değer) ve `"hiz": 22050` döndür.
- `static func vuruslari_bul(ornekler: PackedFloat32Array, hiz: int) -> Array[Dictionary]`:
  her öğe `{ "zaman": float (sn), "bant": int (0 bas, 1 orta, 2 tiz), "guc": float (0..1, şarkı içinde normalize) }`, zamana göre sıralı.
- `static func tempo_bul(vuruslar: Array[Dictionary]) -> Dictionary`: `{ "bpm": float, "faz": float (sn) }`; bulunamazsa `bpm = 0.0`.
- `static func izgaraya_oturt(vuruslar: Array[Dictionary], bpm: float, faz: float) -> Array[Dictionary]`.

**Algoritma kararları (uygulayıcının kendi seçemeyeceği kısım):**
- Bantlar tek kutuplu IIR filtrelerle (FFT yok): bas = alçak geçiren 150 Hz; tiz = yüksek geçiren 4000 Hz;
  orta = (ham − bas − tiz). Filtre katsayısı `a = exp(-2π·fc/hiz)`.
- Pencere 1024 örnek, atlama 256 örnek (~11,6 ms). Her pencerede bant enerjisi (kareler ortalaması) → `log(1e-9 + e)`.
- Onset gücü = `max(0, logE[i] − logE[i-1])`.
- Tepe seçimi: `güç[i]` yerel tepe (±3 pencere) VE `güç[i] > ort(±0,5 sn) + K · std(±0,5 sn)`, `K = 1,5`.
  Aynı bantta iki vuruş arası en az 0,10 sn (güçlü olan kalır).
- Mutlak taban: bant enerjisi tüm şarkının en yüksek enerjisinin %1'inden azsa vuruş sayılmaz (sessizlik vurmaz).
- `guc` = o vuruşun onset gücü / şarkıdaki en büyük onset gücü (tüm bantlar).
- Tempo: bas + orta onset gücü zarfının özilintisi (autocorrelation), gecikme aralığı 70–180 BPM; 90–140 BPM'e
  1,2 kat ağırlık. Faz: ızgara noktalarındaki onset gücü toplamını en çok yapan kayma (0..periyot, 5 ms adım).
- Izgara: vuruş, en yakın **yarım vuruş** ızgara noktasına 0,05 sn'den yakınsa o noktaya taşınır; değilse yerinde kalır.
  `bpm = 0` ise dizi değişmeden döner.

- [ ] **Adım 1: Testleri yaz.** Sentetik sinyalleri testin içinde üret (dosya yok), 22050 Hz:
  - `_davul(bpm: float, sure: float) -> PackedFloat32Array`: her vuruşta kick (60 Hz sinüs, 0,12 sn üstel sönüm, genlik 0,8),
    her yarım vuruşun ortasında (offbeat) hi-hat (beyaz gürültü × yüksek geçiren / basit fark filtresi, 0,03 sn, genlik 0,3),
    ilk vuruş 0,5 sn'de. Gürültü için sabit tohumlu `RandomNumberGenerator`.
  ```gdscript
  func test_bas_vuruslari_bulunur() -> void:      # 120 BPM, 20 sn
      # bant 0 vuruşlarının, beklenen kick zamanlarına 0,05 sn içinde eşleşme oranı:
      dogrula(geri_cagirma >= 0.9, "bas vuruşlarının %90'ı bulunmalı (bulunan %d)")
      dogrula(kesinlik >= 0.9, "bas vuruşlarının %90'ı gerçek olmalı")
  func test_tiz_vuruslari_offbeatte() -> void:     # bant 2 vuruşları hi-hat zamanlarıyla, aynı eşikler
  func test_tempo_120() -> void:                    # tempo_bul → 118 <= bpm <= 122
  func test_tempo_95() -> void:                     # 95 BPM sinyalde 93..97
  func test_izgara_kaymis_vurusu_duzeltir() -> void:
      # bpm 120, faz 0.5; zaman 1.03'teki vuruş → 1.0; 1.27 (yarım vuruşa 0,02) → 1.25; 1.40 (0,10 uzak) → 1.40
  func test_sessizlik_vurus_vermez() -> void:      # 5 sn sıfır + çok hafif gürültü (genlik 0,001) → boş dizi
  func test_pcm_coz_ogg() -> void:                  # res://sesler/... içindeki herhangi bir .ogg → hiz 22050, örnek sayısı ≈ get_length()·22050 (±%2)
  func test_pcm_coz_dongulu_akis_biter() -> void:  # loop = true verilmiş ogg → yine biter, uzunluk ±%2 (sonsuz döngü / sıfır dolgu yok)
  ```
- [ ] **Adım 2:** `<godot> --headless --path . --script res://testler/calistir.gd -- test_ritim` → testler KALIR (sınıf yok).
- [ ] **Adım 3:** `vurus_bulucu.gd`'yi yaz.
- [ ] **Adım 4:** Aynı komut → `TUMU GECTI`.

### Görev 2: Harita (vuruşlar → yönlü oklar)

**Dosyalar:** Oluştur `deneme/ritim/ritim_haritasi.gd` (`class_name RitimHaritasi`); test `testler/test_ritim.gd`'ye ekle.

**Arayüz:**
- `const KOLAY := 0, ORTA := 1, ZOR := 2`
- `static func olustur(vuruslar: Array[Dictionary], zorluk: int, tohum: int = 1) -> Array[Dictionary]`:
  her öğe `{ "zaman": float, "yon": int (Yon.*) }`, zamana göre sıralı.

**Kurallar (sabitler dosya başında):**
- Güç eşiği: zorluğa göre vuruşların **en güçlü** %35 / %60 / %85'i alınır (yüzdelik, şarkıya göre).
- Boşluk: ardışık iki ok arası ≥ `Zorluk.ASGARI_BOSLUK` (0,25 sn); ters yön (180°) için ≥ 0,35 sn.
  Çakışmada güçlü vuruş kalır.
- Yön: bas (0) → yatay eksen (SOL/SAĞ); tiz (2) → dikey eksen (YUKARI/AŞAĞI); orta (1) → önceki okun saat yönünde komşusu.
  Aynı eksende sıradaki ok, önceki oktan ≥ 0,35 sn sonraysa eksenin öbür ucuna geçer, değilse **aynı yönde kalır**
  (ters yön kuralı yüzünden sık vuruşlar düşmesin). `guc >= 0,9` olan vuruş → önceki okun tersi (vurgulu sıçrama;
  ters yön boşluğu yine geçerli, sağlanmıyorsa komşuya gider).
- Aynı yön art arda en çok 3 kez; 4.'sü saat yönündeki komşuya kayar.
- Rastgelelik yalnızca `tohum`lu `RandomNumberGenerator` ile (aynı şarkı = aynı harita).

- [ ] **Adım 1: Testleri yaz:**
  ```gdscript
  func test_harita_asgari_bosluk() -> void        # sık vuruş dizisi (her 0,1 sn) → ardışık fark >= 0.25, terste >= 0.35
  func test_harita_zorluk_sayisi() -> void        # 100 vuruş, artan güç: KOLAY ok sayısı < ORTA < ZOR
  func test_harita_ayni_yon_en_cok_3() -> void    # hep bas, her 0,26 sn, aynı güç (eksen değiştiremez) → hiçbir yerde 4 ardışık aynı yön yok
  func test_harita_ayni_tohum_ayni() -> void      # iki çağrı birebir aynı dizi
  func test_harita_bos_girdi() -> void            # [] → []
  func test_harita_sik_bas_dusmez() -> void       # her 0,26 sn bas, hepsi güçlü, ZOR → okların ≥ %90'ı haritada (ters yön yüzünden düşmez)
  ```
- [ ] **Adım 2:** Kaldığını gör. **Adım 3:** Yaz. **Adım 4:** `-- test_ritim` → `TUMU GECTI`.

### Görev 3: Ritim akışı (ses saatine bağlı ok olayları)

**Dosyalar:** Oluştur `deneme/ritim/ritim_akisi.gd` (`class_name RitimAkisi`, `RefCounted`); test `testler/test_ritim.gd`'ye ekle.

**Bağlam:** `OkUretici.ilerle` her karede `akis.ilerle(delta, t)` çağırır; `{"tur":"uyari","yon":Y,"sure":S}` olayı gelince
ok `UYARI_SURESI` (0,3 sn) sonra doğar ve `varis_suresi · S` sn sonra çekirdeğe varır. Yani olay anından varışa kadar
`UYARI_SURESI + varis · S` geçer.

**Arayüz:**
- `func _init(harita: Array[Dictionary], saat: Callable, varis_getir: Callable) -> void`
  `saat.call() -> float`: şarkının şu an **duyulan** saniyesi. `varis_getir.call() -> float`: `uretici.varis_suresi`.
- `func ilerle(_delta: float, _t: float) -> Array`: sıradaki ok için `zaman − saat ≤ UYARI_SURESI + varis` olunca
  olay yayar ve `"sure" = (zaman − saat − UYARI_SURESI) / varis` (geç kalmış kareyi telafi eder; `sure` en az 0,05).
  Bir karede birden çok olay olabilir.
- `func bitti() -> bool`: tüm oklar yayıldı.
- Oyunun `uretici.akis` üzerinde aradığı alanlar için boş karşılıklar: `var aktif_ad := ""`,
  `var mavi_ok_acik := false`, `func ayna_bagla(_c) -> void: pass`. (Uygulayıcı: `grep -n "uretici.akis\|\.akis\." scriptler/`
  ile başka kullanım varsa onu da boş karşıla.)

- [ ] **Adım 1: Testleri yaz** (sahte saat: testte artırılan bir değişken):
  ```gdscript
  func test_akis_varis_vurusa_denk() -> void:
      # harita [{zaman 3.0, yon SAG}], varis 1.0; saat 0'dan 1/60 adımlarla ilerler
      # olay geldiği andaki saat + 0.3 + 1.0 * sure == 3.0 (± 0.001)
  func test_akis_gec_kare_varis_kaymaz() -> void:
      # saat 1.65'ten 1.75'e tek adımda sıçrar (geç kare) → yine saat + 0.3 + sure == 3.0
  func test_akis_ayni_karede_iki_ok() -> void   # zaman 3.0 ve 3.05 → saat 1.80'de ikisi birden
  func test_akis_bitti() -> void                # son olaydan sonra bitti() == true
  ```
- [ ] **Adım 2–4:** Kaldığını gör → yaz → `-- test_ritim` → `TUMU GECTI`.

### Görev 4: Deneme sahnesi + oyun kancası

**Dosyalar:**
- Oluştur: `deneme/ritim/ritim_deneme.gd`, `deneme/ritim/ritim_deneme.tscn`
- Değiştir: `scriptler/oyun.gd` (yalnızca kanca)

**oyun.gd kancası (asıl oyunda davranış değişmez, varsayılan kapalı):**
- `var deneme_olumsuz := false` ve `signal deneme_iskalandi`.
- Ana oyundaki `Carpisma.Sonuc.VURUS` dalında (≈ satır 1036; demo dalına dokunma): `deneme_olumsuz` açıksa ölüm yerine
  `deneme_iskalandi.emit()` ve ok, bloklanan bir ok gibi kaldırılır; değilse eski kod aynen.

**Sahne akışı (`ritim_deneme.gd`, kök `Node`):**
1. Şarkı yolu: `OS.get_cmdline_user_args()` içinde `--sarki <yol>` varsa o; yoksa `FileDialog`
   (`ACCESS_FILESYSTEM`, `FILE_MODE_OPEN_FILE`, filtre `*.mp3, *.ogg, *.wav`, `use_native_dialog = true`).
   Zorluk: `--zorluk kolay|orta|zor` (varsayılan orta).
2. Ekranda "Çözümleniyor…" → `dosya_yukle` → `pcm_coz` → `vuruslari_bul` → `tempo_bul` → `izgaraya_oturt` →
   `RitimHaritasi.olustur`. Her aşamanın süresini `print` et (ms). Hata/boş sonuçta ekrana tek satır hata, çökme yok.
3. `res://sahneler/oyun.tscn`'i çocuk olarak ekle; bir kare bekle; `oyun.deneme_olumsuz = true`;
   `oyun.bolumu_baslat("YAGMUR", 0)`; hemen ardından `oyun.uretici.baslat(akis)` (bölüm akışının yerine) ve
   `Ses.pad_sustur(0.1)` (oyun müziği şarkıyla çakışmasın).
4. **Saat:** başta `ON_BOSLUK = 2,5` sn: saat −2,5'ten `delta` ile sayar, 0'a gelince `AudioStreamPlayer.play()`.
   Çalarken `saat = player.get_playback_position() + AudioServer.get_time_since_last_mix() − AudioServer.get_output_latency() + gecikme_ayari`
   ve **geri gitmez** (`maxf(onceki, yeni)`).
5. Duraklama: `oyun.durum != Durum.OYUN` iken `player.stream_paused = true` ve saat durur; geri dönünce sürer.
6. Sayaç (köşede, küçük): `isabet / toplam ok` yüzdesi (isabet = `oyun.skor`, ıskalama = `deneme_iskalandi`), BPM.
7. Hata ayıklama tuşları (PC): `T` → her harita vuruşunda `Ses.cal("tik")` aç/kapa (ses saatine göre);
   `+` / `-` → `gecikme_ayari` ±10 ms (ekranda göster). Şarkı bitince sonuç satırını `print` et.
- [ ] **Adım 1:** Kancayı yaz. `<godot> --headless --path . --script res://testler/duman_oyun.gd` → `DUMAN GECTI`.
- [ ] **Adım 2:** Sahneyi yaz. `<godot> --headless --path . --quit` → script hatası yok.
- [ ] **Adım 3:** `build/ritim/` altında geçici bir betikle, Görev 1'deki sentetik 120 BPM davulu WAV olarak kaydet
  (`build/ritim/davul_120.wav`) ve sahneyi pencereli 15 sn çalıştır:
  `<godot> --path . res://deneme/ritim/ritim_deneme.tscn -- --sarki C:/Users/tunak/Projeler/build/ritim/davul_120.wav`
  Konsolda süreler ve BPM ≈ 120 görünmeli; bir ekran görüntüsü al → `build/ritim/deneme.png`.

### Görev 5: Kulak kontrolü dosyası (tıklı WAV) + rapor

**Dosyalar:** Oluştur `deneme/ritim/tik_kaydi.gd` (`extends SceneTree`, başsız çalışır).

- Kullanım: `<godot> --headless --path . --script res://deneme/ritim/tik_kaydi.gd -- <şarkı yolu> [kolay|orta|zor]`
- Şarkıyı Görev 1–2 ile işler, **harita oklarının zamanlarına** kısa tık (1500 Hz, 15 ms, bant rengine göre değil, tek ses)
  bindirip `build/ritim/<ad>_tik.wav` olarak kaydeder (`AudioStreamWAV`, 22050 Hz, 16 bit, `save_to_wav`).
  Ayrıca `build/ritim/<ad>_vuruslar.txt`: her satırda `zaman bant guc yon`. Konsola: süre, BPM, vuruş/ok sayısı.
- Kullanıcı bu WAV'ı dinleyip "tıklar müziğe oturuyor mu?" diye oyunu açmadan karar verebilir.

- [ ] **Adım 1:** Yaz; `build/ritim/davul_120.wav` üzerinde çalıştır → tık sayısı ≈ beklenen ok sayısı, BPM ≈ 120.
- [ ] **Adım 2:** `build/ritim/sarkilar/` içinde dosya varsa (kullanıcı koyacak) her biri için çalıştır ve süreleri yaz.
- [ ] **Adım 3:** `<godot> --headless --path . --script res://testler/calistir.gd -- test_ritim` → `TUMU GECTI`;
  `duman_oyun` bir kez → `DUMAN GECTI`.
- [ ] **Adım 4:** `docs/PLAN.md` sonuna kısa bölüm: "§37 Ritim modu denemesi (2026-12-11)" — dosyalar, nasıl çalıştırılır,
  ölçülen süreler/BPM'ler. Tasarım kararı yazma (deneme sonucu bekleniyor).

**Bitince rapor:** 5–8 satır özet; her komutun son satırı; şarkı başına çözümleme süresi ve BPM; `git status --short`.
Kendi kararın olduysa "(uygulayıcı)" diye işaretle.
