extends Node2D

# SaldiriAkisi'nın ürettiği olayları oklara çevirir: her "uyari" olayında oktan UYARI_SURESI
# önce doğacağı noktada bir parıltı çizer, sonra oku doğurur; "duyuru"
# olayında ok doğurmadan parıltı çizer ve duyuru_yandi'yı bildirir; "kart" olayını saldiri_basladi sinyaliyle bildirir. Zaman oyun döngüsünün çağırdığı ilerle() ile akar; duraklatma kolaydır.

signal ok_dogdu(ok: Ok)
signal saldiri_basladi(ad: String)
signal mavi_ogretici_istendi
signal seviye_basladi(seviye: int, boss: bool, hak: bool)  # Yalnızca bölümde (BolumAkisi).
signal boss_asamasi(asama: int)
signal boss_darbesi(dalga: int, toplam: int)
signal zafer
signal hak_verildi  # Bölümde ayna şartlı saldırı (Kıskaç) tekrarı öncesi.
signal duyuru_yandi(a: bool)  # Ping-Pong duyuru ışığı: A tarafı mı (ses için).

const UYARI_SURESI := SaldiriAkisi.UYARI_SURESI
const HALKA_BAS_ORANI := 0.075   # Uyarı halkası bu yarıçapla (kısa kenar oranı) başlar,
const CEKIRDEK_ORANI := 0.012    # ok doğarken bu çekirdeğe kapanır.
const HALKA_KALINLIK_ORANI := 0.005
const HALKA_NOKTA_SAYISI := 40
const DUYURU_ORANI := 0.06        # Duyuru flaşı normal parıltının iki katı.
const DUYURU_ISIK_SURESI := 0.35  # Flaş hemen parlak yanar, bu sürede söner.

var arena: Arena
var varis_suresi := 1.6
var akis  # Ana oyunda SaldiriAkisi, bölümde BolumAkisi; ikisi de ilerle(delta, t) -> olaylar.

var _calisiyor := false
var _rng := RandomNumberGenerator.new()
var _uyarilar: Array[Dictionary] = []  # { "yon", "kalan", "varis", "yol", "sapma", "yalanci", "aldatmaca" }
var _duyurular: Array[Dictionary] = []  # Ping-Pong duyuru ışıkları: { "yon", "kalan" } (ok doğurmaz)


func _ready() -> void:
	_rng.randomize()


# Her çağrı yeni bir akış kurar: oyun yine serbest bölümle başlar. kaynak verilirse (bölüm)
# akış odur.
func baslat(kaynak = null, ilk_serbest: float = SaldiriAkisi.ILK_SERBEST) -> void:
	_calisiyor = true
	akis = kaynak if kaynak != null else SaldiriAkisi.new(_rng, ilk_serbest)
	_uyarilar.clear()
	_duyurular.clear()


func durdur() -> void:
	_calisiyor = false
	bekleyenleri_temizle()


# Yolda bekleyen uyarıları (henüz doğmamış oklar) ve duyuru ışıklarını siler; üretim sürer.
# akis.uretim_durdu yeni olay üretmeyi keser ama önceden verilmiş uyarılar yine ok doğurur;
# ulti patlaması bunları da iptal eder (spec 2026-12-18 §6.4 nefes payı).
func bekleyenleri_temizle() -> void:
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
					"yalanci": olay.get("yalanci", false), "aldatmaca": olay.get("aldatmaca", false),
					"isirik": olay.get("isirik", false), "cift": olay.get("cift", -1),
					"mavi": olay.get("mavi", false), "bumerang": bool(olay.get("bumerang", false)), "nota": int(olay.get("nota", 0)), "dilim": float(olay.get("dilim", 0.0)), "pingpong_ses": String(olay.get("pingpong_ses", "")),
				})
				cizim_gerekli = true
			"mavi_ogretici":
				mavi_ogretici_istendi.emit()
			"duyuru":
				_duyurular.append({ "yon": olay["yon"], "kalan": DUYURU_ISIK_SURESI })
				duyuru_yandi.emit(olay["a"])
				cizim_gerekli = true
			"kart":
				saldiri_basladi.emit(olay["ad"])
			"seviye":
				seviye_basladi.emit(olay["seviye"], olay["boss"], olay["hak"])
			"boss_asama":
				boss_asamasi.emit(olay["asama"])
			"boss_darbe":
				boss_darbesi.emit(olay["dalga"], olay["toplam"])
			"zafer":
				zafer.emit()
			"hak":
				hak_verildi.emit()
	if cizim_gerekli:
		queue_redraw()


