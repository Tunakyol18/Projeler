# TheShield 4. Aşama: Bölümler — Uygulama Planı

> **Ajanlar için:** GEREKLİ ALT YETENEK: superpowers:executing-plans (kullanıcı Native seçti).
> Görev 1+2 bitince (PLAN §14.8 Adım 1) ve Görev 3 bitince (Adım 2) **tablet testi için durulur**;
> kullanıcı onaylayınca commit. Adımlar `- [ ]` kutularıyla takip edilir.

**Hedef:** Ana menüde her saldırının 4 hız kademeli, meydan okuma türü bölümünü oynatan Bölümler
ekranı; bölümler ana oyunda görülünce açılır, ulaşılan kademe kaydedilir.

**Mimari:** Yeni saf `BolumAkisi`, içindeki bir `SaldiriAkisi`'na `saldiri_kur(tanim, kademe_saniyesi)`
ile saldırıyı tekrar tekrar kurdurur ve serbest bölümü hiç çalıştırmaz; ok üreticiye ana oyunun
akışıyla aynı `ilerle(delta, t) -> Array` arayüzünü sunar, iki yeni olay ekler (`kademe`,
`tamamlandi`). `oyun.gd` bir bölüm modu kazanır; kalkan, çarpışma, çifte kalkan, pause ve geri tuşu
ortak kalır.

**Teknoloji:** Godot 4.7.2, GDScript.

**Spec:** [docs/PLAN.md](PLAN.md) §14 (ve geçerliliğini koruyan §5, §7, §12, §13).

## Genel Kısıtlar

- Sabit piksel koordinatı yok (§5.4) — sahnelerde mevcut çapa + ofset düzeni; renkler yalnızca `Tema.renk()`; ekran metni `tr()` (TR + EN); görseller `_draw()`; yeni PNG yok; font'ta olmayabilecek özel karakter yok.
- Kademe saniyeleri **0, 60, 120, 180**; kademe içinde hız sabit; her kademede saldırı **2** kez.
- Kademe, ikinci tekrarın son oku kalbe vardıktan sonra geçilir. Bölümde bloklarla çifte kalkan hakkı **kazanılmaz**; `"cifte_kalkan": true` tanımlı saldırılarda (Kuşatma, Çifte Girdap) her kademe başında hak verilir.
- Vuruşta hak yoksa bölüm biter; "Bu hızdan tekrar" ve pause **Tekrar** o an bulunulan kademeden başlatır; **Menü** Bölümler ekranına döner.
- Bölümde skor rekoru değişmez; "Daha hızlı!" bildirimi çıkmaz.
- Kayıt (Görev 3): saldırı başına tek sayı — 0 kilitli, 1–4 o kademeye kadar açık, 5 tamamlandı; hiç azalmaz; bozuk değer 0. "Test: tümü açık" yalnızca test sürümünde, varsayılan açık, açıkken bölümler kayda yazmaz.
- Ayar sayıları kendi sınıfının başında `const`. Adlar ve yorumlar Türkçe. Kademe numarası kodda **0 tabanlı** (0–3), ekranda 1–4.
- Her görev sonunda `calistir.gd` → `TUMU GECTI`, `duman_oyun.gd` → `DUMAN GECTI`, `duman_durum.gd` → `DUMAN DURUM GECTI`. Yeni `class_name` sonrası önce `--import`.
- Commit yalnızca kullanıcı tablette onaylayınca.

## İnceleme Odağı

1. **Kademe geçişi sırasında pause:** Nefes/bekleme süreleri duraklamada akmamalı (akış yalnız `ilerle` ile akar). → Görev 2 `duman_durum` `_bolumde_pause_menu_bolumlere_doner` içinde pause süresince kademe değişmediği de doğrulanır.
2. **Bölümden sonra ana oyun:** Menüden kaydırınca bölüm modu tamamen kalkmalı (skor görünür, hak bloklarla kazanılır, rekor çalışır). → Görev 2 `_bolumden_sonra_ana_oyun_temiz`.
3. **Bölümler ekranında kaydırma:** Oyunu başlatmamalı. → Görev 2 `_bolumler_ekrani_ve_geri_tusu`.
4. **Çifte kalkan açıkken yeni kademe:** Açık karşı kalkan kapanmamalı; yalnızca hak tazelenir. → Görev 2 `_kademede_hak_verilir`.
5. **Bölüm biterken (0,5 sn gecikmede) geri tuşu:** Bölümler ekranına dönmeli, bitiş ekranı sonradan üstüne açılmamalı. → Görev 2 `_bolum_bitince_geri_tusu`.

