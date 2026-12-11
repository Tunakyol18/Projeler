# Proje 2 — Arayüz yenilemesi, ücretsiz temalar — Tasarım (2026-12-11)

## 1. Amaç ve neden
Kullanıcı: tuşlar "dikdörtgenler içindeki yazılar" gibi; menü (özellikle telefonda) "bomboş".
Düzgün bir oyun arayüzü istiyor. Tarayıcı önizlemesinde (`.superpowers/brainstorm/…/renkler.html`)
**B stili** (parlayan neon kapsül + ikon) seçildi; renk paletlerini görünce hepsinin seçilebilir
olmasını istedi.

## 2. Hedefler / hedef olmayanlar / anti-hedefler
**Hedefler**
- Tuşlar B stili: yuvarlak uçlu kapsül, neon kenar + dış parlama + iç hafif ışıma, solda kodla
  çizilmiş küçük ikon. Tek yerde: `ArayuzStil` (tüm ekranlar aynı görünümü alır).
- Ana menü (dikey): üstte Rekor, ortada demo arena **biraz yukarıda**, altta büyük dolu **OYNA**,
  altında yan yana **BÖLÜMLER** ve **MAĞAZA**. **Ayarlar** sağ üst köşede küçük, köşeleri
  yuvarlak kare ikon tuşu (çark), güvenli alan içinde.
- Oyna'ya basınca (ya da kaydırınca) kalp + kalkan mevcut geçişle yavaşça ekran merkezine iner.
- Arka planda hafif ızgara (renk temadan) — ekran daha dolu görünür.
- "Skinler" adı **Mağaza** olur (TR "MAĞAZA" / EN "SHOP").
- Mağaza'da **Temalar** sekmesi: 4 tema, hepsi **ücretsiz**, **tek dokunuşla** seçilir ve hemen
  uygulanır (basılı tutma / fiyat yok), seçim kaydedilir.
- Temalar: Neon (bugünkü), Synthwave gece, Undyne yeşili, Gece mavisi + kehribar
  (renk değerleri önizleme dosyasındaki gibi; kalkan/ok/kalp/rekor/Oyna/ızgara dahil).
- Yatay (tablet) menü de aynı tuş stiline geçer; tuşların alta taşması giderilir
  (cihazda doğrulanacak — 2026-12-11'de tablet adb'de görünmedi).
- "Test: 130 sn" kısayolu ve ona bağlı kod/çeviri/test kaldırılır.

**Hedef olmayanlar**
- Ücretli tema, temaya göre skin rengi değişimi, yeni skin.
- Oyun içi HUD'un yeniden tasarımı (yalnızca ortak tuş stili yansır).

**Anti-hedefler**
- Skinlerin rengi temaya göre değişirse (skin kimliği kaybolur).
- Herhangi bir temada okunamayan yazı / görünmeyen tuş.
- Tema seçerken yanlışlıkla satın alma akışına girilmesi.

## 3. Kısıtlar
CLAUDE.md: sabit piksel yok (kısa kenar oranları), renkler yalnızca `Tema.renk()`, metinler
`tr()` (TR+EN), PNG yok (`_draw`/`StyleBoxFlat`), oyun sayıları tek yerde.
**Kural değişikliği:** "Tek tema: Neon" kuralı kalkar → "Temalar `Tema` içinde tanımlı; yeni tema
= tüm anahtarları dolduran bir sözlük (`test_tema` denetler)". CLAUDE.md ve PLAN.md §5.7 güncellenir.

## 4. Yaklaşımlar
| Yaklaşım | Artı | Eksi |
|---|---|---|
| **A) `Tema.RENKLER`'i tema sözlüklerine bölmek, seçili tema kayıtta** ✅ | Tüm kod zaten `Tema.renk()` kullanıyor; tema değişince ekranlar yeniden stil alır | Her temada tüm anahtarlar dolu olmalı (test) |
| B) Godot `Theme` kaynağı (.tres) | Editörde düzenleme | Çizimler `_draw` ile, .tres onları kapsamaz; iki renk kaynağı olur |
| C) Yalnızca menü renklerini değiştirmek | Az iş | Oyun içi ile menü uyumsuz kalır |

Skin rengi: **skin kendi rengini korur** (kullanıcı kararı). Tema yalnızca arka plan, ızgara,
tuşlar, yazılar, rekor ve **varsayılan** kalkan/kalp/ok renklerini belirler.

## 5. Kararlaştırılanlar
- Tema değişince açık ekranlar yeniden stillenir (`Tema` bir sinyal yayar; menü/mağaza dinler).
- Eski kayıttaki `ayarlar/tema` (siyah_beyaz) bilinmeyen değer → Neon.
- Mağaza sekmeleri: mevcut skin sekmelerine "Temalar" eklenir; tema kartı = paletin küçük önizlemesi
  (arka plan + kapsül tuş + kalp), seçili olan vurgulu.

## 6. Uygulayıcıya kalanlar (Claude'un kararı olarak işaretlenecek)
İkon çizimleri (oynat üçgeni, liste, elmas, çark), parlama kalınlığı/katman sayısı, arenanın menüde
ne kadar yukarı kayacağı (kısa kenar oranı, `Yerlesim`'de), yatay sütunun yeni ölçüleri, Ayarlar
penceresi tuş yerleşiminin yeni stile uyarlanması, ızgara aralığı ve opaklığı.

## 7. Sıra (her adım ayrı test edilir)
1. Test 130 sn kısayolunu kaldır.
2. Tema sistemini çoklu temaya aç (+ kayıt, testler, kural güncellemesi).
3. B stili tuş + ikonlar `ArayuzStil`'de.
4. Ana menü yeni düzeni (dikey + yatay, Ayarlar köşe tuşu, ızgara, arena yukarıda + iniş).
5. Skinler → Mağaza, Temalar sekmesi.
6. Tam test + duman + tablete yükleme.