func _ok_olustur(uyari: Dictionary, gecen_sure: float) -> void:
	var ok := Ok.new()
	ok.yon = uyari["yon"]
	ok.yol = uyari["yol"]
	ok.sapma = uyari["sapma"]
	ok.yalanci = uyari["yalanci"]
	ok.aldatmaca = uyari["aldatmaca"]
	ok.isirik = uyari["isirik"]
	ok.cift = uyari["cift"]
	ok.mavi = bool(uyari.get("mavi", false))
	ok.bumerang = bool(uyari.get("bumerang", false))
	ok.pingpong_ses = String(uyari.get("pingpong_ses", ""))
	ok.varis_suresi = uyari["varis"]
	ok.ilerle(gecen_sure)
	ok_dogdu.emit(ok)


func _draw() -> void:
	if arena == null:
		return
	for uyari in _uyarilar:
		# Işık okun gerçekten doğacağı yerde (yolun kayması ile).
		var kayma := OkYolu.kayma(uyari["yol"], uyari["sapma"], 1.0)
		var renk_adi: String = "mavi_ok" if bool(uyari.get("mavi", false)) else "uyari"
		_parilti_ciz(arena.dogma_noktasi(uyari["yon"], kayma), uyari["kalan"], renk_adi)
	for duyuru in _duyurular:
		var renk := Tema.renk("uyari")
		var oran: float = duyuru["kalan"] / DUYURU_ISIK_SURESI
		renk.a = oran
		var yaricap := arena.kisa_kenar * DUYURU_ORANI * (0.8 + 0.2 * oran)
		var nokta := arena.dogma_noktasi(duyuru["yon"])
		# Flaşın etrafına dışa açılan bir halka: uyarı halkasının tersi.
		var dalga := renk
		dalga.a = oran * 0.8
		var dalga_yaricapi := yaricap * (1.0 + 1.2 * (1.0 - oran))
		var isima := Tema.efekt("isima")
		if isima > 0.0:
			var hale := renk
			hale.a = 0.6 * isima * oran
			Isima.parilti(self, nokta, yaricap * 2.6, hale)
		draw_arc(nokta, dalga_yaricapi, 0.0, TAU, HALKA_NOKTA_SAYISI, dalga, arena.kisa_kenar * HALKA_KALINLIK_ORANI * 1.5, true)
		draw_circle(nokta, yaricap, renk, true, -1.0, true)


# Uyarı halkasının yarıçapı (kısa kenar oranı): ilerleme 0 → 1 iken dışarıdan içeri hızlanarak
# daralır ve ok doğduğu an çekirdeğe kapanır; okun ne zaman geleceği gözle okunur.
static func halka_orani(ilerleme: float) -> float:
	var x := clampf(ilerleme, 0.0, 1.0)
	return lerpf(HALKA_BAS_ORANI, CEKIRDEK_ORANI, x * x)


func _parilti_ciz(nokta: Vector2, kalan: float, renk_anahtari: String = "uyari") -> void:
	var renk := Tema.renk(renk_anahtari)
	var isima := Tema.efekt("isima")
	var kk := arena.kisa_kenar
	var ilerleme: float = clampf(1.0 - kalan / UYARI_SURESI, 0.0, 1.0)
	var yaricap := kk * halka_orani(ilerleme)
	var kalinlik := kk * HALKA_KALINLIK_ORANI * (1.0 + ilerleme)
	var cekirdek := kk * CEKIRDEK_ORANI * (0.4 + 0.6 * ilerleme)
	var halka := renk
	halka.a = 0.3 + 0.7 * ilerleme
	var ic := renk
	ic.a = 0.5 + 0.5 * ilerleme
	if isima > 0.0:
		var hale := renk
		hale.a = 0.45 * isima * halka.a
		Isima.yay(self, nokta, yaricap, 0.0, TAU, HALKA_NOKTA_SAYISI, hale, kalinlik * 6.0)
		hale.a = 0.55 * isima * ic.a
		Isima.parilti(self, nokta, cekirdek * 4.0, hale)
	draw_arc(nokta, yaricap, 0.0, TAU, HALKA_NOKTA_SAYISI, halka, kalinlik, true)
	draw_circle(nokta, cekirdek, ic, true, -1.0, true)
