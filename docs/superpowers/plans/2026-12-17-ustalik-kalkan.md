# Ustalıkta seviyeye bağlı tam kalkan + skinli Kurtarıcı animasyonları — Uygulama planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ustalıkların 5+ seviyelerinde blokla tam kalkan, 8+'da Kurtarıcı; Kurtarıcı kazanma ve patlama
animasyonlarında 4 parça oyuncunun kalkan skini olarak çizilir.

**Architecture:** Eşik ve izin `CifteKalkan`'da saf statik fonksiyonlar; `blok_kaydet` eşik/izin alan
bir çekirdeğe devreder. `oyun.gd` ustalık bloğunda bu çekirdeği seviyeye göre çağırır. `arena_cizim.gd`
çizimde `KalkanCizim.ciz` kullanır; ilk kazanım yerinde büyüyerek belirir.

**Tech Stack:** Godot 4.7 GDScript, kendi test koşucusu (`testler/calistir.gd`).

**Spec:** `docs/superpowers/specs/2026-12-17-ustalik-kalkan-design.md`

## Global Constraints
- Sabit piksel yok; boyutlar `arena.halka_yaricapi` / `arena.kisa_kenar` oranı.
- Renk sabiti yazma; skin renkleri `KalkanCizim` içinde kalır.
- Oyun ayarı sayıları tek yerde (`CifteKalkan` sabitleri).
- Adlar/yorumlar Türkçe. Leveller modu (tek can) ve ana oyunun 50/25 kuralı değişmez.

## Review Focus
- Boss (`seviye == seviye_sayisi()` = 8, 0 tabanlı) → 25 + Kurtarıcı olmalı (`test_ustalik_boss_kurtarici`).
- Halka doluyken ve güçlenme kapalıyken (seviye 5–7) sayaç ilerlememeli, KAZANC_GUCLU dönmemeli.
- Bölüm test modu / Leveller: `_level_modunda()` true iken ustalık kazanımı çalışmamalı (zaten `_blok_say` erken döner; dokunma).
- Mavi devam sonrası `cifte` sıfırlanırsa sayaç baştan sayar — kabul (yeni davranış eklenmez).
- `halka_kazanildi` boss/Kıskaç `hak_ver` yolunda da çağrılır → orada da büyüyerek belirme; 4 yön yok.

---

### Task 1: CifteKalkan ustalık eşikleri

**Files:** Modify `scriptler/cifte_kalkan.gd`; Test `testler/test_cifte_kalkan.gd`

**Interfaces — Produces:**
- `const USTALIK_HALKA_SEVIYE := 4`, `USTALIK_HIZLI_SEVIYE := 6`, `USTALIK_KURTARICI_SEVIYE := 7` (0 tabanlı; yorumda 1 tabanlı 5/7/8)
- `static func ustalik_gereken(seviye: int) -> int` → `<4: 0`, `4–5: HALKA_BLOK_YAVAS`, `>=6: HALKA_BLOK_HIZLI`
- `static func ustalik_guclenme_acik(seviye: int) -> bool` → `seviye >= 7`
- `func blok_kaydet_esik(gereken: int, guclenme_acik: bool) -> int`; `blok_kaydet(kademe)` = `blok_kaydet_esik(halka_gereken(kademe), true)`. Halka varken `guclenme_acik` false ise 0 döner, sayaç ilerlemez. `gereken <= 0` → 0.

- [ ] **Step 1: Testleri yaz:** `test_ustalik_gereken` (0,3→0; 4,5→50; 6,7,8→25), `test_ustalik_guclenme` (6→false, 7,8→true), `test_esik_guclenme_kapali` (halka dolu, 100 × `blok_kaydet_esik(25,false)` → hep 0, `guclu==false`, `guclenme_sayac==0`), `test_ustalik_boss_kurtarici` (seviye 8: 25 blokta KAZANC_HALKA, sonra 25 blokta KAZANC_GUCLU), `test_esik_sifir` (gereken 0 → halka dolmaz).
- [ ] **Step 2:** `... calistir.gd -- test_cifte_kalkan` → FAIL.
- [ ] **Step 3:** Uygula.
- [ ] **Step 4:** Aynı komut → GECTI (eski testler de).

### Task 2: oyun.gd ustalık bloğunda kazanım

**Files:** Modify `scriptler/oyun.gd` (`_ustalik_blok_say`, `_blok_say` sonundaki kazanç gösterimi)

**Interfaces — Consumes:** Task 1. `bolum_akisi.seviye` (0 tabanlı, boss = `seviye_sayisi()`).

- [ ] **Step 1:** Ana oyundaki kazanç gösterim bloğunu (`KAZANC_HALKA` → `_halkayi_goster()` + `Ses.an_cal("hak")`; `KAZANC_GUCLU` → `arena_cizim.halka_guclendi()` + `kalkan.kil_parla()` + ses) `_kazanci_goster(kazanc: int) -> void`'a çıkar; görev sayacı (`halka_kazan`) ana oyun tarafında kalır.
- [ ] **Step 2:** `_ustalik_blok_say` sonunda: `var gereken := CifteKalkan.ustalik_gereken(bolum_akisi.seviye)`; `gereken > 0` ise `_kazanci_goster(cifte.blok_kaydet_esik(gereken, CifteKalkan.ustalik_guclenme_acik(bolum_akisi.seviye)))`.
- [ ] **Step 3:** `--headless --quit` hatasız; `-- test_cifte_kalkan test_bolum_akisi` GECTI.

### Task 3: Animasyonlar

**Files:** Modify `scriptler/arena_cizim.gd`; Test `testler/test_halka_akis.gd` veya yeni `test_arena_cizim` yoksa mevcut duman testleri

- [ ] **Step 1:** `halka_kazanildi()`: `_kazanma_t` başlatma; `_halka_belirme = 0` → `_halka_tween` ile `_belirme_ayarla` 0→1 (`KAZANMA_BIRLESME` sn), `_dalga_t = 0`. `_draw`'da `halka_var and _kazanma_t>=0` dalı kalkar; halka normal çizilir.
- [ ] **Step 2:** `halka_guclendi()`: `_kazanma_t = 0` (guclu bayrağı hemen true kalsın ama `_guclu_parilti_ciz` `_kazanma_t < 0` iken çizilsin). `_process`'te bitince `halka_birlesti.emit()`, `_dalga_t = 0`, `_guclenme_t = 0`.
- [ ] **Step 3:** `_kazanma_birlesmesi_ciz`: halka normal çizilir, üstüne her yön için `KalkanCizim.ciz(self, halka_stil, arena.merkez + ofset, arena.halka_yaricapi, Yon.aci(y), kalinlik, 1.0 - e, _zaman, alfa)`. `aci` kuralını `kalkan.gd`'deki çağrıdan doğrula.
- [ ] **Step 4:** `_kurtarici_patlama_ciz`: yay yerine her yön için merkezi `arena.merkez + Yon.vektor(y) * (_patlama_yaricap - arena.halka_yaricapi)` olan, yarıçapı `arena.halka_yaricapi` olan `KalkanCizim.ciz`; `guc = 1 - 0.55*oran`.
- [ ] **Step 5:** `--quit` hatasız; tam test + iki duman testi; `duman_*` `_kazanma_t`'ye bakıyorsa güncelle.

### Task 4: PLAN + tablet

- [ ] PLAN.md İlerleme + §10a Ustalık maddesi + yeni bölüm; APK derle, yükle, kullanıcıya test adımları.
