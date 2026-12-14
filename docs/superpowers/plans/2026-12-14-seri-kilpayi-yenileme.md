# Seri Sayacı ve Kıl Payı Yenilemesi — Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Seri sayacı ve Kıl Payı yazısının yerleşimini, stabil ±7°/±5° açılı sade görünümünü, ilk 10'daki tek başına `"SERİ!" → 10` geçişini, her blokta parlamayı ve her 50'de bir artan 8 renkli skalayı uygulamak.

**Architecture:** Mevcut `autoload/tema.gd`, `scriptler/yerlesim.gd` ve `arayuz/seri_gostergesi.gd` dosyaları doğrudan güncellenir; yeni düğüm, yeni çeviri anahtarı veya yeni ses eklenmez. Tüm ölçüler kısa kenar `s` oranıyla, tüm renkler `Tema.renk("seri_1..8")` ile alınır.

**Tech Stack:** Godot 4.7, GDScript 2.0 (statik tipleme), mevcut `calistir.gd` ve `duman_durum.gd` test altyapısı.

**Spec:** `docs/superpowers/specs/2026-12-14-seri-kilpayi-yenileme-design.md`

## Global Constraints
- Sabit piksel koordinatı yok; konum ve boyutlar ekran merkezi ve kısa kenar `s` oranıyla hesaplanır.
- Renkler yalnızca `Tema.renk(...)` ile alınır; scriptlerde renk sabiti yazılmaz.
- Ekranda görünen metinler `tr()` ile gelir (`SERI`, `SERI_SAYAC`, `KIL_PAYI` mevcut).
- Değişken/fonksiyon adları ve yorumlar Türkçe; statik tipleme zorunlu; LF + UTF-8.
- Commit/push yalnızca kullanıcı isteyince.

## Review Focus
1. **İlk 10 sırasında hızlı bloklar:** `"SERİ!"` girişi (`0,52 sn`) oynarken oyuncu 20'ye ulaşırsa bekleyen basamak kaybolmamalı, giriş bitince en güncel basamak (`20`) düşmeli.
2. **Giriş sırasında sıfırlanma:** `"SERİ!"` girişi oynarken halka kırılırsa (`sifirla`) giriş iptal olmalı ve ardından hayalet `10` düşmemeli.
3. **Kare/dar dikey ekran (`800×1280`, `720×1600`, `540×1200`):** Seri sayacı duraklat tuşuna, skor kutusuna veya ok yollarına binmemeli; ekran içinde kalmalı.
4. **Tema bütünlüğü:** 4 temanın hepsinde `seri_1`..`seri_8` anahtarları eksiksiz olmalı (`test_tema` geçmeli).
5. **Parlama kapalıyken (`Tema.parlama == false`):** `Tema.efekt("isima") == 0.0` olduğundan parıltı katmanı çizilmemeli, yazı yine okunaklı kalmalı.

---

### Task 1: Tema 8 Renkli Seri Skalası (`autoload/tema.gd`)

**Files:**
- Modify: `autoload/tema.gd`
- Test: `testler/test_tema.gd`

**Interfaces:**
- Produces: `Tema.renk("seri_1")` .. `Tema.renk("seri_8")` (tüm temalarda).

- [ ] **Step 1: `testler/test_tema.gd`'ye `seri_1..seri_8` doğrulamasını ekle**
  - `ANAHTARLAR` listesine `seri_5`, `seri_6`, `seri_7`, `seri_8` ekle.
  - `test_seri_sekiz_renk_benzersiz`: `seri_1..seri_8` renklerinin hepsinin benzersiz olduğunu doğrula.
- [ ] **Step 2: Testin kaldığını gör**
  - Run: `<godot> --headless --path . --script res://testler/calistir.gd -- test_tema`
  - Expected: FAIL (`seri_5` yok).
- [ ] **Step 3: `autoload/tema.gd`'yi güncelle**
  - `RENKLER` içindeki `seri_1..4` satırını 8 renkli skalayla değiştir:
    `seri_1: #FFF0A8`, `seri_2: #FFD147`, `seri_3: #FF9E2C`, `seri_4: #FF6426`, `seri_5: #FF3B4E`, `seri_6: #FF2E7E`, `seri_7: #C94DFF`, `seri_8: #F0F8FF`.
  - `_FARKLAR` içindeki eski `seri_1..4` satırlarını kaldır (tüm temalar bu 8 rengi miras alır).
- [ ] **Step 4: Testin geçtiğini gör**
  - Run: `<godot> --headless --path . --script res://testler/calistir.gd -- test_tema`
  - Expected: `TUMU GECTI`.

---

### Task 2: Seri ve Kıl Payı Yerleşimi (`scriptler/yerlesim.gd`)

**Files:**
- Modify: `scriptler/yerlesim.gd`
- Test: `testler/test_yerlesim.gd`

**Interfaces:**
- Produces: `Yerlesim.hud(ekran)["seri"]` ve `Yerlesim.hud(ekran)["kil_payi"]` (`Rect2`).

- [ ] **Step 1: `testler/test_yerlesim.gd` içindeki `test_hud_seri_sayaci_yeri` testini yeni kurallara göre güncelle**
  - Eski `kil.get_center().x + seri.get_center().x == ekran.x` (zorunlu simetri) kontrolü yerine:
    - `seri` ve `kil_payi` ekran içinde, `kutu` ve `duraklat` ile çakışmıyor, ok yollarına binmiyor.
    - Dikey ekranda (`720×1600`, `1080×2400`): `seri` doğma çemberinin üst-sağında (`seri.get_center().x > ekran.x * 0.5`), `kil_payi` sol-üstte (`kil.get_center().x < ekran.x * 0.5`).
    - Yatay ekranda (`1280×800`, `2400×1080`): `seri` doğma çemberinin sağ orta hizasında (`seri.position.x > ekran.x * 0.5 + Arena.DOGMA_ORANI * s - 1.0`).
