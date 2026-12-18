# Yetenekler (Kalkan düğmesi, yükler, Zaman Baloncuğu, skora bağlı ilerleme) Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ana oyuna oyuncunun kontrol ettiği iki yetenek eklemek: 25 blokta bir gelen ve yük biriktiren Kalkan, ve Zaman Baloncuğu ultisi. Ayrıca bütün zorluk ilerlemesini süreden skora taşımak.

**Architecture:** Yeni kurallar saf ve test edilebilir sınıflarda toplanır: `Ilerleme`, `Yetenekler`, `ZamanBaloncugu`. `oyun.gd`'ye yalnızca bağlantılar eklenir. Skora geçiş, ana oyunun bütün saniye tablolarına "skordan hesaplanan eşdeğer saniye" verilerek yapılır; tablolar ve Bölüm/Level kodu değişmez. Çizim yeni `YetenekDugmesi` ve `BaloncukCizim` sınıflarında ve var olan `ArenaCizim`'de yapılır.

**Tech Stack:** Godot 4.7 GDScript (GL Compatibility), `_draw()` vektör çizim, başsız test çalıştırıcı `testler/calistir.gd`, Python ses üretimi (`araclar/*.py`, numpy).

**Spec:** `docs/superpowers/specs/2026-12-18-yetenekler-design.md` (kullanıcı onayladı). Her görevde spec'teki ilgili bölüm numarası verilir; uygulayıcı o bölümü okur.

## Global Constraints

- Proje kuralları: `CLAUDE.md`. Ayrıca `docs/PLAN.md` §10a "Kalıcı kararlar özeti" okunur.
- **Sabit piksel koordinatı yok.** Konum ve boyutlar ekran merkezine ve kısa kenara göre hesaplanır.
- **Renkler yalnızca tema tanımından** gelir (`Tema.renk(anahtar)`). Yeni anahtarlar `autoload/tema.gd` `RENKLER`'e eklenir, gerekiyorsa `_FARKLAR`'a da. `test_tema` geçmeli. Skin çizimleri (`KalkanCizim` vb.) kendi renklerini kullanır.
- **Ekranda görünen her metin `tr()`** ile `ceviri/metinler.csv`'den gelir; satır biçimi `ANAHTAR,English,Türkçe`. Merkezdeki şekle metinlerde "çekirdek" denir, "kalp" değil.
- **Görseller kodla çizilir**, yeni PNG eklenmez. İstisna: öğretici eli `gorseller/el_touch_app.svg`.
- **Çarpışma** fizikle değil, mesafe + yön ile yapılır.
- **Ayar sayıları tek yerde** tutulur: `Yetenekler` ve `ZamanBaloncugu` sabitleri, `Ilerleme.ESDEGER` (spec §9).
- Değişken, fonksiyon adları ve yorumlar **Türkçe** olur; Godot API'si olduğu gibi kalır.
- **Kapsam dışı:** Ustalıklar (Bölümler) ve Leveller değişmez. `CifteKalkan.blok_kaydet_esik` / `ustalik_*` yolu aynen kalır. Ayna kalkanı (çift dokunuş / Boşluk) aynen kalır.
- **Godot:** `G="C:/Users/tunak/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"`.
  - Yeni `class_name` eklenince önce `"$G" --headless --path . --import` çalıştırılır.
  - İlgili testler: `"$G" --headless --path . --script res://testler/calistir.gd -- test_x test_y` → `TUMU GECTI`.
  - Duman testleri: `--script res://testler/duman_oyun.gd` → `DUMAN GECTI`, `--script res://testler/duman_durum.gd` → `DUMAN DURUM GECTI`.
  - Script hata kontrolü: `"$G" --headless --path . --quit` (çıktıda `SCRIPT ERROR` olmamalı).
- Test dosyası kalıbı: `extends TestTemel`, `ornek_olustur("res://...")`, `dogrula(kosul, "mesaj")`, metotlar `test_` ile başlar (bkz. `testler/test_cifte_kalkan.gd`).
- **Commit:** Kullanıcı kuralı gereği yalnız izin verilirse yapılır. Yönetici, iş başlamadan önce kullanıcıdan `yetenekler` dalında görev başına commit izni alır. İzin yoksa görev sonunda commit yapılmaz, ilerleme kaydına "commit yok" yazılır.

## Review Focus

