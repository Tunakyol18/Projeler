# Ritim Modu 1b-2 — Yoğunluk, Hız ve Salvo/Zincir Karışımı — Uygulama Planı

> **Uygulayıcı için:** Görevleri sırayla uygula. Her görevde önce testi yaz/güncelle, kalmasını gör, sonra kodu yaz.
> Commit yapma. Yalnızca bu plandaki dosyalara dokun.

**Neden:** Kullanıcı 1b-1'i oynadı: "müzikte vuran şeylere ok gelmiyordu, boşluklar çoktu, oklar yavaş hissettiriyordu,
ekrandaki boşluk çok etkiliyor". İstenen: ekran dolu; arka arkaya akan oklar + kısa aralıklarla farklı yönlerden gelen
oklar karışık, **vuruşun türüne göre** değişsin. Ayrıca **Aldatmaca daha az** kullanılsın.

**Kapsam:** Yalnız `deneme/ritim/ritim_koreografi.gd`, `deneme/ritim/ritim_desenleri.gd` ve testleri
(`testler/test_koreografi.gd`, gerekirse `testler/test_ritim.gd`). Analiz (Python), `RitimAkisi`, asıl oyun koduna
**dokunma**. Nabız hareketi (B) bu planda yok.

**Spec:** `docs/superpowers/specs/2026-12-11-ritim-modu-design.md` §7.2.1. Önceki plan:
`docs/superpowers/plans/2026-12-11-ritim-1b-koreografi.md` (mimari ve olay biçimi aynı kalır).

## Global Constraints
- Rastgelelik yok: aynı analiz + zorluk = birebir aynı harita; aynı küme = aynı desen (mevcut testler geçmeli).
- Tüm sayılar `ritim_koreografi.gd` başındaki `const` bloğunda; yeni sayılar da orada.
- Gerçek aynı-an iki farklı yön **yok** (tek kalkanla kurtarılamaz); istisna yalnız Kıskaç çifti (zıt yön, ayna).
- Türkçe ad/yorum, LF + UTF-8.
- Testler: `godot --headless --path . --script res://testler/calistir.gd -- test_koreografi test_ritim` → `TUMU GECTI`;
  sonda bir kez `duman_oyun.gd` → `DUMAN GECTI`; `--headless --path . --quit` çıktısında `SCRIPT ERROR` yok.
  Tam test koşusu yok, APK yok, şarkı dosyası kopyalama yok.
- Bitince `build/ritim/1b2_rapor.md` yaz (Claude bekliyor).

## Review Focus
1. **Adillik yoğunlukta:** yön çiftine göre boşluk (aynı yön ≥ 0,15 sn; komşu 90° ≥ 0,22 sn; ters 180° ≥ 0,35 sn; Kıskaç çifti hariç)
   iki şarkının üç zorluğunda da sağlanıyor.
2. **Tekrar bozulmadı:** aynı kümedeki bölümler hâlâ birebir aynı (göreli) desen.
3. **Aldatmaca az:** Gangnam ve Despacito'nun orta zorluğunda hiç Aldatmaca bölümü yok; yalnız ZOR'da ve en çok bir küme.
4. **Ekran dolu ama oynanabilir:** orta zorlukta ardışık okların büyük çoğunluğu 0,15–0,5 sn aralıklı; yön değişimi
   boşluğu aşmıyor.

---

### Görev 1: Adaylar — melodik vurgular da aday
`_adaylar` bugün perkusif vurgu varsa **yalnız** perkusifleri alıyor; melodik/vokal vurgular hiç ok almıyor.
- Perkusifler aynen `guc` ile aday. **Melodik vurgular da aday**, `guc × MELODIK_AGIRLIK` (yeni const, 0.6) ile.
  Aynı noktada ikisi varsa büyüğü kalır (`_ekle_aday` zaten birleştiriyor).
