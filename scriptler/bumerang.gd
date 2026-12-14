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
const RUZGAR_RENK_ANAHTARI := "ruzgar"  # Tema renk anahtarı (tüm temalarda tanımlı).
const RUZGAR_YARICAP := 0.050           # Rüzgar yayının yarıçapı (kısa kenar oranı).
const RUZGAR_MERKEZ_GERI := 0.028       # Yay merkezinin ok ucundan gerideki mesafesi (kısa kenar oranı).
const RUZGAR_YAY_ACISI := 1.02          # Yay yarım açısı (radyan, ±~58°).
const RUZGAR_KALINLIK := 0.0052         # Ana rüzgar şeridinin kalınlığı (kısa kenar oranı).
const RUZGAR_ALFA := 0.68               # Ana şeridin tepe saydamlığı (okunurluğu kapatmaz).
const RUZGAR_DALGA_ORANI := 0.0032      # Akan rüzgar kıvrımının genliği (kısa kenar oranı).
const RUZGAR_AKIS_HIZI := 7.5           # rad/sn: rüzgar dalgalarının akış hızı.
const RUZGAR_ISIMA_CARPANI := 0.45      # Işımalı temada rüzgarın hafif ışıma katı.
const RUZGAR_NOKTA_SAYISI := 12         # Her rüzgar şeridindeki nokta sayısı.
const RUZGAR_DAGILMA_SURESI := 0.35     # sn: ilk çarpmada rüzgar kalkanının dağılma süresi.
const RUZGAR_DAGILMA_MESAFE := 0.055    # Dağılan rüzgar çizgilerinin dışa savrulma mesafesi (kısa kenar oranı).
const RUZGAR_DAGILMA_PARCA := 5         # Dağılma anında dışa savrulan kavisli rüzgar çizgisi sayısı.


# Doğuş anından ikinci kez kalbe varışına kadar geçen süre (kalkan bloğu varsayımıyla).
static func ikinci_varis_suresi(varis_suresi_: float) -> float:
	var ilk_kalkan: float = varis_suresi_ * (1.0 - Arena.KALKAN_VARIS_ORANI)
	var donus_yolu: float = maxf(SEKME_ORANI - Arena.KALP_VARIS_ORANI, 0.0) * varis_suresi_ * DONUS_SURE_CARPANI
	return ilk_kalkan + DONUS_GECIKMESI + donus_yolu
