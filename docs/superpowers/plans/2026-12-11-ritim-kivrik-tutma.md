# Ritim Modu — Kıvrık Tutma (B: açılı sürükleme) — Uygulama Planı

> **Uygulayıcı için:** Görevleri sırayla uygula. Her görevde önce testi yaz, kaldığını gör, sonra kodu yaz.
> Commit yapma. Yalnız bu plandaki dosyalara dokun.

**Amaç:** Bazı uzun notaların kuyruğu çekirdeğin çevresinde **kıvrılır** (ör. yukarıdan sağa 90°). Oyuncu parmağını
kaldırmadan **joystick gibi** döndürerek kalkanı serbest açıyla yolu izler. Yalnız kıvrık tutma sırasında 4 yön
kuralı kalkar.

**Bağlam (oku):** `docs/superpowers/specs/2026-12-11-ritim-modu-design.md` §7.2.2; `docs/PLAN.md` §38.6;
önceki plan `docs/superpowers/plans/2026-12-11-ritim-uzun-nota.md` (A: düz tutma — kod bunun üstüne kurulu).
Dosyalar: `araclar/ritim_analiz/analiz.py`, `sema.py` (+ testleri); `deneme/ritim/ritim_analizi.gd`,
`ritim_koreografi.gd`, `ritim_yay.gd`, `ritim_geribildirim.gd`, `ritim_deneme.gd`; `testler/test_koreografi.gd`,
`testler/test_ritim.gd`. Asıl oyun koduna (`scriptler/`, `arayuz/`, `autoload/`) **dokunma**; kalkana ve oyunun
girdisine deneme kodundan erişilir (aşağıda).

## Global Constraints
- Rastgelelik yok; aynı analiz + zorluk = aynı harita; aynı küme = aynı desen (kıvrımlar dahil).
- "Her hamle bir dönüş": kıvrık tutmadan sonraki hamle, kıvrımın **bittiği yönden** farklı olur ve `gereken_bosluk`a
  (bitiş yönü ve bitiş anından) uyar.
- Sayılar dosya başındaki `const` bloğunda; renk yalnız `Tema.renk(...)`; Türkçe ad/yorum; LF + UTF-8.
- Testler: Python `build/ritim/py/Scripts/python -m pytest araclar/ritim_analiz -q`; Godot
  `--script res://testler/calistir.gd -- test_koreografi test_ritim` → `TUMU GECTI`; `--headless --path . --quit`
  → `SCRIPT ERROR` yok. Tam koşu, APK, commit, şarkı kopyalama yok.
- Bitince `build/ritim/kivrik_rapor.md` yaz (Claude bekliyor); yazınca dur.

## Review Focus
1. Kıvrık tutma sırasında oyunun kaydırma girdisi kalkanı **çevirmez** (yoksa yön değişir → anında KOPTU).
2. Tutma bitince parmak hâlâ ekrandayken eski sürükleme yanlış bir yön **üretmez**.
3. Kalkan görüntüsü tutma boyunca serbest açıda, bitince bitiş yönüne oturur; sıradaki hamle doğru yargılanır.
4. Klavyede (açı yok) kıvrık tutma oynanabilir: yönün tuşu basılıysa kalkan yolu kendisi izler.
5. Gerçek şarkılarda orta/zor haritalarda kıvrık tutma **gerçekten var** (sayıları rapora yaz).

---

### Görev 1: Analiz — uzun notanın perde eğimi (Python)
- Her `uzunlar` öğesine `egim: -1 | 0 | 1` (sürüm 3 kalır; `egim` yoksa okuyucu 0 sayar; `sema` varsa doğrular).
- Yöntem (öneri): harmonik sinyalde bölge içinde `librosa.pyin` (C2–C6); ilk üçte birin ve son üçte birin sesli
  karelerinin medyan perdesi (MIDI). Fark ≥ +1 yarım ses → `1`, ≤ −1 → `-1`, yoksa / sesli kare azsa `0`.
