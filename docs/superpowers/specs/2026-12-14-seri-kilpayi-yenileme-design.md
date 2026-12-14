# Seri Sayacı ve Kıl Payı Yenilemesi — Kısa Tasarım

Tarih: 2026-12-14 · Durum: Kullanıcı onayladı

## Amaç
Oyun içi seri sayacını ve "Kıl Payı!" yazısını telefon dikey ekranı öncelikli olarak daha sade, okunaklı ve tatmin edici hâle getirmek. Mevcut sürümde ±30°/±40° eğik düşüşler, sayının etrafındaki dolum dairesi, kalın çift kontur, sürekli `SERİ` etiketi ve rastgele hissettiren 4 renkli geçiş dağınık görünüyordu.

## Yaklaşım
Mevcut `SeriGostergesi`, `Yerlesim.hud()` ve `Tema` renk tanımı doğrudan güncellenir (yeni düğüm veya katman açılmaz; mevcut sinyal ve kayıt akışı korunur).

## Tasarım Kararları
- **Konum (telefon dikey öncelikli, yatay uyumlu):**
  - **Seri sayacı:** Dikeyde doğma çemberinin hemen üst-sağ kenarına doğru biraz aşağı ve sola çekilmiş (`x ≈ 0,72 × en`, `y ≈ merkez.y - dogma_yaricapi - 0,065 × s`, üst sınır `ust + duraklat + SERI_ARA × s`). Yatayda doğma çemberinin sağ orta hizasında (`y ≈ 0,53 × boy`).
  - **Kıl Payı!:** Eski sol-üst yerinde kalır (skor kutusunun / görev bildiriminin altında, ekran içinde).
- **Etiket ve İlk 10 Akışı:**
  - Sürekli duran `SERİ` etiketi ve etraftaki dolum dairesi kaldırılır.
  - İlk 10'a ulaşıldığında (önceki `deger == 0`) önce tek başına `"SERİ!"` hafif eğimli düşüşle `0,52 sn` belirip kaybolur, ardından `10` sayısı düşüp yerine oturur.
  - Sonraki basamaklarda (`20, 30, 40…`) yalnızca sayı görünür.
  - **Her blokta** (seri aktifken) mevcut sayı kısa beyaz parlama + küçük nabız tepkisi verir; her 10'da bir basamak atlar.
- **Açı ve Çizim:**
  - Sabit ve hafif iniş açıları: `[-7°, +7°, -5°, +5°]` (hem seri hem kıl payı için).
  - Kalın çift dış çizgi ve sürekli uçuşan 4 köşeli yıldızlar kaldırılır; tek ince okunurluk konturu ve temiz neon ışıma kullanılır.
- **8 Renkli Kademe (Her 50'de Bir) ve Artan Parlama:**
  - `Tema.RENKLER` içinde `seri_1`..`seri_8` tanımlanır (tüm temalarda ortak sıcak→plazma ısınma skalası):
    1. `10–40` (`seri_1`): `#FFF0A8` (Krem Altın) — parlama `1,00×`
    2. `50–90` (`seri_2`): `#FFD147` (Altın Sarı) — parlama `1,15×`
    3. `100–140` (`seri_3`): `#FF9E2C` (Amber) — parlama `1,30×`
    4. `150–190` (`seri_4`): `#FF6426` (Alev Turuncu) — parlama `1,45×`
    5. `200–240` (`seri_5`): `#FF3B4E` (Kızıl Mercan) — parlama `1,60×`
    6. `250–290` (`seri_6`): `#FF2E7E` (Neon Fuşya) — parlama `1,75×`
    7. `300–340` (`seri_7`): `#C94DFF` (Elektrik Mor) — parlama `1,90×`
    8. `350+` (`seri_8`): `#F0F8FF` (Beyaz Kor) — parlama `2,10×`
  - 50'lik renk geçişlerinde şok halkası ve parlama ekstra vurgulu olur.
- **Kapsam Dışı:** Seri sayma kuralları (2. kademe, kıl payı +2, halka kırılınca sıfırlanma ve harf dökülmesi, sesler) değişmez.
