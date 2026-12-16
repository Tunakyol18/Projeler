# DeepSeek görevi — Öğretici cilası: yeni el çizimi + sade kart (2026-12-16)

Proje: TheShield (Godot 4.7, GDScript). Önce `CLAUDE.md` ve `docs/PLAN.md` §56'yı oku.
Kurallar özet: sabit piksel yok (kısa kenar `s` oranı), renkler yalnız `Tema.renk(...)`, metinler `tr()` +
`ceviri/metinler.csv` (TR+EN), PNG yok (kodla `_draw`), Türkçe ad/yorum, sayılar dosya başında `const`.
Commit yapma.

## Sorun (kullanıcı geri bildirimi)
1. El (`scriptler/parmak_cizim.gd`) daire+dikdörtgen yığını; kaba, el gibi okunmuyor.
2. Öğretici kartı: harfler arası çok açık, başlık eğik, renk/zemin uyumsuz, kart büyük ve kalın, çok yazı.
   İstenen yön: **az yazı, çok gösterim** — açıklamayı el animasyonu yapsın.

---

## Görev 1 — El çizimini baştan yaz (`scriptler/parmak_cizim.gd`)
Dış arayüz AYNI kalsın: `static func ciz(ci, uc, boy, basinc, alfa, dolgu, kontur)` (çağıranlar:
`hayalet_gosterim.gd:447` ve `:482`). İçerik değişir:

- **Tek parça kontur:** Birim el (parmak ucu orijinde, yukarı bakar, boy=1) `Curve2D` ile kurulmuş kapalı
  yol; `tessellate()` ile `PackedVector2Array`'e çevir, sonucu **statik önbellekte** tut (her karede yeniden
  kurma). Çizim: `draw_colored_polygon` (dolgu) + `draw_polyline` kapalı (kontur, kalınlık `KONTUR * olcek`,
  antialiased). Daire/dikdörtgen birleştirme tekniğini tamamen kaldır.
- **Biçim (işaret eden el, avuç hafif yana dönük):**
  - İşaret parmağı: uzun, uca doğru hafif incelen, ucu yuvarlak (genişlik ≈ 0.20, boy ≈ 0.50).
  - Diğer üç parmak avuca kıvrık: işaret parmağının sağında, üst üste üç yumuşak tümsek (alttaki en küçük);
    aralarına iç çizgi olarak 2 kısa kavisli `draw_polyline` (boğum çizgisi, kontur renginde, ince).
  - Başparmak: sol yanda, işaret parmağına doğru çapraz yatan yuvarlak uçlu çıkıntı; avuçla birleşim
    çizgisi tek kısa kavis.
  - Avuç alt kenarı bileğe doğru hafif daralır; bilek kısa, düz kesik (manşet yok).
  - Tırnak: parmak ucunda küçük yuvarlatılmış dikdörtgen hattı (yarı saydam kontur, alfa 0.5).
- **Hacim:** dolgunun içine, sağ kenar boyunca `kontur` renginde alfa ≈ 0.12 ikinci bir küçük poligon
  (gölge şeridi) — düz tek renk yerine hafif derinlik. Parıltı/gradient yok.
- **Eğim/basınç:** `EGIM` (-0.22) ve `BASINC_KUCULME` korunur; basınçta ek olarak el `uc` yönüne
  `0.03*boy` iner (dokunuş hissi).
- **Doğrulama görseli:** `testler/` altına değil, `araclar/el_onizleme.gd` adlı bir `SceneTree` betiği yaz:
  elin 3 basınç değerinde ve 4 temada çizildiği bir `SubViewport` görüntüsünü
  `build/el_onizleme.png` olarak kaydetsin (başlıklı değil, `--rendering-driver opengl3` ile pencereli çalışır).
  Kullanıcı ve Claude bu PNG'ye bakarak onaylayacak; PNG oyuna girmez.
- **Test:** `testler/test_parmak_cizim.gd` (yoksa oluştur): önbellek poligonunun ≥ 40 nokta, kapalı ve
  `Geometry2D.triangulate_polygon` ile üçgenlenebilir (boş dizi dönmüyor) olduğu; parmak ucu noktasının
  orijine 0.02 içinde olduğu.

## Görev 2 — Kartı sadeleştir (`arayuz/hud.gd`)
Konum mantığı (üstte, duraklat tuşundan kaçma) değişmez. Değişecek sabitler/stiller:

