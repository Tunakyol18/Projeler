# Mağaza eşyaları + ayna kalkanı yalnız Kıskaç'ta — tasarım (2026-12-12)

## Neden
Görevlerle şişen mavi ok ekonomisine harcama yeri: oyuncu mavi okla tek oyunluk eşya alır, oyunu biraz
hızlandırır ya da zor anı (Kuşatma'nın son seviyeleri) atlatır. Subway Surfers'taki gibi küçük, isteğe bağlı
yardımlar; reklam yok. Bölümler "saf zorluk" kalır: eşyalar orada kullanılamaz.

## Kullanıcı kararları (2026-12-12)
- **Satın alma:** Mağaza'ya 5. sekme **"Eşyalar"**. Skinler gibi BASILI TUTARAK 1 adet alınır, kartta stok (x2)
  görünür, biriktirilebilir.
- **Başlangıç eşyaları (Hızlı başlangıç, Mavi ok şansı ×2):** ana oyun başlarken ilk birkaç saniye ekranın
  altında sahip olunan eşyaların düğmeleri çıkar; basılırsa o oyunda etkinleşir, basılmazsa kaybolur ve eşya
  sende kalır. Kullanıcı: "arayüz kısmında takılmayalım tekrar. butonların boyutu, şekli ve tıklanabilirliği önemli."
- **Tek oyunda en çok 2 eşya** kullanılabilir (Kalkan savurması da sayılır).
- **Kalkan savurması:** ÇİFT DOKUNUŞLA tetiklenir. Kalkanın baktığı yön dışındaki 3 yöne doğru kalkanlar
  yavaşça dışa ilerler ve yollarındaki okları siler.
- **Ayna kalkanı artık yalnızca Kıskaç saldırısında açılabilir**; ayna için blok sayacı tutulmaz. Kıskaç
  dışında çift dokunuş: Kalkan savurması varsa o kullanılır, yoksa hiçbir şey olmaz.
- **Sol alttaki küçük tam kalkan ve ayna ikonları (YetenekGostergesi) kaldırılır.** Tam kalkan (halka)
  mekaniği kalır: zaten çekirdeğin çevresinde görünüyor (Claude'un okuması; kullanıcı düzeltebilir).

## Claude'un verdiği kararlar (kullanıcı düzeltebilir)
| Konu | Karar |
|------|-------|
| Fiyatlar | Kalkan savurması 6, Hızlı başlangıç 3, Mavi ok şansı ×2 5 mavi ok. Stok en çok 9. |
| Başlangıç penceresi | 4 sn; bu sürede ok gelmez, oyun süresi işlemez. 2 eşya seçilince ya da seçilecek eşya kalmayınca hemen kapanır. Stok yoksa pencere hiç açılmaz. |
| Seçim | Düğmeye dokunmak eşyayı o an etkinleştirir ve stoktan 1 düşer (geri alma yok). |
| Hızlı başlangıç | Oyun 40. saniyeden (2. hız kademesi) başlar: hız oku, ses ve saldırı havuzu o kademede. Skor 0'dan başlar. |
| Mavi ok şansı ×2 | O oyun boyunca serbest tekli okta mavi ok olasılığı ×2; iki mavi ok arası bekleme (15 sn) aynı. |
| Kalkan savurması | Oyun başına 1 kez. 3 kalkan kalkan yarıçapından arena kenarına ~1,2 sn'de gider. Yolundaki (o yöne gelen ve kalkanın geçtiği mesafedeki) normal oklar kırılır: skor, blok, görev sayacı SAYILMAZ. Mavi ok kırılmaz, toplanır (+1). |
| Nerede yok | Bölümler, öğreticiler, Bölümler test modu: eşya düğmesi yok, savurma yok. |
| Ayna | Ana oyunda Kıskaç her zaman seçilebilir; Kıskaç başlayınca ayna hakkı verilir, Kıskaç bitince kullanılmamış hak silinir. Bölüm Kıskaç'ı eskisi gibi `hak_verildi` ile hak alır. |

## Yaklaşımlar
- **A (seçildi):** stok Mağaza'da, kullanım oyun başı düğmeleri + çift dokunuş. Ana menü kalabalıklaşmaz.
- B: ana menüde Oyna üstünde eşya çipleri. Reddedildi: ana menü dikeyde zaten sıkışık.
- C: Oyna'dan sonra eşya seçme ekranı. Reddedildi: her oyunda fazladan bir ekran.

## Dokunulmayacaklar
Bölüm devam bedelleri, görev/başarım mantığı ve ödülleri, Görevler ekranı ve duraklatma yerleşimi.
