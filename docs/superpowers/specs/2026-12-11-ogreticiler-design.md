# Öğreticiler yenilemesi — Tasarım (2026-12-11)

Yazan: Claude (kullanıcının isteği + Claude'un varsayımları). Uygulayıcı: DeepSeek.
İlgili bölümler: PLAN.md §23, §25, §26 (mevcut öğretici sistemi), §31 (Kademe Atla), §5.3 (kontroller).

## 1. Amaç ve neden

Kullanıcı (2026-12-11): "İlk kez oynayan biri zorluk çekmeyecek." Bugünkü durum:

- Oyunun **nasıl oynandığını** (kaydırınca kalkan döner, kalbi koru) anlatan hiçbir şey yok. Yeni oyuncu
  menüde Oyna'ya basınca doğrudan oklarla karşılaşıyor.
- Saldırı tanıtım kartı **2,5 sn sonra kendiliğinden kapanıyor**; yazı okunmadan geçiyor.
- Bazı metinler argo / sıkışık ("Bloklama! Kalbine gelsin, devam hakkı kazan.", "Sarı yalan söyler").
- Oyun başındaki **"Kademe Atla"** butonu kalkacak.

## 2. Hedefler, hedef olmayanlar, anti-hedefler

**Hedefler**
1. İlk oyunda, oklar başlamadan önce **Temel öğretici**: kalp, kalkan, kaydırma, ilk gelen ok.
2. Tüm öğretici metinleri **daha resmî, daha açık, daha kısa cümlelerle** yeniden yazılır (TR + EN).
3. Öğretici kartları süreyle kapanmaz; altında **"Geç" (EN "Skip")** tuşu olur. Oyuncu okuyunca basar.
4. "Kademe Atla" butonu ve tüm kodu, metni, testi kaldırılır.

**Hedef olmayanlar**
- Yeni saldırı ya da yeni mekanik.
- Bölümler ekranı ipuçlarını (`KILITLI_IPUCU`, `KADEME_IPUCU`, `KILIT_NOTU`) değiştirmek.
- Öğreticiyi Bölümler modunda göstermek (bugünkü gibi yalnızca ana oyunda).
- Ayrı bir "Nasıl oynanır" menü ekranı.

**Anti-hedefler (çalışsa bile başarısızlık)**
- Oyuncu öğretici sırasında ölebiliyorsa.
- "Geç" tuşuna basmak kalkanı çeviriyor ya da ayna kalkanını açıyorsa (çift dokunuş sayılıyorsa).
- Kart yazısı küçük ekranda (540×1200) taşıyor ya da tuşla çakışıyorsa.
- Deneyimli oyuncu her oyunda öğretici görüyorsa (her öğretici **bir kez**).

## 3. Öğretici envanteri (tam liste)

| # | Kayıt adı | Ne zaman | Durum |
|---|---|---|---|
| 1 | `TEMEL` | İlk ana oyun, oklar başlamadan | **YENİ** (3 sayfa + hayalet gösterim) |
| 2 | `YAGMUR` | Yağmur ilk kez gelince | metin yenilenir |
| 3 | `FIRTINA` | Fırtına ilk kez | metin yenilenir |
| 4 | `PINGPONG` | Ping-Pong ilk kez | metin yenilenir |
| 5 | `GIRDAP` | Girdap ilk kez | metin yenilenir |
| 6 | `ALDATMACA` | Aldatmaca ilk kez | metin yenilenir |
| 7 | `KISKAC` | Kıskaç ilk kez (aynayı da anlatır) | metin yenilenir |
| 8 | `KUSATMA` | Kuşatma ilk kez | metin yenilenir |
| 9 | `HALKA` | Tam kalkan ilk kazanılınca (sonraki kartta) | metin yenilenir |
| 10 | `MAVI_OK` | İlk mavi ok çıkınca | metin yenilenir |

Ayna kalkanı için ayrı öğretici **yok** (kullanıcı kararı §26.1: Kıskaç tanıtımı anlatır) — korunur.
Ayarlar → "Öğreticileri sıfırla" `TEMEL` dahil hepsini sıfırlar (mevcut `Kayit.ogreticileri_sifirla`).

## 4. Metinler (TR / EN)

Kural: başlık 1–3 kelime; açıklama **en çok 2 cümle**, her cümle **en çok ~9 kelime**; "sen" hitabı
korunur (oyunun geri kalanı ve "Sıra sende!" ile uyum — Claude'un kararı); argo, ünlem yığını, ok
işareti (→) yok.

### 4.1 Temel öğretici (yeni anahtarlar)
| Anahtar | TR | EN |
|---|---|---|
| `TEMEL_1_BASLIK` | Çekirdeği Koru | Protect the Core |
| `TEMEL_1_METIN` | Oklar dört yönden çekirdeğe gelir. Bir ok çekirdeğe değerse oyun biter. | Arrows come at the core from four sides. If one hits it, the game ends. |
| `TEMEL_2_BASLIK` | Kalkanı Çevir | Turn the Shield |
| `TEMEL_2_METIN` | Parmağını bir yöne kaydır. Kalkan o yöne döner. | Swipe in any direction. The shield turns that way. |
| `TEMEL_2_GOREV` | Dört yöne de kaydır. | Swipe in all four directions. |
| `TEMEL_3_BASLIK` | Önce Parlayanı Karşıla | Block the Glowing One First |
| `TEMEL_3_METIN` | Çekirdeğe ilk varacak ok renkli parlar. Kalkanı önce ona çevir. | The arrow that arrives first glows. Turn the shield to it first. |
| `OGRETICI_GEC` | Geç | Skip |

### 4.2 Mevcut anahtarlar (yeniden yazım)
| Anahtar | TR (yeni) | EN (yeni) |
|---|---|---|
| `ACIKLAMA_YAGMUR` | Oklar art arda aynı yönden gelir. | Arrows come one after another from one side. |
| `ACIKLAMA_FIRTINA` | Oklar kısa gruplar hâlinde gelir. Her grup başka bir yönden gelir. | Arrows come in short groups. Each group comes from a new side. |
| `ACIKLAMA_PINGPONG` | Işıklar sırayı gösterir. Oklar aynı sırayla gelir. | The lights show the order. Arrows follow the same order. |
| `ACIKLAMA_GIRDAP` | Oklar dönerek yaklaşır. Çekirdeğe vardıkları yöne odaklan. | Arrows spiral in. Watch the side where they land. |
| `ACIKLAMA_ALDATMACA` | Renkli ok seni yanıltır. Önce hızlı beyaz oklar çarpar. | The colored arrow is a decoy. The fast white arrows hit first. |
| `ACIKLAMA_KISKAC` | İki ok, zıt yönlerden aynı anda gelir. Ekrana çift dokun; ayna kalkanı arkanı korur. | Two arrows come from opposite sides at once. Double-tap; the mirror shield guards your back. |
| `ACIKLAMA_KUSATMA` | Oklar yavaş ama her yönden gelir. Hepsini sırayla karşıla. | Arrows are slow but come from every side. Block them one by one. |
| `ACIKLAMA_HALKA` | Çekirdeğe değen bir oku senin yerine durdurur. Sonra kırılır. | It stops one arrow that reaches the core. Then it breaks. |
| `ACIKLAMA_MAVI_OK` | Mavi oku karşılama, çekirdeğe ulaşsın. Mavi oklarla devam edebilir ve skin alabilirsin. | Don't block the blue arrow; let it reach the core. Blue arrows buy continues and skins. |

Başlıklar (`SALDIRI_*`, `HALKA_ADI`, `MAVI_OK_ADI`) değişmez. `KADEME_ATLA` satırı silinir.

## 5. Davranış

### 5.1 Öğretici kartı ve "Geç" tuşu (bütün öğreticiler)
- Kart artık **süreyle kapanmaz**. Ekranda başlık + açıklama + altında kapsül **"Geç"** tuşu.
- Kartın arkasında, okunurluk için yarı saydam koyu zemin (Tema `arka_plan`, α ≈ 0,85, köşeleri yuvarlak;
  `ArayuzStil` ile). Renk sabiti yok.
- "Geç" tuşu kart açıldıktan **0,6 sn sonra** basılabilir hâle gelir (o ana kadar soluk). Neden: kart
  oyunun ortasında açılır; oyuncu tam o an dokunuyor olabilir, kazara geçilmesin.
- Kart aşamasında "Geç" → hayalet gösterim başlar (kart gizlenir).
- **Gösterim sırasında da "Geç" tuşu** ekranın altında (güvenli alan içinde) görünür; basılırsa gösterim
  biter → "Sıra sende!" (0,9 sn, bugünkü gibi) → oyun.
- Tuş bir `Button`'dur; dokunuşu tükettiği için `oyun.gd::_unhandled_input`'a ulaşmaz → kalkanı çevirmez,
  çift dokunuş sayılmaz. Masaüstü: **Enter** da "Geç" sayılır.
- Bütün öğretici boyunca oyun durur (hız çarpanı 0), oyuncu ölemez (bugünkü gibi).
- Duraklat / geri tuşu öğreticiyi bozmaz; devam edince aynı adımdan sürer.
- Ekran yönü değişirse kart ve tuş yeniden yerleşir.

### 5.2 Temel öğretici (`TEMEL`)
İlk ana oyunda (`Kayit.ogretici_gorulmus("TEMEL") == false`), `oyunu_baslat()` sonrası hemen, ilk
serbest ok doğmadan başlar. Oyun durur. Adımlar:

1. **Sayfa 1 — kart** "Çekirdeği Koru". Kart ortada. [Geç] → 2.
2. **Sayfa 2 — deneme** "Kalkanı Çevir". Kart **üst kısma** kayar (arena görünsün). Kartın altında
   görev satırı "Dört yöne de kaydır." Arenanın dört yönünde, kalkan çeperinin dışında küçük **yön
   işaretleri** (Tema `vurgu`, kodla çizilmiş üçgen/ok başı). Bu adımda **girdi açık**: oyuncu kaydırınca
   kalkan döner; kalkanın döndüğü yönün işareti "tamam" olur (söner / onay rengine geçer, kısa parlama).
   Dördü de tamamlanınca 0,4 sn sonra kendiliğinden 3'e geçer. [Geç] de 3'e geçirir.
   Tamamlanmamış ilk işarete doğru kayan yarı saydam **hayalet parmak** ipucu döngüde oynar (mevcut
   `hayalet_gosterim.gd` parmak ucu çizimi yeniden kullanılır). Klavye ok tuşları/WASD de sayılır.
3. **Sayfa 3 — kart** "Önce Parlayanı Karşıla". Kart ortada. [Geç] → hayalet gösterim.
4. **Hayalet gösterim `TEMEL`**: dört yavaş tek ok, her biri farklı yönden, aralarında boşluk; hayalet
   kalkan sıradakine döner ve bloklar; sıradaki ok kademe renginde parlar. [Geç] gösterimi atlar.
5. **"Sıra sende!"** → gerçek oyun başlar; ilk serbest bölüm (`ILK_SERBEST`) bu andan sayılır.

`TEMEL` yalnızca 5. adım bitince "görüldü" olur (Geç ile atlanarak bitirmek de sayılır). Yarıda menüye
dönülürse görülmemiş sayılır (mevcut kural).

### 5.3 Saldırı / Tam kalkan / Mavi ok öğreticileri
Akış değişmez (boş alan beklemesi → kart → hayalet → "Sıra sende!"); yalnızca kart süreyle kapanmaz,
"Geç" tuşu eklenir ve metinler yenilenir.

### 5.4 Kademe Atla kaldırılır
`Hud.kademe_atla_butonu`, `kademe_atla_istendi` sinyali, `_kademe_atla_*` fonksiyon/değişkenleri,
`KADEME_ATLA_SURESI`, `kademe_atla_maliyeti`, `_kademe_atla_ciz/_stili`, `KADEME_ATLA` çevirisi,
`duman_durum.gd::_kademe_atlama_butonu_akisi` ve PLAN.md §31'deki madde ("kaldırıldı, 2026-12-11" notu).

## 6. Yaklaşımlar

| Yaklaşım | Artı | Eksi |
|---|---|---|
| **A) Mevcut `Ogretici` durum makinesini adım listesine çevirmek** ✅ | Saldırı öğreticileri, hayalet sistem, boş alan beklemesi aynen kalır; TEMEL yalnızca farklı bir adım listesi | `Ogretici` testleri yeniden yazılır |
| B) Ayrı `TemelOgretici` sınıfı + ayrı sahne | Bağımsız | İki öğretici sistemi; pause, kart, "Sıra sende!" iki kez yazılır |
| C) Menüde ayrı "Nasıl oynanır" ekranı (slaytlar) | Basit | Oyuncu okumadan geçer; oynayarak öğrenmez; istek "ilk başta" |

