# Saldırı öğreticileri — uygulama planı

> **Uygulayıcıya:** Önce kökteki `AGENTS.md`'yi, sonra `docs/PLAN.md` §11 (saldırılar), §19 (ekran
> düzeni), §23 (bu iş) bölümlerini oku. Bu plan bitiş ekranı planından **sonra** uygulanır; ikisi de
> `oyun.gd` ve `metinler.csv`'ye dokunur, aynı anda yapılmaz. Adımlar `- [ ]` ile izlenir.

**Amaç:** Ana oyunda bir saldırıyla ilk kez karşılaşınca oyun yumuşakça ⅓ hıza inip saldırıyı kısa
bir cümle ve çizilmiş bir ipucuyla anlatsın. Saldırı bitince normale dönsün. İlk ayna hakkında
"çift dokun" öğreticisi çıksın.

**Mimari:**
- `Kayit.ogretilen`: hangi öğreticilerin görüldüğünü tutar; Bölümler kilitlerinden ayrıdır.
- `Ogretici` (yeni, saf `RefCounted`): yavaşlatma durumunu ve hız çarpanını tutar.
- `oyun.gd`: yalnızca oyun deltasını çarpanla küçültür; `Engine.time_scale`'e dokunmaz.
- `Hud`: öğretici metnini gösterir.
- `OgreticiCizim` (yeni `Node2D`): oyun dünyasında ipucunu çizer.
- `AyarlarEkrani`: sıfırlama satırı.

**Teknoloji:** Godot 4.7 GDScript. Testler `calistir.gd`, dumanlar `duman_durum.gd` / `duman_oyun.gd`.

**Spec:** `docs/PLAN.md` §23 (metinler ve ipuçları tablosu oradadır, birebir kullan).

## Global kısıtlar
- Sabit piksel yok (S = kısa kenar oranı). Renkler `Tema.renk(...)`; metinler `tr()`, TR+EN. Çizimler
  `_draw()`. Ayar sayıları dosya başında `const`.
- CSV'de satır içi yeni satır gerekiyorsa tek satırda `\n` kaçışı yaz (`unescape_translations=true`);
  hücre içinde gerçek satır sonu kullanma.
- Yeni `class_name` ekledikten sonra `--headless --path . --import`.
- Tema'ya bağlı betikleri testlerde sınıf adıyla değil `load("res://...")` ile yükle.
- Türkçe adlar ve yorumlar. Commit yalnızca kullanıcı isteyince.

## İnceleme odağı
1. Öğretici yavaşlatması sürerken duraklat → devam: çarpan kaldığı yerden sürmeli, hızlanmamalı.
2. Öğretici sırasında ölüm: saldırı öğretilmemiş sayılmalı (bir dahaki sefere yine çıkar), çarpan
   sıfırlanmalı (bitiş ve sonraki koşu normal hızda).
3. Öğretici sırasında `Tekrar` ya da `Menü`: yazı ve ipucu kalmamalı.
4. Üst üste iki yeni saldırı: ikincisinin öğreticisi birincisi bitmeden başlamamalı, bir sonraki
   karşılaşmaya kalmalı.
5. Bölüm modunda hiçbir öğretici, yavaşlatma ya da ayna öğreticisi yok.

---

### Task 1: Kayıt — öğretilenler

**Dosyalar:**
- Değiştir: `autoload/kayit.gd`.
- Test: `testler/test_kayit.gd`.

**Üretir:**
- `var ogretilen: Array[String] = []` (ad listesi; `"AYNA"` da girer).
- `func ogretici_gordu(ad: String) -> void`: listede yoksa ekler.
- `func ogretici_gorulmus(ad: String) -> bool`.
- `func ogreticileri_sifirla() -> void`: listeyi boşaltır.
- Kayıt: `[ogretici] gorulen`.
- Yüklemede doğrulama: değer `Array` değilse yok sayılır; içindeki yalnızca `String`ler alınır,
  tekrarlar atılır. `gorulen` (Bölümler) ile karıştırma.

