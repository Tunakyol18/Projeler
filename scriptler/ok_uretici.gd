extends Node2D

# SaldiriAkisi'nın ürettiği olayları oklara çevirir: her "uyari" olayında oktan UYARI_SURESI
# önce doğacağı noktada bir parıltı çizer, sonra oku doğurur; "kart" olayını saldiri_basladi
# sinyaliyle bildirir. Zaman oyun döngüsünün çağırdığı ilerle() ile akar; duraklatma kolaydır.

signal ok_dogdu(ok: Ok)
signal saldiri_basladi(ad: String)

const UYARI_SURESI := SaldiriAkisi.UYARI_SURESI
const PARILTI_ORANI := 0.03

var arena: Arena
var varis_suresi := 1.6
var akis: SaldiriAkisi

var _calisiyor := false
var _rng := RandomNumberGenerator.new()
var _uyarilar: Array[Dictionary] = []  # { "yon", "kalan", "varis", "yol", "sapma" }


func _ready() -> void:
	_rng.randomize()


# Her çağrı yeni bir akış kurar: oyun yine serbest bölümle başlar.
func baslat() -> void:
	_calisiyor = true
	akis = SaldiriAkisi.new(_rng)
	_uyarilar.clear()


func durdur() -> void:
	_calisiyor = false
	_uyarilar.clear()
	queue_redraw()


# t: oyunda geçen süre (zorluk ve saldırı havuzu buna bağlı).
func ilerle(delta: float, t: float) -> void:
	if not _calisiyor:
		return
	var cizim_gerekli := not _uyarilar.is_empty()
	for uyari in _uyarilar.duplicate():
		uyari["kalan"] -= delta
		if uyari["kalan"] <= 0.0:
			_uyarilar.erase(uyari)
			_ok_olustur(uyari, -uyari["kalan"])
	for olay in akis.ilerle(delta, t):
		match olay["tur"]:
			"uyari":
				_uyarilar.append({
					"yon": olay["yon"], "kalan": UYARI_SURESI, "varis": varis_suresi * olay["sure"],
					"yol": olay.get("yol", OkYolu.DUZ), "sapma": olay.get("sapma", 0.0),
				})
				cizim_gerekli = true
			"kart":
				saldiri_basladi.emit(olay["ad"])
	if cizim_gerekli:
		queue_redraw()


func _ok_olustur(uyari: Dictionary, gecen_sure: float) -> void:
	var ok := Ok.new()
	ok.yon = uyari["yon"]
	ok.yol = uyari["yol"]
	ok.sapma = uyari["sapma"]
	ok.varis_suresi = uyari["varis"]
	ok.ilerle(gecen_sure)
	ok_dogdu.emit(ok)


func _draw() -> void:
	if arena == null:
		return
	var renk := Tema.renk("uyari")
	for uyari in _uyarilar:
		var ilerleme: float = 1.0 - uyari["kalan"] / UYARI_SURESI
		renk.a = 0.25 + 0.6 * ilerleme
		var yaricap := arena.kisa_kenar * PARILTI_ORANI * (0.6 + 0.4 * ilerleme)
		var kayma := OkYolu.kayma(uyari["yol"], uyari["sapma"], 1.0)  # Okun gerçekten doğacağı yer.
		draw_circle(arena.dogma_noktasi(uyari["yon"], kayma), yaricap, renk, true, -1.0, true)