- [ ] **Step 2: Testin kaldığını gör**
  - Run: `<godot> --headless --path . --script res://testler/calistir.gd -- test_yerlesim`
- [ ] **Step 3: `scriptler/yerlesim.gd` içinde `hud()` yerleşimini güncelle**
  - Dikeyde `seri`: `cx = clampf(ekran.x * 0.72, merkez_x + yol + seri_en * 0.5, ekran.x - kenar - seri_en * 0.5)`, `cy = maxf(ekran.y * 0.5 - Arena.DOGMA_ORANI * s - 0.065 * s, ust + d + SERI_ARA * s + seri_boy * 0.5)` (dar dikeyde çemberin üstüne sığmazsa üst-sağ köşede kalır).
  - Yatayda `seri`: `sag_sol = ekran.x * 0.5 + Arena.DOGMA_ORANI * s`, `cx = minf(sag_sol + (ekran.x - kenar - sag_sol) * 0.45, ekran.x - kenar - seri_en * 0.5)`, `cy = ekran.y * 0.53`.
  - `kil_payi`: eski sol-üst yerinde (`ust + d + SERI_ARA * s`, yatayda çemberin solunda, dikeyde `ekran.x * 0.26`).
- [ ] **Step 4: Testin geçtiğini gör**
  - Run: `<godot> --headless --path . --script res://testler/calistir.gd -- test_yerlesim`
  - Expected: `TUMU GECTI`.

---

### Task 3: Seri Göstergesi Görünüm, Akış ve 8 Kademeli Parlama (`arayuz/seri_gostergesi.gd`)

**Files:**
- Modify: `arayuz/seri_gostergesi.gd`
- Test: `testler/test_seri_gostergesi.gd`

**Interfaces:**
- Consumes: `Tema.renk("seri_1..8")`, `Tema.renk("vurgu")`, `Tema.efekt("isima")`.
- Produces: Mevcut `SeriGostergesi` genel API'si (`basamak_goster`, `ilerleme_goster`, `katman_soku`, `kil_payi`, `sifirla`, `temizle`, `animasyon_var`, `seri_rengi`, `seri_kademesi`, `parlama_carpani`).

- [ ] **Step 1: `testler/test_seri_gostergesi.gd` testlerini güncelle ve yeni testleri ekle**
  - `test_basamak_ve_sifirlama`: ilk 10'da önce `"SERİ!"` girişi (`_seri_giris >= 0.0`), `0.55 sn` sonra `10` düşüşü, sıfırlanınca sadece sayının harfleri dökülür (sürekli `SERİ` başlığı kalktı).
  - `test_giris_sirasinda_hizli_basamak_ve_sifirlama`: Review Focus 1 & 2'yi doğrular.
  - `test_her_blokta_parlama`: `deger = 10` iken `ilerleme_goster(11)` çağrılınca `_blok_parlama > 0.5` olur ve zamanla söner.
  - `test_sekiz_kademe_ve_elli_renk_gecisi`: `10..40 → 1`, `50..90 → 2`, ..., `350+ → 8`; parlama çarpanı kademeyle artar; `inis_acisi` `±7°/±5°` aralığındadır.
- [ ] **Step 2: Testin kaldığını gör**
  - Run: `<godot> --headless --path . --script res://testler/calistir.gd -- test_seri_gostergesi`
- [ ] **Step 3: `arayuz/seri_gostergesi.gd`'yi uygula**
  - `INIS_ACILARI := [-7.0, 7.0, -5.0, 5.0]`.
  - Dolum dairesi (`YAY_*`), sürekli `SERİ` başlığı ve sürekli ışıltı üretimi (`_isilti_uret`) kaldırılır.
  - İlk 10 girişi (`SERI_GIRIS_SURESI := 0.52`, `_seri_giris`, `_bekleyen_basamak`) eklenir: `deger == 0` iken ilk `basamak_goster` çağrısında önce `"SERİ!"` tek başına belirip söner, ardından bekleyen sayı düşer.
  - `ilerleme_goster(sayi_)` yeni blok geldiğinde (`k > _ilerleme_sayi` ve `deger > 0`) `_blok_parlama = 1.0` tetikler ve 3 küçük kıvılcım saçar.
  - `seri_kademesi() -> int`: `clampi(deger / 50 + 1, 1, 8)`.
  - `parlama_carpani() -> float`: `1.0 + float(seri_kademesi() - 1) * 0.15` (`1.0` → `2.05`).
  - `seri_rengi() -> Color`: `Tema.renk("seri_%d" % seri_kademesi())`.
  - 50'lik renk kademesi değişince şok halkası 1,5× büyür.
  - `_yazi_ciz`: tek ince koyu okunurluk konturu (`boy * 0.08`) + `Tema.efekt("isima") * parlama_carpani()` tabanlı temiz neon parlama.
- [ ] **Step 4: Tüm ilgili testleri ve duman testlerini çalıştır**
  - Run: `<godot> --headless --path . --script res://testler/calistir.gd -- test_tema test_yerlesim test_seri_gostergesi`
  - Run: `<godot> --headless --path . --script res://testler/calistir.gd` → `TUMU GECTI`
  - Run: `<godot> --headless --path . --script res://testler/duman_durum.gd` → `DUMAN DURUM GECTI` (sıfır `SCRIPT ERROR`)
- [ ] **Step 5: APK derle ve tablete yükle, `docs/PLAN.md` ilerleme notunu güncelle**
  - Commit atma; kullanıcıya tablette nasıl test edeceğini Türkçe anlat.
