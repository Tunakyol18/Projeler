class_name SaldiriAkisi
extends RefCounted

# Oyunun ok akışını zamanlar: serbest bölüm (rastgele tekli oklar) → isim kartı → saldırı → ...
# Olay üretir, ok üretmez: { "tur": "uyari", "yon": int, "sure": float, "yol": int, "sapma": float } ve
# { "tur": "kart", "ad": String }. Zaman yalnızca ilerle() ile akar; oyun duraklayınca akış da durur.
# Adillik varışa göre: bir okun kalbe varışı yoldaki bir okun varışına sınır altında yakınsa
# (farklı yön 0,25 / aynı yön 0,12 sn) o okun doğuşu gerektiği kadar ertelenir.

enum Asama { SERBEST, KART, SALDIRI }

const ILK_SERBEST := 10.0
const SERBEST_BASLANGIC := 8.0
const SERBEST_TABAN := 3.0
const KART_SURESI := 1.0
const ILK_TEKLI_GECIKME := 0.6
const UYARI_SURESI := 0.3  # Uyarı parıltısından okun doğuşuna kadar geçen süre.

var asama: int = Asama.SERBEST
var aktif_ad := ""

var _rng: RandomNumberGenerator
var _serbest_kalan := ILK_SERBEST
var _tekli_sayac := ILK_TEKLI_GECIKME
var _sayac := 0.0          # KART: kalan süre; SALDIRI: bir sonraki adıma kalan süre
var _adimlar: Array = []
var _adim_no := 0
var _saat := 0.0           # Akışın kendi saati (yalnızca ilerle() ile akar)
var _varislar: Array = []  # Yoldaki okların kalbe varışları: { "an": float, "yon": int }
var _bekleyen_tekli_yon := Yon.YOK  # Ertelenen tekli okun yönü (yeniden çekilmesin)


func _init(rng: RandomNumberGenerator) -> void:
	_rng = rng


static func serbest_suresi(t: float) -> float:
	var ilerleme := smoothstep(0.0, 1.0, clampf(t / Zorluk.TABAN_SURESI, 0.0, 1.0))
	return lerpf(SERBEST_BASLANGIC, SERBEST_TABAN, ilerleme)


func kalan_adim() -> int:
	return _adimlar.size() - _adim_no if asama == Asama.SALDIRI else 0


func ilerle(delta: float, t: float) -> Array:
	_varislar = _varislar.filter(func(v): return v["an"] >= _saat)
	var olaylar := []
	match asama:
		Asama.SERBEST:
			_serbest_ilerle(delta, t, olaylar)
		Asama.KART:
			_sayac -= delta
			if _sayac <= 0.0:
				asama = Asama.SALDIRI
				_saldiri_ilerle(0.0, t, olaylar)  # İlk adım kart biter bitmez.
		Asama.SALDIRI:
			_saldiri_ilerle(delta, t, olaylar)
	_saat += delta
	return olaylar


# Oku şimdi doğurmayı dener. Varışı adilse olayı ekler ve 0 döner; değilse gereken
# ertelemeyi döner (olay eklenmez).
func _uyari_dene(yon: int, sure: float, t: float, olaylar: Array, yol := OkYolu.DUZ, sapma := 0.0) -> float:
	var varis := _saat + UYARI_SURESI + Zorluk.varis_suresi(t) * sure * Arena.KALP_YOL_ORANI
	var gecikme := Saldiri.gereken_gecikme(varis, yon, _varislar)
	if gecikme > 0.0:
		return gecikme
	_varislar.append({ "an": varis, "yon": yon })
	olaylar.append({ "tur": "uyari", "yon": yon, "sure": sure, "yol": yol, "sapma": sapma })
	return 0.0


func _serbest_ilerle(delta: float, t: float, olaylar: Array) -> void:
	_serbest_kalan -= delta
	_tekli_sayac -= delta
	while _tekli_sayac <= 0.0 and _serbest_kalan > 0.0:
		if _bekleyen_tekli_yon == Yon.YOK:
			_bekleyen_tekli_yon = Yon.HEPSI[_rng.randi_range(0, 3)]
		var gecikme := _uyari_dene(_bekleyen_tekli_yon, 1.0, t, olaylar)
		if gecikme > 0.0:
			_tekli_sayac = gecikme
			break
		_bekleyen_tekli_yon = Yon.YOK
		_tekli_sayac += Zorluk.aralik(t)
	if _serbest_kalan <= 0.0:
		var tanim := Saldiri.sec(t, aktif_ad, _rng)
		aktif_ad = tanim["ad"]
		_adimlar = Saldiri.ac(tanim, _rng.randi_range(0, 3), _rng.randi_range(0, 1) == 0, _rng)
		_adim_no = 0
		_bekleyen_tekli_yon = Yon.YOK
		_sayac = KART_SURESI
		asama = Asama.KART
		olaylar.append({ "tur": "kart", "ad": aktif_ad })


func _saldiri_ilerle(delta: float, t: float, olaylar: Array) -> void:
	_sayac -= delta
	while _sayac <= 0.0 and _adim_no < _adimlar.size():
		var adim: Dictionary = _adimlar[_adim_no]
		var gecikme := _uyari_dene(adim["yon"], adim["sure"], t, olaylar, adim["yol"], adim["sapma"])
		if gecikme > 0.0:
			_sayac = gecikme
			break
		_adim_no += 1
		if _adim_no < _adimlar.size():
			var sonraki: Dictionary = _adimlar[_adim_no]
			_sayac += Saldiri.bekleme(adim["carpan"], Zorluk.aralik(t), adim["yon"], sonraki["yon"])
	if _adim_no >= _adimlar.size():
		asama = Asama.SERBEST
		_serbest_kalan = serbest_suresi(t)
		_tekli_sayac = Zorluk.aralik(t)
