extends Node2D

# SaldiriAkisi'nın ürettiği olayları oklara çevirir: her "uyari" olayında oktan UYARI_SURESI
# önce doğacağı noktada bir parıltı çizer, sonra oku doğurur; "duyuru"
# olayında ok doğurmadan parıltı + ses verir; "kart" olayını saldiri_basladi sinyaliyle bildirir. Zaman oyun döngüsünün çağırdığı ilerle() ile akar; duraklatma kolaydır.

signal ok_dogdu(ok: Ok)
signal saldiri_basladi(ad: String)
signal kademe_basladi(kademe: int, hak: bool)  # Yalnızca bölümde (BolumAkisi).
signal bolum_tamamlandi

const UYARI_SURESI := SaldiriAkisi.UYARI_SURESI
const PARILTI_ORANI := 0.03
const DUYURU_ORANI := 0.06        # Duyuru flaşı normal parıltının iki katı.
const DUYURU_ISIK_SURESI := 0.35  # Flaş hemen parlak yanar, bu sürede söner.

var arena: Arena
var varis_suresi := 1.6
var akis  # Ana oyunda SaldiriAkisi, bölümde BolumAkisi; ikisi de ilerle(delta, t) -> olaylar.

var _calisiyor := false
var _rng := RandomNumberGenerator.new()
var _uyarilar: Array[Dictionary] = []  # { "yon", "kalan", "varis", "yol", "sapma" }
var _duyurular: Array[Dictionary] = []  # Ping-Pong duyuru ışıkları: { "yon", "kalan" } (ok doğurmaz)


func _ready() -> void:
	_rng.randomize()


# Her çağrı yeni bir akış kurar: oyun yine serbest bölümle başlar. kaynak verilirse (bölüm)
# akış odur.
func baslat(kaynak = null) -> void:
	_calisiyor = true
	akis = kaynak if kaynak != null else SaldiriAkisi.new(_rng)
	_uyarilar.clear()
	_duyurular.clear()


func durdur() -> void:
	_calisiyor = false
	_uyarilar.clear()
	_duyurular.clear()
	queue_redraw()


# t: oyunda geçen süre (zorluk ve saldırı havuzu buna bağlı).
func ilerle(delta: float, t: float) -> void:
	if not _calisiyor:
		return
	var cizim_gerekli := not _uyarilar.is_empty() or not _duyurular.is_empty()
	for duyuru in _duyurular.duplicate():
		duyuru["kalan"] -= delta
		if duyuru["kalan"] <= 0.0:
			_duyurular.erase(duyuru)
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
			"duyuru":
				_duyurular.append({ "yon": olay["yon"], "kalan": DUYURU_ISIK_SURESI })
				Ses.cal("duyuru_a" if olay["a"] else "duyuru_b")
				cizim_gerekli = true
			"kart":
				saldiri_basladi.emit(olay["ad"])
			"kademe":
				kademe_basladi.emit(olay["kademe"], olay["hak"])
			"tamamlandi":
				bolum_tamamlandi.emit()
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
	for uyari in _uyarilar:
		# Işık okun gerçekten doğacağı yerde (yolun kayması ile).
		var kayma := OkYolu.kayma(uyari["yol"], uyari["sapma"], 1.0)
		_parilti_ciz(arena.dogma_noktasi(uyari["yon"], kayma), uyari["kalan"])
	for duyuru in _duyurular:
		var renk := Tema.renk("uyari")
		var oran: float = duyuru["kalan"] / DUYURU_ISIK_SURESI
		renk.a = oran
		var yaricap := arena.kisa_kenar * DUYURU_ORANI * (0.8 + 0.2 * oran)
		draw_circle(arena.dogma_noktasi(duyuru["yon"]), yaricap, renk, true, -1.0, true)


func _parilti_ciz(nokta: Vector2, kalan: float) -> void:
	var renk := Tema.renk("uyari")
	var ilerleme: float = 1.0 - kalan / UYARI_SURESI
	renk.a = 0.25 + 0.6 * ilerleme
	var yaricap := arena.kisa_kenar * PARILTI_ORANI * (0.6 + 0.4 * ilerleme)
	draw_circle(nokta, yaricap, renk, true, -1.0, true)