- Slotta tür bilgisi taşınsın: `{"t", "guc", "olcu", "cumle", "tur": "perkusif"|"melodik"|"izgara"}`
  (`_ekle_aday`/`_yuvalari_sec` güncellenir; `_buyuk_bosluklari_doldur` slotları `"tur": "izgara"` ile eklesin).
- [ ] Test: `test_melodik_vurgu_da_ok_alir` — sentetik analizde (perkusif vuruş başında, melodik çeyrek sonra) ORTA
  nakaratta, seçilen slotların en az %30'u melodik vurguya denk gelir (ok `zaman`ı melodik vurgu zamanlarından biri).

### Görev 2: Yoğunluk ve boşluklar
- `TABAN_OK_CUMLE` 12.0 → **24.0**. `ENERJI_ALT` aynı kalır. Hedef (sentetik analiz, 120 BPM, orta zorluk):
  nakarat (enerji 0,9, 32 vuruş) en az **54 farklı varış** (vuruş başına ~1,7), kıta (enerji 0,5, 16 vuruş) en az **16**.
  KOLAY'da nakarat ≥ 32, ZOR'da nakarat ≥ 70. Gerekirse `ZORLUK_CARPANI` ([0.5, 0.75, 1.0]) ayarla; amaç bu eşikler.
- Boşluk sabitleri: `ASGARI_BOSLUK` 0.25 → **`AYNI_YON_BOSLUK := 0.15`**; yeni **`KOMSU_BOSLUK := 0.22`**; `TERS_BOSLUK`
  0.35 kalır. `_mesafe_uygun` (yuva seçimi) en küçük değer olan `AYNI_YON_BOSLUK`'u kullanır (yön henüz belli değil).
  `ASGARI_BOSLUK` başka yerde kullanılıyorsa (grep: `RitimDesenleri`, testler) çiftin yönüne göre yeni sabite çevir.
- `_adillik_duzelt` yön çiftine göre çalışsın: bir ok önceki okla `dt` farkındaysa gereken boşluk = aynı yön 0,15 /
  komşu 0,22 / ters 0,35. Sağlanmıyorsa önce **yönü** gereken boşluğu sağlayan komşu ya da aynı yöne çevir (önceki okun
  yönü, sonra +1, sonra −1); hiçbiri yetmiyorsa oku sil (Kıskaç çifti silinirse eşiyle birlikte, mevcut davranış).
- Test güncelle: `test_adillik_bosluklari` yeni üç eşiği yön çiftine göre denetlesin (Kıskaç çifti hariç).
  `test_yogunluk_muzige_yetisir` eşikleri yukarıdaki hedeflere (≥54 / ≥16). `test_zorluk_yogunluk` (KOLAY < ORTA < ZOR) kalsın.
- [ ] Önce testleri güncelle ve kaldığını gör, sonra kodla.

### Görev 3: Hız
- `VARIS_BASLANGIC` 1.6 → **1.1**, `VARIS_TABAN` 0.8 → **0.6**. `VARIS_ZORLUK` ([1.2, 1.0, 0.85]) kalsın.
  Aldatmaca yalancı ×3,2 ve Kuşatma ×1,5 çarpanları kalsın.
