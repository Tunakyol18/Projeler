# Bitiş ekranı — kırık kalp ve Ant melodisi — uygulama planı

> **Uygulayıcıya:** Önce kökteki `AGENTS.md`'yi, sonra `docs/PLAN.md` §15 (kaybetme), §18 (ses),
> §22 (bu iş) bölümlerini oku. Adımlar `- [ ]` ile izlenir; her komutun çıktısını "Beklenen" ile karşılaştır.

**Amaç:** Ölünce kalp ikiye çatlayıp ekranda kalsın ve melodinin vuruşuyla atsın. Tüplü TV kapanması
ve arkadaki demo kalksın. Skor, rekor ve butonlar panelsiz, kalbin çevresinde dursun. Döngüde "Ant"
melodisi çalsın.

**Mimari:**
- Ant, mevcut sesler gibi `araclar/ses_uret.py` ile önceden `sesler/<stil>/kaybetme_dongusu.ogg`
  olarak üretilir. `Ses` onu ayrı bir oynatıcıda döngüde çalar.
- Tempo tek yerde tutulur: `Muzik.KAYBETME_TEMPO`. Python tarafındaki `ANT_TEMPO` bir testle buna
  bağlanır.
- `Kaybetme` sarsıntı ve çatlamayı çizer. Kırık kalbi `durdur()`a kadar tutar.
- `BitisEkrani` öğelerini `Yerlesim.bitis(ekran)`'ın verdiği dikdörtgenlere koyar.
- `oyun.gd`'de bitiş artık demo başlatmaz.

**Teknoloji:** Godot 4.7 GDScript; Python 3 + numpy/scipy/soundfile (üretici). Testler `calistir.gd`,
dumanlar `duman_durum.gd` / `duman_oyun.gd`.

**Spec:** `docs/PLAN.md` §22. Kaynak sayfa: `build/ses_deneme/bitis_melodisi.html` (aday 3 "Ant");
sesin doğrusu bu sayfadır.

## Global kısıtlar
- Sabit piksel yok: ölçüler kısa kenar S'ye oranla. Renkler yalnızca `Tema.renk(...)`. Metinler
  `tr()` ile, TR+EN. Çizimler `_draw()`. Yeni PNG yok.
- Ayar sayıları dosyanın başında `const` olarak, tek yerde. Tempo yalnızca `Muzik.KAYBETME_TEMPO`.
- Türkçe adlar ve yorumlar. Commit yalnızca kullanıcı isteyince.

## İnceleme odağı
1. Bitiş ekranındayken ekran döner. Kırık kalp yeni `arena.merkez`e, yazılar ve butonlar yeni
   yerleşime geçmeli.
2. Kaybetme canlandırması sürerken Menü/Tekrar'a basılır (ya da geri tuşu). Ant hiç başlamamalı,
   kalp kalmamalı, kalkan geri görünür olmalı.
3. Bitiş ekranında Ayarlar butonu yok; ama `Ses` düzeyinde ses kapanıp açılırsa Ant durmalı ve istendiyse
   geri gelmeli, stil değişirse yeni tınıya geçmeli (ileride Ayarlar bitişe eklenirse diye; Task 1 testleri).
4. Bölüm "Tamamlandı": kalp sağlam ortada, Ant çalmıyor, pad menü düzeyinde.

---

### Task 1: Ant döngüsü (üretici) ve `Ses`

**Dosyalar:**
- Değiştir: `araclar/ses_uret.py`, `scriptler/muzik.gd`, `autoload/ses.gd`.
- Test: `testler/test_ses.gd`, `testler/test_muzik.gd`.

**Üretir:**
- `Muzik.KAYBETME_TEMPO := 84.0`, `Muzik.KAYBETME_VURUS := 32` (8 ölçü × 4).
- `Ses.kaybetme_baslat()`: ses açıksa `kaybetme_dongusu`yu döngüde başlatır. `KAYBETME_ACILIS` 1,0 sn'de
  açılır; `calindi.emit("kaybetme_dongusu")`. Zaten çalıyorsa bir şey yapmaz.
