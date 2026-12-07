# Bölümler dizisinde sürükleme ve fiske — uygulama planı

> **Uygulayıcıya:** Önce kökteki `AGENTS.md`'yi, sonra `docs/PLAN.md` §20 ve §24'ü oku. Adımlar `- [ ]`
> ile izlenir; her adımı sırayla yap, her komutun çıktısını oku ve "Beklenen" satırıyla karşılaştır.

**Amaç:** Bölümler ekranındaki kart dizisi parmağı birebir takip etsin; bırakınca en yakın karta otursun,
hızlı fiske hıza göre 1–4 kart atlatsın.

**Mimari:** Yalnızca `arayuz/bolumler_ekrani.gd` değişir. Hesaplar iki saf statik fonksiyonda
(`lastikli_kayma`, `birakma_hedefi`) ve testli. `_input` sürüklerken `_kayma`yı doğrudan ayarlar;
bırakınca tween ile hedefe oturtur. `kaydir()` (ok tuşları) ve `dokun()` olduğu gibi kalır.

**Teknoloji:** Godot 4.7 GDScript. Testler `testler/calistir.gd`, duman `testler/duman_durum.gd`.

**Spec:** `docs/PLAN.md` §24 (ve §20.3: dizi ölçüleri).

## Global kısıtlar
- Sabit piksel yok: uzunluklar kısa kenar `S = minf(_ekran.x, _ekran.y)` ile oranlı; hız `S/sn`.
- Ayar sayıları dosyanın başındaki `const` bloğunda, tek yerde.
- Türkçe adlar ve yorumlar; renkler yalnızca `Tema`'dan (bu işte yeni renk yok).
- Commit yalnızca kullanıcı isteyince (`AGENTS.md`).

## İnceleme odağı (testlerin kapsamadığı, kullanıcıyı en çok etkileyebilecekler)
1. Sürükleme sırasında ekran döner → `yerlesimi_uygula` çağrılır; sürükleme iptal olmalı, dizi en yakın
   karta oturmalı (çökme, yarım kalmış kayma yok).
2. İki parmak: ikinci parmağın dokunuşu ilk sürüklemeyi bozmamalı (yalnızca ilk `index` izlenir).
3. Sürüklerken saldırı sayfası açılamaz (dokunuş eşiği aşıldıysa bırakış `dokun` çağırmaz).
4. Uçta sert fiske: hedef 0 ile `n-1` arasına kırpılır, lastik geri döner.
5. Sürükleme sürerken geri tuşu → ana menüye dönüş; dönünce dizi temiz (`_dokunus_var` sıfır).

---

### Task 1: Saf hesaplar — lastik ve bırakma hedefi

**Dosyalar:** Değiştir `arayuz/bolumler_ekrani.gd`; Test `testler/test_bolumler_ekrani.gd`.

**Üretir:**
- `const LASTIK := 0.35` — uçtan taşan kaymanın uygulanan oranı.
- `const FISKE_ESIGI := 1.2` — S/sn; bunun altı "yavaş bırakış".
- `const FISKE_KART_HIZI := 1.2` — S/sn başına bir kart.
- `const FISKE_EN_COK := 4`
- `const COKLU_KAYMA_EK := 0.07` — her ek kart için oturma süresine eklenen sn.
- `static func lastikli_kayma(ham: float, kart_sayisi: int) -> float` — `ham` [0, n−1] içindeyse
  aynen; dışındaysa sınır + taşan × LASTIK.
- `static func birakma_hedefi(kayma: float, parmak_hizi: float, kart_sayisi: int) -> int` —
  `parmak_hizi` S/sn cinsinden işaretli yatay hız (parmak sağa +). Parmak sola = sonraki kart, yani
  yön = −sign(parmak_hizi).
  - |hız| < FISKE_ESIGI → `roundi(kayma)`.
  - Değilse ek = clampi(int(|hız| / FISKE_KART_HIZI), 1, FISKE_EN_COK).
  - Hedef = (yön > 0 ise `floori(kayma)` değilse `ceili(kayma)`) + yön × ek.
  - Sonuç `odak_sinirla(hedef, kart_sayisi)`.

