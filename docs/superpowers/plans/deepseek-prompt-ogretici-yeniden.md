# DeepSeek görevi — Öğreticiyi yeniden kurgula: kaybetmek yok, geri sarıp tekrar (2026-12-16)

Proje: TheShield (Godot 4.7). Önce `CLAUDE.md`, `docs/PLAN.md` §56 ve §56.2'yi oku. Kurallar: sabit piksel yok
(kısa kenar `s` oranı), renkler yalnız `Tema.renk`, metinler `tr()` + `ceviri/metinler.csv` (TR+EN, sonra
`--import`), sayılar dosya başında `const`, Türkçe ad/yorum. Commit yapma. Emin olmadığın yerde dur, sor.

İlgili dosyalar: `scriptler/ogretici.gd` (adım makinesi), `scriptler/oyun.gd` (≈ satır 405–420 başlangıç,
880–1170 öğretici bağlantıları), `scriptler/hayalet_gosterim.gd` (hologram + `pratik_baslat`),
`scriptler/temel_akis.gd`, `scriptler/deneme_isaretleri.gd` (yön işaretleri), `arayuz/hud.gd` (kart, ilerleme).

## Kullanıcının istediği (tablet geri bildirimi)
- İlk açılışta 4 kart/adım çok fazla, iki kart aynı şeyi söylüyor. Doğrudan aksiyon olsun.
- Öğreticide **kaybetmek yok**: ok çekirdeğe değerse oyun bitmez, **zaman geri sarılır** ve aynı deneme
  baştan tekrarlanır (Subway Surfers'taki "geri sar, tekrar dene" gibi). Başarmadan ilerlenmez.
- Bu kural **her saldırının ilk öğreticisinde** de geçerli.
- "Önce Parlayan" kartı ve onun hologramı kalkar.
- Kart daha küçük; altında **tek bir ilerleme çubuğu** (bölümlü değil).
- Yanlış yön uyarısı tamamen kalkar; oyuncu sadece istenen hareketi yaptığında ilerler, diğerleri yok sayılır.
- Kalkanı Çevir'de el çekirdeğin tam üstünde duruyor (yanlış); dört yönü gösteren işaret okları çirkin.
- HATA: istenen yöne kaydırınca bile "yanlış yön" diyor.

---

## Aşama A — TEMEL eğitimi (ilk "Oyna")
Yeni akış (`Ogretici.basla("TEMEL")`), toplam 2 adım, tek ilerleme çubuğu:

1. **CEVIR** (eski DENEME'nin yerine): Kart başlığı `TEMEL_BASLIK` = "Çekirdeği Koru" / "Protect the Core",
   metin `TEMEL_METIN` = "Kalkanla çekirdeğe gelen okları karşıla." / "Use the shield to block arrows
   heading for the core.", görev `TEMEL_2_GOREV` (aynı). Kart açılır, `OKUMA_SURESI` (1,2 sn) sonra el ipucu
   başlar ve girdi açılır. Kart açıkken de girdi açık olabilir.
   - Rastgele sırayla 4 yön istenir; **yalnız istenen yön sayılır, diğer her şey sessizce yok sayılır**
     (`UYARI_YON` ve onu üreten kod silinir; `UYARI_BASILI`/`UYARI_DOKUNMA` kalabilir).
   - **HATA DÜZELT:** Kalkan zaten istenen yöne bakıyorsa kaydırma "yön değişimi" üretmiyor olabilir. Sayım,
     kalkan yön değişimine değil **algılanan kaydırma yönüne** bağlanmalı; ayrıca ilk istenen yön kalkanın
     şu anki yönü olmasın. Önce bunu yeniden üreten bir test yaz (`test_ogretici`), sonra düzelt.
   - **El yeri:** el ipucu çekirdeğin üstünden değil, çekirdekten istenen yönün **tersine** `EL_UZAKLIK`
     (≈ 0.32 × kısa kenar) uzaktan başlayıp istenen yöne doğru kayar; çekirdeğin üstünden geçmez (yan kaydırma
     yatay eksende çekirdeğin altından, dikey kaydırma çekirdeğin sağından). Sabitler `hayalet_gosterim.gd`'de.
   - **Yön işaretleri:** dört okluk işaret seti kaldırılır. Yalnız **istenen kenarda** ince, yumuşak nabız
     atan bir yay (kalkan yayı biçiminde, `vurgu` rengi, alfa 0.35–0.8 nabız) çizilir. Yapılan yönler
     işaretsiz kalır (ilerleme zaten çubukta).
2. **PRATIK** (Oku Durdur): ayrı kart yok — aynı kartın metni `TEMEL_4_GOREV` ("Oku karşıla") olur.
   3 yavaş tek ok sırayla (her biri farklı, kalkanın bakmadığı yön). Ok çekirdeğe değerse → **GERI_SARMA**
   (aşağıda), aynı ok tekrar. Üçü de bloklanınca eğitim biter; `Kayit` TEMEL'i görülmüş işaretler, normal
   oyun 0. saniyeden başlar.

Kaldırılanlar: TEMEL'deki TANITIM kartları (sayfa 1/3), `TEMEL_3_*` kartı, TEMEL GOSTERIM'i ve SIRA_SENDE.
`TEMEL_1_*`, `TEMEL_3_*`, `TEMEL_2_BASLIK/METIN`, `UYARI_YON` çeviri satırlarını sil (test_ceviri'yi uyarla).
TEMEL'de Geç tuşu yok.

## Aşama B — Geri sarma (ortak)
Yeni `scriptler/geri_sarma.gd` (`class_name GeriSarma`, RefCounted ya da Node2D) + `oyun.gd` bağlantısı:
- Tetik: öğretici deneme adımında ok çekirdeğe değer (gerçek oyunda hasar/ölüm **olmaz**).
- Görsel (`GERI_SARMA_SURESI = 0.7` sn): ekrandaki oklar geldikleri yola doğru geriye akar (ilerleme
  değerleri hızla geri azalır), tüm sahneye hafif `vurgu` renkli yarı saydam örtü + ekran kenarlarında ince
  "VHS" çizgileri (kodla, 3–4 yatay ince şerit, alfa ≤ 0.25), ortada kısa yazı `GERI_SAR` = "Tekrar!" /
  "Again!". Ses: `Ses` içinde mevcut seslerden biri tersten/aşağı perdeli (yeni dosya üretme; yoksa
  `Ses.kirilma()` kullan).
- Bitince deneme **aynı başlangıç durumundan** yeniden başlar (oklar temiz, kalkan son yönünde).
- Test: `test_geri_sarma.gd` — değme anında ölüm sinyali yok, süre sonunda deneme yeniden kuruldu,
  arka arkaya 3 başarısızlık sonsuz döngüye/çökmeye yol açmıyor.

## Aşama C — Saldırı öğreticileri (her saldırının ilk görülüşü)
Akış (tüm saldırılar; KISKAC dahil), tek kart, tek ilerleme çubuğu (`OKUMA` → `GOSTERIM` → `DENEME`
süre/ilerlemesine göre dolar):
1. **OKUMA:** kart (saldırı adı + açıklama) `SALDIRI_OKUMA_SURESI` (2,2 sn) boyunca, oyun duraklı.
2. **GOSTERIM:** mevcut hologram (hayalet bot kalkanla) oynar.
3. **DENEME (yeni):** aynı saldırı deseni hologram akışıyla, ama **oyuncunun gerçek kalkanıyla**
   (`hayalet.pratik_baslat`'ı genelleştir: `deneme_baslat(ad, arena)` — çarpışma `pratik_kalkan_yon` /
   ayna için oyuncunun gerçek ayna durumuyla). Bir ok çekirdeğe değerse → GERI_SARMA → DENEME baştan.
   Desenin tüm okları karşılanınca öğretici biter (KISKAC için eski CIFT adımı bu denemeye katılır: ısırık
   okunu ayna olmadan geçemez).
4. Bittiğinde **SIRA_SENDE yok**: bekleyen gerçek saldırı iptal edilir, oyun serbest aralıktan devam eder
   (`SaldiriAkisi`'nde bunu yapan en küçük değişiklik; saldırı tekrar sırası normal akışla gelir).
- **Geç tuşu kalır** (kullanıcı kararı): saldırı öğreticisinin tamamını atlar (eskisi gibi).
- HALKA ve MAVI_OK gibi özel hologram kipleri: DENEME'de de aynı kurallar; başarı ölçütü o kipin
  "bot başardı" koşulunun oyuncu karşılığı. Bir kip için genelleme çok zorsa o kipte DENEME'yi atla,
  raporda belirt.

## Aşama D — Kart ve ilerleme çubuğu (`arayuz/hud.gd`)
- `TANITIM_AZAMI_EN` 0.85 → 0.62, `TANITIM_BASLIK_YAZI` 0.056 → 0.046, açıklama boyları ×0.85,
  `KART_ZEMIN_PAYI` 0.026 → 0.02. Üst etiket/adım sayacı satırı ("1/5" gibi) kaldırılır.
- İlerleme: bölümlü çubuk yerine **tek sürekli çubuk** (`tanitim_ilerleme_cubugu`): 0–1 oran alır,
  `hud.tanitim_ilerleme(oran)`; tween ile yumuşak dolar. Görev şeridi + sayaç kalabilir (TEMEL: "2/4").

## Doğrulama
Her aşamadan sonra ilgili testler (`test_ogretici test_geri_sarma test_ceviri test_kaydirma`), en sonda
`--import`, tam koşu (`TUMU GECTI`), `duman_oyun.gd` (`DUMAN GECTI`), `duman_durum.gd`
(`DUMAN DURUM GECTI`). Duman testlerindeki öğretici döngülerini yeni akışa uyarla (TEMEL 2 adım, saldırı
öğreticisi DENEME'yi bot girdisiyle geçer); davranış testlerini silme, uyarla.

## Bitince
`docs/PLAN.md`'ye "## 57. Öğretici yeniden kurgu — geri sarma" bölümü + İlerleme satırı; tablette deneme
adımları: Ayarlar → Öğreticileri sıfırla → Oyna (eğitim doğrudan başlar), bir oku bilerek kaçır (geri
sarma), ilk Kıskaç'ta okuma → hologram → deneme.