- `Ses.kaybetme_sustur(sure := KAYBETME_SONMESI)`: `KAYBETME_SONMESI` 0,6 sn; `sure <= 0` ise hemen durur.
- `Ses.kaybetme_caliyor() -> bool`. "İstendi" bilgisi saklanır.
- Kurallar:
  - `acik_ayarla(false)` Ant'ı keser; `true` olunca istendiyse geri başlatır.
  - `stil_sec` Ant çalıyorsa yeni stile geçer (konum korunur).
  - Düzey `hacim_hesapla(0.0, duzey)` ile.
  - `arka_tini` Ant'ı etkilemez.

**Ant verisi** (sayfadan birebir; üreticiye `ANT_*` sabitleri olarak):
- `ANT_TEMPO = 84`, vuruş = 60 / 84 sn, döngü = 32 vuruş ≈ 22,857 sn.
- Akorlar (ölçü başına): `Am G F E Am G F E`.
- Akor sesleri: `kok` (bas) ve `uclu` (pad):
  - Am: kök 45, üçlü [57, 60, 64]
  - G: kök 43, üçlü [55, 59, 62]
  - F: kök 41, üçlü [53, 57, 60]
  - E: kök 40, üçlü [56, 59, 64]
- Melodi `[midi, vuruş]`, toplam 32 vuruş:
  `[69,1.5],[69,.5],[72,1],[76,1], [74,1.5],[74,.5],[71,1],[67,1], [72,1.5],[72,.5],[69,1],[72,1], [71,3],[68,1],
   [76,1.5],[76,.5],[81,1],[79,1], [79,1.5],[77,.5],[74,1],[71,1], [77,1],[76,1],[74,1],[72,1], [71,2],[71,1],[68,1]`
- Melodi notası:
  - Neon: `synth(k, m, t, 1.1, s, s * 0.5)`, `s = clamp(nota_süresi × 0.95, 0.35, 1.8)` sn
    (`synth` imzası: `synth(k, midi, t, guc, sure, kesim_suresi)`).
  - Fiziksel: `can(k, m - 12, t, 1.1)`.
- Pad (her ölçü, süre = 4 vuruş):
  - Sesler: üçlünün ilk notası bir oktav aşağıda, diğerleri olduğu gibi.
  - Her nota iki osilatör, ±9 sent (neon `sawtooth`, fiziksel `triangle`).
  - `suzgec("lowpass", …, 1100 neon / 750 fiziksel, 1)`, her nota düzeyi 0,05.
  - Zarf: 0'dan 0,35 sn'de 1'e doğrusal; `sure − 0,1`e kadar 1; `sure + 0,5`te 0'a doğrusal.
  - `k.ekle(…, yanki_payi=1.5)`.
- Bas (atış): her vuruşta bir kez.
  - `triangle` dalga, kökte; `suzgec("lowpass", …, 260, 1)`.
  - Tepe 0,22 (1. ve 3. vuruş) / 0,16 (2. ve 4.).
  - 0,02 sn'de tepeye doğrusal, `0,7 × vuruş`ta 0,001'e üstel.
  - `yanki_payi=0.3`.
- Dikişsiz döngü: aynı olayları art arda **üç tur** üret (`Karisim(3 × döngü)`), ortadaki turu al. Önceki
  turun yankı ve pad kuyruğu başa taşar, olaylar periyodik olduğu için dikiş kesintisiz olur.
  Sonra `ANA_KAZANC` uygula. `tohumla(f"{stil}/kaybetme_dongusu")`.
- `uret()`: her stil için `kaybetme_dongusu`yu `dosyalar`a ekle.
- Dinleme için `build/ses_deneme/kaybetme_<stil>.wav` olarak iki tur yaz (`yaz(..., ogg=False)`).
- `denetle()`:
  - Beklenen listeye `kaybetme_dongusu` eklenir.
  - Uzunluk `round(32 × 60/84 × SR)` ± 1 örnek.
  - Dikiş sıçraması `|x[-1] − x[0]| < 0,02`.
  - Tepe < 0,99.