- [x] **Adım 1 — Testler** (mevcut `test_gorulen_kaydet_yukle` / `test_bozuk_gorulen` kalıbıyla, geçici
  `dosya_yolu`):
  - `test_ogretici_gordu`:
    - `ogretici_gordu("YAGMUR")` iki kez → `ogretilen == ["YAGMUR"]`.
    - `ogretici_gorulmus("YAGMUR")` doğru, `ogretici_gorulmus("GIRDAP")` yanlış.
  - `test_ogretilen_kaydet_yukle`: kaydet → yeni örnekte yükle → aynı liste.
  - `test_bozuk_ogretilen`:
    - Dosyada `gorulen = 5` → boş liste.
    - Dosyada `["YAGMUR", 3, "YAGMUR"]` → `["YAGMUR"]`.
  - `test_sifirlama_kilitlere_dokunmaz`:
    - `saldiri_gordu("GIRDAP", 2)`, `ogretici_gordu("GIRDAP")`, `ogreticileri_sifirla()`.
    - Sonuç: `kademe_acik("GIRDAP", 2)` hâlâ doğru.
- [x] **Adım 2 — Kaldığını gör:** `calistir.gd -- test_kayit`. Beklenen: KALDI.
- [x] **Adım 3 — Uygula.**
- [x] **Adım 4 — Aynı komut.** Beklenen: `TUMU GECTI`.

### Task 2: `Ogretici` — yavaş çekim mantığı

**Dosyalar:**
- Oluştur: `scriptler/ogretici.gd` (`class_name Ogretici extends RefCounted`).
- Test: `testler/test_ogretici.gd` (oluştur; `calistir.gd` `test_*.gd` dosyalarını kendiliğinden bulur).

**Üretir:**
- `const YAVAS := 1.0 / 3.0`, `const INIS := 0.3` (sn, gerçek zaman), `const DONUS := 0.5`
  (sn, gerçek zaman).
- `enum Asama { YOK, INIYOR, YAVAS, DONUYOR }`; `var asama`, `var ad := ""`.
- `func basla(ad_: String) -> bool`: `YOK` değilse false (bir seferde tek öğretici); değilse
  `INIYOR`'a geçer, true.
- `func ilerle(gercek_delta: float, saldiri_bitti: bool) -> String`:
  - `INIYOR`: çarpan 1'den `YAVAS`'a `INIS` sn'de doğrusal iner, sonra `YAVAS`.
  - `YAVAS`: `saldiri_bitti` doğruysa `DONUYOR`.
  - `DONUYOR`: çarpan `YAVAS`'tan 1'e `DONUS` sn'de çıkar; bitince `YOK` olur ve **o çağrıda**
    öğretilen adı döndürür (oyun bunu `Kayit.ogretici_gordu` ile işaretler).
  - Diğer çağrılar `""` döndürür.
- `func hiz_carpani() -> float` (1 veya arası).
- `func iptal() -> void`: `YOK`, çarpan 1, ad boş; işaretleme yok.
- `func aktif() -> bool`.

- [x] **Adım 1 — Testler** (`load("res://scriptler/ogretici.gd").new()`):
  - `test_baslayinca_yavaslar`:
    - `basla("YAGMUR")` true.
    - `ilerle(0.15, false)` → çarpan ≈ (1 + 1/3) / 2.
    - `ilerle(0.2, false)` → çarpan ≈ 1/3.
  - `test_tek_seferde_bir`: aktifken `basla("GIRDAP")` false, `ad == "YAGMUR"`.
  - `test_saldiri_bitince_doner_ve_bildirir`:
    - Yavaşta `ilerle(0.1, true)` → `""`, `DONUYOR`.
    - Toplam 0,5 sn daha ilerlet → son çağrı `"YAGMUR"` döndürür; çarpan 1, `asama == YOK`.
  - `test_iptal`: yavaşta `iptal()` → çarpan 1, `not aktif()`. Sonraki `ilerle` hep `""`.
- [x] **Adım 2 — `--import`, kaldığını gör:** `calistir.gd -- test_ogretici`. Beklenen: KALDI
  (betik yok).
- [x] **Adım 3 — Uygula.**
- [x] **Adım 4 — Aynı komut.** Beklenen: `TUMU GECTI`.

### Task 3: Oyuna bağlama — yavaş çekim, metin, işaretleme

**Dosyalar:**
- Değiştir: `scriptler/oyun.gd`, `arayuz/hud.gd` (+ `hud.tscn` ya da kodla kurulan etiket),
  `ceviri/metinler.csv`.
- Test: `testler/test_ceviri.gd`, `testler/duman_durum.gd`.

