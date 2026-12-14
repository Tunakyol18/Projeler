TheShield (Godot 4.7) projesindesin. Önce CLAUDE.md'yi oku. `uzun-oyun` dalındasın
(`git branch --show-current` ile doğrula); dal değiştirme, commit atma, push yapma.

## Görev: Izgara kademelerini optimize et (görüntü aynı kalsın)

Kod: `scriptler/izgara_arka_plan.gd`. Kademeli etkiler (dalgalanma, nabız, blok kayması, renk kayması)
bir önceki adımda eklendi ve **görsel olarak beğenildi; görünüş değişmesin.** Ama iPhone web sürümünde
(Safari, tek iş parçacığı) kademeler açılınca belirgin kasma var. Android'de de pil/ısınma için hafif olmalı.

Bilinenler: kademe açıkken ızgara her karede yeniden çiziliyor ve her çizgi 12 parçaya bölünüyor
(`draw_polyline` benzeri çok sayıda çağrı). Aralık yeni 0.045 (daha az çizgi).

Önce ölç, sonra düzelt:
1. Başsız bir ölçüm betiği/testi yaz: kademe 0 ve kademe 4'te `_draw()`'ın kare başına çizim çağrısı
   sayısını ve süresini (ör. 300 kare ortalaması, 1280×800 ve 390×844 ekran) raporlasın. Önce/sonra sayıları
   rapora yaz.
2. Olası iyileştirmeler (ölçüme göre seç):
   - Tüm çizgileri tek bir `draw_multiline` / `draw_multiline_colors` çağrısında topla (çizgi başına ayrı
     çağrı yerine). Nokta dizilerini her karede yeniden ayırma; önceden ayrılmış `PackedVector2Array`'leri
     yerinde güncelle.
   - Dalgalanma ve renk kayması çok yavaş (saniyelerce periyot): her karede değil, ör. saniyede 20–30 kez
     yeniden çiz (`queue_redraw` sınırlaması); blok kayması ve blok dalgası etkin olduğunda normal hızda.
   - Sinüs hesaplarını çizgi başına önceden hesapla (aynı satırdaki noktalar aynı fazı paylaşıyorsa).
   - Kalkan içi maske için kare kök yerine kare mesafe karşılaştırması.
   - Gerekirse ızgarayı bir kez dokuya (SubViewport / önbellek) çizip etkileri yalnızca dönüşüm/renk ile
     uygulamak — ama yalnızca yukarıdakiler yetmezse ve görüntüyü bozmazsa.
3. Kademe 0'da (ve `IZGARA_KADEMELERI_ACIK = false`) davranış ve maliyet bugünküyle aynı kalmalı.

Kurallar: görünüş değişmez (mevcut ızgara testleri aynen geçmeli), sabit piksel yok, renk sabiti yok,
adlar/yorumlar Türkçe, ayar sayıları dosyanın başında.

Doğrulama (godot = `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`):
- İlgili testler: `"<godot>" --headless --path . --script res://testler/calistir.gd -- test_izgara_arka_plan`
- Sonda bir kez: tam koşu → `TUMU GECTI`; `duman_oyun.gd` → `DUMAN GECTI`.

Bitince: kısa özet, ölçüm sonuçları (önce/sonra), `docs/PLAN.md` → "İlerleme"ye bir satır.