- [x] **Adım 1 — Testleri yaz:**
  - `test_muzik.gd` → `test_kaybetme_temposu`: `Muzik.KAYBETME_TEMPO == 84.0` ve
    `Muzik.KAYBETME_VURUS == 32`.
  - `test_ses.gd` → `test_kaybetme_dongusu_uzunlugu`: `res://sesler/neon/kaybetme_dongusu.ogg` ve
    fiziksel olanı yüklenir. `absf(akis.get_length() - 32 * 60.0 / Muzik.KAYBETME_TEMPO) < 0.01`.
    Bu test Python'daki `ANT_TEMPO` ile GDScript tempoyu birbirine bağlar.
  - `test_ses.gd` → `test_kaybetme_calar_ve_susar` (mevcut `_agacta_ses`/`_dinle` yardımcılarıyla):
    - `kaybetme_baslat()` → `calinanlar == ["kaybetme_dongusu"]` ve `kaybetme_caliyor()`.
    - İkinci `kaybetme_baslat()` yeni kayıt eklemez.
    - `kaybetme_sustur(0.0)` → `not kaybetme_caliyor()`.
  - `test_ses.gd` → `test_kaybetme_ses_kapaliyken`:
    - `acik_ayarla(false)` sonra `kaybetme_baslat()` → çalmaz.
    - `acik_ayarla(true)` → çalar (istenmişti).
- [x] **Adım 2 — Kaldığını gör:** `calistir.gd -- test_ses test_muzik`. Beklenen: yeni testler KALDI.
- [x] **Adım 3 — Üreticiyi yaz, sonra üret ve denetle:**
  `python araclar/ses_uret.py` → `python araclar/ses_uret.py --denetle`. Beklenen: `DENETIM GECTI`.
- [x] **Adım 4 — Eski dosyaları koru (önemli).** Üretici 148 eski `.ogg`'yi de yeniden yazar. Ses
  aynıdır ama ogg baytları farklı çıkar. Değişmiş görünen her izlenen dosyayı HEAD ile çözüp
  karşılaştır; hepsi bit bit aynıysa git'teki hâllerine döndür. Böylece yalnızca 2 yeni dosya kalır.

  ```bash
  S=<karalama dizini>; fark=0
  for f in $(git status --short sesler | awk '$1=="M"{print $2}'); do
    git show HEAD:$f > "$S/eski.ogg"
    r=$(python -c "
  import soundfile as sf, numpy as np, sys
  a,_=sf.read(sys.argv[1]); b,_=sf.read(sys.argv[2])
  print('ok' if len(a)==len(b) and np.abs(a-b).max()==0 else 'FARK')" "$S/eski.ogg" "$f")
    [ "$r" != ok ] && { echo "$f $r"; fark=1; }
  done
  [ $fark = 0 ] && git checkout -- sesler/
  ```

  Beklenen: hiçbir dosya "FARK" yazmaz; `git status sesler` yalnızca iki `kaybetme_dongusu.ogg`
  gösterir. Sonra yeni `.ogg`'ler için `--headless --path . --import` çalıştır.
- [x] **Adım 5 — Kulak kontrolü için kullanıcıya ver.** İki önizleme dosyasını
  (`build/ses_deneme/kaybetme_neon.wav`, `kaybetme_fiziksel.wav`) kullanıcıya gönder. Sayfadaki Ant ile
  "aynı mı" diye sor. Sen dinleyemezsin; onay gelmeden Task 2'ye geçme.
- [x] **Adım 6 — `Muzik` sabitlerini ve `Ses` API'sini uygula.** Ayrı bir `AudioStreamPlayer` kullan,
  `_init`'te kur (mevcut pad oynatıcıları gibi). Zarfı tween ile yap.
- [x] **Adım 7 — Testler:** `calistir.gd -- test_ses test_muzik`. Beklenen: `TUMU GECTI`.

### Task 2: Kırık kalp canlandırması (TV kapanması kalkar)

**Dosyalar:**
- Değiştir: `scriptler/kaybetme.gd` (büyük ölçüde yeniden).
- Test: `testler/test_kaybetme.gd` (yeniden).

**Kalanlar:** `baslat(kalp_noktalari, kalp_merkezi, kisa_kenar, ekran_merkezi)`, `durdur()`,
`ilerle(delta)`, `calisiyor`, `kalp_kirildi`, `donusum()` (artık yalnızca sarsıntı), `genlik(t)`,
`SARSINTI_SURESI`, `SARSINTI_GENLIGI`, `KIRILMA_ANI`, `TITREME_ORANI`.

