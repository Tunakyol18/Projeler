# Zorunlu kontrol öğreticisi (2026-12-15)

**Neden:** 15–20 kişilik denemede oyuncular (1) parmağı basılı tutunca kalkanın o açıda kalacağını
sandı, (2) çift dokunuşu anlamadı. Mevcut hayalet daire "parmak" olarak okunmuyor.

**Gerçek kontrol:** Kalkan dokunulan yere değil parmağın **kaydığı yöne** döner (~6 mm, 4 yön); parmak
kalkınca kalkan yerinde kalır. Basılı tutmak/yerinde dokunmak hiçbir şey yapmaz. Kaymayan iki dokunuş
≤0,3 sn arayla = çift dokunuş → ayna kalkanı (yalnız Kıskaç'ta).

## Yaklaşımlar
- A: mevcut adımları "Geç"siz yapmak + uyarı. Ucuz ama gösterim aynı kalır.
- **B (seçildi):** zorunlu adımlar + kodla çizilmiş el/parmak + anında geri bildirim + Kıskaç'ta
  oyun içi hatırlatma.
- C: B + ayrı alıştırma ekranı. Fazla iş, yeni oyuncu bulmaz.

Kullanıcı: "B olsun ama bir insan oynayacağı için anlaşılabilir olmalı. Şuanki hayalet gösterge pek
anlaşılmıyor. Bir parmak olabilir."

## Tasarım
- **El çizimi (`ParmakCizim`):** işaret parmağı uzatılmış yumruk silüeti, açık dolgu + koyu kontur
  (renkler temadan: `yazi` / `arka_plan`), parmak ucu dokunma noktasında. Basınca hafif küçülür, uçta
  halka yayılır.
- **Kaydırma ipucu:** el belirir → bastırır (halka) → o yöne kayar, arkasında ok başlı iz (`vurgu`)
  → kalkar → söner (döngü).
- **Çift dokunuş ipucu:** el merkezde iki kez bastırır, her basışta halka.
- **TEMEL akışı:** Kart 1 → **Kalkanı Çevir (Geç yok)**: yönler rastgele sırayla tek tek istenir →
  **Oku Durdur (Geç yok)**: tek yavaş gerçek ok, oyuncunun kalkanıyla bloklanmalı; kaçarsa yeniden gelir
  (oyun bitmez) → Kart 3 → gösterim → Sıra sende.
- **KISKAC akışı:** kart → gösterim → **Çift Dokun (Geç yok)**: ayna açılana kadar biter değil;
  başarıda ayna kalkanı görünür.
- **Anında geri bildirim** (görev şeridi kırmızımsı yanar, kart sallanır, metin 1,8 sn):
  basılı tutup kaydırmamak (0,45 sn), yerinde dokunmak, yanlış yöne kaydırmak, ok kaçırmak; Çift Dokun'da
  tek dokunuş / kaydırma.
- **Oyuncu izi:** deneme adımlarında oyuncunun parmak izi kısa süre çizilir, dokunuşlarda halka.
- **Oyun içi hatırlatma:** ilk 3 Kıskaç'ta (Kıskaç'ta ölünce 1 hak geri gelir) ayna kapalıyken ısırık
  okları yarı yola gelince çekirdeğin altında "Çift dokun!" + el animasyonu, saldırı başına bir kez.

## Builder'a kalanlar
Sabitlerin değerleri, uyarı yazıları (TR+EN), testler.
