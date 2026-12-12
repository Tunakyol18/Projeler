class_name ToplamaGosterisi
extends Control

# Görevler ekranında elle toplamanın gösterisi (2026-12-12): "Topla"ya basılınca düğmeden bakiye hapına
# doğru ödül kadar küçük mavi ok uçar (görsel olarak en fazla AZAMI_OK; ödül büyükse son varış kalanı
# ekler). Basınca "pop" + "vuuş"; her varışta hap sayısı artar, zıplar ve yükselen bir "ding" çalar;
# son varışta La majör akor gelir (Ses.topla_*, 2026-12-13).
# Dokunmayı engellemez: art arda toplanan görevlerin okları birlikte uçar.

const UCUS := 0.45            # Bir okun uçuş süresi (sn).
const ARALIK := 0.08          # Okların art arda çıkış arası (sn).
const AZAMI_OK := 8           # Görsel ok sayısı en çok bu (ödül daha büyükse son varış kalanı ekler).
const ZIPLAMA_SONME := 0.22   # Hap sayısının zıplamasının sönme süresi (sn).
const KAVIS := 0.22           # Uçuş yolunun kavisi / iki nokta arası uzunluk.
const PATLAMA_SURESI := 0.25  # Düğmedeki küçük ışık patlaması (sn).
# Ölçüler kısa kenara oran (sabit piksel yok).
const IKON_ORANI := 0.032     # Uçan ok boyu.
const HAP_EN_ORANI := 0.24    # Bakiye hapı eni.
const HAP_YAZI_ORANI := 0.034 # Hap yazısı boyu.

var kisa_kenar: float = 1000.0

var _oklar: Array[Dictionary] = []
var _patlamalar: Array[Dictionary] = []
var _zaman: float = 0.0
var _gosterilen: int = 0
var _zibrit: float = 0.0
var _tikan: int = 0
var _hap_merkez := Vector2.ZERO
var _hap_boy := Vector2.ZERO
var _hap_yazi_boy: int = 14
var _hap_var: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


# Bakiye hapının yeri (global) ve boyu; ekran her karede tazeler (pencere yerleşimi gecikmeli).
func hap_ayarla(merkez: Vector2, boy: Vector2, yazi_boy: int) -> void:
	_hap_merkez = merkez
	_hap_boy = boy
	_hap_yazi_boy = maxi(yazi_boy, 8)
	_hap_var = boy.x > 1.0 and boy.y > 1.0
	queue_redraw()


# Ödülü uçurur: `bas` düğmenin (global), `son` hapın merkezi; `baslangic` toplamadan önceki bakiye.
func baslat(bas: Vector2, son: Vector2, odul: int, baslangic: int) -> void:
	if odul <= 0:
		return
	if _oklar.is_empty():
		_gosterilen = maxi(baslangic, 0)
		_zaman = 0.0
		_tikan = 0
	var adet: int = mini(odul, AZAMI_OK)
	var yerel_bas: Vector2 = get_global_transform().affine_inverse() * bas
	var yerel_son: Vector2 = get_global_transform().affine_inverse() * son
	for i in adet:
		var pay := 1
		if i == adet - 1:
			pay = odul - (adet - 1)
		_oklar.append({
			"t_bas": _zaman + float(i) * ARALIK,
			"bas": yerel_bas,
			"son": yerel_son,
			"pay": pay,
			"son_mu": i == adet - 1,
			"gecti": false,
		})
	_patlamalar.append({"konum": yerel_bas, "t": 0.0})
	Ses.topla_patla()
	Ses.topla_firlat()
	visible = true
	set_process(true)
	queue_redraw()


# Gösteri sürüyor mu (uçan ya da henüz varmamış ok var mı)?
func aktif() -> bool:
	for ok: Dictionary in _oklar:
		if not bool(ok["gecti"]):
			return true
	return false


# Uçan/varacak ok sayısı (test ve denetim için).
func ucusan_sayisi() -> int:
	var sayi := 0
	for ok: Dictionary in _oklar:
		if not bool(ok["gecti"]):
			sayi += 1
	return sayi


# Hapın gösterdiği bakiye: animasyon sırasında tık tık artan değer, bitince gerçek bakiye.
func gosterilen() -> int:
	return _gosterilen if aktif() else Kayit.mavi_ok


# Hap sayısının zıplama gücü (1 → 0).
func zibrit() -> float:
	return _zibrit


func sifirla() -> void:
	_oklar.clear()
	_patlamalar.clear()
	_zaman = 0.0
	_zibrit = 0.0
	_tikan = 0
	queue_redraw()


