# Gemini görevi — Kalkan paketi: geri tepme, Ustalık göstergeleri, Kurtarıcı tam kalkan (2026-12-17)

TheShield (Godot 4.7, GL Compatibility, Android). Önce `CLAUDE.md` ve `docs/PLAN.md` §26, §47, §50, §58'i oku.
Üç bağımsız aşama var; **sırayla** yap, her aşamadan sonra odak testleri çalıştır.

`.claude/worktrees/` altındaki kopyaları **yok say** (eski dallar); yalnız depo kökündeki dosyalarla çalış.

## Durum (dokunma, bozma)
- `main` temiz, görevler dalı (`gorev-duzeni`) birleşmiş. Başlamadan tam koşuyu çalıştır, `TUMU GECTI` gör.
- Ustalık modu = `oyun.gd`'de `bolum_adi != ""`. Level modu (`_level_modunda()`) **bu işin dışında** (tek can kuralı).
- Tam kalkan = `CifteKalkan.halka_var` (sayaç 50/25, `halka_gereken(kademe)`), çizimi `ArenaCizim` + `HalkaCizim`.
- Kalkan çizimi: `scriptler/kalkan.gd` (`parla()`, `kil_parla()`, `gorunum_ilerle()`, `_draw()`).

---

## Aşama 1 — Kalkana blok geri tepmesi

Bloklama anında kalkan, okun geldiği yönün **tersine (çekirdeğe doğru)** kısa itilir ve yaylanarak yerine döner.
**Yalnız görüntü:** çarpışma `yon` ve `arena.kalkan_yaricapi` ile aynı kalır.

- `kalkan.gd`'ye sabitler: `GERI_TEPME_ORAN := 0.012` (kısa kenar oranı), `GERI_TEPME_SURESI := 0.12` (sn).
- `func geri_tep(ok_yonu: int)`: `_tepme = 1.0`, `_tepme_yonu = ok_yonu`. Art arda bloklarda (Kuşatma) **üst üste
  eklenmez, yeniden başlar**.
- `gorunum_ilerle(delta)` içinde `_tepme` 1→0 iner. Görünen itme miktarı eğrisi: ilk %30'da hızlı çıkış, sonra
  yumuşak dönüş (ör. `x = 1 - _tepme; m = x < 0.3 ? x/0.3 : 1 - ease((x-0.3)/0.7)`), `m * GERI_TEPME_ORAN * kisa_kenar`.
- Ofset vektörü: `-Yon.vektor(_tepme_yonu) * miktar` (çekirdeğe doğru). `_draw()`'da:
  - `_tepme_yonu == yon` ise ana yay (`KalkanCizim.ciz` + `kil_parlama` yayı) `arena.merkez + ofset` ile çizilir;
  - `_tepme_yonu == Yon.ters(yon)` ve `karsi_oran > 0` ise karşı (ayna) yay aynı mantıkla
    kendi tarafında çekirdeğe doğru itilir.
  - Diğer durumda (ör. rüzgarlı bumerang açılı geldi) ana yay itilir.
- Çağrı yeri: `oyun.gd` `_blok_efekti(ok)` → `kalkan.geri_tep(ok.yon)` (rüzgarlı bumerang dalı dahil). Demo da
  bu fonksiyonu kullandığı için menü demosunda da görünür — bu istenen.
- `sifirla()` `_tepme`'yi sıfırlar.
- Test (`test_kalkan.gd`): `geri_tep` sonrası `GERI_TEPME_SURESI` kadar `gorunum_ilerle` ile 0'a döner; art arda
  iki çağrı değeri 1'i aşmaz; `yon` değişmez.

## Aşama 2 — Ustalıklarda kıl payı ve arka halkalar

Ana oyundaki kıl payı (yavaşlama, efekt, "Kıl payı!" yazısı, kalkan parlaması, titreşim, ses) ve seri katmanına göre
büyüyen arka halkalar + blok dalgası Ustalıklarda da çalışsın. **Seri sayacı sayısı ekranda gösterilmez**, skor yok,
görev sayaçları ve `cifte.blok_kaydet` Ustalıkta **çalışmaz** (§14.4: bölümde blokla hak kazanılmaz).