- [ ] Test: `test_enerji_hizi` (yüksek enerjili bölümün `varis`'i düşük enerjiden kısa) kalsın; yeni
  `test_varis_araligi`: tüm oklarda orta zorlukta `0.6 ≤ varis ≤ 1.1` (Aldatmaca/Kuşatma okları hariç, `saldiri` alanına bak).

### Görev 4: Salvo / zincir karışımı (vuruşun türüne göre yön)
Yeni: `RitimDesenleri.karisim_yonleri(slotlar: Array[Dictionary], baslangic_yon: int) -> Array[int]`
(her slot için yön döner; `slotlar` zamana göre sıralı, Görev 1'deki `tur` ve `guc` alanlarıyla).
- **Salvo:** `tur == "perkusif"` ve `guc ≥ SALVO_ESIK` (yeni const, 0.7) olan slot salvo başlatır. Salvo = bu slot +
  kendinden sonra **0,6 sn içindeki** (`SALVO_PENCERE`) en çok 2 slot (toplam ≤ 3 ok). Salvodaki her ok bir öncekinden
  **90° döner** (yön yönü salvo içinde sabit: saat yönü; salvodan salvoya dönüş yönü değişir). 3 okluk salvoda ilk ile son
  yön ters çıkabilir; bunun için dt ≥ 0,35 olmak zorunda değil (arada ara yön var), ama genel adillik düzeltmesi çalışır.
- **Zincir:** salvoda olmayan slotlar (hafif perkusif, melodik, ızgara). Yön, 4 okta bir **bir komşu yöne** (90°) kayar,
  aralarında aynı yön; yani akan bir "yağmur zinciri".
- Salvo sonrası zincir, salvonun son yönünden devam eder.
- Kullanım: `FIRTINA`'nın yön ataması (`_firtina`) bu fonksiyonla yapılır (bugünkü "2–4 oklu grup" mantığının yerine).
  `KISKAC`'ta ısırık olmayan **tekil** oklar da bu fonksiyonla yön alır. `YAGMUR`, `GIRDAP` (saat yönü + SARMAL),
  `PINGPONG`, `KUSATMA` yön mantıkları **değişmez**.
- [ ] Testler:
  - `test_karisim_salvo_ve_zincir`: elle kurulmuş slot listesiyle (güçlü perkusif ardından 0,2 sn arayla iki slot; sonra
    uzun hafif slot dizisi) salvoda yönlerin ardışık 90° döndüğü, zincirde ilk 4 okun aynı yön olduğu.
  - `test_firtina_salvo_var`: sentetik haritada FIRTINA bölümünde en az bir yerde 0,6 sn içinde 3 farklı yönden ok.
  - `test_tekrar` testleri (aynı küme aynı desen) geçmeye devam.

### Görev 5: Aldatmaca az
- `SALDIRI_YUKSEK` listesinden `ALDATMACA` çıkar: `["KISKAC", "GIRDAP", "FIRTINA"]`.
- `_saldiri_ata`: yüksek enerjili **3. küme** (varsa) yalnız `zorluk == ZOR` ise `ALDATMACA`, diğer zorluklarda
  `FIRTINA`. Başka hiçbir küme Aldatmaca almaz (en çok bir küme).
- `RitimDesenleri._aldatmaca`: yalancı yavaş ok **her ölçüde değil, 2 ölçüde bir** (cümle başına bir).
- [ ] Testler: `test_aldatmaca_yalniz_zorda` (ORTA ve KOLAY haritalarda `saldiri == "ALDATMACA"` olay yok; ZOR'da
  sentetik analizde en çok bir küme). Mevcut testlerden Aldatmaca bekleyenler ZOR'a çevrilir.

### Görev 6: Doğrulama ve rapor
- [ ] `-- test_koreografi test_ritim` → `TUMU GECTI`; `duman_oyun` → `DUMAN GECTI`; `--quit` → `SCRIPT ERROR` yok.
- [ ] Başsız: `ritim_deneme.tscn --quit-after 30 -- --sarki <GangamStyle.mp3> --zorluk kolay|orta|zor` ve Despacito ile; ok sayıları.
- [ ] `docs/PLAN.md` §38.5'e 1b-2 notu (3-4 satır).
- [ ] **En son** `build/ritim/1b2_rapor.md`: iki şarkı × üç zorluk için ok sayısı, nakarat/kıta için vuruş başına ok,
  ortalama ardışık ok aralığı (orta), salvo sayısı, hangi bölüm hangi saldırıyı aldı (tablo), "(uygulayıcı)" kararları,
  komutların son satırları, `git status --short`.
