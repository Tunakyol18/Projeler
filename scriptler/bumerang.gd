class_name Bumerang

# Bumerang okunun ayar sabitleri ve varış süresi hesabı.
# Tema'ya (autoload) bağımlı değildir; hem Ok hem SaldiriAkisi güvenle kullanır.

enum Durum { RUZGARLI, SEKIYOR, BEKLIYOR, DONUYOR }

const SEKME_ORANI := 0.92         # Sekip durduğu oran (doğma çemberine yakın).
const DONUS_GECIKMESI := 1.0      # sn: sekme + bekleme toplam süresi (kare hızından bağımsız sabit).
const SEKME_PAYI := 0.45          # Toplam gecikmenin sekme hareketine ayrılan oranı (kalanı bekleme).
const DONUS_SURE_CARPANI := 1.45  # Dönüşte ilk gelişinden bu çarpan kadar yavaş (süre uzar).
const SOLUK_ALFA_TABAN := 0.42    # Bekleyen/seken bumerangın sıradaki rengindeki taban saydamlığı.
const SOLUK_ALFA_NABIZ := 0.12    # Düşük nabız genliği (taban ± nabız).
const SOLUK_NABIZ_HIZI := 3.2     # rad/sn: bekleme nabzının yavaş frekansı.
const SOLUK_ISIMA_CARPANI := 0.35 # Işımalı temada soluk bumerangın düşük parıltı katı.


# Doğuş anından ikinci kez kalbe varışına kadar geçen süre (kalkan bloğu varsayımıyla).
static func ikinci_varis_suresi(varis_suresi_: float) -> float:
	var ilk_kalkan: float = varis_suresi_ * (1.0 - Arena.KALKAN_VARIS_ORANI)
	var donus_yolu: float = maxf(SEKME_ORANI - Arena.KALP_VARIS_ORANI, 0.0) * varis_suresi_ * DONUS_SURE_CARPANI
	return ilk_kalkan + DONUS_GECIKMESI + donus_yolu