**Tüketir:** Task 1, Task 2.

**Mevcut:**
- `uretici.saldiri_basladi(ad)` bağlantısı `oyun.gd` `_ready`'de.
- `uretici.akis` ana oyunda bir `SaldiriAkisi`: `asama`, `SaldiriAkisi.Asama.SERBEST`,
  `kalan_varis() -> float`.
- `hud.saldiri_adi_goster(metin)`, `Hud.AD_YAZI`, `Yerlesim.hud(ekran)["ad_y"]`.

**Üretir:**
- `oyun.gd`:
  - `var ogretici := Ogretici.new()`.
  - `saldiri_basladi` işleyicisinde, yalnızca `bolum_adi == ""` iken ve
    `not Kayit.ogretici_gorulmus(ad)` ise: `if ogretici.basla(ad): hud.ogretici_goster(tr("OGRETICI_" + ad))`.
  - `_process`'in OYUN dalında oyun deltası `var od := delta * ogretici.hiz_carpani()`. Şunlarda `delta`
    yerine `od` kullanılır:
    - `gecen_sure += od`;
    - `cifte.ilerle(od)`;
    - `ok.ilerle(od)`;
    - `uretici.ilerle(od, t)`.
  - Kaybetme, geçiş, demo, HUD, sesler gerçek deltada kalır.
  - Aynı dalda, öğretici aktifse:
    - `bitti := ogretici.ilerle(delta, uretici.akis is SaldiriAkisi and uretici.akis.asama == SaldiriAkisi.Asama.SERBEST and uretici.akis.kalan_varis() <= 0.0)`.
    - `bitti != ""` ise `Kayit.ogretici_gordu(bitti)`, `Kayit.kaydet()`, `hud.ogretici_gizle()`.
  - `oyunu_bitir()`, `_bolum_bitir()`, `_ekranlari_kapat()`: `ogretici.iptal()` ve `hud.ogretici_gizle()`.
  - Ayna öğreticisi:
    - `_blok_say()`'daki `cifte.blok_kaydet()` dalında, `not Kayit.ogretici_gorulmus("AYNA")` ise
      `hud.ogretici_goster(tr("OGRETICI_AYNA"), AYNA_OGRETICI_SURESI)` (3,0 sn, yavaşlatma yok).
    - Ardından `Kayit.ogretici_gordu("AYNA")`, `Kayit.kaydet()`.
    - Öğretici çizime ayna ipucu verilir (Task 4).
- `hud.gd`:
  - `OgreticiYazisi` Label (`var ogretici_yazisi: Label`, testler buna bakar): ortalı, `autowrap` kapalı, Tema `"yazi"`.
  - Boy `OGRETICI_YAZI := 0.034` S.
  - Yer: saldırı adının taban çizgisinin `OGRETICI_ARA := 0.9` × ad yazı boyu altında, yatayda ekranın
    ortası.
  - `func ogretici_goster(metin: String, sure := 0.0)`: 0,25 sn'de belirir. `sure > 0` ise o kadar
    sonra kendiliğinden kaybolur.
  - `func ogretici_gizle()`: 0,3 sn'de kaybolur, sonra `visible = false`.
  - Ekran dönünce `yerlesimi_uygula` yeniden konumlar.
- `metinler.csv`: §23.1 tablosundaki 8 metin birebir:
  - Anahtarlar `OGRETICI_YAGMUR`, `OGRETICI_FIRTINA`, `OGRETICI_PINGPONG`, `OGRETICI_GIRDAP`,
    `OGRETICI_ALDATMACA`, `OGRETICI_KISKAC`, `OGRETICI_KUSATMA`, `OGRETICI_AYNA`.
  - Sütun sırası `keys,en,tr`; virgül içeren metni çift tırnakla sar.
  - Ayrıca Task 5 için `OGRETICILER` (Tutorials / Öğreticiler), `SIFIRLA` (Reset / Sıfırla),
    `SIFIRLANDI` (Done / Sıfırlandı).

