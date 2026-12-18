# Kurtarıcı elle + yük geri bildirimi düğmede + ulti saati — Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans (kullanıcı tek oturumda uygulama istedi). Adımlar `- [ ]`.

**Goal:** Yükte uçan kalkanı kaldırmak, Kurtarıcı'yı 4 yükte düğmeyle elle patlatmak (yavaşlayan 0,9 sn hareket),
Ustalıkta kalkan düğmesini açmak (ulti yok) ve ulti açılışına saat animasyonu eklemek.

**Architecture:** Saf mantık `Yetenekler`'de (eşikli blok kaydı + `patlat`), hareket eğrisi `Kurtarici`'de, çizimler
`ArenaCizim` / `YetenekDugmesi` / `BaloncukCizim`'de; bağlama `oyun.gd` + `hud.gd`.

**Tech Stack:** Godot 4.7 GDScript, kendi test koşucusu `testler/calistir.gd`.

**Spec:** `docs/superpowers/specs/2026-12-19-kurtarici-elle-design.md`

## Global Constraints
- Sabit piksel yok (kısa kenar/yarıçap oranı); renkler yalnız `Tema.renk(...)`; metinler `tr()` TR + EN.
- Ayar sayıları tek yerde: `Yetenekler` (eşikler, `ULTI_SURE := 10.0`, `USTALIK_YUK_ESIK := 6`), `Kurtarici`
  (süre/eğri), `BaloncukCizim` (saat).
- Adlar ve yorumlar Türkçe. Test: `<godot> --headless --path . --script res://testler/calistir.gd -- <dosyalar>`.

## Review Focus
1. Halka takılıyken 4 yükte düğmeye basılmadan ok değerse: normal kırılma, seri sıfırlanır, yük 0 — Task 5 testi.
2. Elle patlama seri **sıfırlamaz**, `tam_kalkan` görevini saymaz, mavi okları silmez — Task 5 duman adımı.
3. Kıskaç'ın bedava halkası takılıyken (yük kapalı/pasif) düğmeye basmak hiçbir şey yapmaz — Task 1 testi
   (`patlat` yük < 4 iken false).
4. Ustalık 1–4. seviyede düğme görünmez, 5. seviyede belirir; boss girişinde düğmeye hak gelir — Task 5 duman.
5. Ultide/duraklatmada saat animasyonu donar (BaloncukCizim `canli`) — Task 6 testi.

---

### Task 1: Yetenekler — eşikli kayıt, patlat, ULTI_SURE 10

**Files:** Modify `scriptler/yetenekler.gd`; Test `testler/test_yetenekler.gd`