Bugün Ustalık üç yerde kapalı; bunları değiştir:
1. `_kil_payi_dene`: `bolum_adi != ""` erken dönüşünü kaldır (level ve öğretici kalsın). Ustalıkta dönen puan yine
   `SeriSayaci.KIL_PAYI_PUANI` (iç seriye +2).
2. `_blok_say`: bölüm dalındaki erken `return`'den önce **yalnız** şunlar çalışsın:
   - `seri.blok(SeriSayaci.BASLANGIC_KADEMESI, seri_puani)` (Ustalık kısa; hız kademesine bakmadan baştan sayar),
   - dalga gücü hesabı + `izgara.dalga_baslat(...)`,
   - katman değişince `izgara.katman = yeni` (**`Ses.seri_katmani` Ustalıkta çağrılmaz**; boss müziği bozulmasın).
   - `hud.seri_ilerleme / seri_basamak / seri_katman_soku` ve seri rengiyle `kalkan.kil_parla` Ustalıkta **çağrılmaz**.
   Bunu `_ustalik_blok_say(seri_puani)` gibi ayrı küçük bir fonksiyonla yap; ana oyun dalı birebir aynı kalsın.
3. `durum_degistir`: `izgara.canli` Ustalıkta da true olsun (level'de false kalsın). Ustalıkta süreye bağlı ızgara
   kademe etkileri **kapalı** kalmalı: bölüm başlarken ve her karede `izgara.sure_ayarla(0.0)` (boss `nabiz` aynen kalır).
- Bölüm başında ve her yeni bölüm denemesinde `seri.sifirla()` + `izgara.katman = 0` (kontrol et, eksikse ekle).
  Tam kalkan Ustalıkta kırılınca mevcut VURUS dalı zaten seriyi sıfırlayıp çöküş başlatıyor — Ustalıkta da
  çalıştığını doğrula; `Ses.seri_kirildi()` Ustalıkta çağrılmasın.
- HUD: `hud.kil_payi()` → `seri_gostergesi.kil_payi()`. `bolumde_goster` seri göstergesini gizliyorsa kıl payı
  yazısı yine çizilmeli: gerekirse seri göstergesi görünür kalsın ama seri sayısı çizilmesin (seri hiç beslenmediği
  için 0 kalır). Yazının seviye çizgisiyle (`seviye_cizgisi`) çakışmadığını kontrol et.
- Test: `test_izgara_arka_plan` / `test_seri_sayaci` gerekirse; `duman_oyun.gd`'ye kısa bir Ustalık blok + kıl payı
  senaryosu eklenebiliyorsa ekle (izgara katmanı artıyor, skor 0 kalıyor).

## Aşama 3 — Tam kalkan kazanma animasyonu + Kurtarıcı (güçlenmiş) tam kalkan

### 3a. Kazanma animasyonu
`ArenaCizim.halka_kazanildi()` bugün yalnız büyüyerek belirme. Yerine (önce bu oynar, sonra mevcut nefes):
- **Birleşme:** 4 çeyrek yay ekranın 4 kenarından (üst/sağ/alt/sol, merkez + `Yon.vektor(y) * kenara uzaklık`)
  merkeze doğru hızla gelir ve `halka_yaricapi`'nda birleşir: `KAZANMA_BIRLESME := 0.35` sn, ease-out.
- Birleşince tek **ışık dalgası** (halkadan dışa genişleyip sönen ince çember, `Tema.renk("vurgu")`,
  `Isima` varsa hale) `KAZANMA_DALGA := 0.4` sn ve kalkana `kil_parla()`.
- Ses: mevcut `Ses.an_cal("hak")` kalsın (yeni ses ekleme).
- Çeyrek yaylar `HalkaCizim.ciz` stiline uyumlu olsun: en kolayı `HalkaCizim.ana_renk(halka_stil)` ile kalın yay.
- `halka_gizli` (hologram) açıkken çizilmez ama animasyon zamanı ilerler; `halka_sifirla()` animasyonu keser.
- Bölümün verdiği halka (`_hak_ver`) ve ana oyunda blokla kazanılan halka aynı animasyonu kullanır.

### 3b. Güçlenme (Kurtarıcı)
`CifteKalkan`:
- Yeni: `var guclu := false`, `var guclenme_sayac := 0`, `const KAZANC_GUCLU := 4`.
- `blok_kaydet(kademe)`: `halka_var and not guclu` iken `guclenme_sayac += 1`; `>= halka_gereken(kademe)` olunca
  `guclu = true`, sayaç 0, dönüşe `KAZANC_GUCLU` biti eklenir. (Aynı 50/25 kuralı: kademe 1–2'de 50, 3–4'te 25.)
  `guclu` iken sayaç durur.
- `hakki_kullan()`, `hak_ver()` ve sıfırlama `guclu = false`, `guclenme_sayac = 0` yapar. `hakki_kullan()`'dan
  önce okunabilmesi için `guclu_mu()` yardımcı veya `hakki_kullan()` dönüşünü değiştirmeden `oyun.gd` önce `cifte.guclu`'yu okur.
- Yalnız ana oyunda kazanılır (Ustalık `blok_kaydet` çağırmaz — böyle kalsın). Koşu kaydında halka saklanmıyor;
  yeni alan da saklanmaz.
- Test (`test_cifte_kalkan.gd`): halka yokken güçlenme sayılmaz; halka varken 50 (kademe 1) / 25 (kademe 3) blokta
  `KAZANC_GUCLU`; `guclu` iken sayaç durur; `hakki_kullan` ve `hak_ver` sıfırlar.

Görünüm (`ArenaCizim` + gerekirse `HalkaCizim`):
- `var halka_guclu := false`; güçlenme anında kısa nabız (halka `GUCLENME_NABIZ := 0.3` sn şişip söner) +
  `kalkan.kil_parla()` + `Ses.an_cal("hak")` (veya `parilti` katmanı varsa o; yeni ses dosyası yok).
- Kalıcı **parıltı**: halkanın üstüne `Tema.renk("vurgu")` ile nefes alan ince hale (`Isima`, tema `isima` 0 ise
  düz yarı saydam yay) + halka üzerinde 4 eşit aralıklı, yavaşça dönen parlak nokta (4 parçayı ima eder).
  Tüm halka stillerinin (klasik, alev, kristal, katana, patron…) üstüne biner; stilin kendisini değiştirme.
  Renk sabiti yazma; yalnız `Tema.renk` / `HalkaCizim.ana_renk`.

### 3c. Kurtarıcı patlaması
`oyun.gd` VURUS dalında, `cifte.hakki_kullan()` başarılıysa ve kullanmadan **önce** `cifte.guclu` true idiyse:
- Ok yine yutulur (mevcut davranış), `arena_cizim.halka_kirildi()` yerine `arena_cizim.halka_patlat()` çağrılır.
- **Parçalar:** halka 4 çeyreğe ayrılır; her çeyrek kendi yönünde (üst/sağ/alt/sol) dışa uçar ve
  `KURTARICI_SURE := 0.35` sn'de ekran kenarını geçer (yarıçap `halka_yaricapi` → ekran köşegeni/2, ease-in).
  Parça yarıçapı ve süresi **oyun zamanıyla** ilerler (`_oklari_ilerlet`'in `od`'u veya `_process` duraklamada durur).
- **Temizleme (çarpışma mesafe + yön ile, PLAN §7):** her karede `oklar` içindeki her ok için: okun merkeze göre
  açısı hangi çeyreğe düşüyorsa (±45°) o parçanın **o anki yarıçapından küçük** mesafedeyse ok temizlenir:
  `efektler.blok(...)` parçalanma efekti + `ok.queue_free()`. Rüzgarlı bumerang da temizlenir.
  **Mavi oklar temizlenmez** (dokunma). Temizlenen oklar skor/seri/görev **saymaz**.
- Patlama anında `_donma_kalan = Carpisma.KIL_PAYI_DONMA` kadar çok kısa donma, `_titrestir(TITRESIM_KIL_PAYI_MS)`,
  `Ses.an_cal("ayna_kir")` (yeni ses yok), kısa ekran sarsıntısı varsa mevcut olanı kullan.
- Seri: normal kırılmadaki gibi **sıfırlanır** (kullanıcı kararı): `hud.seri_sifirla(seri.sifirla())`, katman ≥1 ise `Ses.seri_kirildi()` + `izgara.cokus_baslat()` — mevcut VURUS dalındaki kodu paylaş, kopyalama. Normal kırılmada olduğu gibi `tam_kalkan` görev sayacı +1.
- Bu mantığı küçük ayrı bir sınıfa koy: `scriptler/kurtarici.gd` (`class_name Kurtarici`, `RefCounted`):
  `baslat()`, `ilerle(delta) -> float yaricap`, `bitti()`, `static func temizlenir_mi(ok_konum, merkez, yaricap) -> bool`.
  Test `testler/test_kurtarici.gd`: çeyrek seçimi (45° sınırları), yarıçap süre sonunda kenarı geçer, mavi ok hariç.
  (Yeni `class_name` → önce `--import`.)
- Bölüm/level/öğretici: güçlenme yalnız ana oyunda olur; yine de `guclu` false ise eski `halka_kirildi()` yolu aynen kalsın.
- Hologram (`halka_gizli`) sırasında patlama olmaz (oyun duruyor) — ekstra iş yok.

### Varsayılan kararlar (kullanıcı değiştirebilir; sabit/küçük dallarla kolay çevrilecek şekilde yaz)
- Geri tepme çekirdeğe doğru, yalnız görüntü.
- Ustalıkta seri sayısı gösterilmez; müzik katmanı değişmez; süre kademe ızgara etkileri kapalı.
- Kurtarıcıda temizlenen oklar skor/seri saymaz; mavi oklar temizlenmez. (Seri sıfırlanır — kullanıcı kararı, 2026-12-17.)

## Kurallar (CLAUDE.md'den, kesin)
- Sabit piksel yok: her boyut `arena.kisa_kenar` / merkez oranı.
- Renkler yalnız temadan (`Tema.renk`, `Tema.efekt`); skin çizimlerinin kendi renkleri istisna. Yeni tema anahtarı
  eklersen **tüm** temalara ekle ve `test_tema` geçsin (gerekmiyorsa ekleme; `vurgu` yeter).
- Yeni ekran metni yok (gerekirse `tr()` + TR/EN).
- Çizim kodla (`_draw()`); PNG/ses dosyası ekleme.
- Oyun ayarı sayıları tek yerde, ilgili dosyanın başında `const` (bu belgedeki adlarla).
- Değişken/fonksiyon/yorum Türkçe.
- Commit yapma.

## Doğrulama
Godot: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`
1. Aşama sonlarında odak: `--headless --path . --script res://testler/calistir.gd -- test_kalkan test_cifte_kalkan test_seri_sayaci test_izgara_arka_plan test_kurtarici`
2. En sonda bir kez: `--headless --path . --import`, tam koşu → `TUMU GECTI`, `duman_oyun.gd` → `DUMAN GECTI`,
   `duman_durum.gd` → `DUMAN DURUM GECTI`, çıktıda `SCRIPT ERROR` yok.

## Bitince
- `docs/PLAN.md` §58 → "58.1 İlerleme" maddelerini `[x]` yap, test sayısını yaz; §10 İlerleme listesindeki
  "Kalkan paketi" satırını `[x]` yap ve sonucu (test sayısı) ekle.
- Kısa rapor: değişen dosyalar, varsayılan kararlardan saptıkların, emin olmadığın noktalar.