func _process(delta: float) -> void:
	if not visible:
		set_process(false)
		return
	_zaman += delta
	var degisti := _zibrit > 0.0
	_zibrit = maxf(_zibrit - delta / ZIPLAMA_SONME, 0.0)
	if degisti:
		queue_redraw()
	for ok: Dictionary in _oklar:
		if bool(ok["gecti"]):
			continue
		if _zaman - float(ok["t_bas"]) >= UCUS:
			ok["gecti"] = true
			_gosterilen += int(ok["pay"])
			_zibrit = 1.0
			_tikan += 1
			if bool(ok["son_mu"]):
				Ses.topla_son()
				_zibrit = 1.6  # Son varışta hap daha güçlü zıplar.
			else:
				Ses.topla_sesi(_tikan)
			queue_redraw()
	# Uçuşu bitenler listeden düşer; patlamalar söner.
	for i in range(_oklar.size() - 1, -1, -1):
		if bool(_oklar[i]["gecti"]):
			_oklar.remove_at(i)
	for i in range(_patlamalar.size() - 1, -1, -1):
		var p: Dictionary = _patlamalar[i]
		p["t"] = float(p["t"]) + delta / PATLAMA_SURESI
		if float(p["t"]) >= 1.0:
			_patlamalar.remove_at(i)
		elif not degisti:
			queue_redraw()


func _draw() -> void:
	if _hap_var:
		_hap_ciz()
	var isima: float = Tema.efekt("isima")
	for p: Dictionary in _patlamalar:
		var t: float = clampf(float(p["t"]), 0.0, 1.0)
		if isima <= 0.0:
			continue
		var renk: Color = Tema.renk("mavi_ok_cekirdek")
		renk.a = (1.0 - t) * 0.6 * isima
		Isima.parilti(self, p["konum"], maxf(kisa_kenar * 0.045, 12.0) * (0.6 + t), renk)
	var ikon: float = maxf(kisa_kenar * IKON_ORANI, 10.0)
	for ok: Dictionary in _oklar:
		var t: float = clampf((_zaman - float(ok["t_bas"])) / UCUS, 0.0, 1.0)
		if t <= 0.0 or t >= 1.0:
			continue
		var bas: Vector2 = ok["bas"]
		var son: Vector2 = ok["son"]
		var kontrol: Vector2 = (bas + son) * 0.5 + Vector2(0.0, -bas.distance_to(son) * KAVIS)
		var konum: Vector2 = bas.lerp(kontrol, t).lerp(kontrol.lerp(son, t), t)
		if isima > 0.0:
			var iz: Color = Tema.renk("mavi_ok_parilti")
			iz.a = 0.35 * isima
			Isima.parilti(self, konum, ikon * 0.9, iz)
		MaviOkCizim.ikon_ciz(self, konum, ikon, _zaman, 1.0)


# --- Bakiye hapı ---

func _hap_ciz() -> void:
	var merkez: Vector2 = get_global_transform().affine_inverse() * _hap_merkez
	var boy: Vector2 = _hap_boy
	var ana: Color = Tema.renk("mavi_ok")
	var parilti: Color = Tema.renk("mavi_ok_parilti")
	var cekirdek: Color = Tema.renk("mavi_ok_cekirdek")
	var isima: float = Tema.efekt("isima")
	var font: Font = ArayuzStil.BASLIK_FONTU
	var yazi_boy: int = _hap_yazi_boy
	var metin: String = str(gosterilen())
	var olcu: Vector2 = font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy)
	var ikon_boy: float = minf(boy.y * 0.62, float(yazi_boy) * 1.5)
	var ara: float = maxf(boy.y * 0.16, 4.0)
	var ic_en: float = ikon_boy + ara + olcu.x
	var kapsul := Rect2(merkez - boy * 0.5, boy)
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = Color(ana.r, ana.g, ana.b, 0.14)
	kutu.border_color = Color(ana.r, ana.g, ana.b, 0.65)
	kutu.set_border_width_all(maxi(1, roundi(boy.y * 0.06)))
	kutu.set_corner_radius_all(int(boy.y * 0.5))
	if isima > 0.0:
		Isima.parilti(self, merkez, boy.x * 0.55,
			Color(parilti.r, parilti.g, parilti.b, 0.22 * isima))
	draw_style_box(kutu, kapsul)
	var x: float = merkez.x - ic_en * 0.5
	MaviOkCizim.ikon_ciz(self, Vector2(x + ikon_boy * 0.5, merkez.y), ikon_boy, _zaman, 1.0)
	var yazi_renk: Color = cekirdek
	var sayi_merkez := Vector2(x + ikon_boy + ara + olcu.x * 0.5, merkez.y)
	if _zibrit > 0.0:
		var olcek: float = 1.0 + 0.35 * _zibrit
		draw_set_transform(sayi_merkez, 0.0, Vector2(olcek, olcek))
		draw_string(font, Vector2(-olcu.x * 0.5, font.get_ascent(yazi_boy) * 0.36), metin,
			HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, yazi_renk)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	else:
		draw_string(font, Vector2(x + ikon_boy + ara, merkez.y + font.get_ascent(yazi_boy) * 0.36),
			metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yazi_boy, yazi_renk)
