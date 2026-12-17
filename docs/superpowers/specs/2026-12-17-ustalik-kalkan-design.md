# Ustalıkta seviyeye bağlı tam kalkan + skinli kalkan animasyonları (kısa tasarım, 2026-12-17)

## Amaç
Ustalıklar (bölümler) sona doğru çok zor (bilerek; bkz. hafıza "Bölümler zorluğu"). Geç seviyelerde
oyuncuya blokla kazanılan tam kalkan ödülü verilir; kalkan kazanma/patlama animasyonu seçili kalkan
skinini yansıtır.

## Kurallar (kullanıcı)
- Ustalıkta blokla **yalnız tam kalkan** (halka) kazanılır; ayna hakkı yok.
- Seviye (1 tabanlı, "dahil" okuması): 1–4 → kazanılmaz; 5–6 → 50 blokta bir; 7 → 25 blokta bir;
  8 ve boss → 25 blokta bir + Kurtarıcı (doluyken 25 blok daha → güçlenme).
- 1–7'de Kurtarıcı güçlenmesi yok (halka doluyken sayaç durur).
- Kazanma sayacı seviyeler arası sıfırlanmaz; 5. seviyeden önceki bloklar sayılmaz.
- Mevcutlar korunur: boss girişinde verilen halka, Kıskaç ustalığının seviye başı hakkı.
- Leveller modu (tek can) ve ana oyun değişmez.

## Animasyon sırası (kullanıcı düzeltmesi, 2026-12-17)
- İlk tam kalkan kazanımında 4 yönden gelme **yok**: halka yerinde büyüyerek belirir (`_halka_belirme`
  tween'i + ışık dalgası; Claude kararı).
- 4 yönden gelen skinli kalkanlar **Kurtarıcı (güçlenme) kazanılınca** oynar: var olan halkanın
  üstüne gelip birleşir, sonra güçlü parıltı başlar. Bu her yerde (ana oyun + ustalık) geçerli.

## Yaklaşımlar
1. **Seçilen:** gelen 4 parça ve Kurtarıcı'da dışa fırlayan 4 parça, `KalkanCizim.ciz` ile oyuncunun
   kendi kalkan skini olarak çizilir (13 skin otomatik). Parçalar halka yarıçapında sabit boyutta,
   merkezleri yön boyunca kaydırılır.
2. Halka stillerinin çeyrek dilimleri (12 fonksiyona açı aralığı eklemek) — daha uzun, hataya açık; elendi.

## Yapı
- `CifteKalkan`: ustalık için seviyeden gereken blok sayısı ve Kurtarıcı izni veren saf fonksiyonlar;
  `blok_kaydet`'e "gereken" ve "güçlenme açık mı" parametresi (ana oyun davranışı aynı).
- Eşikler tek yerde sabit (oyun ayarı sayıları kuralı).
- `oyun.gd` `_ustalik_blok_say`: eşik varsa `cifte.blok_kaydet` çağırır, kazançları ana oyundaki gibi
  gösterir (görev sayacı yok).
- `arena_cizim.gd`: `_kazanma_birlesmesi_ciz` ve `_kurtarici_patlama_ciz` düz yay yerine `KalkanCizim.ciz`.

## Builder'a kalan
Kalkan çiziminin kalınlık/parlama değerleri, skin renginde kısa iz olup olmayacağı.