---

### Görev 1: `BolumAkisi` (saf, testli)

**Dosyalar:**
- Oluştur: `scriptler/bolum_akisi.gd`, `testler/test_bolum_akisi.gd`
- Değiştir: `scriptler/saldiri_akisi.gd`, `scriptler/saldirilar.gd`, `testler/test_akis.gd`

**Arayüzler — Üretir:**
- `SaldiriAkisi.kalan_varis() -> float` — yoldaki okların en geç varışına kalan süre (`max(an) - _saat`, yoksa 0).
- `Saldirilar.bul(ad: String) -> Dictionary` — tanımı döner (yoksa `{}`). Kuşatma ve Çifte Girdap tanımına `"cifte_kalkan": true`.
- `class_name BolumAkisi extends RefCounted`:
  - `const KADEMELER := [0.0, 60.0, 120.0, 180.0]`, `const TEKRAR := 2`, `const KADEME_NEFESI := 1.5` (kademe olayından ilk isim kartına), `const TEKRAR_ARASI := 0.8` (son ok vardıktan sonra).
  - `var tanim: Dictionary`, `var kademe: int`, `var tamamlandi := false`
  - `func _init(rng: RandomNumberGenerator, tanim_: Dictionary, baslangic_kademe: int)`
  - `func hiz_saniyesi() -> float` → `KADEMELER[kademe]`
  - `func ilerle(delta: float, _t: float) -> Array` — `t` yok sayılır, iç akışa `hiz_saniyesi()` verilir. Olaylar: iç akışınkiler (`kart`, `uyari`, `duyuru`) + `{ "tur": "kademe", "kademe": int, "hak": bool }` + `{ "tur": "tamamlandi" }`. Tamamlandıktan sonra hep `[]`.
  - Aşamalar: NEFES → (iç akış `saldiri_kur`, `kart` olayı) SALDIRI → iç akış `SERBEST`'e dönünce (o çağrıda serbest çalışmaz) bekleme `kalan_varis() + TEKRAR_ARASI` → sonraki tekrar / sonraki kademe (`kademe` olayı) / `tamamlandi`. İç akış `SERBEST`'teyken `ilerle`'si **çağrılmaz**.