**Kalkanlar:** `ezilme`, `cizgi_parlakligi`, `_cizgi_ciz`, `EZILME_BASI`, `CIZGI_ANI`, `NOKTA_ANI`,
`EN_INCE`, `CIZGI_KALINLIK_ORANI`, `NOKTA_ORANI`, 8 parçalık `parcalar` ve `_kalbi_kir`'ın yelpaze
dilimleri.

**Yeni:**
- `const YARILMA_SURESI := 0.45`: kırılmadan sonra yarımların ayrılma süresi.
- `const YARIM_ARALIK := 0.035`: her yarımın yana kayması (S oranı).
- `const YARIM_EGIM := 0.12`: yarımların dışa dönmesi (radyan).
- `const CATLAK_GENLIGI := 0.12`: zikzak çatlağın yatay genliği (kalp yarıçapı oranı).
- `const CATLAK_KIRIM := 4`: zikzaktaki kırık sayısı.
- `const TOPLAM := KIRILMA_ANI + YARILMA_SURESI + 0.25`: canlandırma süresi.
- `const ATIS_GENLIGI := 0.08`, `const ATIS_SONUMU := 4.0`.
- `static func kalbi_yar(noktalar: PackedVector2Array, merkez: Vector2, yaricap: float) -> Array`:
  - Kalbi üst çentikten alt uca giden zikzak bir çatlakla ikiye böler.
  - Çatlak noktaları `merkez.x ± CATLAK_GENLIGI × yaricap` arasında gidip gelir.
  - Döner: `[sol_yarim, sag_yarim]` (`PackedVector2Array`); ikisi de çatlak noktalarını paylaşır.
- `func atmaya_basla()`: kalp vuruşla atar.
  - Vuruş = 60 / `Muzik.KAYBETME_TEMPO`.
  - Ölçek `1 + ATIS_GENLIGI × exp(−evre × ATIS_SONUMU)`; `evre` = vuruş içindeki oran (0–1).
  - Kalp merkezine göre uygulanır.
- `func yerlesim_guncelle(kalp_noktalari, kalp_merkezi, kisa_kenar)`: ekran dönünce yarımları yeni
  yere taşır.
- `func gorunur() -> bool`: kırık kalp ekranda mı (`kalp_kirildi` ve `durdur()` çağrılmadı).
- `ilerle()`, `calisiyor` bittikten sonra da `gorunur()` iken atışı ilerletir.
- Çizim:
  - Kırılmadan önce titreyen tam kalp.
  - Sonra iki yarım: her biri `YARILMA_SURESI` boyunca 0'dan `YARIM_ARALIK × S`'ye yana kayar
    (ease-out) ve `±YARIM_EGIM` döner.
  - Kalp rengi `Tema.renk("kalp")`; `Tema.efekt("isima") > 0` ise arkasında `Isima.parilti`.

- [x] **Adım 1 — Eski testleri ve kullananları bul:**
  `grep -n "ezilme\|cizgi_parlakligi\|EZILME\|CIZGI_ANI\|NOKTA_ANI\|parcalar\|TV\|KAYBETME_SONRASI\|TOPLAM" testler/ scriptler/`.
  `test_kaybetme.gd`'deki `test_tv_gibi_ezilir`, `test_cizgi_parlakligi`,
  `test_donusum_ekran_merkezine_ezer` ve `test_kalp_titrer_sonra_parcalanir` kalkar ya da yeniden
  yazılır. `test_toplam_sure_yaklasik_08`'in sıra denetimi yeni sabitlerle yazılır.
  `duman_durum.gd`'deki "görüntü TV gibi ezilmeli" denetimi (≈ satır 766) "görüntü ezilmemeli
  (ölçek 1)" olur.
- [x] **Adım 2 — Yeni testleri yaz** (`_kur`, `_ilerlet`, `_kalp` yardımcıları kalır):
  - `test_kalbi_ikiye_yarar`:
    - `kalbi_yar(_kalp(), MERKEZ, 40.0)` iki çokgen döndürür, ikisi de ≥ 3 nokta.
    - Sol yarımın tüm noktaları `x <= MERKEZ.x + 0.12*40 + 0.01`; sağınki simetrik.
    - İki yarımın alanları toplamı tam kalbin alanının %95–105'i (alanı ayakkabı bağı formülüyle
      hesaplayan küçük bir yardımcı yaz).
  - `test_kirilinca_kalp_kalir`: `TOPLAM + 1.0` sn ilerlet → `not k.calisiyor`, `k.gorunur()`,
    `k.kalp_kirildi`.
  - `test_ezilme_yok`: her an `k.donusum().get_scale()` ≈ `Vector2.ONE` (yalnızca kayma var).
  - `test_atis`:
    - `atmaya_basla()`.
    - Vuruş başında ölçek > 1.05; vuruş ortasında < 1.02.
    - Ölçek için `func atis_olcegi() -> float` aç ve onu test et.
  - `test_durdurunca_kaybolur`: `durdur()` → `not k.gorunur()`.
