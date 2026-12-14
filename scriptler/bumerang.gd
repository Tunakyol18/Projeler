class_name Bumerang

# Bumerang okunun ayar sabitleri ve varış süresi hesabı.
# Tema'ya (autoload) bağımlı değildir; hem Ok hem SaldiriAkisi güvenle kullanır.

enum Durum { RUZGARLI, SEKIYOR, BEKLIYOR, DONUYOR }

const SEKME_ORANI := 0.92         # Sekip durduğu oran (doğma çemberine yakın).
const DONUS_GECIKMESI := 1.0      # sn: varsayılan sekme + bekleme toplam süresi (kare hızından bağımsız sabit).
const SEKME_PAYI := 0.45          # Toplam gecikmenin sekme hareketine ayrılan oranı (kalanı bekleme).
const SEKME_AZAMI_SURE := 0.45    # sn: uzun beklemeli bumerangların sekme hareketi bu sürede biter.
const DONUS_SURE_CARPANI := 1.35  # Dönüşte ilk gelişinden bu çarpan kadar yavaş (süre uzar).
const TUR1_ARA_CARPAN := 0.90     # 1. turda 4 bumerang arası bekleme çarpanı (0,4 sn tabanda 0,36 sn).
const TUR2_BASLANGIC_PAYI := 0.55 # sn: 4. bumerang bloğundan 1. bumerangın dönüşe çıkışına kadar.
const TUR2_KENAR_ARASI := 0.80    # sn: 2. turda ardışık kenarların dönüşe çıkış aralığı (taban zorlukta).
const TUR2_GECIS_PAYI := 0.35     # sn: önceki kenarın bumerangından sonraki kenarın 1. hızlı okuna asgari pay.
const HIZLI_SURE_CARPANI := 0.55  # Arkadan gelip sollayan hızlı düz okların süre çarpanı.
const HIZLI_ARA_CARPAN := 0.34    # Saldırı adımı bekleme çarpanı (adillik tablosu uyumu).
const HIZLI_GECIKME := 0.0        # sn: 1. hızlı okun bumerang dönüşüne göre çıkış gecikmesi.
const HIZLI_ARASI := 0.135        # sn: aynı kenardan çıkan hızlı düz oklar arası (> 0,12 sn adillik sınırı).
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
static func ikinci_varis_suresi(varis_suresi_: float, gecikme: float = DONUS_GECIKMESI) -> float:
	var ilk_kalkan: float = varis_suresi_ * (1.0 - Arena.KALKAN_VARIS_ORANI)
	var donus_yolu: float = maxf(SEKME_ORANI - Arena.KALP_VARIS_ORANI, 0.0) * varis_suresi_ * DONUS_SURE_CARPANI
	return ilk_kalkan + gecikme + donus_yolu


# 2. turda ardışık kenarların dönüş aralığı: taban zorlukta TUR2_KENAR_ARASI, daha yavaş hızlarda geçiş payını korur.
static func tur2_kenar_arasi(varis_suresi_: float) -> float:
	var bm_kalp: float = maxf(SEKME_ORANI - Arena.KALP_VARIS_ORANI, 0.0) * varis_suresi_ * DONUS_SURE_CARPANI
	var hizli_kalp: float = Arena.KALP_YOL_ORANI * varis_suresi_ * HIZLI_SURE_CARPANI
	return maxf(TUR2_KENAR_ARASI, bm_kalp - hizli_kalp + TUR2_GECIS_PAYI)


# 1. turda sira (0..3) indisiyle çıkan bumerangın 4. bloktan sonra sırasıyla dönmesi için bekleme süresi.
static func adim_donus_gecikmesi(sira: int, tur1_ara: float, kenar_arasi: float) -> float:
	return float(3 - sira) * tur1_ara + TUR2_BASLANGIC_PAYI + float(sira) * kenar_arasi
