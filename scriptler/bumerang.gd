class_name Bumerang

# Bumerang okunun ayar sabitleri ve varış süresi hesabı.
# Tema'ya (autoload) bağımlı değildir; hem Ok hem SaldiriAkisi güvenle kullanır.

enum Durum { RUZGARLI, SEKIYOR, DONUYOR }

const SEKME_ORANI := 0.92         # Sekip döndüğü tepe oran (doğma çemberine yakın).
const DONUS_GECIKMESI := 0.85     # sn: kesintisiz sekme + dönüş tepe noktasına ulaşma süresi (her bumerangda aynı).
const DONUS_SURE_CARPANI := 1.20  # Dönüşte ilk gelişinden biraz yavaş (süre uzar).
const ORGU_ARASI := 0.46          # sn: Figür B (Örgü) karşılıklı iki bumerang arası.
const YANKI_ARASI := 0.30         # sn: Figür C (Yankı) aynı kenardan peş peşe iki bumerang arası.
const FIGUR_TEKRAR_PAYI := 0.36   # sn: figür içi 1. yarı son dönüşten 2. yarı başlangıcına nefes payı.
const FIGUR_ARASI_PAY := 0.36     # sn: 500+ zincirde ardışık figürler arası nefes payı.
const FIGUR_CARPAN := 1.40        # Adım tablosu varsayılan bekleme çarpanı.
const SOLUK_ALFA_TABAN := 0.42    # Seken bumerangın sıradaki rengindeki taban saydamlığı.
const SOLUK_ALFA_NABIZ := 0.12    # Düşük nabız genliği (taban ± nabız).
const SOLUK_NABIZ_HIZI := 3.2     # rad/sn: soluk nabzın yavaş frekansı.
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