- [x] **Adım 1 — Testler:**
  - `test_ceviri.gd`: anahtar listesine 11 yeni anahtar. Ayrıca `Saldirilar.SIRA`'daki her ad için
    `OGRETICI_<AD>` var mı diye bakan bir test.
  - `duman_durum.gd` → yeni `_ogretici_ilk_saldirida`:
    - `kayit.ogretilen = []`, `sahne.oyunu_baslat()`.
    - `sahne.uretici.saldiri_basladi.emit("GIRDAP")` → `sahne.ogretici.aktif()` ve
      `sahne.hud.ogretici_yazisi.visible`, metin `tr("OGRETICI_GIRDAP")`.
    - 0,5 sn bekle → `sahne.ogretici.hiz_carpani() < 0.4`.
    - Gerçek bir 0,5 sn içinde `gecen_sure`'nin artışı < 0,25 (yavaşlama oyun saatine işledi).
    - `sahne.ogretici.iptal()`; `sahne.ana_menuye_don()`.
  - `_ogretici_bir_kez`:
    - `kayit.ogretilen = ["GIRDAP"]`, oyunu başlat, `saldiri_basladi.emit("GIRDAP")`.
    - Sonuç: `not sahne.ogretici.aktif()`.
  - `_ogretici_bolumde_yok`:
    - `bolumu_baslat("GIRDAP", 0)`, `kayit.ogretilen = []`, `saldiri_basladi.emit("GIRDAP")`.
    - Sonuç: `not aktif()`.
  - `_ogreticide_olunce_isaretlenmez`:
    - Öğretici başlasın, `sahne.oyunu_bitir()`.
    - Sonuç: `not kayit.ogretici_gorulmus("GIRDAP")` ve `sahne.ogretici.hiz_carpani() == 1.0`.
  - `_ayna_ogreticisi`:
    - `kayit.ogretilen = []`, oyunu başlat, `CifteKalkan.GEREKEN_BLOK` kez `sahne._blok_say()`.
    - Sonuç: `kayit.ogretici_gorulmus("AYNA")`, yazı görünür, `hiz_carpani() == 1.0`.
  - Her senaryo sonunda `kayit.ogretilen`'i senaryo öncesine geri koy.
- [x] **Adım 2 — Kaldığını gör:** `calistir.gd -- test_ceviri` ve `duman_durum.gd`. Beklenen: KALDI.
- [x] **Adım 3 — Uygula.**
- [x] **Adım 4 — Aynı komutlar.** Beklenen: geçer, `SCRIPT ERROR` yok.
- [x] **Adım 5 — `duman_oyun.gd`.** Beklenen: `DUMAN GECTI`. Bu duman bir oyunu baştan oynar; temiz
  kayıtta Yağmur öğreticisi çıkacağı için süre sınırlarını aşarsa betiğin başında
  `Kayit.ogretilen = Saldirilar.SIRA + ["AYNA"]` yap ve nedenini yoruma yaz.

### Task 4: İpucu çizimleri

**Dosyalar:**
- Oluştur: `scriptler/ogretici_cizim.gd` (`extends Node2D`; Tema'ya bağlı olduğu için `class_name`
  verme, `oyun.gd` `preload` ile kursun, `efektler` gibi).
- Değiştir: `scriptler/oyun.gd`.
- Test: `testler/duman_durum.gd`.

**Üretir:** `func goster(ad: String)`, `func gizle()`, `func guncelle(arena: Arena, oklar: Array, delta: float)`, `var ad := ""`; `oyun.gd`'de `var ogretici_cizim`. `hud.ogretici_goster` çağrılan her yerde `ogretici_cizim.goster(ad)`, `ogretici_gizle` çağrılan her yerde `ogretici_cizim.gizle()` da çağrılır.

`oyun.gd`, `efektler`'in hemen üstüne ekler. `_process` her karede `ogretici_cizim.guncelle(arena, oklar.get_children(), delta)` çağırır.

İpucu ad'a göre çizilir. Renkler Tema'dan: "kalkan", "vurgu", "yazi". Saydamlık ≤ 0,6; ince çizgi
(0,004 S). `Isima` varsa hafif hale.