1. **Düğmeye basma ile kaydırma çakışması:** düğme dairesinin içinde başlayıp eşiği geçen bir dokunuş kalkanı çevirmeli ve düğmeyi tetiklememeli; düğmeye iki hızlı dokunuş aynayı açmamalı. (Görev 5'e test eklendi.)
2. **Ulti sırasında bütün oklar çekirdeğe ulaşmadan biter mi?** En hızlı kademede, baloncuk kenarına takılan bir ok 5 sn içinde çekirdeğe varmamalı. (Görev 3'e test eklendi.)
3. **Ulti sonrası nefes:** patlamadan sonra 1 sn boyunca hiçbir ok doğmamalı, ekranda normal ok kalmamalı. (Görev 7'ye test eklendi.)
4. **Devam yolları** (ücretsiz, mavi ok, kalp tamiri) ulti açıkken ve kalkan takılıyken: ulti iptal edilmeli, ulti dolumu korunmalı, halka bugünkü kurala göre verilmeli, sayaçlar tutarsız kalmamalı. (Görev 7'ye test eklendi.)
5. **Telefon dikey yerleşim:** düğmeler güvenli alanın içinde olmalı ve arena, seri sayacı ya da kılpayı yazısıyla çakışmamalı; üst alan dengeli dağılmalı. (Görev 5'e duman testi ve ekran görüntüsü eklendi.)

---

## Ekip ve yürütme (yönetici: Claude, bu oturum)

- Görevler **sırayla** yürür. Her görev için:
  - bir taze **uygulayıcı ajan**: model opus (bütün görevler; kullanıcı kararı 2026-12-18). 5 saatlik limit %90 olunca görevler arasında durulur ve kullanıcıya danışılır;
  - görev bitince bir **görev inceleyicisi** (model: opus). İnceleyici spec uygunluğunu, Global Constraints'i ve Review Focus'u denetler.
- Bütün görevler bitince **tüm değişiklik için son inceleme** yapılır (model: opus).
- Ardından yönetici tam test koşusunu yapar, APK'yı tablete yükler ve ekran görüntüleriyle kontrol eder.
- **Görsel görevlerde** (5, 6, 8) uygulayıcı bir görüntü üretme betiği yazar (`araclar/yetenek_goruntu.gd`, Görev 5'te kurulur) ve çıkan PNG'lerin yolunu raporlar. Yönetici görüntülere bakmadan görevi kabul etmez.
- Görevlerin "Interfaces" blokları arasındaki adlar bağlayıcıdır; uygulayıcı bunları değiştirmez. Değiştirmek gerekirse yöneticiye sorar.

## Dosya haritası

| Dosya | Sorumluluk | Görev |
|---|---|---|
| `scriptler/ilerleme.gd` (yeni) | skor → eşdeğer saniye, kademe skoru | 1 |
| `scriptler/yetenekler.gd` (yeni) | kalkan sayacı, hak, yük, ulti dolumu ve süresi | 2 |
| `scriptler/zaman_baloncugu.gd` (yeni) | yavaşlatma eğrisi, kopya kalkanlar, temizleme kuralı | 3 |
| `scriptler/kaydirma.gd` | "dokunuşun ilk yönü" bilgisi | 3 |
| `scriptler/saldiri_akisi.gd` | `uretim_durdu` (ok üretimini geçici durdurma) | 3 |
| `arayuz/yetenek_dugmesi.gd` (yeni) | düğme çizimi ve durumları | 5 |
| `arayuz/kademe_gostergesi.gd` (yeni) | üst alanda kademe ilerlemesi ve kilitli ikon | 5 |
| `scriptler/yerlesim.gd` | düğme ve gösterge yerleşim sabitleri/fonksiyonları | 5 |
| `arayuz/hud.gd` | düğmeleri ve göstergeyi kurup yerleştirme | 5 |
| `scriptler/arena_cizim.gd` | yük animasyonları, nefes parıltısı | 6, 7 |
| `scriptler/baloncuk_cizim.gd` (yeni) | ulti görselleri | 8 |
| `scriptler/ogretici.gd` | ISARET aşaması, yetenek öğreticileri, "geçildi" bilgisi | 9 |
| `scriptler/oyun.gd` | bütün bağlantılar | 1, 4, 5, 7, 9, 10 |
| `autoload/tema.gd`, `ceviri/metinler.csv` | yeni anahtarlar | 5, 8, 9 |
| `araclar/yetenek_sesleri.py` (yeni), `sesler/`, `autoload/ses.gd` | sesler | 10 |
| `testler/*` | testler | hepsi |
| `docs/PLAN.md` | ilerleme kaydı | 11 |

---

### Task 1: Skora bağlı ilerleme

Spec §6.1, §4.5, §4.6 (Hayalet ve Demo).

**Files:**
- Create: `scriptler/ilerleme.gd`, `testler/test_ilerleme.gd`
- Modify: `scriptler/oyun.gd` (her `gecen_sure` ve `HizOku.kademe_bul(gecen_sure)` kullanımı; `oyunu_baslat`), `testler/duman_durum.gd` ve `araclar/olum_goruntu.gd` (`oyunu_baslat(saniye)` çağrıları)

**Interfaces:**
- Produces:
  - `class_name Ilerleme`
  - `const ESDEGER: Array = [[0,0.0],[30,25.0],[50,40.0],[66,50.0],[105,75.0],[146,100.0],[195,125.0],[278,160.0],[377,200.0],[612,300.0],[1083,500.0]]`
  - `static func esdeger_saniye(zorluk_skoru: int) -> float`
  - `static func kademe_skoru(kademe: int) -> int`: `HizOku.KADEME_SINIRLARI[kademe-1]` saniyesine denk gelen en küçük skor; kademe 1 → 0.
  - `oyun.gd`:
    - `func _zorluk_saniyesi() -> float` (ana oyunda `Ilerleme.esdeger_saniye(skor + _bas_skor)`; bölüm ve levelde bugünkü `hiz_saniyesi()`);
    - `func _zorluk_kademesi() -> int` (= `HizOku.kademe_bul(_zorluk_saniyesi())`);
    - `var _bas_skor := 0`;
    - `func oyunu_baslat(bas_skor := 0) -> void`.

- [ ] **Step 1: Write the failing tests** in `testler/test_ilerleme.gd`:
  - `test_noktalarda_tam_deger`: `esdeger_saniye(0)==0.0`, `esdeger_saniye(50)==40.0`, `esdeger_saniye(278)==160.0`.
  - `test_ara_deger_dogrusal`: `is_equal_approx(esdeger_saniye(40), 32.5)` (30→25 ile 50→40 arası).
  - `test_son_noktadan_sonra_son_egimle`: `esdeger_saniye(1083+471)` ≈ `500 + 471*(200.0/471.0)` = 700.
  - `test_negatif_sifir`: `esdeger_saniye(-5)==0.0`.
  - `test_monoton`: 0..1500 arasında her skor için `esdeger_saniye(s+1) >= esdeger_saniye(s)`.
  - `test_kademe_skoru`: `kademe_skoru(1)==0`; `HizOku.kademe_bul(esdeger_saniye(kademe_skoru(k))) == k` ve `HizOku.kademe_bul(esdeger_saniye(kademe_skoru(k)-1)) == k-1` (k = 2, 3, 4).
  - `test_kalibrasyon_simulasyonu`: `SaldiriAkisi`'ni 10 tohumla `t = Ilerleme.esdeger_saniye(ok_sayisi)` vererek simüle et; kusursuz oyuncuda her doğan ok 1 blok sayılır, bumerang 2 sayılır, olay sözlüğünde `"yon"` vardır. Kademe 2/3/4'e ulaşma gerçek süresinin ortalaması 40/100/160 sn'nin ±%15'i içinde olmalı. (Kalibrasyon yöntemi: spec §6.1.)
- [ ] **Step 2: Run** `"$G" --headless --path . --script res://testler/calistir.gd -- test_ilerleme`. Expected: FAIL (script bulunamadı).
- [ ] **Step 3: Implement `Ilerleme`** (önce `--import`). Parçalı doğrusal ara değer; son eğim son iki noktadan hesaplanır.
- [ ] **Step 4: Run** aynı komut. Expected: `TUMU GECTI`.
- [ ] **Step 5: Wire `oyun.gd`.**
  - Ana oyundaki her zorluk kullanımı `_zorluk_saniyesi()` / `_zorluk_kademesi()`'ne geçer: `_process`'teki `t`, `HizOku.kademe_bul(gecen_sure)` geçişleri, `seri.blok(...)`, `cifte.blok_kaydet(...)`, `Kayit.saldiri_gordu`, `Ses.hiz_kademesi`, `hud.hiz_kademesi`, görev `kademe_en`, `izgara.sure_ayarla`, `serbest_suresi(gecen_sure)`, `saldiri_iptal(gecen_sure)`, `hayalet.baslat/deneme_baslat(..., gecen_sure, ...)`.
  - `gecen_sure` yalnız gerçek süre olarak kalır.
  - Uygulayıcı, `grep -n gecen_sure scriptler/oyun.gd` çıktısının **her satırını** raporunda "değişti / gerçek süre olarak kaldı + neden" diye listeler.
  - `oyunu_baslat(bas_skor := 0)`: `_bas_skor = bas_skor`, başlangıç kademesi `_zorluk_kademesi()`'nden alınır.
  - Saniyeyle çağıran test kısayolları `Ilerleme.kademe_skoru(k)` ile güncellenir: bu kısayolların hangi kademeyi hedeflediği `HizOku.kademe_bul(eski_saniye)` ile bulunur.
  - Menü demosu (`Demo.HIZ_SANIYESI`) değişmez.
- [ ] **Step 6: Run** `"$G" --headless --path . --quit`, ardından `calistir.gd -- test_ilerleme test_akis test_saldiri test_hiz_oku`, `duman_oyun.gd`, `duman_durum.gd`. Expected: hata yok, `TUMU GECTI`, `DUMAN GECTI`, `DUMAN DURUM GECTI`. Bir test süreye bağlı varsayım yüzünden kırılırsa, test skora göre düzeltilir ve raporda gerekçesi yazılır.
- [ ] **Step 7: Commit** (izin varsa): `git add scriptler/ilerleme.gd testler/test_ilerleme.gd scriptler/oyun.gd testler/duman_durum.gd araclar/olum_goruntu.gd && git commit -m "Ilerleme: zorluk skora bagli (esdeger saniye)"`

### Task 2: `Yetenekler` saf mantığı

Spec §6.2, §4.1, §4.3, §4.4, §8 satır 1–5 ve 11.

**Files:**
- Create: `scriptler/yetenekler.gd`, `testler/test_yetenekler.gd`

**Interfaces:**
- Produces: `class_name Yetenekler extends RefCounted`.
  - **Sabitler:** `KALKAN_ESIK := 25`, `AZAMI_YUK := 4`, `KIL_PAYI_PUANI := 3`, `ULTI_ESIK := 100`, `KALKAN_KADEME := 2`, `YUK_KADEME := 3`, `ULTI_KADEME := 4`, `ULTI_SURE := 5.0`.
  - **Olay bitleri:** `OLAY_HAK := 1`, `OLAY_YUK := 2`, `OLAY_HAZIR := 4`, `OLAY_ULTI_HAZIR := 8`.
  - **Durum:** `var sayac := 0`, `var kalkan_hakki := false`, `var yuk := 0`, `var ulti_dolum := 0`, `var ulti_aktif := false`, `var ulti_kalan := 0.0`.
  - **Fonksiyonlar:**
    - `func blok_kaydet(puan: int, kademe: int, halka_var: bool) -> int`
    - `func kalkan_tak() -> bool`
    - `func halka_kirildi() -> void`
    - `func ulti_baslat() -> bool`
    - `func ilerle(delta: float) -> bool` (ulti bu çağrıda bittiyse true)
    - `func olum() -> void`
    - `func kalkan_orani() -> float` (= `sayac / KALKAN_ESIK`, 0..1)
    - `func ulti_orani() -> float`
    - `static func acik_mi(yetenek: String, kademe: int) -> bool` (yetenek: `"kalkan"`, `"yuk"`, `"ulti"`)

- [ ] **Step 1: Write the failing tests** (`testler/test_yetenekler.gd`). Her biri ayrı metot:
  - `test_kademe1_hic_saymaz`: kademe 1'de 100 blok → `sayac==0`, hak yok, dolum 0.
  - `test_25_blokta_hak`: kademe 2'de 24 blok → olay 0; 25. → `OLAY_HAK`, `kalkan_hakki`.
  - `test_hak_varken_sayac_25te_durur`: hak varken 10 blok daha → `sayac==25`, olay 0, `kalkan_orani()==1.0`.
  - `test_takinca_sayac_sifir`: hak → `kalkan_tak()==true` → `sayac==0`, `yuk==0`, hak yok. Halka yokken ve hak yokken `kalkan_tak()==false`.
  - `test_kademe2_yuk_yok`: takılı halka (`halka_var=true`), kademe 2, 50 blok → `yuk==0`, `sayac==25`.
  - `test_kademe3_yukler`: kademe 3, takılı halka: her 25 blokta `OLAY_YUK`; 100. blokta `OLAY_YUK|OLAY_HAZIR` ve `yuk==4`; 25 blok daha → olay 0, `yuk==4`.
  - `test_kilpayi_devri`: sayaç 24 iken `blok_kaydet(3, 2, false)` → `OLAY_HAK`, `sayac==2`. Hak varken bu devir olmaz (sayaç 25'te durur).
  - `test_kirilinca_sifir`: yük 2 iken `halka_kirildi()` → `yuk==0`, `sayac==0`.
  - `test_kademe2den_3e_gecis`: halka takılı, kademe 2'de sayaç 25'te durmuş; kademe 3'te 1 blok → `OLAY_YUK`, `yuk==1`, `sayac==1` (25'te duran sayaç +1 = 26, tık sonrası 1). (Kural: duran sayaç kademe açılınca ilk blokta tıkı verir. Spec §8 satır 4: "o andan sonraki tıklar yük verir".)
  - `test_ulti_kademe4ten_once_dolmaz`: kademe 3'te 200 blok → `ulti_dolum==0`.
  - `test_ulti_100de_hazir`: kademe 4'te 99 blok → olayda `OLAY_ULTI_HAZIR` yok; 100. blokta var. 101. blokta dolum 100'de kalır, olay tekrar gelmez.
  - `test_ulti_kilpayi_3`: kademe 4'te 33 kılpayı (`puan=3`) + 1 normal = 100 → hazır.
  - `test_ulti_baslat_ve_bitis`: dolu → `ulti_baslat()==true`, `ulti_dolum==0`, `ulti_aktif`; `ilerle(4.9)==false`, `ilerle(0.2)==true`, `ulti_aktif==false`. Dolu değilken `ulti_baslat()==false`.
  - `test_ulti_sirasinda_dolum_artmaz`: ulti aktifken 50 blok → `ulti_dolum==0`.
  - `test_olum_ultiyi_iptal_eder_dolumu_korur`: (a) aktif ulti + `olum()` → aktif değil, dolum 0 kalır; (b) dolum 60 iken `olum()` → 60 kalır.
  - `test_acik_mi`: `acik_mi("kalkan",1)==false`, `("kalkan",2)==true`, `("yuk",2)==false`, `("yuk",3)==true`, `("ulti",3)==false`, `("ulti",4)==true`.
- [ ] **Step 2: Run** `... calistir.gd -- test_yetenekler`. Expected: FAIL.
- [ ] **Step 3: Implement `Yetenekler`** (önce `--import`). Tık kuralı:

  ```
  sayac += puan; while sayac >= KALKAN_ESIK: (tıkı uygulayabiliyorsa) sayac -= KALKAN_ESIK, tıkı uygula; (uygulayamıyorsa) sayac = KALKAN_ESIK, dur
  tık uygulanabilir: (halka yok ve hak yok) → hak; (halka var ve kademe >= YUK_KADEME ve yuk < AZAMI_YUK) → yuk += 1
  ```

  Ulti dolumu yalnız `kademe >= ULTI_KADEME and not ulti_aktif` iken artar (spec §6.2).
- [ ] **Step 4: Run** aynı komut. Expected: `TUMU GECTI`.
- [ ] **Step 5: Commit** (izin varsa): `git add scriptler/yetenekler.gd testler/test_yetenekler.gd && git commit -m "Yetenekler: kalkan hakki, yukler, ulti dolumu (saf mantik)"`

### Task 3: Ulti ve girdi için saf yardımcılar

Spec §6.4, §6.5 (girdi kuralı), §9.

**Files:**
- Create: `scriptler/zaman_baloncugu.gd`, `testler/test_zaman_baloncugu.gd`
- Modify: `scriptler/kaydirma.gd`, `testler/test_kaydirma.gd` (yoksa yeni), `scriptler/saldiri_akisi.gd`, `testler/test_saldiri_akisi.gd` (ya da var olan akış testi dosyası; uygulayıcı `ls testler` ile bulur)

**Interfaces:**
- Produces:
  - `class_name ZamanBaloncugu extends RefCounted`
    - **Sabitler:** `BALON_ORANI := 2.2`, `GECIS_BANDI := 0.25`, `ULTI_YAVAS := 0.06`, `KOPYA_MENZIL := 2.6`, `KOPYA_SURE := 0.3`, `KOPYA_ARALIGI := 0.15`, `ULTI_NEFES := 1.0`, `ACILIS_SURE := 0.35`, `BITIS_SURE := 0.3`.
    - **Durum:** `var kopyalar: Array` (her biri `{"yon": int, "t": float}`; t = 0..KOPYA_SURE), `var _bekleme := 0.0`.
    - **Fonksiyonlar:**
      - `static func balon_yaricapi(kalkan_yaricapi: float) -> float`
      - `static func yavaslatma(mesafe: float, balon_r: float) -> float`: `mesafe >= balon_r` → 1.0; `mesafe <= balon_r*(1-GECIS_BANDI)` → `ULTI_YAVAS`; arası smoothstep ile.
      - `func kopya_gonder(yon: int) -> bool` (aralık dolmadıysa false)
      - `func ilerle(delta: float) -> void`
      - `static func kopya_yaricapi(t: float, kalkan_yaricapi: float) -> float` (ease-out, kalkan yarıçapından `KOPYA_MENZIL × kalkan_yaricapi`'ye)
      - `static func kopya_saydamligi(t: float) -> float` (1 → 0)
      - `static func temizler_mi(ok_konum: Vector2, merkez: Vector2, yon: int, kopya_r: float) -> bool` (`Kurtarici.ceyrek_yonu(ok_konum, merkez) == yon and ok_konum.distance_to(merkez) < kopya_r`)
      - `func sifirla() -> void`
  - `KaydirmaAlgilayici`: `var son_yon_ilk := false`. `hareket()` bir yön döndürdüğünde, bu yön o parmağın bu dokunuştaki **ilk** yönüyse true, değilse false olur.
  - `SaldiriAkisi`: `var uretim_durdu := false`. True iken `ilerle(delta, t)` yalnızca `_saat += delta` yapar ve `[]` döner. Varış kayıtları gerçek zamanla uyumlu kalır (`bekle` gibi).

- [ ] **Step 1: Write the failing tests.**
  - `test_zaman_baloncugu.gd`:
    - `test_yavaslatma_disarida_1`, `test_yavaslatma_icerde_yavas`, `test_yavaslatma_bantta_arada` (balon_r=100: mesafe 120 → 1.0; 50 → 0.06; 87.5 → 0.06 ile 1.0 arasında; monoton).
    - `test_kopya_araligi`: `kopya_gonder(0)==true`, hemen `kopya_gonder(1)==false`, `ilerle(0.16)` sonra true.
    - `test_kopya_omru`: `ilerle(KOPYA_SURE+0.01)` sonra `kopyalar` boş.
    - `test_temizler_ceyrek`: merkez (0,0), yön YUKARI, ok (0,-50), kopya_r 60 → true; ok (50,0) → false; ok (0,-70) → false.
    - `test_hicbir_ok_ulti_bitmeden_varmaz` (Review Focus 2): en hızlı varış `Zorluk.varis_suresi(500.0)` ve en yavaşlatıcı olmayan kenar durumu için; baloncuk kenarından (balon_r) giren bir okun hızı = `(Arena yol uzunluğu) / varis_suresi` × `yavaslatma(m)`. 1/60 adımla 5 sn ilerletildiğinde mesafe > `kalkan_yaricapi` kalmalı, ve baloncuk yarıçapının %10'undan fazla ilerlemiş olmalı (hareket sezilir). Hız hesabı `Ok`'un gerçek ilerleme formülünden alınır; uygulayıcı `scriptler/ok.gd` `ilerle`/`mesafe`'yi okuyup aynı formülü test yardımcısı olarak kullanır. Bu ölçüt tutmazsa `ULTI_YAVAS` ayarlanır ve raporda yazılır (spec §6.4 kabul ölçütü: %15–25).
  - `test_kaydirma`:
    - `test_ilk_yon_isareti`: `basla(0,p)`, eşiği geçen `hareket` → yön ve `son_yon_ilk==true`; aynı parmakla eşiği yine geçen ikinci `hareket` (aynı ya da farklı yön) → `son_yon_ilk==false`; `bitir` + yeni `basla` → ilk hareket yine true.
    - `test_iki_parmak_ayri`: farklı indekslerin ilk yönleri birbirini etkilemez.
  - Akış testi: `test_uretim_durdu_ok_uretmez`: `uretim_durdu=true` iken 10 sn `ilerle` → hiç olay yok; false yapınca olaylar yeniden gelir.
- [ ] **Step 2: Run** `... calistir.gd -- test_zaman_baloncugu test_kaydirma <akış_test_dosyası>`. Expected: FAIL.
- [ ] **Step 3: Implement** (önce `--import`).
- [ ] **Step 4: Run** aynı komut + `test_akis test_saldiri`. Expected: `TUMU GECTI`.
- [ ] **Step 5: Commit** (izin varsa): `git commit -m "ZamanBaloncugu, kaydirmada ilk yon, akista uretim durdurma"` (ilgili dosyalar).

### Task 4: Kalkan akışı (oyun.gd)

Spec §6.3, §6.7, §4.1, §4.6 (Görevler).

**Files:**
- Modify: `scriptler/oyun.gd`, `ceviri/metinler.csv`, `scriptler/cifte_kalkan.gd` (yalnız baştaki yorum: ana oyunda kazanma artık `Yetenekler`'de), ilgili testler (`testler/test_gorevler.gd` vb. kırılırsa)
- Test: `testler/duman_oyun.gd` ya da yeni `testler/test_kalkan_akisi.gd` (oyun sahnesini kurmadan test edilemiyorsa duman_oyun'a eklenir)

**Interfaces:**
- Consumes:
  - `Yetenekler` (Task 2): `blok_kaydet`, `kalkan_tak`, `halka_kirildi`, `OLAY_*`, `KIL_PAYI_PUANI`, `acik_mi`;
  - `_zorluk_kademesi()` (Task 1).
- Produces (`oyun.gd`):
  - `var yetenekler: Yetenekler` (her `oyunu_baslat`'ta yeni);
  - `func _kalkan_dugmesi() -> bool` (kalkan takıldıysa true);
  - `func _yetenek_olaylarini_isle(olay: int) -> void`.
  - Sinyaller yerine HUD çağrıları Görev 5'te eklenir. Bu görevde olaylar için yalnız ses (`Ses.an_cal("hak")`) ve var olan arena çağrıları kullanılır:
    - `OLAY_HAK` → ses;
    - `OLAY_YUK` → `kalkan.kil_parla()`;
    - `OLAY_HAZIR` → `cifte.guclu = true; arena_cizim.halka_guclendi()`.
  - Görev 6 bu çağrıları yük animasyonuyla değiştirir.

- [ ] **Step 1: Write the failing test(s).**
  - `test_kalkan_akisi_hak_tak_kir`: ana oyunda kademe 2 zorluk skoruyla başla (`oyunu_baslat(Ilerleme.kademe_skoru(2))`), 25 blok say (`_blok_say` doğrudan) → `yetenekler.kalkan_hakki`, `cifte.halka_var == false`. `_kalkan_dugmesi()` → `cifte.halka_var == true`. Çekirdeğe ok vurdur (ya da `cifte.hakki_kullan()` yolunu tetikleyen `VURUS` senaryosu) → halka gider, `yetenekler.yuk == 0`.
  - `test_ana_oyunda_otomatik_halka_yok`: kademe 4 skorunda 100 blok → `cifte.halka_var == false` (hak düğmede).
  - `test_yukler_kurtarici`: kademe 3'te tak + 100 blok → `cifte.guclu_mu() == true`.
  - `test_kilpayi_3_sayar`: kılpayı bloğu (`_blok_say` kılpayı bilgisiyle) sayacı 3 artırır, seri 2 artar.
  - `test_ustalik_degismedi`: `test_cifte_kalkan` ve `test_bolum_akisi` aynen geçer.
- [ ] **Step 2: Run** ilgili test. Expected: FAIL.
- [ ] **Step 3: Implement.**
  - `_blok_say(ses_anahtari, yon, seri_puani)`: kılpayı bilgisi `seri_puani >= SeriSayaci.KIL_PAYI_PUANI` ile anlaşılır; yetenek puanı = kılpayıysa `Yetenekler.KIL_PAYI_PUANI`, değilse 1. Ana oyun dalında `cifte.blok_kaydet(...)` + `_kazanci_goster` yerine `_yetenek_olaylarini_isle(yetenekler.blok_kaydet(puan, _zorluk_kademesi(), cifte.halka_var))`.
  - `halka_kazan` görev sayacı `_kalkan_dugmesi()` başarılı olunca artar (Kıskaç'ın `hak_ver`'i saymaz).
  - VURUS dalında `cifte.hakki_kullan()` true dönerse `yetenekler.halka_kirildi()` de çağrılır (güçlü ya da güçsüz).
  - `_kalkan_dugmesi()` koşulları: spec §6.3 (`Durum.OYUN`, `ogretici.girdi_acik()`, ana oyun, `acik_mi("kalkan", ...)`). Başarıda `cifte.halka_var=true; cifte.guclu=false; cifte.guclenme_sayac=0; _halkayi_goster(); Ses.an_cal("hak")`.
  - Geçici olarak `Q` tuşu `_kalkan_dugmesi()`'ni çağırır (Görev 5 düğmeyi ekler).
  - `_halka_ogretici_hazir()` ve HALKA öğreticisinin ana oyun tetikleyicisi **bu görevde kaldırılmaz** (Görev 9 kaldırır). Ama halka artık düğmeyle geldiği için HALKA öğreticisinin tetiklenmesi `false` döndürülerek devre dışı bırakılır ve yorumla işaretlenir.
  - `metinler.csv`: `GOREV_HALKA_1..4_ACIKLAMA` → TR "Kalkan kullan" / "Toplam 5 kez kalkan kullan" / "Toplam 15 kez kalkan kullan" / "Toplam 30 kez kalkan kullan"; EN "Use a shield" / "Use a shield 5 times" / "Use a shield 15 times" / "Use a shield 30 times".
- [ ] **Step 4: Run** `calistir.gd -- test_cifte_kalkan test_bolum_akisi test_gorevler test_yetenekler` + yeni test + `duman_oyun.gd` + `duman_durum.gd`. Expected: hepsi geçer.
- [ ] **Step 5: Commit** (izin varsa): `git commit -m "Ana oyunda tam kalkan dugmeyle: hak, yukler, Kurtarici"`

### Task 5: Yetenek düğmeleri, kademe göstergesi, yerleşim, girdi

Spec §6.5, §7.1, §7.4, §4.6 (düğme alanında kaydırma), §8 satır 15–16, 18, 20.

**Files:**
- Create: `arayuz/yetenek_dugmesi.gd`, `arayuz/kademe_gostergesi.gd`, `testler/test_yetenek_dugmesi.gd`, `araclar/yetenek_goruntu.gd` (görüntü üretme betiği)
- Modify: `scriptler/yerlesim.gd`, `arayuz/hud.gd`, `scriptler/oyun.gd` (dokunma ve klavye girdisi, HUD güncellemeleri), `autoload/tema.gd`, `ceviri/metinler.csv`, `testler/duman_durum.gd`, `testler/test_yerlesim.gd` (varsa)

**Interfaces:**
- Consumes: `Yetenekler` (oranlar, `kalkan_hakki`, `yuk`, `ulti_*`, `acik_mi`), `_kalkan_dugmesi()` (Task 4), `KalkanCizim.ciz`, `Kayit.kalkan_skin`.
- Produces:
  - `class_name YetenekDugmesi extends Control`
    - `enum Durum { GIZLI, DOLUYOR, HAZIR, KULLANIMDA, PASIF }`
    - `var tur := "kalkan"` (ya da `"ulti"`)
    - `func durum_ayarla(d: int, oran: float, yuk: int = 0) -> void`
    - `func kilit_ac() -> void` (§7.1 kayarak gelme + "AÇILDI" etiketi; `tr("YETENEK_ACILDI")`)
    - `func basildi_animasyonu() -> void`
    - `func icinde_mi(konum: Vector2) -> bool` (dairesel isabet; dokunma hedefi en az `GEC_ASGARI_BOY`'a denk)
    - `var tus_harfi := ""` (boş değilse ikonun altında çizilir)
    - `mouse_filter = MOUSE_FILTER_IGNORE`
  - `class_name KademeGostergesi extends Control`: `func ayarla(zorluk_skoru: int) -> void` (bir sonraki kademeye oran ve açılacak yeteneğin ikonu; 4. kademe ve sonrası "hepsi açık" hali), `func kilit_kir() -> void` (§7.4).
  - `Yerlesim`:
    - `static func yetenek_dugmeleri(ekran: Vector2, guvenli: Rect2, arena_alt: float) -> Dictionary` → `{"kalkan": Rect2, "ulti": Rect2}`;
    - `static func kademe_gostergesi(ekran: Vector2, skor_kutusu: Rect2, duraklat: Rect2) -> Rect2`;
    - sabitler `DUGME_CAP := 0.17` (kısa kenar oranı) ve gerekenler.
  - `HUD`:
    - `var kalkan_dugmesi: YetenekDugmesi`, `var ulti_dugmesi: YetenekDugmesi`, `var kademe_gostergesi: KademeGostergesi`;
    - `func yetenekleri_guncelle(y: Yetenekler, kademe: int, halka_var: bool) -> void`;
    - `func yetenekler_gorunur(gorunur: bool) -> void` (bölüm, level ve menüde gizli).
  - `oyun.gd`:
    - `func _ulti_dugmesi() -> bool` (Görev 7 doldurur; bu görevde gövdesi `return false`);
    - dokunma kuralı: `ScreenTouch` basıldığında başlangıç konumu `_dokunus_baslangici[index]`'e yazılır. Bırakıldığında `kaydirma.bitir` çift dokunuş döndürmediyse, `son_tek_dokunus` true ise ve başlangıç konumu bir düğmenin `icinde_mi`'ysa o düğmenin fonksiyonu çağrılır.
    - Düğme içinde başlayan dokunuşlar çift dokunuş sayacına girmez. Bunun için `kaydirma.bitir`'e bu dokunuşta çift dokunuşu değerlendirmemesini söyleyen bir yol eklenir (ör. `bitir(indeks, konum, zaman, cift_say := true)`). Ayna yanlışlıkla açılmaz.
    - Klavye: `KEY_Q` → `_kalkan_dugmesi()`, `KEY_E` → `_ulti_dugmesi()`. `tus_harfi` yalnız `OS.has_feature("web")` ya da `OS.has_feature("editor")` / masaüstü platformlarında ve dokunmatik ekran yokken (`DisplayServer.is_touchscreen_available() == false`) ayarlanır.
- **Tema anahtarları** (`RENKLER`'e; `_FARKLAR`'da gerekirse): `yetenek_zemin`, `yetenek_dolum`, `yetenek_hazir`, `yetenek_kilit`, `kademe_serit`. Değerler var olan paletle uyumlu seçilir (ör. `yetenek_hazir` = tema `kalkan` rengi). Uygulayıcı her tema için görüntüyle kontrol eder.
- **Metinler:** `YETENEK_ACILDI` ("UNLOCKED","AÇILDI"), `YETENEK_KALKAN` ("Shield","Kalkan"), `YETENEK_ULTI` ("Time Bubble","Zaman Baloncuğu"), `KADEME_SONRAKI` ("Next: %s","Sıradaki: %s").

- [ ] **Step 1: Write the failing tests** (`test_yetenek_dugmesi.gd` ve `duman_durum.gd` eklemeleri):
  - `test_durum_gecisleri`: `durum_ayarla(GIZLI)` → `visible==false`; DOLUYOR → görünür.
  - `test_icinde_mi_dairesel`: kare köşesi false, merkez true.
  - `test_yerlesim_dikey_telefon`: ekran (1080,2340), tam güvenli alan. İki düğme arena altının altında, güvenli alanın içinde, yatayda merkeze göre simetrik (`|merkez_x - ekran.x/2|` eşit ± 1 px), çakışmıyor.
  - `test_yerlesim_yatay_tablet`: ekran (2560,1600). Kalkan sol yarıda, ulti sağ yarıda, ikisi alt yarıda, güvenli alan içinde.
  - `test_yerlesim_centikli`: güvenli alan üstten ve alttan 100 px kırpılmış; düğmeler yine içeride.
  - `test_kademe_gostergesi_skorun_saginda`: dikey telefonda gösterge `skor_kutusu.end.x`'ten sonra, `duraklat.position.x`'ten önce başlar ve biter; dikey merkezi skor kutusununkine ± %10 kısa kenar içinde.
  - `duman_durum`:
    - `kademe_1_dugmeler_gizli`;
    - `kademe_2_kalkan_gorunur_ulti_gizli`;
    - `bolumde_dugmeler_gizli`;
    - `dugmede_baslayan_kaydirma_kalkani_cevirir` (kalkan dugmesi merkezinde başlayıp eşiği geçen sürükleme → `kalkan.yon` değişir, `_kalkan_dugmesi` çağrılmaz, halka takılmaz). Review Focus 1;
    - `dugmeye_cift_dokunus_aynayi_acmaz` (Kıskaç hakkı varken düğmeye iki hızlı dokunuş → `cifte.acik==false`);
    - `dugmeye_tek_dokunus_kalkani_takar`;
    - `q_tusu_kalkani_takar`.
- [ ] **Step 2: Run** `... calistir.gd -- test_yetenek_dugmesi` ve `duman_durum.gd`. Expected: FAIL.
- [ ] **Step 3: Implement.**
  - Çizim spec §7.1:
    - DOLUYOR'da dairesel dolum halkası;
    - HAZIR'da 0,25 sn %115 pop + bir halka dalgası, sonra 1,6 sn periyotla %100–106 nefes;
    - basılınca %90'a çöküş;
    - KULLANIMDA'da kalkan için 4 yük noktası, ulti için kalan süre halkası;
    - PASIF soluk.
  - Kalkan ikonu `KalkanCizim.ciz` ile oyuncunun skininde küçük bir yay; ulti ikonu baloncuk ve saat motifi (çember + iki ibre).
  - **Üst alan** (spec §6.5 "Üst alanın dağılımı"): dikeyde kademe göstergesi skor kutusu ile duraklat arasındaki boşluğu doldurur. Kılpayı ve seri satırı simetrik kalır. Üst blok ile arena arası boşluk eşit paylara bölünür.
  - Düğmeler ve gösterge tema ya da dil değişince yeniden çizilir (`hud.stil_uygula` / tema sinyali yolu; spec §8 satır 19–20).
  - Halka varken (ör. Kıskaç'ın verdiği bedava halka) kalkan düğmesi hak olsa bile PASIF görünür (spec §8 satır 5).
  - Her kare: `hud.yetenekleri_guncelle(yetenekler, _zorluk_kademesi(), cifte.halka_var)`. Kademe 2 ve 4'e ilk geçişte `kilit_ac()` ve `kilit_kir()` bir kez çağrılır.
  - **Görüntü betiği** `araclar/yetenek_goruntu.gd`: `araclar/telefon_goruntu.gd`'nin yaklaşımıyla, dikey telefon (1080×2340) ve yatay tablet (2560×1600) için oyun ekranını kademe 1, 2 ve 4 durumlarında PNG'ye yazar (`build/goruntu/yetenek_*.png`).
- [ ] **Step 4: Run** testler + `"$G" --headless --path . --script res://araclar/yetenek_goruntu.gd` (ya da betiğin gerektirdiği komut). Expected: testler geçer, PNG'ler oluşur. **Raporda PNG yolları verilir.** Yönetici görüntülerde üst alan dengesini, düğme konumlarını ve çakışmaları kontrol eder.
- [ ] **Step 5: Run** `test_tema test_yerlesim test_hud` (var olanlar) + `duman_oyun` + `duman_durum`. Expected: geçer.
- [ ] **Step 6: Commit** (izin varsa): `git commit -m "Yetenek dugmeleri, kademe gostergesi, dengeli ust alan, Q/E"`

### Task 6: Yük animasyonları

Spec §7.2.

**Files:**
- Modify: `scriptler/arena_cizim.gd`, `scriptler/oyun.gd` (`_yetenek_olaylarini_isle`), `testler/test_halka_cizim.gd` ya da yeni `testler/test_arena_yuk.gd`, `araclar/yetenek_goruntu.gd` (yük kareleri)

**Interfaces:**
- Consumes: `OLAY_YUK`, `OLAY_HAZIR`, `yetenekler.yuk` (Task 2, 4).
- Produces (`ArenaCizim`):
  - `func yuk_eklendi(yuk: int) -> void` (1..4; yön sırası `[Yon.YUKARI, Yon.SAG, Yon.ASAGI, Yon.SOL][yuk-1]`);
  - `var yuk_sayisi := 0` (çizimde parlak çeyrekler);
  - `const YUK_GELIS := 0.35`;
  - `halka_kirildi()`, `halka_patlat()` ve `halka_sifirla()`, `yuk_sayisi = 0` yapar.
  - 4. yükte `yuk_eklendi(4)` parça oturunca bugünkü `halka_guclendi()` parıltısını ve dalgasını başlatır. `halka_guclendi()`'nin 4'lü birleşme yolu ana oyunda artık kullanılmaz, ama Ustalık hâlâ kullandığı için **silinmez**.

- [ ] **Step 1: Write the failing tests:**
  - `test_yuk_sayisi`: `yuk_eklendi(1..3)` → `yuk_sayisi` 3; `halka_kirildi()` → 0.
  - `test_yuk_yonu_sirasi`: eklenen yükün yönü 1 → YUKARI, 2 → SAG, 3 → ASAGI, 4 → SOL (test için `son_yuk_yonu` değişkeni açılabilir).
  - `test_dorduncu_yuk_guclendirir`: `yuk_eklendi(4)` sonra `YUK_GELIS+0.05` sn `_process` simülasyonu → `halka_guclu == true` ve güçlenme parıltısı başlamış.
  - `test_ustalik_guclenme_yolu_duruyor`: `halka_guclendi()` hâlâ 4'lü birleşmeyi başlatır (`_kazanma_t >= 0`).
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement** spec §7.2:
  - tek parça, o yönün ekran kenarından ease-in-out 0,35 sn'de gelen skinli `KalkanCizim` kopyası;
  - oturunca o çeyrek kalıcı olarak daha parlak ve kalın çizilir (halka çiziminin çeyrek yaylarına ek katman);
  - kısa kıvılcım (`efektler` var olan blok kıvılcımı);
  - 4. yükte güçlenme parıltısı ve dalgası, varsa hafif sarsıntı.
  - `oyun.gd`: `OLAY_YUK` → `arena_cizim.yuk_eklendi(yetenekler.yuk)`; `OLAY_HAZIR` → `cifte.guclu = true` (görsel güçlenme `yuk_eklendi(4)` içinden gelir).
- [ ] **Step 4: Run** testler + görüntü betiği (yük 1, 2, 4 ve geliş anı karesi). Yönetici PNG'lere bakar.
- [ ] **Step 5: Commit** (izin varsa): `git commit -m "Yuk animasyonlari: her yuk bir yonden, 4.de Kurtarici"`

### Task 7: Ulti akışı (oyun.gd)

Spec §6.4, §4.2, §4.6 (Duraklatma ve ölüm), §8 satır 6, 9–14.

**Files:**
- Modify: `scriptler/oyun.gd`, `scriptler/arena_cizim.gd` (yalnız nefes parıltısı: `func nefes_baslat(sure: float)`), `testler/duman_oyun.gd`, `testler/duman_durum.gd`

**Interfaces:**
- Consumes: `Yetenekler.ulti_baslat/ilerle/olum/ULTI_SURE` (Task 2), `ZamanBaloncugu` (Task 3), `KaydirmaAlgilayici.son_yon_ilk` (Task 3), `SaldiriAkisi.uretim_durdu` (Task 3), HUD (Task 5).
- Produces (`oyun.gd`):
  - `var baloncuk: ZamanBaloncugu`;
  - `var _nefes_kalan := -1.0`;
  - `func _ulti_dugmesi() -> bool` (gerçek gövde);
  - `func _ulti_bitir() -> void` (patlama: ekrandaki bütün normal ve bumerang oklar sayılmadan, efektle temizlenir; mavi oklar kalır; `uretici.akis.uretim_durdu = true`, `_nefes_kalan = ULTI_NEFES`);
  - `func _ulti_iptal() -> void` (ölüm ve devam: görsel kapanır, nefes yok);
  - `func _kopya_sildi(ok: Ok) -> void` (efekt, ses, skor +1, seri +1, `skor_tek` ve seri görevleri; yetenek sayaçları ve `blok_toplam` yok).
  - Görev 8 için: `baloncuk`, `yetenekler.ulti_kalan`, `_nefes_kalan` okunabilir durum.

- [ ] **Step 1: Write the failing tests** (duman testlerinde ya da sahneyi kuran yeni bir test dosyasında):
  - `ulti_dolu_e_tusu_baslatir`: kademe 4 skoru + `yetenekler.ulti_dolum = 100` → E → `yetenekler.ulti_aktif`.
  - `ulti_oklar_yavaslar`: ulti aktifken baloncuk içindeki bir okun bir karedeki ilerlemesi, normal ilerlemenin `ULTI_YAVAS × 1.5`'inden küçük.
  - `kopya_ayni_yone_ilk_kaydirmada`: kalkan YUKARI, yukarıdaki bir ok baloncukta. Yeni dokunuşla yukarı kaydırma → ok silinir, skor +1, `yetenekler.sayac` değişmez. Aynı dokunuşun devam eden yukarı hareketi ikinci kopyayı göndermez.
  - `farkli_yon_kopya_gondermez_cevirir`.
  - `ulti_bitince_ekran_temiz_ve_nefes` (Review Focus 3): ulti süresi dolunca ekranda mavi olmayan ok kalmaz. Sonraki `ULTI_NEFES - 0.05` sn boyunca yeni ok doğmaz (`oklar.get_child_count()` 0 kalır). Nefes bitince `uretim_durdu == false` olur ve serbest aralıktan devam edilir (`uretici.akis.asama == SaldiriAkisi.Asama.SERBEST`).
  - `ulti_duraklatmada_donar`: ulti aktif, `duraklat()` → 2 sn `_process` → `ulti_kalan` değişmez; devam → azalır.
  - `olumde_ulti_iptal_dolum_korunur` ve `devam_yollari_ulti` (Review Focus 4): ulti aktifken kaybet, sonra `_ucretsiz_devam_et`, `_mavi_okla_devam_et` ve `_kalp_tamiriyle_devam_et` (her biri ayrı senaryo) → `ulti_aktif == false`, `baloncuk.kopyalar` boş, `uretim_durdu == false`. Halka, devam yolunun bugünkü kuralına göre. `yetenekler.kalkan_hakki` ve `yuk` tutarlı: halka yoksa `yuk == 0`.
  - `ogretici_sirasinda_ulti_baslamaz`.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement** spec §6.4.
  - `_oklari_ilerlet`: ulti aktifken normal ve bumerang ok için mesafe ilerlemeden önce hesaplanır, `ok.ilerle(od * ZamanBaloncugu.yavaslatma(mesafe, balon_r))` çağrılır. Mavi oklar yavaşlamaz.
  - Kopya temizliği her karede `baloncuk.kopyalar` için `temizler_mi` ile yapılır. Bumerang oku kopya ya da patlamayla silinince tamamen kaldırılır (`sek` değil).
  - Kıskaç ısırık oku silinirse eşi için `_esini_isaretle` çağrılır.
  - `_yon_girdisi`'ne kaynak bilgisi eklenir: dokunmada `kaydirma.son_yon_ilk`, klavyede her basış "ilk" sayılır. Ulti aktifken ilk yön `kalkan.yon`'a eşitse `baloncuk.kopya_gonder(yon)`, değilse normal çevirme.
  - `_nefes_kalan` `_process`'te düşer. Bitince `uretici.akis.saldiri_iptal(_zorluk_saniyesi())` ve `uretim_durdu = false`.
  - Nefes sırasında `arena_cizim.nefes_baslat(ULTI_NEFES)`: kalkan ve çekirdek yumuşak parıltı, son 0,5 sn nabız hızlanması.
  - Ölümde (`oyunu_bitir` ve kaybetme yolu) `yetenekler.olum()` + `_ulti_iptal()`. Bütün devam fonksiyonlarında `uretim_durdu = false` ve `_nefes_kalan = -1`.
- [ ] **Step 4: Run** testler + `duman_oyun` + `duman_durum` + `test_akis test_saldiri test_yetenekler test_zaman_baloncugu`. Expected: geçer.
- [ ] **Step 5: Commit** (izin varsa): `git commit -m "Zaman Baloncugu ulti akisi: yavaslatma, kopya kalkan, patlama ve nefes"`

### Task 8: Ulti görselleri

Spec §7.3.

**Files:**
- Create: `scriptler/baloncuk_cizim.gd`, `testler/test_baloncuk_cizim.gd`
- Modify: `scriptler/oyun.gd` (çizim düğümünü kurma ve besleme), `scriptler/ok_cizim.gd` ya da `scriptler/ok.gd` (baloncuktaki ok izi ve soğuk ton; uygulayıcı en az dokunan yolu seçer), `autoload/tema.gd` (`ulti_ortu`, `ulti_baloncuk`, `ulti_soguk`), `araclar/yetenek_goruntu.gd`

**Interfaces:**
- Consumes: Task 7'nin okunabilir durumu (`baloncuk`, `yetenekler.ulti_aktif/ulti_kalan`, `_nefes_kalan`), `ZamanBaloncugu.kopya_yaricapi/kopya_saydamligi/balon_yaricapi/ACILIS_SURE/BITIS_SURE`.
- Produces:
  - `class_name BaloncukCizim extends Node2D`;
  - `func ac() -> void`, `func kapat_patlama() -> void`, `func iptal() -> void`;
  - `func guncelle(kalan: float, kopyalar: Array, kalkan_yon: int) -> void`.
  - Ok tarafı: `Ok.baloncukta := false` ve `Ok.yavas_oran := 1.0`. Çizim, iz uzunluğunu ve rengi bunlardan alır. `oyun.gd` her kare ayarlar.

- [ ] **Step 1: Write the failing tests:** `test_acilis_buyur` (ac sonra yarıçap `ACILIS_SURE`'de 0'dan `balon_yaricapi`'na), `test_son_saniye_yanip_sonme` (kalan < 1 iken kenar alfası zamanla değişiyor), `test_patlama_kenara_kadar` (`kapat_patlama` sonra `BITIS_SURE`'de yarıçap ekran köşegeninin yarısına ulaşır ve alfa 0'a iner), `test_iptal_aninda_gizler`.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement** spec §7.3:
  - açılış küresi ve parlak kenar, en fazla %25 örtü;
  - kenarda 2–3 sinüs dalgalanması, içte soluk dönen eşmerkezli halkalar;
  - baloncuktaki okların soluk, titreşen izi ve soğuk ton;
  - kopya kalkan: skinli `KalkanCizim`, ease-out, saydamlaşma, hafif büyüme, kısa iz;
  - son 1 sn kenar yanıp sönmesi;
  - pop: kenara kadar genişleme ve saydamlaşma.
  - Hepsi `delta` ile ilerler ve duraklatmada durur (Tween kullanılıyorsa `Durum.OYUN` dışında `set_speed_scale(0)` ya da `_process` kaynaklı ilerleme).
- [ ] **Step 4: Run** testler + görüntü betiği. Kareler: açılış ortası, baloncuk içinde 3 yavaş ok, kopya yolda, son saniye, pop ortası, nefes. Dikey telefon ve yatay tablet; neon ve bir başka tema. Yönetici PNG'lere bakar.
- [ ] **Step 5: Commit** (izin varsa): `git commit -m "Zaman Baloncugu gorselleri"`

### Task 9: Yetenek öğreticileri ve "Geç" hatası

Spec §6.6, §8 satır 7–8.

**Files:**
- Modify: `scriptler/ogretici.gd`, `scriptler/oyun.gd`, `arayuz/hud.gd` (el işaretinin düğmeye konumlanması, "Aynı yöne kaydır!" ipucu), `ceviri/metinler.csv`, `testler/test_ogretici.gd`, `testler/duman_durum.gd`; HALKA öğreticisinin kaldırılmasıyla ilgili testler

**Interfaces:**
- Consumes: düğmeler (Task 5), `_kalkan_dugmesi()` / `_ulti_dugmesi()` (Task 4, 7), `SaldiriAkisi.uretim_durdu`, `kalan_varis()`.
- Produces:
  - `Ogretici.Asama.ISARET` (yeni);
  - `basla("KALKAN_DUGME" | "YUK" | "ULTI")` adımları:
    - KALKAN_DUGME ve ULTI: `[OKUMA, ISARET]`;
    - YUK: `[OKUMA]`;
  - `func isaret_tamam() -> void` (ISARET'te düğmeye basıldı → öğretici biter, `_biten` ayarlanır);
  - `var gecildi := false` (`gec()` true yapar; `basla` sıfırlar);
  - `girdi_acik()` ISARET'te false. Düğme girdisi ayrıca `func dugme_girdisi_acik(tur: String) -> bool` ile verilir (ISARET'te yalnız ilgili düğme ve klavye tuşu true; öğretici yokken true).
  - `oyun.gd`:
    - `var _bekleyen_yetenek_ogretici := ""`;
    - `func _yetenek_ogreticisi_iste(ad: String) -> void` (görülmemişse bekleyene yazar ve `uretici.akis.uretim_durdu = true`);
    - `_process` içinde sahne boşalınca (`uretici.akis.kalan_varis() <= 0.0`, ekranda ok yok, ulti aktif değil, öğretici yok) öğretici başlar.
- **Metinler:** `KALKAN_DUGME_BASLIK` ("Shield","Kalkan"), `KALKAN_DUGME_METIN` ("Tap to wrap the core in a full shield. It stops one arrow.","Dokun: kalkan çekirdeği sarar ve değen bir oku durdurur."), `YUK_BASLIK` ("Charge","Yük"), `YUK_METIN` ("While the shield holds, every 25 blocks adds a charge. At 4 charges it explodes instead of breaking.","Kalkan kırılmadan her 25 blokta yük alır. 4 yükte kırılmaz, patlar."), `ULTI_BASLIK` ("Time Bubble","Zaman Baloncuğu"), `ULTI_METIN` ("Arrows near the core almost stop. Swipe the way your shield faces to fire a copy.","Çekirdeğe yaklaşan oklar neredeyse durur. Kalkanın baktığı yöne kaydır: kopyası fırlar."), `DUGME_GOREV` ("Tap!","Bas!"), `ULTI_IPUCU` ("Swipe the same way!","Aynı yöne kaydır!"). Kılpayı ×3 bilgisi istenirse `YUK_METIN`'e eklenmez (sade kalsın).

- [ ] **Step 1: Write the failing tests:**
  - `test_ogretici`: `test_kalkan_dugme_adimlari` (OKUMA sonra süre dolunca ISARET; `isaret_tamam()` → biten "KALKAN_DUGME"); `test_yuk_tek_adim`; `test_isarette_girdi` (`girdi_acik()==false`, `dugme_girdisi_acik("kalkan")==true`, `("ulti")==false`); `test_gec_isaretler` (`gec()` → `gecildi==true`).
  - `duman_durum`:
    - `gec_sonrasi_saldiri_gelir`: bir saldırı öğreticisi (ör. PINGPONG) OKUMA'dayken Geç → öğretici biter, saldırı iptal edilmez, kart ya da oklar gelir (`uretici.akis.aktif_ad == "PINGPONG"` ya da `asama != SERBEST`);
    - `kendiliginden_biten_iptal_eder` (bugünkü §57 C korunur);
    - `ilk_hakta_kalkan_ogreticisi`: kademe 2 skoru, 25 blok → bekleyen olur, yeni ok doğmaz, sahne boşalınca KALKAN_DUGME başlar; ISARET'te Q → halka takılır, öğretici biter, `uretim_durdu == false`, `Kayit.ogretici_gorulmus("KALKAN_DUGME")`;
    - `ulti_ogreticisi_baloncugu_acar` (ISARET'te E → ulti aktif, ipucu görünür, ilk kopyada gizlenir);
    - `ulti_sirasinda_ogretici_ertelenir`;
    - `halka_ogreticisi_yok` (ana oyunda halka takılınca HALKA öğreticisi açılmaz).
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.**
  - "Geç" hatası: `_ogretici_bitisini_isle`, `ogretici.gecildi` true ise ve bir saldırı öğreticisi bittiyse `saldiri_iptal` çağırmaz; bekleyen saldırı normal başlar (bugünkü bekletme `ogretici_bekle` callable'ı serbest kalır).
  - Yetenek öğreticisinde Geç: yetenek kullanılmamış kalır, `uretim_durdu = false`.
  - ISARET'te el ikonu düğmenin üstünü işaret eder (bugünkü el çizimi yeniden kullanılır).
  - Tetikleyiciler: `OLAY_HAK` ilk kez → `KALKAN_DUGME`; `OLAY_YUK` ilk kez → `YUK`; `OLAY_ULTI_HAZIR` ilk kez → `ULTI`.
  - HALKA öğreticisi kaldırılır: `_halka_ogretici_hazir`, `Ogretici`'deki "HALKA" dalı, ilgili kart dalı ve testleri. `HALKA_ADI` ve `ACIKLAMA_HALKA` başka yerde kullanılmıyorsa silinir; kullanılıyorsa kalır (uygulayıcı `grep` ile kontrol eder).
- [ ] **Step 4: Run** `test_ogretici` + `duman_durum` + `duman_oyun`. Expected: geçer.
- [ ] **Step 5: Commit** (izin varsa): `git commit -m "Yetenek ogreticileri (ISARET), Gec sonrasi saldiri gelir, HALKA ogreticisi kalkti"`

### Task 10: Sesler

Spec §6.8.

**Files:**
- Create: `araclar/yetenek_sesleri.py`, `sesler/...` (üretilen `.ogg`)
- Modify: `autoload/ses.gd`, `scriptler/oyun.gd` (çağrılar), `testler/test_ses.gd` ya da ilgili ses testi

**Interfaces:**
- Consumes: olay noktaları (Task 4–9).
- Produces: anahtarlar `kalkan_hak`, `kalkan_tak`, `yuk_1`..`yuk_4`, `ulti_hazir`, `ulti_ac`, `kopya`, `ulti_bitis`. `Ses`'te `func yetenek_cal(anahtar: String) -> void` ve `func ulti_filtre(etkin: bool) -> void`.

- [ ] **Step 1:** Uygulayıcı `araclar/ses_uret.py` ve `araclar/ui_ve_kalkan_sesleri.py`'yi okur. Bugünkü `hak` / `ayna_kir` seslerinin akor başına dosyalarla (`an_cal` → `<an>_<akor>`) nasıl üretildiğini raporlar. Yeni sesler müzikle uyumlu olmalıysa aynı akor yöntemi kullanılır (kalkan_hak, yuk_N, ulti_hazir). Ritimden bağımsız olanlar (ulti_ac, kopya, ulti_bitis, kalkan_tak) tek dosyadır.
- [ ] **Step 2: Write the failing test:** `test_yetenek_sesleri_var`: her anahtar için (akorlu olanlarda her akor için) `ResourceLoader.exists(yol)`.
- [ ] **Step 3: Run** → FAIL.
- [ ] **Step 4: Implement** `yetenek_sesleri.py` (numpy; var olan yardımcı kalıpları kullanılır):
  - yuk_1..4: yükseldikçe perdesi çıkan, 4.'sü tok ve parlak;
  - ulti_ac: aşağı kayan perde ve uğultu, ≈0,5 sn;
  - kopya: hafif "vınn", ≈0,15 sn;
  - ulti_bitis: yumuşak pop ve parıltı.
  - `python araclar/yetenek_sesleri.py` ile üretilir. Seviye `python araclar/ses_olc.py` ile mevcut `hak` sesine ±2 dB uydurulur, `--import` yapılır.
  - `Ses.ulti_filtre`: müzik bus'ına `AudioEffectLowPassFilter` ekleyip çıkarır ya da bus düzeyini azaltır. Uygulayıcı bus yapısını raporlar ve en sade çalışan yolu seçer.
  - Çağrılar oyun.gd'deki olay noktalarına eklenir; Görev 4'teki geçici `Ses.an_cal("hak")` çağrıları yenileriyle değiştirilir.
- [ ] **Step 5: Run** ses testi + `duman_oyun`. Expected: geçer, çıktıda `ERROR` yok.
- [ ] **Step 6: Commit** (izin varsa): `git commit -m "Yetenek sesleri ve ulti muzik filtresi"`

### Task 11: Belgeler, tam doğrulama

**Files:**
- Modify: `docs/PLAN.md` (§10a'daki tam kalkan, Kurtarıcı ve zorluk-süre maddeleri güncellenir; sona yeni bölüm "§64 Yetenekler" eklenir: özet, sabitler tablosu, test ettiği yerler), `CLAUDE.md`'ye gerek varsa tek satır.

- [ ] **Step 1:** PLAN.md güncellemesi. Bölüm, spec'e bağlantı verir ve "nasıl test edilir" maddelerini içerir.
- [ ] **Step 2: Run** tam koşu: `--import`, `--quit` (hata yok), `calistir.gd` (tamamı) → `TUMU GECTI (N test)`, `duman_oyun.gd` → `DUMAN GECTI`, `duman_durum.gd` → `DUMAN DURUM GECTI`.
- [ ] **Step 3: Commit** (izin varsa): `git commit -m "PLAN: Yetenekler bolumu"`

Bu görevden sonra **yönetici:**
- son inceleme ajanını çalıştırır;
- bulunan Kritik ve Önemli sorunları düzelttirir;
- APK'yı derleyip tablete yükler;
- dikey ve yatayda ekran görüntüsü alıp kontrol eder;
- kullanıcıya "nasıl test edilir" listesini verir.