- [ ] **Adım 1: Kırmızı testler** — `testler/test_bolum_akisi.gd` (yardımcı: `_calistir(ad, baslangic) -> Array` her olaya `"an"` saatini ekleyerek `tamamlandi`'ya kadar 0,05 adımla koşar, en fazla 300 sn):
  - `test_ilk_olay_kademe`: `BolumAkisi.new(rng, Saldirilar.bul("GIRDAP"), 2)`; ilk `ilerle(0.0, 0.0)` → `[{tur:"kademe", kademe:2, hak:false}]`; `hiz_saniyesi() == 120.0`.
  - `test_olay_sirasi`: YAGMUR, başlangıç 0 → `kademe` olaylarının sırası `[0,1,2,3]`; her iki `kademe` arasında tam **2** `kart`; son olay `tamamlandi`; başka tür yalnızca `uyari`.
  - `test_serbest_ok_yok`: YAGMUR kademe başına `uyari` sayısı `2 * 9 = 18`.
  - `test_son_ok_varmadan_gecmez`: her `uyari` için varış = `an + UYARI_SURESI (+SAHTE) + Zorluk.varis_suresi(kademe saniyesi) * sure * KALP_YOL_ORANI`; sonraki `kademe` (ve `tamamlandi`) olayının `an`'ı ≥ önceki kademenin en geç varışı + `TEKRAR_ARASI` − 0,06.
  - `test_hak_cifte_saldirilarda`: KUSATMA ve CIFTE_GIRDAP `kademe` olaylarında `hak == true`, GIRDAP'ta `false`.
  - `test_bolumler_adil`: `Saldirilar.LISTE`'deki her saldırı başlangıç 0'dan → `test_varislar_adil` ile aynı ölçüt, ihlal 0.
  - `test_tamamlaninca_sessiz`: `tamamlandi`'dan sonra 20 kez `ilerle(0.1, 0)` → hep `[]`, `tamamlandi == true`.
  - `test_akis.gd`'ye `test_kalan_varis`: yeni akışta `kalan_varis() == 0.0`; serbestte ilk `uyari` üretilince `kalan_varis() > 0`.
- [ ] **Adım 2:** `--import` sonra `calistir.gd` → yeni testler KALDI (betik yok / metot yok), diğerleri geçer.
- [ ] **Adım 3:** `kalan_varis`, `Saldirilar.bul`, `"cifte_kalkan"` alanı ve `BolumAkisi`'nı yaz.
- [ ] **Adım 4:** `--import`, `calistir.gd` → `TUMU GECTI`.

---

### Görev 2: Oyunda bölüm modu + Bölümler ekranı (her şey açık)

**Dosyalar:**
- Oluştur: `arayuz/bolumler_ekrani.gd`, `arayuz/bolumler_ekrani.tscn`
- Değiştir: `scriptler/ok_uretici.gd`, `scriptler/oyun.gd`, `sahneler/oyun.tscn`, `scriptler/durum.gd`, `arayuz/hud.gd`, `arayuz/bitis_ekrani.gd`, `arayuz/ana_menu.gd`, `arayuz/ana_menu.tscn`, `ceviri/metinler.csv` (+ `.translation` yeniden üretilir), `testler/test_ceviri.gd`, `testler/duman_durum.gd`

**Arayüzler — Tüketir:** Görev 1'in `BolumAkisi`, `Saldirilar.bul`.
**Üretir:**
- `OkUretici.baslat(kaynak = null)` — `kaynak` verilirse akış odur, yoksa `SaldiriAkisi.new(_rng)`; `akis` tipsiz. Yeni sinyaller `kademe_basladi(kademe: int, hak: bool)`, `bolum_tamamlandi`.
- `Durum.BOLUMLER`.
- `oyun.gd`: `var bolum_adi := ""` (boş = ana oyun), `var bolum_kademe := 0`, `var bolum_akisi: BolumAkisi`, `func bolumu_baslat(ad: String, kademe: int)`, `func bolumler_ekranini_ac()`, `func _kademe_basladi(kademe: int, hak: bool)` (üreticinin sinyaline bağlı), `func _bolum_bitir(tamam: bool)`. `oyunu_baslat` bölüm modunu temizler. Bitiş/pause `tekrar_istendi` ve `menu_istendi` moda göre yönlenir (bölümde: `bolumu_baslat(bolum_adi, bolum_kademe)` / `bolumler_ekranini_ac()`).
  - `_process`: bölümde `t = bolum_akisi.hiz_saniyesi()` (varış ve `uretici.ilerle` için), eşik bildirimi yok; ana oyunda değişmez.
  - `_blok_say`: bölümde `cifte.blok_kaydet()` çağrılmaz (sadece blok sesi), rekor/skor yazısı yok.
  - `kademe_basladi`: `bolum_kademe` güncellenir, HUD bildirimi `tr("HIZ") % [k+1, 4]`, HUD başlığı; `hak` ise `cifte.hak_var = true` + `hud.cifte_kalkan_hazir(true)` (açık karşı kalkana dokunulmaz).
  - Vuruşta hak yoksa / `bolum_tamamlandi`: `_bolum_bitir(tamam: bool)` — `oyunu_bitir`'in bölüm karşılığı (ses: başarısızlıkta `olum`, başarıda `halka_kazan`), `BITIS_GECIKMESI` sonra `durum == BITTI` ise `bitis_ekrani.bolum_goster(...)`.
  - Geri tuşu: `BOLUMLER` → ana menü; `BITTI` bölümdeyse → Bölümler ekranı. `_yon_girdisi` yalnız `MENU`'de oyunu başlatır (değişmez; `BOLUMLER` başlatmaz).
- `Hud.bolum_goster(metin: String)` — skor etiketine daha küçük puntoyla "Girdap · Hız 2/4"; `skor_goster` eski punto ve davranışa döner.
- `BitisEkrani.bolum_goster(saldiri_metni: String, kademe: int, tamam: bool)` — başlık saldırı adı; değer "k+1/4"; tamamda `TAMAMLANDI` vurgulu; Tekrar butonu `BU_HIZDAN` (tamamda `YENIDEN`, kademe 0'dan); Menü butonu `BOLUMLER`. `goster()` gizlenen her etiketi yeniden görünür yapar.
- `BolumlerEkrani` (Control): `signal bolum_secildi(ad: String, kademe: int)`, `signal geri_istendi`; `goster()`, `gizle()`, `kademe_butonu(ad: String, kademe: int) -> Button`. `Saldirilar.LISTE` sırasıyla satır (ad + 4 buton "1"–"4"), üstte Geri; `ScrollContainer` içinde; 720 kısa kenarda 8 satır kaydırılarak erişilebilir.
- `AnaMenu`: `signal bolumler_istendi`, `BolumlerButonu` TemaButonu'nun hemen üstünde aynı boyutta.
- Çeviriler (TR / EN): `BOLUMLER` Bölümler / Levels, `GERI` Geri / Back, `HIZ` "Hız %d/%d" / "Speed %d/%d", `BU_HIZDAN` Bu hızdan / This speed, `TAMAMLANDI` Tamamlandı! / Complete!. `test_ceviri` GEREKLI listesine eklenir.

- [ ] **Adım 1: Kırmızı duman senaryoları** — `duman_durum.gd`'ye:
  - `_bolumler_ekrani_ve_geri_tusu`: menüdeyken `bolumler_ekranini_ac()` → `durum == BOLUMLER`, ekran görünür, ana menü gizli; `_yon_girdisi(Yon.UST)` → hâlâ `BOLUMLER`; `_geri_tusu()` → `MENU`.
  - `_bolum_dugmesi_bolumu_baslatir`: `bolumler_ekrani.kademe_butonu("GIRDAP", 2).pressed.emit()` → `durum == OYUN`, `bolum_adi == "GIRDAP"`, `bolum_kademe == 2`.
  - `_bolum_vurulunca_biter_ve_bu_hizdan_tekrar`: `bolumu_baslat("FIRTINA", 1)`, kalkana dokunmadan ≤ 20 sn bekle → `durum == BITTI`; 0,6 sn sonra bitiş ekranı görünür ve Tekrar yazısı `tr("BU_HIZDAN")`; `bitis_ekrani.tekrar_istendi.emit()` → `OYUN`, `bolum_kademe == 1`.
  - `_bolumde_pause_menu_bolumlere_doner`: `bolumu_baslat("YAGMUR", 0)`, `duraklat()`, 2 sn bekle → `bolum_kademe` ve akışın `kademe`'si değişmemiş; `pause_ekrani.menu_istendi.emit()` → `BOLUMLER`.
  - `_kademede_hak_verilir`: `bolumu_baslat("KUSATMA", 0)`, 0,1 sn → `cifte.hak_var`; `cifte_kalkan_ac()`; `bolum_akisi`'na elle `kademe` olayı yerine `_kademe_basladi(1, true)` çağır → `cifte.acik` ve `cifte.hak_var` ikisi de true.
  - `_bolumden_sonra_ana_oyun_temiz`: bölüm başlat, `ana_menuye_don()`, `oyunu_baslat()` → `bolum_adi == ""`, `uretici.akis is SaldiriAkisi`, `hud.skor_etiketi.text == "0"`.
  - `_bolum_bitince_geri_tusu`: bölümde `_bolum_bitir(false)` çağır, hemen `_geri_tusu()` → `BOLUMLER`; 0,7 sn sonra bitiş ekranı görünmez.
- [ ] **Adım 2:** `duman_durum.gd` → `DUMAN DURUM KALDI` (metot/düğüm yok hataları).
- [ ] **Adım 3:** Arayüzleri yukarıdaki gibi yaz; çevirileri ekleyip `--import`.
- [ ] **Adım 4:** `calistir.gd` → `TUMU GECTI`; `duman_oyun.gd` → `DUMAN GECTI`; `duman_durum.gd` → `DUMAN DURUM GECTI`.
- [ ] **Adım 5:** Kendi kontrolün: export + tablete kur (adb bağlıysa), `screencap` ile ana menü ve Bölümler ekranında çakışma olmadığını gör. PLAN §14.11 Adım 1'i "tablet testi bekliyor" diye not et. **Dur — kullanıcı tablet testi.**

---

### Görev 3: Kilit ve ilerleme (PLAN §14.8 Adım 2)

**Dosyalar:**
- Değiştir: `autoload/kayit.gd`, `testler/test_kayit.gd`, `scriptler/oyun.gd`, `arayuz/bolumler_ekrani.gd` (+ `.tscn`), `ceviri/metinler.csv`, `testler/test_ceviri.gd`, `testler/duman_durum.gd`, `docs/PLAN.md` (§8 notu zaten var)

**Arayüzler — Üretir:**
- `Kayit`: `var bolumler := {}` (ad → int), `var test_tumu_acik := OS.is_debug_build()` (kaydedilmez);
  `func bolum_ulasilan(ad: String) -> int`, `func saldiri_goruldu(ad: String) -> void` (0 ise 1), `func kademe_gecildi(ad: String, kademe: int) -> void` (değer = max(değer, kademe + 2), en çok 5); ikisi de değişince `kaydet()`. Dosyada `[bolumler]` bölümü; tam sayı olmayan / aralık dışı değer 0.
- `oyun.gd`: ana oyunda `saldiri_basladi` → `Kayit.saldiri_goruldu(ad)`; bölümde `test_tumu_acik` kapalıyken `kademe_basladi(k)` (k > bölümün başladığı kademe) → `kademe_gecildi(ad, k - 1)`, `bolum_tamamlandi` → `kademe_gecildi(ad, 3)`.
- `BolumlerEkrani`: ulaşılan değere göre kilitli satır ("?" + `tr("ACILIS_IPUCU") % maxi(giris, ILK_SERBEST)`, buton yok/devre dışı), ulaşılmamış kademe butonları devre dışı, 5'te `TAMAMLANDI` yazısı; `test_tumu_acik` açıkken her şey açık. Yalnız test sürümünde görünen `TestButonu` ("Test: tümü açık: Açık/Kapalı") `Kayit.test_tumu_acik`'i değiştirir ve listeyi yeniler.
- Çeviriler: `ACILIS_IPUCU` "%d. sn'den sonra çıkar" / "Appears after %d s", `TUMU_ACIK` "Test: tümü açık" / "Test: all open", `ACIK` Açık / On, `KAPALI` Kapalı / Off.

- [ ] **Adım 1: Kırmızı testler**
  - `test_kayit.gd`: `test_bolum_varsayilan_kilitli` (`bolum_ulasilan("GIRDAP") == 0`); `test_saldiri_goruldu` (0→1, değeri 3 olan 3 kalır); `test_kademe_gecildi_azalmaz` (`kademe_gecildi(ad,2)` → 4, sonra `(ad,0)` → 4, `(ad,3)` → 5); `test_bolum_kaydet_yukle`; `test_bozuk_bolum_degeri` (dosyaya `"x"` ve `9` yaz → 0).
  - `duman_durum.gd`: `_ana_oyunda_kart_kilidi_acar` (kayıt yolu duman dosyası, `bolumler` boş; `oyunu_baslat()` ve ilk `kart` olayına kadar bekle (≤ 15 sn) → o saldırının değeri 1); `_tumu_acik_kapaliyken_kilit` (`Kayit.test_tumu_acik = false`, ekranı aç → GIRDAP'ın `kademe_butonu(…,0).disabled`); `_kapaliyken_kademe_kaydedilir` (değer 1 iken `bolumu_baslat("YAGMUR",0)`, `_kademe_basladi(1,false)` → değer 2); `_tumu_acikken_kayda_yazilmaz`.
- [ ] **Adım 2:** `calistir.gd` ve `duman_durum.gd` → KALDI.
- [ ] **Adım 3:** Yaz; çevirileri ekle, `--import`.
- [ ] **Adım 4:** Üç komut → `TUMU GECTI`, `DUMAN GECTI`, `DUMAN DURUM GECTI`.
- [ ] **Adım 5:** Tablete kur, PLAN §14.11 notu. **Dur — kullanıcı tablet testi** (düğme kapalıyken 45 sn sonrası Girdap/Ping-Pong açılır; 2. kademe geçilince 3. buton açılır; uygulama yeniden açılınca ilerleme durur).
