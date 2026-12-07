# Ekran Düzeni Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Oyun ekranını baştan düzenlemek: sol üstte skor | rekor + hız oku kutusu, sol altta dokunulmayan ayna/halka göstergesi (ayna butonu kalkar), kutunun altında kayan saldırı adı, Bölümler ekranında saldırı görselleri.

**Architecture:** Her parça kendini `_draw()` ile çizen ayrı bir `Control` (`SkorKutusu`, `HizOku`, `YetenekGostergesi`, `SaldiriGorseli`); sayılar `Label`. Konumlar saf `Yerlesim.hud(ekran)` fonksiyonundan, kısa kenar oranlarıyla. `oyun.gd` bugün butonu/bildirimleri güncellediği yerlerde yeni `Hud` metotlarını çağırır.

**Tech Stack:** Godot 4.7 (GDScript), GL Compatibility.

**Spec:** `docs/PLAN.md` §19 (tasarım); taslaklar `build/ses_deneme/yerlesim2.html` (kutu, ok, yetenekler, kayan ad — çizim sayıları `hizOkuIc`, `skorKutusuIc`, `yetenekIc` içinde) ve `build/ses_deneme/saldiri_gorselleri.html` (yedi görsel).

## Global Constraints

- Sabit piksel yok: boyutlar kısa kenar `S` oranı (§19.5'teki sayılar). Ayar sayıları parçaların `const`'larında / `Yerlesim`'de.
- Renkler yalnızca `Tema.renk(...)`; yeni anahtar `rekor` (neon `#4DA3FF`, siyah_beyaz `#9A9A9A`).
- Ekrandaki her metin `tr()`; saldırı adı büyük harfe çevrilmez.
- Görseller kodla çizilir, PNG yok. Adlar ve yorumlar Türkçe.
- Testler: `calistir.gd` → `TUMU GECTI`; duman: `DUMAN GECTI`, `DUMAN DURUM GECTI`. Çalışırken yalnızca ilgili test dosyaları; görev sonunda tam koşu.
- Yeni `class_name` eklenince önce `--headless --path . --import`.
- Tema'ya bağlı betikler testlerde yalnızca yolla yüklenir (`ornek_olustur(yol)` / `load(yol)`); duman betikleri bu sınıfların adını doğrudan kullanamaz.
- Her görev sonunda: tablete yükle (CLAUDE.md), kullanıcıya nasıl deneyeceğini söyle, §19.9'a ilerleme satırı. Commit yalnızca kullanıcı isteyince.

## Review Focus

1. **Tekrar / menüye dönüş / yeni bölüm:** kutu skoru 0'a, oku doğru kademeye (sessizce) döndürür; kayan ad ve yetenek göstergesi eski koşudan kalmaz. → Task 2 duman `_tekrarda_hiz_oku_sifirlanir`, Task 4 duman (mevcut `_tekrar...` senaryosu güncellenir).
2. **Ekran dönüşü / güvenli alan:** dikey ↔ yatay ve çentik değişince kutu, duraklat ve yetenekler yeniden yerleşir, doğma çemberine binmez. → Task 1 `test_hud_dogma_cemberine_binmez` + duman güvenli alan senaryosu.
3. **Tema değişimi (Ayarlar, duraklatmada):** tüm yeni parçalar yeni renklerle yeniden çizilir. → Task 1 duman `_tema_degisince_kutu_yeniden_cizilir`.
4. **Rekor 0 iken ilk koşu:** gösterilen rekor skorla birlikte artar, "rekor geçildi" parlaması bir kez olur (her blokta değil). → Task 1 `test_rekor_gecildi_bir_kez`.
5. **Kart arka arkaya gelirse** (bölümde tekrar başı): önceki kayma kesilir, ad çakışmaz. → Task 4 duman `_ust_uste_kartta_ad_tek`.

---

### Task 1: Yerleşim, tema anahtarı ve skor kutusu

**Files:**
- Modify: `autoload/tema.gd` (`rekor` anahtarı iki temada)
- Modify: `scriptler/yerlesim.gd` (`hud()` + sabitler)
- Create: `arayuz/skor_kutusu.gd` (`class_name SkorKutusu`)
- Modify: `arayuz/hud.gd`, `arayuz/hud.tscn` (Skor etiketi → `SkorKutusu`; duraklat konumu koddan)
- Modify: `scriptler/oyun.gd` (`_bolum_yazisi` → yalnızca bölüm adı; ekran değişince `hud.yerlesimi_uygula`)
- Test: `testler/test_tema.gd`, `testler/test_yerlesim.gd`, Create `testler/test_skor_kutusu.gd`, `testler/duman_durum.gd`

**Interfaces:**
- Produces: `Yerlesim.hud(ekran: Vector2) -> Dictionary` → `{"kutu": Rect2, "duraklat": Rect2, "yetenek": Rect2, "ad_y": float, "telefon": bool}`. Sabitler: `HUD_KENAR 0.045`, `TELEFON_ORANI 1.8`, `TELEFON_UST 0.05`, `TELEFON_ALT 0.06`, `KUTU_EN 0.36`, `KUTU_ORAN 0.34`, `YETENEK_EN 0.28`, `YETENEK_ORAN 26.0/60.0`, `AD_ARALIGI 0.065`, `DURAKLAT_BOY 0.122`.
- Produces: `SkorKutusu` — `skor_goster(skor: int, rekor: int) -> bool` (true yalnızca skor rekoru bu çağrıda ilk kez geçtiyse), `bolum_goster(ad: String)`, `sifirla()`, `hiz_oku: HizOku` (Task 2 doldurur; bu görevde alt satır boş kalabilir), static `gosterilen_rekor(skor: int, rekor: int) -> int`.
- Produces: `Hud.yerlesimi_uygula(ekran: Vector2)`, `Hud.skor_kutusu: SkorKutusu`; `Hud.skor_goster(skor)` kutuyu `Kayit.rekor` ile günceller.

- [ ] **Step 1: Failing tests.**
  - `test_tema.gd`: `ANAHTARLAR`'a `"rekor"` ekle.
  - `test_yerlesim.gd`:
    - `test_hud_kutu_sol_ustte`: `Vector2(1280, 800)` için `kutu.position ≈ (0.045·800, 0.045·800)`, `kutu.size.x ≈ 0.36·800`, `kutu.size.y ≈ kutu.size.x·0.34`; `duraklat.end.x ≈ 1280 − 0.045·800`; `yetenek.position.x ≈ 0.045·800`, `yetenek.end.y ≈ 800 − 0.045·800`; `telefon == false`.
    - `test_hud_telefon_paylari`: `Vector2(2400, 1080)` → `telefon`, `kutu.position.y ≈ (0.045 + 0.05)·1080`, `yetenek.end.y ≈ 1080 − (0.045 + 0.06)·1080`; `Vector2(1080, 2400)` aynı.
    - `test_hud_dogma_cemberine_binmez`: dört şekil (1280×800, 800×1280, 2400×1080, 1080×2400) için kutu ve yetenek dikdörtgenlerinin merkeze en yakın noktası merkezden `> 0.45·S`.
  - `test_skor_kutusu.gd`:
    - `test_gosterilen_rekor`: `(5, 10) → 10`, `(12, 10) → 12`, `(0, 0) → 0`.
    - `test_rekor_gecildi_bir_kez`: yeni örnek, `skor_goster(3, 5)` false, `skor_goster(6, 5)` true, `skor_goster(7, 5)` false; `sifirla()` sonrası `skor_goster(6, 5)` yine true.
    - `test_rekor_sifirken_gecilmis_sayilmaz`: `skor_goster(0, 0)` false, `skor_goster(1, 0)` true.
  Run: `... calistir.gd -- test_tema test_yerlesim test_skor_kutusu` → Expected: KALDI (eksik anahtar / fonksiyon / dosya).
- [ ] **Step 2: Implement.** `tema.gd` anahtarı; `Yerlesim.hud` (S = kısa kenar; duraklat kare `DURAKLAT_BOY·S`, sağ üst, üst kenarı kutuyla aynı); `SkorKutusu` (§19.5 iç düzeni; iki `Label` çocuk `Skor`/`Rekor`, yazı boyu kutu enine göre `ArayuzStil.yazi` ile; `Rekor` rengi `rekor`; bölümde tek `Label` ortada, ayraçlar yalnızca yatay; rekor geçilince `Rekor` 0,4 sn'de parlayıp söner — `modulate` tween). `hud.tscn`: `Skor` düğümü yerine `SkorKutusu`; `Hud.yerlesimi_uygula` kutu/duraklat dikdörtgenlerini uygular; `oyun.gd` `_ekran_degisti`'nde ve güvenli alan değişince çağırır (HUD'un iç boyutuyla). `_bolum_yazisi` yalnızca `tr("SALDIRI_" + bolum_adi)`.
  Run: Step 1 komutu → Expected: `TUMU GECTI`.
- [ ] **Step 3: Duman.** `duman_durum.gd`: satır 295'teki `skor_etiketi.text` kontrolü `hud.skor_kutusu` skor yazısına; satır 385 FPS çakışması `skor_kutusu.get_global_rect()` ile. Yeni senaryo `_tema_degisince_kutu_yeniden_cizilir`: oyun başlat, `Tema.sonraki()`, bir kare bekle, `skor_kutusu` rekor etiketi rengi `Tema.renk("rekor")`. Yeni senaryo `_bolumde_kutu_bolum_adi`: `bolumu_baslat("GIRDAP", 1)` → kutu yazısı `tr("SALDIRI_GIRDAP")`, "Hız" içermez.
  Run: `--script res://testler/duman_durum.gd` → Expected: `DUMAN DURUM GECTI`.
- [ ] **Step 4: Tablet.** Tam koşu (`calistir.gd`, iki duman), APK yükle; kullanıcıya: "yatay/dikey çevir, kutu sol üstte, rekor mavi; bölümde kutuda bölüm adı". §19.9'a satır.

### Task 2: Hız oku ve kademe sesi

**Files:**
- Create: `arayuz/hiz_oku.gd` (`class_name HizOku`)
- Modify: `arayuz/skor_kutusu.gd` (alt satıra `HizOku`)
- Modify: `scriptler/oyun.gd` (kademe takibi; `DAHA_HIZLI` bildirimi kalkar; bölümde `HIZ` bildirimi kalkar)
- Modify: `scriptler/zorluk.gd` (`BILDIRIM_ESIKLERI`, `esik_gecildi_mi` silinir), `ceviri/metinler.csv` (`DAHA_HIZLI`, `HIZ` silinir)
- Test: Create `testler/test_hiz_oku.gd`; Modify `testler/test_zorluk.gd` (eşik testi silinir), `testler/test_ceviri.gd` (iki anahtar listeden çıkar), `testler/duman_durum.gd`

**Interfaces:**
- Consumes: `SkorKutusu.hiz_oku`.
- Produces: `HizOku` — `kademe: int` (1–4), `kademe_ayarla(yeni: int, sesli: bool)` (yükselişte ve `sesli` ise 0,25 sn 1,25× büyüyüp parlar ve `Ses.an_cal("kademe")`), static `kademe_bul(t: float) -> int` (`BolumAkisi.KADEMELER` ile). `Hud.hiz_kademesi(kademe: int, sesli: bool)`.

- [ ] **Step 1: Failing tests.** `test_hiz_oku.gd`: `test_kademe_bul` — `0 → 1`, `59.9 → 1`, `60 → 2`, `119.9 → 2`, `120 → 3`, `180 → 4`, `500 → 4` (betik yolla yüklenir, static çağrı). `test_kademe_ayarla_sinirlar`: örnek; `kademe_ayarla(0, false)` → 1, `kademe_ayarla(9, false)` → 4.
  Run: `... calistir.gd -- test_hiz_oku` → Expected: KALDI.
- [ ] **Step 2: Implement `HizOku`.** Çizim 60×24 birimlik kutuya ölçeklenir; değerler `yerlesim2.html` `hizOkuIc` ile birebir (§19.5): renk `siradaki_ok`, rüzgâr `ok`, ışıma `Isima.cizgi/parilti`. 1. kademede `_process` ile α 0,45↔0,85 (~1,2 sn); diğerlerinde `_process` kapalı (`set_process`). Yeniden çizim yalnızca durum değişince ve 1. kademede.
  Run: Step 1 komutu → Expected: `TUMU GECTI`.
- [ ] **Step 3: Bağla.** `oyun.gd`: ana oyunda her karede `HizOku.kademe_bul(gecen_sure)` önceki kademeden büyükse `hud.hiz_kademesi(k, true)`; `oyunu_baslat`'ta `hud.hiz_kademesi(kademe_bul(baslangic), false)`. Bölümde `bolumu_baslat` ve `_kademe_basladi` → `hud.hiz_kademesi(kademe + 1, false)` (ses `_kademe_basladi`'daki mevcut `Ses.an_cal("kademe")`; `bildirim_goster` satırı silinir). `DAHA_HIZLI` satırı ve `Zorluk` eşikleri, çeviriler ve ilgili testler silinir.
- [ ] **Step 4: Duman.** `duman_durum.gd` yeni `_ana_oyunda_60_snde_kademe_2`: `oyunu_baslat(59.5)`, ~0,6 sn bekle → `hud.skor_kutusu.hiz_oku.kademe == 2` ve `sesler`'de `kademe_` ile başlayan bir ad. `_tekrarda_hiz_oku_sifirlanir`: 130 sn'den başlat (kademe 3), `_tekrar()` → kademe 1, yeni `kademe_` sesi yok.
  Run: duman_durum → Expected: `DUMAN DURUM GECTI`.
- [ ] **Step 5: Tablet.** Tam koşu, APK; kullanıcıya: "menüdeki Test: 130 sn ile başla, ok 3. kademede rüzgârlı; 180. sn'de 4'e geçerken parlar ve kademe sesi çalar". §19.9.

### Task 3: Yetenek göstergesi; ayna butonu kalkar

**Files:**
- Create: `arayuz/yetenek_gostergesi.gd` (`class_name YetenekGostergesi`)
- Delete: `arayuz/cifte_kalkan_butonu.gd` (+ `.uid`)
- Modify: `arayuz/hud.gd`, `arayuz/hud.tscn` (`CifteKalkanButonu` → `YetenekGostergesi`; `cifte_kalkan_istendi`, `cifte_kalkan_hazir` kalkar)
- Modify: `scriptler/oyun.gd` (buton çağrıları → `hud.yetenekleri_goster`; `cifte_kalkan_istendi` bağlantısı kalkar)
- Test: Create `testler/test_yetenek_gostergesi.gd`; Modify `testler/duman_durum.gd` (165, 275, 770, 774), `testler/duman_oyun.gd` (55, 63)

**Interfaces:**
- Produces: `YetenekGostergesi` — `ayna: String` ("hazir"/"acik"/"yok"), `kalan_oran: float`, `halka: bool`, `goster(ayna_, kalan_oran_, halka_)`, static `ayna_durumu(hak_var: bool, acik: bool) -> String`. `Hud.yetenekleri_goster(ayna: String, kalan_oran: float, halka: bool)`, `Hud.yetenekler: YetenekGostergesi`.

- [ ] **Step 1: Failing tests.** `test_yetenek_gostergesi.gd`: `test_ayna_durumu` — `(true, false) → "hazir"`, `(false, true) → "acik"`, `(true, true) → "acik"`, `(false, false) → "yok"`. `test_goster_saklar`: `goster("acik", 0.5, true)` sonrası alanlar; `kalan_oran` 0–1'e kırpılır (`1.7 → 1.0`).
  Run: `... calistir.gd -- test_yetenek_gostergesi` → Expected: KALDI.
- [ ] **Step 2: Implement** (§19.5 ölçüleri, `yetenekIc` ile birebir; `MOUSE_FILTER_IGNORE`; ayna açıkken `_process`'te yeniden çizim, değilse kapalı).
- [ ] **Step 3: Bağla.** `oyun.gd`'de tek yardımcı `_yetenekleri_guncelle()`: `hud.yetenekleri_goster(YetenekGostergesi.ayna_durumu(cifte.hak_var, cifte.acik), cifte.kalan_sure / CifteKalkan.SURE, cifte.halka_var)` — bugün `cifte_kalkan_hazir` çağrılan her yerde (231, 371, 609, 618), halka kırılınca (553 civarı) ve ayna açıkken her karede (`_karsi_kalkani_guncelle` yanında). `_sahneyi_temizle`'de `goster("yok", 0, false)`. Çift dokunuş ve Boşluk aynen.
- [ ] **Step 4: Duman.** Buton kontrolleri `hud.yetenekler.ayna == "hazir"` / `!= "hazir"` ve `hud.yetenekler.halka` ile değişir; yeni kontrol: ayna açılınca `ayna == "acik"`. `hud.get_node_or_null("CifteKalkanButonu") == null`.
  Run: duman_durum, duman_oyun → Expected: `DUMAN DURUM GECTI`, `DUMAN GECTI`.
- [ ] **Step 5: Tablet.** Tam koşu, APK; kullanıcıya: "sağ alt buton yok; 40 blokta sol altta ayna ve halka yanar; çift dokununca aynanın yayları kısalarak söner; vurulunca halka kesikli olur". §19.9.

### Task 4: Kayan saldırı adı; eski kart ve bildirim etiketleri kalkar

**Files:**
- Modify: `arayuz/hud.gd`, `arayuz/hud.tscn` (`Bildirim`, `SaldiriKarti` → `SaldiriAdi` Label; `bildirim_goster`, `saldiri_karti_goster` kalkar)
- Modify: `scriptler/oyun.gd` (satır 70: `hud.saldiri_adi_goster(...)`)
- Test: Modify `testler/duman_durum.gd` (185–190), `testler/duman_oyun.gd` (86)

**Interfaces:**
- Consumes: `Yerlesim.hud(...)["ad_y"]`, `["kutu"]`.
- Produces: `Hud.saldiri_adi_goster(metin: String)`, `Hud.saldiri_adi: Label`. Sabitler (`hud.gd`): `AD_GELIS 0.28`, `AD_DURUS 1.4`, `AD_GIDIS 0.35`, `AD_YAZI 0.046`.

- [ ] **Step 1: Failing duman.** `duman_durum.gd` 185–190 senaryosu: `saldiri_adi_goster("TEST")` → hemen `saldiri_adi.visible`; `_tekrar()` → gizli. Yeni `_ad_kayip_cikar`: göster, `AD_GELIS + AD_DURUS + AD_GIDIS + 0.1` sn bekle → gizli. `_ust_uste_kartta_ad_tek`: iki kez arka arkaya göster → tek etiket, metin ikincisi. `duman_oyun.gd` 86: `SaldiriKarti` yerine `SaldiriAdi`.
  Run: duman_durum → Expected: hata (metot yok).
- [ ] **Step 2: Implement.** Etiket `ad_y` satırında; geliş: ekranın sağ kenarı dışından kutunun sol hizasına `EASE_OUT`; duruş; gidiş: `EASE_IN` ile `-(etiket eni)`'ne; bitince gizli. Yeni çağrı eski tween'i öldürür; `temizle()` gizler. Yazı `yazi` renginde, boyu `AD_YAZI·S`, harf aralığı geniş (`ArayuzStil.yazi` + tema sabiti).
  Run: duman_durum, duman_oyun → Expected: `DUMAN DURUM GECTI`, `DUMAN GECTI`.
- [ ] **Step 3: Tablet.** Tam koşu, APK; kullanıcıya: "saldırı başlarken adı kutunun altına sağdan kayarak gelir, durur, sola çıkar". §19.9.

### Task 5: Bölümler ekranında saldırı görselleri

**Files:**
- Create: `arayuz/saldiri_gorseli.gd` (`class_name SaldiriGorseli`)
- Modify: `arayuz/bolumler_ekrani.gd` (`_listeyi_kur`: satırın başına görsel)
- Test: Create `testler/test_saldiri_gorseli.gd`; Modify `testler/duman_durum.gd`

**Interfaces:**
- Produces: `SaldiriGorseli` — `ad: String`, const `ADLAR := ["KISKAC", "YAGMUR", "GIRDAP", "PINGPONG", "KUSATMA", "ALDATMACA", "FIRTINA"]`, static `cizer_var(ad: String) -> bool`.

- [ ] **Step 1: Failing tests.** `test_saldiri_gorseli.gd`: `test_her_saldirinin_gorseli_var` — `Saldirilar.LISTE`'deki her `ad` için `cizer_var(ad)`; `test_bilinmeyen_ad` — `cizer_var("YOK") == false`.
  Run: `... calistir.gd -- test_saldiri_gorseli` → Expected: KALDI.
- [ ] **Step 2: Implement.** 200 birimlik kutuda çizim, `Control` boyutuna ölçekli; `saldiri_gorselleri.html`'deki son haller birebir (kalp formülü `ArenaCizim.kalp_noktalari` ile aynı; yay, ok, kıvılcım, sarmal yol `OkYolu.kayma` mantığıyla; HTML bulanıklığı → düşük alfalı kalın yay + `Isima`). Bilinmeyen adda yalnızca kalp + kalkan.
  Run: Step 1 komutu → Expected: `TUMU GECTI`.
- [ ] **Step 3: Bağla + duman.** `_listeyi_kur`: her satırın ilk çocuğu `SaldiriGorseli` (`custom_minimum_size` = satır yüksekliği `dugme_min.y` × 1,4 kare). Duman `_bolumler_satirlarinda_gorsel`: Bölümler ekranını aç, her satırın ilk çocuğu `SaldiriGorseli` ve `ad` satırınki.
  Run: duman_durum → Expected: `DUMAN DURUM GECTI`.
- [ ] **Step 4: Tablet.** Tam koşu, iki duman, APK; ekran görüntüsü (`adb exec-out screencap`) ile görselleri taslakla karşılaştır; kullanıcıya: "Bölümler ekranında her satırın başında saldırının resmi". §19.9; commit için kullanıcıya sor.