| Ne | Şimdi | Yeni |
|---|---|---|
| Başlık eğimi (`_egik_baslik_stili`) | `AD_EGIM` ile eğik + `AD_HARF_ARALIGI` | Öğretici kartında **eğim yok, harf aralığı 0**. Yeni `_kart_baslik_stili(etiket, boy)` yaz; `_egik_baslik_stili` saldırı adı için kalsın, tanıtımda kullanılmasın (`_tanitimi_yerlestir` ve `_tanitim_stili`). |
| Üst etiket harf aralığı `TANITIM_ETIKET_ARALIK` | 0.14 | 0.04 |
| Başlık boyu `TANITIM_BASLIK_YAZI` | 0.064 | 0.056 |
| Kart azami eni `TANITIM_AZAMI_EN` | 1.1 | 0.85 |
| Kart köşe `KART_ZEMIN_KOSE` | 0.075 | 0.035 |
| Zemin payı `KART_ZEMIN_PAYI` | 0.022 | 0.026 (nefes payı biraz artar) |
| Kenar `KART_KENAR_ALFA` | 0.55 (kalkan rengi) | 0.18, renk `yazi` |
| Dış ışıma `KART_GOLGE_ALFA` | 0.2 kalkan | 0.0 (kapat; tema parlaması kartı boğuyor) |
| Açıklama opaklığı `TANITIM_ACIKLAMA_ALFA` | 0.8 | 0.72 |
| Görev şeridi | kartın içinde vurgu zeminli şerit | Aynı yer, ama zemin alfa 0.10 ve metin `yazi` rengi, yalnız sayaç `vurgu` |

- Açıklama ve görev etiketlerine `ArayuzStil.yazi` sonrasında `line_spacing` = `-0.08 * boy` (satır
  arası sıkılaşsın) ekle; sabit olarak `SATIR_SIKILIK := -0.08`.
- Tüm metin etiketleri **ortaya hizalı** (`HORIZONTAL_ALIGNMENT_CENTER`); üst etiket/sayaç satırı hariç.
- Yeni sabitler dosya başındaki sabit bloğunda, Türkçe yorumla.

## Görev 3 — Metinleri kısalt (`ceviri/metinler.csv`, sonra `--import`)
Açıklamalar tek kısa cümle; görev 2–4 kelime. Uyarılar tek kısa cümle. Yalnız şu satırları değiştir:

| Anahtar | EN | TR |
|---|---|---|
| TEMEL_1_METIN | Arrows fly at the core. Don't let one touch it. | Oklar çekirdeğe uçar. Hiçbirini değdirme. |
| TEMEL_2_METIN | Swipe to turn the shield. | Kalkanı kaydırarak çevir. |
| TEMEL_2_GOREV | Swipe to the lit side | Parlayan yöne kaydır |
| TEMEL_3_BASLIK | Glowing One First | Önce Parlayan |
| TEMEL_3_METIN | The glowing arrow lands first. | Parlayan ok önce gelir. |
| TEMEL_4_METIN | Swipe toward it before it lands. | Çekirdeğe varmadan o yöne kaydır. |
| TEMEL_4_GOREV | Block the arrow | Oku karşıla |
| CIFT_METIN | Double-tap: the mirror guards your back. | Çift dokun: ayna arkanı korur. |
| CIFT_GOREV | Double-tap | Çift dokun |
| UYARI_BASILI | Don't hold — swipe! | Basılı tutma, kaydır! |
| UYARI_DOKUNMA | Don't tap — swipe! | Dokunma, kaydır! |
| UYARI_YON | Other way! | Öbür yöne! |
| UYARI_KACTI | Missed — swipe sooner! | Kaçtı, daha erken kaydır! |
| UYARI_CIFT_TEK | Faster, twice! | Daha hızlı, iki kez! |
| UYARI_CIFT_KAYDIRMA | Tap, don't swipe! | Kaydırma, dokun! |

Metinlerde merkezdeki şekle "çekirdek" denir ("kalp" değil). Test `test_ceviri` anahtar eksikliğini denetler.

## Görev 4 — El ipucu biraz daha okunur (`scriptler/hayalet_gosterim.gd`)
- `EL_ORANI`'nı %15 büyüt.
- Kaydırma ipucunda elin arkasındaki iz: ok başı daha belirgin (mevcut sabitleri %25 büyüt), iz alfa 0.85.
- Elin dolgu/kontur çağrıları aynı kalır (`yazi` / `arka_plan`).

## Doğrulama (sırayla)
```
"<godot_console>" --headless --path . --import
"<godot_console>" --headless --path . --script res://testler/calistir.gd -- test_parmak_cizim test_ogretici test_ceviri test_kaydirma
"<godot_console>" --headless --path . --script res://testler/calistir.gd        # TUMU GECTI
"<godot_console>" --headless --path . --script res://testler/duman_oyun.gd      # DUMAN GECTI
"<godot_console>" --headless --path . --script res://testler/duman_durum.gd     # DUMAN DURUM GECTI
"<godot_console>" --path . --script res://araclar/el_onizleme.gd                # build/el_onizleme.png
```
Testler metinlerin eski haline bakıyorsa testi yeni metne uyarla, davranış testlerini silme.

## Bitince
`docs/PLAN.md` §56'nın altına "### 56.2 Cila" alt başlığı ekle (ne değişti, test sonuçları) ve İlerleme
listesine bir satır. Kullanıcıya tablette nasıl deneneceği: Ayarlar → Öğreticileri sıfırla → Oyna.