- [x] **Adım 3 — Kaldığını gör:** `calistir.gd -- test_kaybetme`. Beklenen: yeni testler KALDI.
- [x] **Adım 4 — Uygula.**
- [x] **Adım 5 — Aynı komut.** Beklenen: `TUMU GECTI`.

### Task 3: Panelsiz bitiş yerleşimi

**Dosyalar:**
- Değiştir: `scriptler/yerlesim.gd`, `arayuz/bitis_ekrani.gd`, `arayuz/bitis_ekrani.tscn`.
- Test: `testler/test_yerlesim.gd` (var; yeni test ekle), `testler/duman_durum.gd`.

**Üretir:**
- `static func bitis(ekran: Vector2) -> Dictionary` (`Yerlesim`).
  - Kalp merkezi ve yarıçapı `Arena.new(ekran)`'dan.
  - Döner: `"ust"` (başlık + skor + rekor + not kutusu, Rect2), `"butonlar"` (Rect2), `"yatay"` (bool,
    butonlar yan yana mı), `"dugme"` (Vector2, tek buton boyu), `"yazi"` (Dictionary: `baslik`, `skor`,
    `kucuk`, int punto).
  - Başlangıç oranları; ekran görüntüsüyle ayarlanır, hepsi `yerlesim.gd`'de `const`:

    | Yön | Üst kutunun alt kenarı | Butonların üst kenarı | Buton boyu (en × boy) | Butonlar arası |
    |---|---|---|---|---|
    | Yatay (`ekran.x >= ekran.y`) | `merkez.y − 0,16 S` | `merkez.y + 0,18 S` | 0,30 × 0,10 S | 0,04 S |
    | Dikey | `merkez.y − 0,20 S` | `merkez.y + 0,24 S` | 0,60 × 0,13 S | 0,03 S |

  - Yazı boyları: başlık 0,075 S, skor 0,15 S, küçük (rekor / yeni rekor / not) 0,04 S.
- Sahne: `Sutun` PanelContainer kalkar.
  - Kök `Control` (tam ekran, `mouse_filter` = IGNORE) altında `UstKutu`: `VBoxContainer`
    (Baslik, SkorBasligi, SkorDegeri, Rekor, YeniRekor), ortalı, `mouse_filter` = IGNORE.
  - Aynı kök altında `Butonlar`: `BoxContainer` (Tekrar, Menu). `vertical`, yatayda false, dikeyde
    true.
  - Yatayda skor ve rekor yan yana istenmişti (`128   Rekor 240`). `UstKutu` içinde `SkorDegeri` ile
    `Rekor`u bir `HBoxContainer`'a al; dikeyde alt alta olmaları için onu da `BoxContainer` yap.
- `BitisEkrani` genel arayüzü aynı kalır:
  - Sinyaller `tekrar_istendi`, `menu_istendi`.
  - `goster(skor, en_yuksek, yeni_mi)`, `bolum_goster(saldiri_metni, kademe, tamam, kilit_notu := false)`,
    `gizle()`, `yerlesimi_uygula(ekran)`.
  - Alanlar `baslik`, `skor_basligi`, `skor_degeri`, `rekor`, `yeni_rekor`, `tekrar_butonu`,
    `menu_butonu`; `@onready` yolları yeni sahneye göre.
- `_ac()` artık yan sütun kaydırması (`ArayuzStil.sutun_kaydir`) yapmaz. Öğeler 0,35 sn'de saydamlıktan
  belirir (`modulate.a` tween).
- Stil: `ArayuzStil.yazi(...)`, `ArayuzStil.vurgulu_buton(tekrar)`, `ArayuzStil.buton(menu)`.
  Yazı gölgesi ya da arka plan yok; renkler Tema'dan.