**Interfaces — Produces:**
- `const ULTI_SURE := 10.0`, `const USTALIK_YUK_ESIK := 6`
- `func blok_kaydet_esik(puan: int, hak_esik: int, yuk_esik: int, halka_var: bool) -> int` — ulti dolumu yok;
  `hak_esik <= 0` → 0 döner; `yuk_esik <= 0` → yük yok (halka varken sayaç `hak_esik`'te durur). Halka yokken
  `hak_esik`'te hak (OLAY_HAK); halka varken `yuk_esik`'te yük (OLAY_YUK, 4.'sünde OLAY_HAZIR).
- `blok_kaydet(puan, kademe, halka_var)` kalkan kısmını `blok_kaydet_esik(puan, KALKAN_ESIK, KALKAN_ESIK if kademe >= YUK_KADEME else 0, halka_var)`
  ile yapar (kademe < KALKAN_KADEME ise kalkan kısmı atlanır); ulti kısmı aynen.
- `func patlat() -> bool` — `yuk >= AZAMI_YUK` ise yuk = 0, sayac = 0, true; değilse false.
- `func patlamaya_hazir() -> bool` — `yuk >= AZAMI_YUK`.

- [ ] Testler: `test_esikli_hak_50` (hak_esik 50: 49 blokta olay 0, 50.de OLAY_HAK), `test_esikli_yuk_6`
  (halka_var, yuk_esik 6: 24 blokta yuk 4 ve son olayda OLAY_HAZIR), `test_esikli_yuk_kapali` (yuk_esik 0, halka
  var: 100 blok → yuk 0), `test_patlat` (yuk 4 → true, yuk 0, sayac 0; yuk 3 → false, yuk 3 kalır),
  mevcut `ULTI_SURE` testi 10 ile geçer.
- [ ] Koş: `-- test_yetenekler` → önce FAIL, uygula, PASS.

### Task 2: Kurtarıcı hareket eğrisi

**Files:** Modify `scriptler/kurtarici.gd`; Test `testler/test_kurtarici.gd`

**Interfaces — Produces:** `const KURTARICI_SURE := 0.9`, `const FIRLAMA_BITIS := 0.25`, `const SUZULME_BITIS := 0.6`,
`const FIRLAMA_KAT := 1.6`, `const SUZULME_KAT := 1.75`; `static func yaricap_orani(t: float, bas: float, son: float) -> float`
(t 0..1). Eğri: `[0, 0.25]` ease-out kübik `bas → bas*1.6`; `[0.25, 0.6]` doğrusal `bas*1.6 → bas*1.75`;
`[0.6, 1]` ease-in kübik `bas*1.75 → son`. `ilerle` bunu kullanır. `oran()` aynı.

- [ ] Testler: `test_egri_firlama` (t=0.25 → 1.6·bas ±%1), `test_egri_suzulme` (t=0.6 → 1.75·bas; 0.25–0.6 arası
  artış < 0.2·bas), `test_egri_kacis` (t=1 → son), `test_egri_artan` (100 adımda azalmaz); mevcut süre testleri
  `KURTARICI_SURE` ile geçer.
- [ ] Koş: `-- test_kurtarici`.

### Task 3: Arena — yük uçuşu yok, patlama solması

**Files:** Modify `scriptler/arena_cizim.gd`; Test `testler/test_arena_yuk.gd`

- `yuk_eklendi(yuk)`: `_yuk_t` hiç başlamaz; yuk_sayisi yazılır, o çeyrek hemen parlak çizilir, `yuk_oturdu`
  sinyali hemen yayılır (kıvılcım + ses oyun tarafında aynen). 4.'sünde bugünkü güçlenme (halka_guclu, dalga, nabız).
  `_yuk_gelisi_ciz`, `YUK_GELIS`, `_yuk_t` silinir; `yuk_geliyor()` silinir ve oyun.gd'deki çağrıları kalkar (Task 5).
- `_kurtarici_patlama_ciz`: saydamlık `1 - clamp((oran - Kurtarici.SUZULME_BITIS) / (1 - SUZULME_BITIS))` (süzülürken tam
  görünür), kalınlık aynı formül.
- [ ] Testler: `test_arena_yuk.gd`'deki uçuş testleri şu hale gelir: `yuk_eklendi(2)` sonrası `yuk_oturdu` hemen 1 kez
  yayıldı, `yuk_sayisi == 2`; `yuk_eklendi(4)` → `halka_guclu == true`.
- [ ] Koş: `-- test_arena_yuk`.

### Task 4: Düğme geri bildirimi + HUD imzaları

**Files:** Modify `arayuz/yetenek_dugmesi.gd`, `arayuz/hud.gd`; Test `testler/test_yetenek_dugmesi.gd`

- Düğme: `YUK_NOKTA_ORANI` 0.085 → 0.13; dolu nokta çevresinde `Tema.parlama` iken ışıma; `yuk` artınca o nokta
  `YUK_POP_SURE := 0.25` sn pop (ölçek 1→1.5→1). `HAZIR` durumunda `tur == "kalkan"` ve `yuk >= AZAMI_YUK` ise HAZIR
  görünümü (pop, dalga, nefes) + 4 dolu nokta çizilir.
- HUD: `yetenekleri_guncelle(y: Yetenekler, kalkan_acik: bool, yuk_acik: bool, ulti_acik: bool, halka_var: bool)`.
  Kalkan: kapalı → GIZLI; halka varken `y.patlamaya_hazir()` → HAZIR(yuk 4); yuk_acik → KULLANIMDA(yuk); değilse PASIF;
  halka yokken hak → HAZIR; değilse DOLUYOR (`y.kalkan_orani()` yerine yeni `y.kalkan_orani_esik(hak_esik)` gerekmez:
  `Yetenekler.hak_esigi` alanı tutulur, `blok_kaydet_esik` her çağrıda yazar; `kalkan_orani()` onu kullanır).
- `yetenekler_gorunur(gorunur: bool, kademe_gorunur: bool = true)`: yeni `_kademe_modu`; `Yerlesim.hud(ekran, _kademe_modu)`
  ve kademe göstergesi görünürlüğü `_kademe_modu`'na bağlanır (Ustalık üst düzeni değişmez).
- [ ] Testler: `test_hazir_yuklu` (durum HAZIR, yuk 4 → çizim hatasız, `_hazir_t` başladı), `test_hud_ustalik`
  (`yetenekler_gorunur(true, false)` → kademe göstergesi gizli, kalkan düğmesi görünür olabilir), mevcutlar yeni
  imzaya uyarlanır.
- [ ] Koş: `-- test_yetenek_dugmesi`.

### Task 5: oyun.gd — elle patlama, normal kırılma, Ustalık

**Files:** Modify `scriptler/oyun.gd`, `ceviri/metinler.csv` (+ `--import`); Test `testler/duman_oyun.gd`, `testler/duman_durum.gd`

- `_kalkan_dugmesi()`: `bolum_adi != ""` engeli kalkar (Level engeli kalır). Kalkan açıklığı `_kalkan_acik()`:
  ana oyunda `Yetenekler.acik_mi("kalkan", kademe)`, Ustalıkta `CifteKalkan.ustalik_gereken(seviye) > 0`.
  Halka varken `yetenekler.patlamaya_hazir()` → `_kurtarici_patlat()`; değilse false.
- `_kurtarici_patlat()`: `yetenekler.patlat()`, `cifte.hakki_kullan()`, `arena_cizim.halka_patlat()`,
  `kurtarici.baslat(...)`, `_titrestir(TITRESIM_KIL_PAYI_MS)`, `Ses.an_cal("ayna_kir")`; donma, seri sıfırlama ve görev yok.
- VURUS dalı: `gucluydu` kolu silinir — her zaman `arena_cizim.halka_kirildi()`; `yetenekler.halka_kirildi()` hem ana
  oyun hem Ustalıkta.
- `_ustalik_blok_say`: `cifte.blok_kaydet_esik` yerine `yetenekler.blok_kaydet_esik(puan, CifteKalkan.ustalik_gereken(s),
  Yetenekler.USTALIK_YUK_ESIK if s >= CifteKalkan.USTALIK_KURTARICI_SEVIYE else 0, cifte.halka_var)` →
  `_yetenek_olaylarini_isle` (öğretici istekleri Ustalıkta zaten erken döner). Puan: kılpayında `Yetenekler.KIL_PAYI_PUANI`.
- `_seviye_basladi` boss: `cifte.halka_var = true` yerine halka yoksa `yetenekler.kalkan_hakki = true`.
- `bolumu_baslat`: `yetenekler = Yetenekler.new()`, `hud.yetenekler_gorunur(true, false)`.
- `_yetenek_hudunu_guncelle`: Ustalıkta `hud.yetenekleri_guncelle(y, ustalik_gereken(s) > 0, s >= USTALIK_KURTARICI_SEVIYE, false, halka)`,
  kademe göstergesi/kilit animasyonu yok; düğme 5. seviyede ilk kez açılınca `kilit_ac()`.
- `yuk_geliyor()` çağrıları kalkar (ses `_yuk_oturdu`'dan gelir).
- Çeviri `YUK_METIN`: TR "Kalkan kırılmadan her 25 blokta yük alır. 4 yükte kalkan düğmesine bas: kalkan patlar,
  okları siler." EN "While the shield holds, every 25 blocks adds a charge. At 4 charges press the shield button to
  blast the arrows away."
- [ ] Duman: `duman_oyun` — 4 yükle düğme → kurtarici aktif, seri sıfırlanmadı; 4 yükle VURUS → kırıldı, kurtarici
  pasif. `duman_durum` — Ustalık 4. seviye düğme gizli, 5. seviye görünür, boss girişinde `kalkan_hakki`.
- [ ] Koş: ilgili testler + `duman_oyun.gd`, `duman_durum.gd`.

### Task 6: Ulti saati

**Files:** Modify `scriptler/baloncuk_cizim.gd`; Test `testler/test_baloncuk_cizim.gd`

**Interfaces — Produces:** `const SAAT_HIZLI := 0.5`, `const SAAT_FREN := 0.08`, `const SAAT_SOLMA := 0.4`,
`const SAAT_YELKOVAN_HIZ := 5.0` (tur/sn), `const SAAT_AKREP_HIZ := 0.9` (tur/sn), `const SAAT_YAVAS := 0.02` (fren sonu çarpan),
`const SAAT_ORANI := 0.45` (baloncuk yarıçapı oranı); `static func saat_acilari(t: float) -> Vector2` (x akrep, y yelkovan, radyan,
-PI/2'den başlar); `func saat_alfasi() -> float`. `ac()` `_saat_t = 0`; `_process` `canli` iken ilerletir;
çizim: yarı saydam kadran halkası + 12 çentik + iki ibre, renk `Tema.renk("ulti_baloncuk")`, `SAAT_HIZLI+SAAT_FREN+SAAT_SOLMA` sonra çizilmez.
- [ ] Testler: `test_saat_hizli_sonra_yavas` (0.1–0.2 arası yelkovan açısal hızı > 0.6–0.7 arasının 20 katı; akrep için de
  > 10 katı), `test_saat_solar` (t > toplam → alfa 0), `test_saat_donar` (`canli=false` iken `_process` `_saat_t`'yi değiştirmez).
- [ ] Koş: `-- test_baloncuk_cizim`.

### Task 7: Belge, tam koşu, web, commit/push

- [ ] `docs/PLAN.md` sonuna §65 (kısa: kararlar, sabitler, nasıl denenir) + §10a'da Kurtarıcı satırı güncellenir.
- [ ] Tam koşu `calistir.gd` → `TUMU GECTI`, `duman_oyun` → `DUMAN GECTI`, `duman_durum` → `DUMAN DURUM GECTI`.
- [ ] `araclar/web_yayinla.ps1` ile web sürümü.
- [ ] Commit; `git push origin HEAD:yetenekler`.
