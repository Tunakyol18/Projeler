# Görevler ve Başarımlar — tasarım (2026-12-12)

Kullanıcıyla konuşularak kararlaştırıldı. Ekran taslakları: "Görevler nerede görünür" sayfası
(claude.ai artifact, kullanıcı onayladı + duraklatmaya "Tüm görevler" düğmesi istedi).

## Amaç
Oyuncuyu oyunda tutan bir hedef sistemi: kısa vadede "bir el daha" (oyun bitti ekranında "38 puan kaldı"),
uzun vadede değerli ödül (Bölümler boss'ları; hepsi yenilince sadece görevle alınan özel skin).
Bölümler bilerek çok zor (kullanıcı 5. seviyede takılıyor); boss başarımları bu yüzden en büyük ödüller.

## Kapsam dışı (sonraki adım)
Mağaza eşyaları (kalkan savurması, hızlı başlangıç, mavi ok şansı ×2) ayrı planda yapılacak; Bölümler'de
kullanılamayacaklar. "İkinci şans" konuşulmadı (ana oyunda mavi okla devam zaten var: 1, 2, 4, 8…).

## Görev listesi
Ödüller mavi ok; "Kimmiş Patron?" özel kalkan skini verir. Sayılar kullanıcıdan; (C) = Claude'un önerisi.

**Başarımlar** (bölümün boss'unu ilk kez yen; test modu sayılmaz):
| id | ad | saldırı | ödül (C) |
|---|---|---|---|
| BASARIM_YAGMUR | Şemsiye | YAGMUR | 15 |
| BASARIM_FIRTINA | Fırtınanın Gözü | FIRTINA | 18 |
| BASARIM_PINGPONG | Ping-Pong Ustası | PINGPONG | 20 |
| BASARIM_GIRDAP | Başım Döndü | GIRDAP | 22 |
| BASARIM_ALDATMACA | Aldanmaz | ALDATMACA | 25 |
| BASARIM_KISKAC | Sıkıysa Sık | KISKAC | 28 |
| BASARIM_KUSATMA | İsterse Ordu Gelsin | KUSATMA | 30 |
| BASARIM_PATRON | Kimmiş Patron? | yedi boss'un hepsi | özel kalkan skini "patron" |

**Görevler:**
| grup | hedefler | ödüller (C) |
|---|---|---|
| Tek oyunda skor (ana oyun) | 250 / 500 / 1000 / 2000 | 2 / 4 / 8 / 15 |
| Tam kalkan kır (toplam) | 20 / 100 / 200 / 500 | 3 / 6 / 12 / 25 |
| Mavi ok topla (toplam) | 10 / 25 / 50 / 100 (C) | 2 / 5 / 10 / 20 |
| Kıskaç'ta öl (toplam) | 5 / 20 / 50 / 100 | 1 / 3 / 6 / 10 |
| Kuşatma'da öl (toplam) | 5 / 20 / 50 / 100 | 1 / 3 / 6 / 10 |
| Gizli: ilk okta öl | 1 | 3 |

## Ekonomi (C, kullanıcı "enflasyonu artıralım" dedi)
İyi oyuncu tavan hızında dakikada ~1 mavi ok kazanır (MAVI_SOGUMA 15 sn). Yeni skin fiyatları:
- Çekirdek: kalp 35, alev 35, reaktör 45, nova 60, hilal 60.
- Kalkan: alev 30, kristal 30, reaktör 40, nova 50, hilal 50; patron satılmaz.
- Ok: su 30, sonik 30, glitch 40, karadelik 40, güneş 40, diken 30, alev 25, kristal 25, reaktör 30, nova 30, hilal 30.
- Bölüm devam bedelleri DEĞİŞMEZ (1, 1, 1, 2, 2, 2, 3, 3, 4; kullanıcı: "bölümler zaten zor"). Ana oyunun mavi devamı (1, 2, 4, 8…) da aynı kalır.
- Boss'un eski doğrudan +5 ödülü kalkar; yerini başarım ödülü alır.
- Önceden satın alınmış skinler açık kalır; bakiye korunur.

## Nerede görünür
1. **Ana menü:** Bölümler/Mağaza'nın altında "Görevler" düğmesi; toplanacak ödül varsa yanında pembe nokta.
2. **Görevler ekranı:** iki sekme (Başarımlar / Görevler). Satır: ad, açıklama, ilerleme çubuğu, sağda
   "Topla +N" (bitmiş, toplanmamış), ✓ (toplanmış) ya da kilit + ödül. Kilitli başarımda o bölümdeki en iyi
   seviye yazar. Gizli görev bitene kadar "???". Kimmiş Patron satırı altın vurgulu, "1/7" ilerleme.
   Ödül kendiliğinden verilmez: "Topla"ya basınca eklenir (küçük tören, oyuncuyu geri getirir).
3. **Duraklatma:** bitmeye en yakın 3 görev canlı ilerlemesiyle + "Tüm görevler" düğmesi (Görevler ekranını
   açar; kapanınca duraklatmaya döner).
4. **Oyun içi bildirim:** görev bittiği an üstte 2 sn'lik ince "Görev tamamlandı · ad · +N" şeridi; okları
   kapatmaz, oyunu durdurmaz.
5. **Oyun bitti (ana oyun):** skorun altında bitmeye en yakın görev: "Sıradaki: 500 puan — 38 kaldı".
   Bölüm zaferinde yeni açılan başarım yazar.

## Kurallar
- Geçmişe dönük: rekor ≥ hedef olan skor görevleri ve önceden yenilmiş boss'lar yüklemede tamam sayılır.
- Bölüm test modunda hiçbir sayaç artmaz.
- Patron kalkanı yalnızca toplanınca açılır; mağazada kilitli kartında "Kimmiş Patron? başarımıyla açılır".
- Patron kalkanı ve halkası altın, taç dişli (kendi kimlik renkleri; CLAUDE.md skin istisnası).