- [x] **Adım 1 — Testleri yaz:**
  - `test_yerlesim.gd` → `test_bitis_kalbin_cevresinde`: ekranlar `Vector2(1280, 800)` ve
    `Vector2(540, 1200)`. Her biri için `m := Arena.new(ekran)`, `b := Yerlesim.bitis(ekran)` ve:
    - `b["ust"].end.y <= m.merkez.y - m.kalp_yaricapi`: üst kutu kalbin üstünde.
    - `b["butonlar"].position.y >= m.merkez.y + m.kalp_yaricapi`: butonlar altında.
    - İki dikdörtgen de `Rect2(Vector2.ZERO, ekran)` içinde.
    - Yatayda `b["yatay"] == true`, dikeyde `false`.
  - `duman_durum.gd` → yeni `_bitis_yerlesimi`:
    - `sahne.bitis_ekrani.goster(12, 30, false)`, iki kare bekle.
    - Tekrar ve Menü butonlarının `get_global_rect()`'i ekranın içinde ve birbiriyle kesişmiyor.
    - Butonların üst kenarı `sahne.arena.merkez.y`'nin altında; `baslik`'ın alt kenarı üstünde.
    - Sonra `gizle()`.
- [x] **Adım 2 — Kaldığını gör:**
  - `calistir.gd -- test_yerlesim` (yeni `class_name` yoksa `--import` gerekmez).
  - `duman_durum.gd`.
  - Beklenen: KALDI.