Seçilen: **A** (Claude'un kararı).

## 7. Mimari (uygulayıcıya yol gösterir)

- `Ogretici` adım listesiyle çalışır. Aşamalar: `YOK, TANITIM, DENEME, GOSTERIM, SIRA_SENDE`.
  - `basla(ad)` adım listesini kurar: `TEMEL` → `[TANITIM(1), DENEME(2), TANITIM(3), GOSTERIM, SIRA_SENDE]`;
    diğerleri → `[TANITIM, GOSTERIM, SIRA_SENDE]`.
  - `sayfa: int` (TEMEL'de 1..3, diğerlerinde 0) kartın hangi metni göstereceğini söyler.
  - `gec() -> bool`: TANITIM/DENEME/GOSTERIM'de bir sonraki adıma geçer (TANITIM ve DENEME'de yalnızca
    `ASGARI_KART = 0.6` sn dolduysa); SIRA_SENDE'de bir şey yapmaz.
  - TANITIM ve DENEME **süreyle bitmez**; GOSTERIM `gosterim_bitti` ya da `AZAMI_GOSTERIM` ile biter (bugünkü),
    SIRA_SENDE `SIRA_SENDE_SURESI` ile.
  - `deneme_yon(yon)`: DENEME'de dört yönden yapılanları tutar; dördü tamamsa `DENEME_BITIS = 0.4` sn sonra
    `ilerle` adımı geçirir. `deneme_yapilan() -> Array` çizim için.
  - `girdi_acik()`: TANITIM ve GOSTERIM'de false; DENEME ve SIRA_SENDE'de true. `hiz_carpani()` aktifken 0.
  - `TANITIM_SURESI` kalkar.
- `oyun.gd`: ilk ana oyunda `ogretici.basla("TEMEL")`; adım değişimlerinde kartı/deneme işaretlerini/gösterimi
  açar-kapatır (bugünkü `onceki → yeni` karşılaştırmasının genellemesi). DENEME'de `kalkan.cevir` sonrası
  `ogretici.deneme_yon(yon)`. `hud.ogretici_gec_istendi` → `ogretici.gec()`.
- `Hud`: `tanitim_goster(baslik, aciklama, gorev := "", ust := false)`; kartın zemini; `gec_butonu`
  (kart altında ya da gösterimde ekran altında); `gec_goster/gec_gizle`; zamanlı kapanma tween'i kalkar.
- `arena_cizim.gd` (ya da küçük yeni çizim düğümü): deneme yön işaretleri; boyutlar kısa kenar oranı.
- `hayalet_gosterim.gd`: `"TEMEL"` modu (yeni küçük `TemelAkis`, `HalkaAkis`/`MaviOkAkis` örneğiyle: dört
  yön, tek ok, yavaş varış, aralarında boşluk) + DENEME için kayan parmak ipucu.
- Sayılar dosya başında `const`: `ASGARI_KART`, `DENEME_BITIS`, temel gösterim ok aralığı/varış süresi,
  işaret boyutu/uzaklığı, kart zemini alfası.

## 8. Uygulayıcıya kalanlar
- Kart zemini, yön işareti ve "tamam" hâlinin tam görünümü (Tema anahtarlarıyla; zevk sorusu çıkarsa kullanıcıya sor).
- Hayalet parmak kaydırma animasyonunun süresi (0,8–1,2 sn makul).
- `TemelAkis` ok aralığı / varış süresi (ilk saniyenin hızından yavaş olmalı).