- [x] **Adım 1 — Testleri yaz** (`test_bolumler_ekrani.gd`'de mevcut testler gibi betiği yolla yükle):
  - `test_lastikli_kayma`: `lastikli_kayma(2.4, 10) == 2.4`;
    `is_equal_approx(lastikli_kayma(-1.0, 10), -0.35)`;
    `is_equal_approx(lastikli_kayma(10.0, 10), 9.35)`.
  - `test_yavas_birakma_en_yakina`: `birakma_hedefi(1.4, 0.5, 10) == 1`;
    `birakma_hedefi(1.6, -0.5, 10) == 2`; `birakma_hedefi(0.0, 0.0, 10) == 0`.
  - `test_fiske_kart_atlatir`:
    - `birakma_hedefi(1.0, -1.3, 10) == 2` (sola fiske, bir kart);
    - `birakma_hedefi(1.0, -3.7, 10) == 4` (üç kart);
    - `birakma_hedefi(1.0, -20.0, 10) == 5` (en çok dört);
    - `birakma_hedefi(1.3, -1.3, 10) == 2` (yarı yoldan: önce 1'e taban, +1);
    - `birakma_hedefi(3.0, 2.5, 10) == 1` (sağa fiske, iki kart geri);
    - `birakma_hedefi(8.5, -9.0, 10) == 9` (uçta kırpılır).
- [x] **Adım 2 — Kaldığını gör:**
  `"<godot>" --headless --path . --script res://testler/calistir.gd -- test_bolumler_ekrani`
  Beklenen: üç yeni test KALDI (fonksiyon yok).
- [x] **Adım 3 — Uygula** (yukarıdaki sabitler ve iki statik fonksiyon, sabit bloğunun altına).
- [x] **Adım 4 — Aynı komut.** Beklenen: `TUMU GECTI`.

### Task 2: Parmağı takip eden dizi ve fiske

**Dosyalar:** Değiştir `arayuz/bolumler_ekrani.gd` (`_input`, `kaydir`, `gizle`, `yerlesimi_uygula`);
Test `testler/duman_durum.gd`.

**Tüketir:** Task 1'in fonksiyonları. **Mevcut:** `_kayma`, `_kayma_tween`, `_kaymayi_ayarla(deger)`,
`odak`, `_dokunus_bas`, `_dokunus_var`, `_kaydirildi`, `KAYDIRMA_ESIGI`, `KAYMA_SURESI`, `ARALIK`.

Davranış:
- Dokunuş (`pressed`): yalnızca başka dokunuş yokken başlar; `index`'i, başlangıç konumunu ve o anki
  `_kayma`yı sakla; çalışan `_kayma_tween`'i öldür.
- Sürükleme (aynı `index`): parmak `KAYDIRMA_ESIGI * S` yolu geçince `_kaydirildi = true`. O andan
  sonra her olayda
  `_kayma = lastikli_kayma(bas_kayma - (x - bas_x) / (ARALIK * S), n)` ve `_gorunumu_guncelle()`.
  Son olayın `velocity.x`'ini sakla (`InputEventScreenDrag.velocity`, piksel/sn).
- Bırakış:
  - `_kaydirildi` değilse ve yol eşiğin altındaysa bugünkü gibi `dokun(konum)`.
  - Değilse `hedef = birakma_hedefi(_kayma, velocity.x / S, n)`, `odak = hedef`, `_kayma`dan hedefe
    tween. Süre `KAYMA_SURESI + COKLU_KAYMA_EK * maxi(absi(hedef - round(bas_kayma)) - 1, 0)`; geçiş
    bugünkü `kaydir`daki gibi (TRANS_CUBIC, EASE_OUT).
- `gizle()` ve `yerlesimi_uygula()` sürüklemeyi iptal eder: `_dokunus_var = false`;
  `_kayma != odak` ise `odak_ayarla(roundi(_kayma))`.
- Sayfa açıkken `_input` bugünkü gibi hiçbir şey yapmaz.
- `kaydir(adim)` ve ok tuşları değişmez.

- [x] **Adım 1 — Duman testlerini yaz/güncelle** (`duman_durum.gd`):
  - Mevcut `_surukle(konum)` yardımcısına isteğe bağlı `hiz := Vector2.ZERO` parametresi ekle,
    `olay.velocity = hiz` yap. **`parse_input_event` olaylarında hız kendiliğinden gelmez; her testte
    açıkça ver.**
  - `_bolumler_kaydirma_dokunusla` (mevcut): 0,3 S'lik yavaş (hız 0) sürükleme → odak 1. Bu
    davranış korunmalı (0,3 / 0,46 ≈ 0,65 kart → en yakın 1). Değiştirme; geçmeye devam etmeli.
  - Yeni `_bolumler_surukleme_takip`:
    - kart 0'dan parmağı 0,23 S sola sürükle (bırakmadan) →
      `absf(b._kayma - 0.5) < 0.05` ("dizi parmağı takip etmeli").
    - Sonra hız 0 ile bırak → odak 1.
  - Yeni `_bolumler_fiske`: kart 0'dan 0,1 S sola sürükle, son sürükleme olayında
    `hiz = Vector2(-3.7 * S, 0)`, bırak → odak 3 (0,22 kayma, taban 0, +3).
  - Yeni `_bolumler_uc_lastik`: kart 0'da 0,3 S **sağa** sürükle →
    `b._kayma < 0.0 and b._kayma > -0.3` ("uçta esner"); bırak, `KAYMA_SURESI + 0.1` sn bekle →
    `b.odak == 0 and is_zero_approx(b._kayma)`.
  - Her senaryo sonunda `sahne.ana_menuye_don()` ve `b.odak_ayarla(0)`.
  - Senaryoları `_initialize` listesinde `_bolumler_kaydirma_dokunusla`'nın hemen ardından `await` ile
    çağır.
- [x] **Adım 2 — Kaldığını gör:**
  `"<godot>" --headless --path . --script res://testler/duman_durum.gd 2>&1 | grep -E "^\s+-|DUMAN|SCRIPT ERROR"`
  Beklenen: yeni senaryolar listede "-" ile; `DUMAN DURUM KALDI`.
- [x] **Adım 3 — Uygula** (yukarıdaki davranış).
- [x] **Adım 4 — Aynı komut.** Beklenen: `DUMAN DURUM GECTI` ve hiç `SCRIPT ERROR` yok.
- [x] **Adım 5 — Tam koşu:** `calistir.gd` → `TUMU GECTI`; `duman_oyun.gd` → `DUMAN GECTI`.
- [x] **Adım 6 — Ekran görüntüsü** (yatay 1280x800 ve dikey 540x1200): karalama dizininde,
  Bölümler'i açıp `_kayma = 0.5` yapan ve görüntü kaydeden küçük bir `SceneTree` betiği yaz. İki kart
  arası yarı yoldaki dizi düzgün görünmeli (kartlar üst üste binmez, ortadaki ad yarı saydam).
  Görüntüleri kullanıcıya göster.
- [x] **Adım 7 — PLAN.md §24.2**'de ilk maddeyi işaretle (tarih ve kısa not). APK'yı tablete yükle
  (`AGENTS.md` → Tablet) ve kullanıcıya nasıl deneyeceğini söyle:
  - yavaş sürükleyip bırak;
  - sert fiske at;
  - iki uçta esnemeyi dene;
  - kartlara dokun.
