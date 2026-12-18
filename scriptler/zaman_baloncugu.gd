class_name ZamanBaloncugu
extends RefCounted

# Zaman Baloncuğu (ulti) saf mantığı (spec §6.4): okların yavaşlama eğrisi, kopya kalkanlar ve
# kopyanın temizleme kuralı. Çizim ve oyun bağlantısı başka yerde (baloncuk_cizim.gd, oyun.gd).
# Ulti ayar sayıları burada tek yerde (spec §9).

const BALON_ORANI := 2.2       # Baloncuk yarıçapı = kalkan yarıçapı × bu.
const GECIS_BANDI := 0.15      # Kenardaki geçiş bandı (baloncuk yarıçapının oranı): oklar sertçe durmaz, "takılır".
# Baloncuğun içindeki hız çarpanı. Kullanıcı: oklar tam durmasın, durmuş kadar yavaş ama hareket sezilsin.
# Başlangıç 0,06 en hızlı kademede oku 5 sn'de çekirdeğe ulaştırıyordu. Ölçüm (test_zaman_baloncugu,
# GECIS_BANDI 0,15 ile): kenara takılan ok 5 sn'de baloncuk yarıçapının %24'ü (en hızlı Ping-Pong oku,
# varış 0,455) / %21'i (varış 0,7) / %17'si (varış 1,6) kadar ilerler (spec §6.4 hedefi %15–25); kalkan
# yarıçapının en az 1,67 katı dışarıda kalır; son hızı kısa kenarın ~%0,3'ü/sn. Yolun çoğunu geçiş bandı
# aldırır (ok banda tam hızla girer), bu yüzden alt sınırı bant genişliği belirler.
const ULTI_YAVAS := 0.005
const KOPYA_MENZIL := 2.6      # Kopya kalkan kalkan yarıçapından bu kata kadar açılır (baloncuk kenarını biraz geçer).
const KOPYA_SURE := 0.3        # Bir kopyanın ömrü (sn).
const KOPYA_ARALIGI := 0.15    # İki kopya arası en az bekleme (sn).
const ULTI_NEFES := 1.0        # Baloncuk patladıktan sonra hiç ok doğmayan hazırlanma süresi (sn).
const ACILIS_SURE := 0.35      # Baloncuğun açılış animasyonu (sn).
const BITIS_SURE := 0.3        # Baloncuğun patlama animasyonu (sn).

var kopyalar: Array = []  # Her biri { "yon": int, "t": float }; t = 0..KOPYA_SURE.
var _bekleme := 0.0


static func balon_yaricapi(kalkan_yaricapi: float) -> float:
	return kalkan_yaricapi * BALON_ORANI


# Okun hız çarpanı: baloncuk dışında 1, geçiş bandında yumuşakça (smoothstep) ULTI_YAVAS'a iner.
static func yavaslatma(mesafe: float, balon_r: float) -> float:
	if mesafe >= balon_r:
		return 1.0
	var ic := balon_r * (1.0 - GECIS_BANDI)
	if mesafe <= ic:
		return ULTI_YAVAS
	return lerpf(ULTI_YAVAS, 1.0, smoothstep(ic, balon_r, mesafe))


# Yeni kopya kalkan gönderir; bekleme dolmadıysa göndermez (false).
func kopya_gonder(yon: int) -> bool:
	if _bekleme > 0.0:
		return false
	kopyalar.append({ "yon": yon, "t": 0.0 })
	_bekleme = KOPYA_ARALIGI
	return true


func ilerle(delta: float) -> void:
	_bekleme = maxf(_bekleme - delta, 0.0)
	for kopya in kopyalar:
		kopya["t"] += delta
	kopyalar = kopyalar.filter(func(kopya): return kopya["t"] < KOPYA_SURE)


# Kopyanın o anki yarıçapı: kalkan yarıçapından KOPYA_MENZIL katına, yavaşlayarak (ease-out).
static func kopya_yaricapi(t: float, kalkan_yaricapi: float) -> float:
	var p := clampf(t / KOPYA_SURE, 0.0, 1.0)
	var e := 1.0 - (1.0 - p) * (1.0 - p)
	return lerpf(kalkan_yaricapi, kalkan_yaricapi * KOPYA_MENZIL, e)


static func kopya_saydamligi(t: float) -> float:
	return 1.0 - clampf(t / KOPYA_SURE, 0.0, 1.0)


# Kurtarıcı ile aynı çeyrek kuralı: ok kopyanın yönünün çeyreğinde ve kopyanın o anki
# yarıçapından içerideyse temizlenir. Mavi ok kuralı çağıran tarafta (oyun.gd).
static func temizler_mi(ok_konum: Vector2, merkez: Vector2, yon: int, kopya_r: float) -> bool:
	return Kurtarici.ceyrek_yonu(ok_konum, merkez) == yon and ok_konum.distance_to(merkez) < kopya_r


func sifirla() -> void:
	kopyalar.clear()
	_bekleme = 0.0