- [ ] Testler: sentetik yükselen glissando (ör. 220→330 Hz, 2 sn) → `egim 1`; alçalan → `-1`; sabit ton → `0`;
  şema `egim` 2 ise hata.
- [ ] **Dört** şarkının analizini yeniden üret: `build/ritim/sarkilar/` içindeki `GangamStyle`, `Despacito`,
  `feelgoodinc-beatit`, `HipsDontLie` → `build/ritim/<ad>_beat_this_analiz.json`; ilk üçünü
  `deneme/ritim/analizler/` altına da kopyala (web oradan okur). `egim` dağılımını rapora yaz.

### Görev 2: Haritada kıvrım (Godot)
- `RitimAnalizi.uzunlar` öğelerinde `egim` (yoksa 0).
- Ok olayına `kivrim: float` (radyan, işaretli; 0 = düz; tüm ok olaylarında bulunur) ve `bitis_yon: int`
  (düz notada `yon`).
- Kurallar (const: `KIVRIM_EN_KISA_VURUS := 3.0`, `KIVRIM_180_VURUS := 4.0`):
  - KOLAY: kıvrım yok.
  - ORTA: uzunluğu ≥ 3 vuruş olan uzun notalar ±90°. ZOR: ≥ 3 vuruş ±90°, ≥ 4 vuruş ±180°.
  - Yön: `egim 1` → saat yönü (Godot açısında +), `-1` → ters (−). `egim 0` ise yön, o bölümdeki uzun notanın
    sırasına göre dönüşümlü (+, −, +…) — deterministik; aynı kümenin tekrarında aynı.
  - `bitis_yon` = `yon`un `kivrim / 90°` adım döndürülmüşü (`Yon` sırası YUKARI→SAG→ASAGI→SOL saat yönüdür;
    kontrol et).
  - Adillik: kıvrık notadan sonraki ilk hamlenin yönü `bitis_yon`dan farklı; boşluk `bitis`ten ve `bitis_yon`dan
    `gereken_bosluk` ile ölçülür (A'daki `_onceki_zaman` mantığının yön eşi).
- Saf fonksiyon `RitimKoreografi.yol_acisi(ok: Dictionary, t: float) -> float`: `t ≤ zaman` → `Yon.aci(yon)`;
  `t ≥ bitis` → `Yon.aci(yon) + kivrim`; arada `Yon.aci(yon) + kivrim * smoothstep(0, 1, oran)`.
- [ ] Testler: `test_kolayda_kivrim_yok`, `test_orta_kivrim_90` (sentetik uzun 3 vuruş, egim 1 → `kivrim ≈ +PI/2`,
  `bitis_yon` saat yönünde komşu), `test_zor_kivrim_180` (≥4 vuruş), `test_kivrim_sonrasi_yon_farkli`,
  `test_yol_acisi` (başta, ortada, sonda), `test_ayni_kume_kivrim_ayni`; mevcut testler geçmeye devam.

### Görev 3: Kıvrık tutmanın kuralı ve görüntüsü (RitimYay)
- `tut(simdi, bakilan_yon, basili, bakilan_aci := NAN)`: düz notada bugünkü gibi. Kıvrık notada (`kivrim != 0`):
  - `sapma = absf(angle_difference(bakilan_aci, yol_acisi(ok, simdi)))`; `bakilan_aci` NAN ise (klavye) sapma 0.
  - `basili` değilse → KOPTU. `sapma > KIVRIM_TOLERANS (deg 35)` kesintisiz `SAPMA_AFFI (0.15 sn)`'den uzun sürerse
    → KOPTU. `bitis − IYI_PENCERE`ye ulaşınca → TUTTU. Sinyal (`yargi_verildi`) A'daki gibi.
- `tutulan_aci() -> float` (tutma yoksa NAN): geri bildirim kıvılcımı ve kalkan görüntüsü için yolun şimdiki açısı.
- Çizim (kıvrık not): kuyruk düz bant yerine yolu izleyen **kalın şerit**: `t` ∈ [max(zaman, simdi), bitis] için
  yarıçap `yay_yaricapi(t − simdi)`, açı `yol_acisi(t)` (≈ 24 nokta, `draw_polyline`, kalınlık ≈ yay kalınlığı × 2,5,
  saydamlık `KUYRUK_ALFA`). Tutma sırasında kalkan çizgisi üstünde **rehber**: şimdiki açıdan bitiş açısına ince yay
  (`vurgu`, yarı saydam) ve şimdiki yol açısında **hedef nokta** (dolu daire, `vurgu`). Sapma toleransı aşılınca
  hedef nokta `kalp` renginde.
- `ritim_geribildirim.gd`: tutarken kıvılcım noktası `tutulan_aci()` (NAN değilse) açısından.
- [ ] Testler: `test_kivrik_tuttu` (yolu adım adım izleyen `bakilan_aci` → TUTTU), `test_kivrik_sapinca_koptu`
  (0,2 sn boyunca 60° sapma → KOPTU), `test_kivrik_kisa_sapma_affedilir` (0,1 sn sapma → hâlâ TUTTU),
  `test_kivrik_klavye_aci_yok` (NAN + basılı → TUTTU), `test_kivrik_birakinca_koptu`.

### Görev 4: Joystick girdisi ve kalkan (ritim_deneme.gd)
- Joystick: dokunmada (ve sol fare tuşunda) basma noktası referans; sürüklemede `(konum − referans)` uzunluğu
  ≥ `JOYSTICK_ESIK_ORANI (0.03) × kisa_kenar` ise `_joystick_aci = (konum − referans).angle()`, değilse NAN.
  Referans her yeni basmada yenilenir. (Godot ekran açısı: sağ 0, aşağı +PI/2 — `Yon.aci` ile aynı düzlemde mi
  doğrula.)
- Kıvrık tutma **başlayınca** (RitimYay bunu bildirir; ör. `tutulan_aci()` NAN değil ve `kivrim != 0`):
  - Oyunun girdisini kapat: `oyun.set_process_input(false)` ve gerekiyorsa `set_process_unhandled_input(false)`
    (oyun.gd'nin kaydırmayı nerede işlediğine bak; yalnız deneme kodundan kapat).
  - Her karede kalkan görüntüsünü serbest açıya koy: dokunma/fare varsa `_joystick_aci`, yoksa (klavye)
    `yol_acisi(simdi)`. Kalkanın görünen açısını `kalkan.gd`deki `gorunen_aci` / `_donus_*` alanlarıyla ayarla
    (dönüş animasyonu araya girmesin), `kalkan.queue_redraw()`.
  - `tut(...)`a `bakilan_aci` olarak joystick açısını ver (klavyede NAN).
- Kıvrık tutma **bitince** (TUTTU ya da KOPTU): `kalkan.cevir(bitis_yon)`; oyunun girdisini aç; ekrandaki her
  parmak için `oyun.kaydirma.basla(indeks, simdiki_konum)` ile kaydırma referansını sıfırla (eski sürükleme yanlış
  yön üretmesin).
- Geliştirici satırında kıvrık tutma sayısı/sonucu görünür (ör. `kıvrık 3/5`).
- [ ] Test edilebilen kısım saf fonksiyon: `static func joystick_acisi(referans, konum, esik) -> float`
  (eşik altı NAN) — `test_joystick_acisi`. Gerisi başsız sahne koşusu + gözle (rapora "gözle doğrulanmalı" yaz).

### Görev 5: Doğrulama ve rapor
- [ ] Testler; `--quit` temiz; başsız `ritim_deneme.tscn --quit-after 30 -- --sarki <mp3> --analiz <json> --zorluk orta|zor`
  dört şarkıda hata yok; kıvrık sayısını yazdır.
- [ ] `docs/PLAN.md` §38.6 altına 3–4 satır "kıvrık tutma (B)".
- [ ] **En son** `build/ritim/kivrik_rapor.md`: egim yöntemi ve dağılımı, şarkı × zorluk kıvrık sayısı (90/180),
  örnek 5 kıvrık notanın zamanı ve yönü, "(uygulayıcı)" kararları, komut çıktılarının son satırları,
  `git status --short`.