- [x] **Adım 3 — Uygula** (sahne + betik + `Yerlesim.bitis`).
- [x] **Adım 4 — Aynı komutlar.** Beklenen: geçer. Duman çıktısında `SCRIPT ERROR` olmamalı (grep'le).

### Task 4: Oyun akışı — demo yok, kırık kalp kalır, Ant çalar

**Dosyalar:**
- Değiştir: `scriptler/oyun.gd`.
- Test: `testler/duman_durum.gd`, `testler/duman_oyun.gd`.

**Tüketir:** Task 1–3'ün arayüzleri.

**Değişecekler** (`oyun.gd`):
- `oyunu_bitir()` ve `_bolum_bitir(false)`:
  - Bugünkü gibi: ölüm sesi, pad söner, üretici durur, oklar temizlenir, `_kaybetmeyi_baslat()`.
  - Ek olarak `kalkan.visible = false`.
  - `Kaybetme.TOPLAM + KAYBETME_SONRASI` sonra hâlâ BITTI'deyse:
    - `bitis_ekrani.goster(...)` / `bolum_goster(...)` ve `bitis_ekrani.yerlesimi_uygula(...)`.
    - `Ses.kaybetme_baslat()` ve `kaybetme.atmaya_basla()`.
    - Rekor sesi bugünkü gibi.
  - `_bitis_demosunu_baslat()` çağrılmaz.
- `_bolum_bitir(true)`:
  - Kalp sağlam ve görünür kalır, kalkan gizlenir, `bolum_sonu` sesi.
  - `BITIS_GECIKMESI` sonra `bolum_goster(...)`, ardından `_menu_muzigi()` (pad kısık). Ant yok.
- `_bitis_demosu` ve `_bitis_demosunu_baslat()` tamamen kalkar. Kullanıldığı yerler: `_process`,
  `_menu_yerlesimini_uygula`, `_ekranlari_kapat`, `_bitis_demosunu_baslat`.
  - `_process` ve `_menu_yerlesimini_uygula`'daki `or (durum == Durum.BITTI and _bitis_demosu)`
    parçalarını sil; MENU yolu aynen kalmalı.
  - BITTI'de dünya dönüşümü kimlik (`Transform2D.IDENTITY`): arena oyundaki yerinde.
- `_process`: `kaybetme.calisiyor` iken bugünkü gibi `ilerle` ve `_donusum_uygula(kaybetme.donusum())`.
  Ek olarak `kaybetme.gorunur()` iken `kaybetme.ilerle(delta)` (atış). Dönüşüm uygulanmaz.
- `_ekranlari_kapat()`: `Ses.kaybetme_sustur()`, `kaybetme.durdur()`, `kalkan.visible = true`
  (`_goruntuyu_duzelt` zaten `kaybetme.durdur()` çağırıyor; çift çağrı zararsız).
- `_ekran_degisti()`:
  - BITTI'de kırık kalp görünüyorsa `kaybetme.yerlesim_guncelle(arena_cizim.kalp_noktalari(arena.merkez, arena.kalp_yaricapi), arena.merkez, arena.kisa_kenar)`.
  - Ayrıca `bitis_ekrani.yerlesimi_uygula(boyut)`.
- `KAYBETME_SONRASI` yorumundaki "TV kapanması" ifadesini güncelle.
- `_goruntuyu_duzelt()` yorumundaki "Kapanmış TV" ifadesini güncelle.

- [x] **Adım 1 — Dumanları yaz/güncelle** (`duman_durum.gd`):
  - Mevcut kaybetme senaryosu (≈ satır 760–775):
    - Canlandırma sürerken bitiş görünmez.
    - Görüntü **ezilmez**: `canvas_transform.get_scale()` ≈ 1.
    - Bittikten sonra bitiş görünür.
    - `sahne.kaybetme.gorunur()` doğru.
    - `Ses.kaybetme_caliyor()` doğru.
    - `not sahne.kalkan.visible`.
    - Hiç demo oku yok: 1 sn bekle, `sahne.oklar.get_child_count() == 0`.
  - Yeni `_bitisten_tekrarda_temiz`:
    - Öl, bitişi bekle, `bitis_ekrani.tekrar_istendi.emit()`.
    - Sonuç: `not Ses.kaybetme_caliyor()`, `not sahne.kaybetme.gorunur()`, `sahne.kalkan.visible`.
  - Yeni `_bolum_tamamlaninca_kalp_saglam`:
    - `bolumu_baslat("YAGMUR", 3)`, sonra `sahne._bolum_bitir(true)`.
    - `BITIS_GECIKMESI + 0.2` bekle.
    - Sonuç: `sahne.arena_cizim.kalp_gorunur`, `not sahne.kaybetme.gorunur()`,
      `not Ses.kaybetme_caliyor()`, `Ses.pad_caliyor()`.
  - Yeni `_canlandirmada_menuye_donus` (İnceleme odağı 2):
    - Öl, 0,2 sn sonra `ana_menuye_don()`.
    - `Kaybetme.TOPLAM + 0.5` bekle.
    - Sonuç: `not Ses.kaybetme_caliyor()`, `not bitis_ekrani.visible`.
  - Bekleme süreleri `Kaybetme.TOPLAM`/`KAYBETME_SONRASI`'ndan hesaplanmalı (sabit sayı yazma);
    ≈ satır 969'daki bekleme zaten öyle.
- [x] **Adım 2 — Kaldığını gör:** `duman_durum.gd`. Beklenen: yeni maddeler "-" ile, KALDI.
- [x] **Adım 3 — Uygula.**
- [x] **Adım 4 — Doğrula:**
  - `duman_durum.gd` → `DUMAN DURUM GECTI`.
  - `duman_oyun.gd` → `DUMAN GECTI`.
  - `calistir.gd` → `TUMU GECTI`.
  - Hiçbirinde `SCRIPT ERROR` yok (duman "GECTI" basıp yine de hata içerebilir; çıktıyı grep'le).
- [x] **Adım 5 — Ekran görüntüleri:**
  - Karalama dizininde bir `SceneTree` betiği oyunu başlatsın, ilk okta ölsün,
    `Kaybetme.TOPLAM + 1` sn sonra görüntü alsın: 1280x800 ve 540x1200.
  - Bölüm "Tamamlandı" için de birer görüntü al.
  - Kontrol: yazılar ve butonlar kalbin üstüne binmiyor, ekran dışına taşmıyor, kalkan ve ok yok.
  - Görüntüleri kullanıcıya göster; oranları gerekirse `yerlesim.gd` sabitlerinden ayarla.
- [x] **Adım 6 — PLAN.md §22.3**'ü işaretle (tarih, kısa not). APK'yı tablete yükle; kullanıcıya nasıl
  deneyeceğini söyle:
  - ana oyunda öl, kırık kalbi ve melodiyi dinle, Tekrar ve Menü'yü dene;
  - bir bölümü bitir;
  - bitişte ekranı döndür;
  - Ayarlar'dan tınıyı değiştir.
