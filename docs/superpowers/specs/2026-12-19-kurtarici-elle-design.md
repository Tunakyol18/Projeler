# Kurtarıcı elle, yük geri bildirimi düğmede, ulti saati (kısa tasarım, 2026-12-19)

Dal: `yetenekler` üstüne. Ana oyun + Ustalık (Ustalıkta ulti yok). Leveller değişmez.

## Ustalık (kullanıcı, 2026-12-19)
- Kalkan düğmesi Ustalıkta da var (ulti düğmesi yok). Blokla kazanılan tam kalkan kendiliğinden takılmaz, düğmeye
  hak gelir; eşikler aynı: 5–6. seviye 50, 7. seviye ve boss 25 blok (`CifteKalkan.ustalik_gereken`). 1–4. seviyede
  düğme görünmez.
- Yük yalnız boss'ta: takılı kalkan kırılmadıkça **her 6 blokta 1 yük** (4 yük ≈ 24 blok, eski 25 blokluk Kurtarıcı
  temposu). 4 yükte düğmeye basınca patlar; basmadan ok değerse normal kırılır.
- Boss girişindeki bedava kalkan düğmeye **hak** olarak gelir (takılı gelmez).
- Kıskaç'ın verdiği hak (`hak_ver`) dokunulmaz; kullanıcı Ustalık Kıskaç'ını ayrıca ele alacak.

## Neden
Yükte kenardan uçan kalkan skini yanlış anlaşılıyor ve çirkin. Kurtarıcı kendiliğinden patlıyor; oyuncu
karar vermiyor. Ulti açılışı "zaman yavaşladı" hissini vermiyor.

## Kararlar (kullanıcı)
1. **Yük animasyonu kalkar.** `arena_cizim.yuk_eklendi` uçan parçası ana oyunda çizilmez. Yük sayısı sol alttaki kalkan
   düğmesinden okunur; hazır olduğu açıkça anlaşılmalı.
2. **Kurtarıcı elle:** 4 yük dolunca düğmeye (Q) yeniden basınca patlar. Basılmadan çekirdeğe ok değerse halka
   normal kırılır, 4 yük boşa gider (seçenek A).
3. **Patlama hareketi:** 4 kalkan yerinden fırlar, biraz ötede yavaşlar, sonra hızlanıp ekrandan çıkar. Süre en fazla
   1 sn.
4. **Ulti saati:** baloncuğun oluştuğu yerde akrep ve yelkovan hızlı döner, sonra ikisi birden aniden yavaşlar.
5. `ULTI_SURE` 10 sn (kullanıcının yaptığı değişiklik, bu işe dahil).
6. Bittikten sonra web sürümü güncellenir, commit + push.

## Yaklaşımlar
- Hazır geri bildirimi: **A (seçildi)** düğme + arena — düğmede 4 nokta (dolu parlak, dolunca pop), 4. yükte düğme
  HAZIR görünümü (pop, dalga, nefes ışıması); arenadaki güçlü halka parıltısı (dönen 4 nokta) kalır. B: yalnız düğme
  (sade ama göz arenadayken kaçar).
- Patlama hareketi: **A (seçildi)** tek eğri — 0,9 sn; ilk %25'te halka yarıçapının ~1,6 katına hızla çıkar, %35
  neredeyse durur, son %40 hızlanarak çıkar; ok temizleme yarıçapı aynı eğriyi izler. B: üç ayrı zamanlayıcı (daha çok
  kod, kazanç yok).

## Benim kararlarım (kullanıcı onayladı)
- Elle patlamada seri **sıfırlanmaz**; temizlenen oklar skor/seri saymaz; mavi oklar kalır.
- Patlamadan sonra yükler 0, sayaç 0; yeni hak için yine 25 blok. `tam_kalkan` görev sayacı patlamada sayılmaz
  (kırılma değil).
- `YUK` öğretici kartı metni: 4 yükte düğmeye basılır (TR + EN).
- Ulti saati: baloncuk açılırken yarı saydam kadran; ~0,5 sn çok hızlı dönüş, sonra iki ibre birden ani frenle
  neredeyse durur, ~0,4 sn sonra solar. Renkler temadan.
- Sabitler tek yerde: patlama süresi/eğri `Kurtarici`, saat süreleri `BaloncukCizim`.

## Builder'a kalan
Düğme durum eşlemesi (halka + 4 yük → HAZIR, basılabilir), arena güçlü halkasının basılınca patlatılması,
otomatik patlama yolunun ana oyunda kapatılması, testlerin güncellenmesi.