| Ad | Ne çizilir | Veri |
|---|---|---|
| YAGMUR | Kalbin çevresinde, kalkan yarıçapında çeyrek yay boyunca gidip gelen parmak izi (dolu küçük daire + solan iz), 1,2 sn'lik döngü | `arena.merkez`, `arena.kalkan_yaricapi` |
| FIRTINA | `siradaki_mi` olan okun `yon` tarafında, kalkan yarıçapında parlayan 60°'lik yay | `ok.siradaki_mi`, `ok.yon` |
| PINGPONG | çizim yok | — |
| GIRDAP | `yol == OkYolu.SARMAL` olan her okun `yon` tarafında kısa yay | `ok.yol`, `ok.yon` |
| ALDATMACA | `aldatmaca and not yalanci` oklarının çevresinde 0,4 sn'de bir yanıp sönen halka | `ok.aldatmaca`, `ok.yalanci`, `ok.position` |
| KISKAC, AYNA | Kalbin üstünde iki kez genişleyip sönen halka (çift dokunuş), 1,0 sn'lik döngü | `arena.merkez` |
| KUSATMA | `kalan_sure()`'ye göre ilk 3 okun yanında 1, 2, 3 numaraları (`draw_string`, `ArayuzStil.BASLIK_FONTU`, 0,03 S) | `ok.kalan_sure()`, `ok.position` |

- [x] **Adım 1 — Duman:** `_ogretici_ipucu`:
  - `sahne.ogretici_cizim.goster("KISKAC")` → `ad == "KISKAC"` ve `visible`.
  - `gizle()` → `not visible`.
  - Task 3'teki `_ogretici_ilk_saldirida` senaryosuna ekle: `ogretici_cizim.ad == "GIRDAP"`;
    `iptal`/menüde `not visible`.
- [x] **Adım 2 — Kaldığını gör, uygula, geçtiğini gör** (`duman_durum.gd`). `SCRIPT ERROR` yok.
- [x] **Adım 3 — Ekran görüntüleri:**
  - Karalama dizininde bir `SceneTree` betiği: oyunu başlatsın, `kayit.ogretilen = []`, sırayla
    `saldiri_basladi.emit(ad)` ile her saldırıyı tetiklesin ve 1,5 sn sonra görüntü alsın.
  - 1280x800 ve 540x1200 için yap.
  - Kontrol: yazı saldırı adının altında, ekran içinde; ipucu oyun alanını kapatmıyor.
  - Görüntüleri kullanıcıya göster.

### Task 5: Ayarlar — öğreticileri sıfırla

**Dosyalar:**
- Değiştir: `arayuz/ayarlar_ekrani.gd`.
- Test: `testler/duman_durum.gd`.

**Üretir:**
- `_kur()`'un sonuna `_satir("OGRETICILER")` ve tek seçenek: `SIFIRLA` butonu.
  - Basınca `Kayit.ogreticileri_sifirla()`, `Kayit.kaydet()`.
  - Buton metni `SIFIRLANDI` olur ve `disabled`; Ayarlar yeniden açılınca (`goster`) eski haline döner.
- `func ogretici_sifirla_butonu() -> Button` (testler için, diğer `*_butonu` erişimcileri gibi).

- [x] **Adım 1 — Duman** `_ogretici_sifirla`:
  - `kayit.ogretici_gordu("YAGMUR")`, Ayarlar'ı aç, butona `pressed.emit()`.
  - Sonuç: `kayit.ogretilen.is_empty()`, buton `disabled`.
  - Ayarlar'ı kapat-aç → buton yeniden etkin.
- [x] **Adım 2 — Kaldığını gör, uygula, geçtiğini gör.**
- [x] **Adım 3 — Satır sığıyor mu:** Ayarlar ekranının 1280x800 ve 540x1200 görüntüsünü al. Yeni satır
  taşmamalı; gerekiyorsa Ayarlar ekranı zaten kaydırılabiliyor mu kontrol et, değilse kullanıcıya sor.
- [x] **Adım 4 — Tam koşu:**
  - `calistir.gd` → `TUMU GECTI`.
  - İki duman → `DUMAN DURUM GECTI` / `DUMAN GECTI`.
  - Hiçbirinde `SCRIPT ERROR` yok.
- [x] **Adım 5 — PLAN.md §23.3**'ü işaretle. APK'yı tablete yükle; kullanıcıya nasıl deneyeceğini söyle:
  - Ayarlar → Öğreticiler → Sıfırla.
  - Ana oyunda her saldırının yavaşlamasını ve metnini izle.
  - Bir öğreticide bilerek öl; aynı öğretici yine gelmeli.
  - 40 blokta (`CifteKalkan.GEREKEN_BLOK`) ayna öğreticisi.
