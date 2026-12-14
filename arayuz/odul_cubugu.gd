class_name OdulCubugu
extends Control

# Bitiş ekranındaki mavi ok çubuğu (PLAN.md §44; 2026-12-12'de büyük yatay mavi ok oldu). Mantık
# önceden hesaplanmıştır (Kayit.cubuk_ekle); burası yalnızca gösterir: ok kuyruktan başlayıp dolum
# oranı kadar parlar, sağında "9/35" sayacı durur, dolunca kopan küçük mavi ok bitiş ekranının alt stok
# sayacına uçar (tek bakiye orada yazılır). Görev ödülleri burada gösterilmez: oyuncu onları
# Görevler'den elle toplar. Dokunmayı yutmaz, sesi kendi çalar; atla() animasyonu sona atlar.

const DOLUM_SURESI := 0.7     # Tam bir çubuğun dolma süresi (sn).
const EN_UZUN := 3.0          # Tüm dolum adımlarının toplam süresi en çok bu (aşarsa orantılı hızlanır).
const UCUS := 0.35            # Kopan mavi okun stok sayacına uçuşu (sn).
const TIK_SAYISI := 7         # Her çubukta çalınan tık sayısı (notalar 57..69).
const ZIBRIT_SONME := 0.22    # Stok sayacının zıplamasının sönme süresi (sn).
# Ölçüler: hepsi bu denetimin YÜKSEKLİĞİNE oran (bitis_ekrani yüksekliği kısa kenardan verir).
const GOVDE_ORANI := 0.20     # Gövde kalınlığı / yükseklik (kısa kenarın ~%2,6'sı).
const SAYI_ORANI := 0.30      # Sayaç yazısı boyu / yükseklik (kısa kenarın ~%4'ü).
const ROZET_ORANI := 0.15     # Üst rozet yazısı boyu / yükseklik.
const OK_UZUNLUK_ORANI := 0.62  # Ok uzunluğu / denetimin eni (üst kutu eninin ~%62'si).
const SAYI_ARALIGI := 0.9     # Sayaç ile ok başı arası / gövde kalınlığı.
const YUKSEKLIK_ORANI := 0.134  # Denetimin yüksekliği / kısa kenar (bitis_ekrani uygular).

const FAZ_BOSTA := 0
const FAZ_GECIKME := 1
const FAZ_DOLUM := 2
const FAZ_UCUS := 3

var bitti: bool = false
# Uçan mavi okun gideceği nokta (global): bitiş ekranı alt stok sayacının merkezini verir.
var bakiye_hedefi: Vector2 = Vector2.ZERO
# Bitiş ekranının bu çubuğa ayırdığı yükseklik. `custom_minimum_size` kullanılmaz: Control'ün asgari
# boyut önbelleği bir kare geciktiği için yerleşim aynı karede kırpılırdı (2026-12-12).
var istenen_boy: float = 0.0

var _cubuk: Dictionary = {}
var _bakiye_once: int = 0
var _gosterilen: int = 0
var _faz: int = FAZ_BOSTA
var _gecikme_kalan: float = 0.0
var _adimlar: Array = []
var _sureler: Array[float] = []
var _adim_i: int = 0
var _adim_t: float = 0.0
var _bar_bas: int = 0
var _bar_son: int = 0
var _goster_hedef: int = 1
var _dolum_goster: float = 0.0
var _tik_i: int = 0
var _ucus_t: float = 0.0
var _ucus_bas := Vector2.ZERO
var _ucus_son := Vector2.ZERO
var _zibrit: float = 0.0
var _anim_t: float = 0.0
var _stil_boy: int = 0
var _rozet_label: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = false
	_rozet_label = Label.new()
	_rozet_label.name = "Rozet"
	_rozet_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rozet_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_rozet_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_rozet_label)
	visible = false
	set_process(false)
	_yerlesim()
	_etiketleri_guncelle()


# cubuk: Kayit.cubuk_ekle() çıktısı (boşsa yalnızca durağan durum gösterilir); bakiye_once: animasyon
# öncesi bakiye; gecikme: başlamadan önce beklenecek süre.
func baslat(cubuk: Dictionary, bakiye_once: int, gecikme: float) -> void:
	_cubuk = cubuk
	_bakiye_once = maxi(bakiye_once, 0)
	_gosterilen = _bakiye_once
	_adimlar = []
	_sureler = []
	_adim_i = 0
	_adim_t = 0.0
	_tik_i = 0
	_ucus_t = 0.0
	_zibrit = 0.0
	_anim_t = 0.0
	bitti = false
	_faz = FAZ_BOSTA
	visible = true
	if cubuk.is_empty():
		# Veri yok: yalnızca mevcut çubuk durağan görünür.
		var durum: Dictionary = Kayit.cubuk_durumu()
		_dolum_goster = float(durum["dolum"])
		_goster_hedef = maxi(int(durum["hedef"]), 1)
		bitti = true
		set_process(true)  # Rozet/çizim tazelensin; ilk karede duracak.
		_yerlesim()
		_etiketleri_guncelle()
		queue_redraw()
		return
	_dolum_goster = float(int(cubuk.get("onceki_dolum", cubuk.get("dolum", 0))))
	_goster_hedef = maxi(int(cubuk.get("onceki_hedef", Odul.hedef(0))), 1)
	_adimlar = (cubuk.get("adimlar", []) as Array).duplicate()
	_sureleri_hesapla()
	_gecikme_kalan = maxf(gecikme, 0.0)
	_faz = FAZ_GECIKME if _gecikme_kalan > 0.0 else FAZ_DOLUM
	if _faz == FAZ_DOLUM and not _adimlar.is_empty():
		_adim_baslat(0)
	elif _adimlar.is_empty():
		_bitti_yap()
	_yerlesim()
	_etiketleri_guncelle()
	set_process(true)
	queue_redraw()


# Animasyonu sona atlar: ses çalmaz, bakiye hedefe ulaşır, bitti olur.
func atla() -> void:
	if bitti:
		return
	if _cubuk.is_empty():
		bitti = true
		_faz = FAZ_BOSTA
		set_process(false)
		return
	_dolum_goster = float(int(_cubuk.get("dolum", 0)))
	_goster_hedef = maxi(int(_cubuk.get("hedef", Odul.hedef(0))), 1)
	_gosterilen = _bakiye_once + int(_cubuk.get("kazanilan", 0))
	_bitti_yap()


# Gizlenirken: animasyon ve sesler durur (yarıda kalan uçuş yok sayılır).
func durdur() -> void:
	_faz = FAZ_BOSTA
	_ucus_t = 0.0
	set_process(false)
	visible = false


# Bitiş ekranının alt stok sayacı bu değeri yazar (animasyon sırasında tık tık artar).
func gosterilen_bakiye() -> int:
	return _gosterilen


# Stok sayacının zıplama gücü (1 → 0); bitiş ekranı ölçek olarak kullanır.
func zibrit_degeri() -> float:
	return _zibrit


# Okun sağındaki sayaç: "dolum/hedef" (ör. "9/35").
func sayac_metni() -> String:
	return "%d/%d" % [clampi(roundi(_dolum_goster), 0, _goster_hedef), _goster_hedef]


func _bitti_yap() -> void:
	bitti = true
	_faz = FAZ_BOSTA
	set_process(false)
	_etiketleri_guncelle()
	queue_redraw()


func _sureleri_hesapla() -> void:
	_sureler.clear()
	var toplam := 0.0
	for adim: Dictionary in _adimlar:
		var fark: int = maxi(int(adim["son"]) - int(adim["bas"]), 1)
		var hedef: int = maxi(int(adim["hedef"]), 1)
		var sure: float = maxf(DOLUM_SURESI * float(fark) / float(hedef), 0.05)
		_sureler.append(sure)
		toplam += sure
	if toplam > EN_UZUN:
		var k: float = EN_UZUN / toplam
		for i in _sureler.size():
			_sureler[i] *= k


func _adim_baslat(i: int) -> void:
	_adim_i = i
	_adim_t = 0.0
	var adim: Dictionary = _adimlar[i]
	_bar_bas = int(adim["bas"])
	_bar_son = int(adim["son"])
	_goster_hedef = maxi(int(adim["hedef"]), 1)
	_dolum_goster = float(_bar_bas)
	_tik_i = 0
	# Kısmen dolu çubukta geçilmiş eşikler sessiz atlanır (her çubuk kendi başından sayar).
	while _tik_i < TIK_SAYISI \
			and float(_goster_hedef) * float(_tik_i + 1) / float(TIK_SAYISI) <= float(_bar_bas):
		_tik_i += 1


func _adim_bitti() -> void:
	var adim: Dictionary = _adimlar[_adim_i]
	if bool(adim["doldu"]):
		Ses.an_cal("hak")
		_ucus_baslat()
	else:
		_adim_i += 1
		if _adim_i < _adimlar.size():
			_adim_baslat(_adim_i)
		else:
			_bitti_yap()


func _ucus_baslat() -> void:
	_faz = FAZ_UCUS
	_ucus_t = 0.0
	_dolum_goster = 0.0  # Yeni çubuk sıfırdan başlar.
	var sonraki := _adim_i + 1
	if sonraki < _adimlar.size():
		_goster_hedef = maxi(int((_adimlar[sonraki] as Dictionary)["hedef"]), 1)
	else:
		_goster_hedef = maxi(int(_cubuk.get("hedef", Odul.hedef(0))), 1)
	_ucus_bas = _dolum_ucu()
	_ucus_son = _bakiye_merkezi()


func _ucus_bitti() -> void:
	_gosterilen += 1
	_zibrit = 1.0
	_adim_i += 1
	if _adim_i < _adimlar.size():
		_adim_baslat(_adim_i)
		_faz = FAZ_DOLUM
	else:
		_bitti_yap()


func _process(delta: float) -> void:
	if not visible:
		set_process(false)
		return
	if bitti:
		set_process(false)
		return
	_anim_t += delta
	_zibrit = maxf(_zibrit - delta / ZIBRIT_SONME, 0.0)
	match _faz:
		FAZ_GECIKME:
			_gecikme_kalan = maxf(_gecikme_kalan - delta, 0.0)
			if _gecikme_kalan <= 0.0:
				_faz = FAZ_DOLUM
				if not _adimlar.is_empty():
					_adim_baslat(0)
				else:
					_bitti_yap()
		FAZ_DOLUM:
			_adim_t = minf(_adim_t + delta / maxf(_sureler[_adim_i], 0.0001), 1.0)
			_dolum_goster = lerpf(float(_bar_bas), float(_bar_son), _adim_t)
			while _tik_i < TIK_SAYISI \
					and _dolum_goster + 0.001 >= float(_goster_hedef) * float(_tik_i + 1) / float(TIK_SAYISI):
				Ses.cubuk_tiki(_tik_i)
				_tik_i += 1
			if _adim_t >= 1.0:
				_adim_bitti()
		FAZ_UCUS:
			_ucus_t = minf(_ucus_t + delta / UCUS, 1.0)
			if _ucus_t >= 1.0:
				_ucus_bitti()
	_etiketleri_guncelle()
	queue_redraw()


# --- Etiketler ve yerleşim ---

func _rozet_metni() -> String:
	var parcalar: Array[String] = []
	if bool(_cubuk.get("gunun_ilki", false)):
		parcalar.append(tr("CUBUK_GUNUN_ILKI"))
	if bool(_cubuk.get("rekor_ikramiyesi", false)):
		parcalar.append(tr("CUBUK_REKOR") % Odul.REKOR_IKRAMIYESI)
	return "   ".join(parcalar)


func _etiketleri_guncelle() -> void:
	if _rozet_label == null:
		return
	_rozet_label.text = _rozet_metni()
	_rozet_label.visible = not _rozet_label.text.is_empty()
	_yerlesim()


func _olculer() -> Dictionary:
	var w: float = maxf(size.x, 1.0)
	var h: float = maxf(size.y, 1.0)
	var rozet_boy: int = maxi(roundi(h * ROZET_ORANI), 9)
	var rozet_h: float = float(rozet_boy) * 1.45
	var govde: float = maxf(h * GOVDE_ORANI, 4.0)
	var sayi_boy: int = maxi(roundi(h * SAYI_ORANI), 11)
	var ok_en: float = maxf(w * OK_UZUNLUK_ORANI, govde * 4.0)
	var ok_sol := Vector2((w - ok_en) * 0.5, rozet_h + (h - rozet_h) * 0.5)
	return {
		"w": w, "h": h,
		"rozet_boy": rozet_boy, "rozet_h": rozet_h,
		"govde": govde, "sayi_boy": sayi_boy,
		"ok_en": ok_en, "ok_sol": ok_sol,
		"sayi_x": ok_sol.x + ok_en + maxf(govde * SAYI_ARALIGI, 4.0),
	}


func _yerlesim() -> void:
	if _rozet_label == null:
		return
	var o := _olculer()
	_rozet_label.position = Vector2.ZERO
	_rozet_label.size = Vector2(float(o["w"]), float(o["rozet_h"]))
	if _stil_boy != int(o["rozet_boy"]):
		_stil_boy = int(o["rozet_boy"])
		ArayuzStil.yazi(_rozet_label, int(o["rozet_boy"]), false, "vurgu")


func _dolum_ucu() -> Vector2:
	var o := _olculer()
	var ok_sol: Vector2 = o["ok_sol"]
	return Vector2(ok_sol.x + float(o["ok_en"]), ok_sol.y)


# Uçan okun hedefi: bitiş ekranının verdiği stok sayacı; verilmemişse okun sağ ucu.
func _bakiye_merkezi() -> Vector2:
	if bakiye_hedefi == Vector2.ZERO:
		return _dolum_ucu() + Vector2(float(_olculer()["govde"]) * 4.0, 0.0)
	return get_global_transform().affine_inverse() * bakiye_hedefi


# --- Çizim ---

func _draw() -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return
	var o := _olculer()
	var dolum: float = clampf(_dolum_goster / float(maxi(_goster_hedef, 1)), 0.0, 1.0)
	MaviOkCizim.yatay_ok_ciz(self, o["ok_sol"], float(o["ok_en"]), float(o["govde"]), dolum, _anim_t, 1.0)
	# Sağdaki sayaç: "dolum/hedef".
	var font: Font = ArayuzStil.BASLIK_FONTU
	var sayi_boy: int = int(o["sayi_boy"])
	var baseline: float = float(o["ok_sol"].y) + font.get_ascent(sayi_boy) * 0.36
	draw_string(font, Vector2(float(o["sayi_x"]), baseline), sayac_metni(),
		HORIZONTAL_ALIGNMENT_LEFT, -1, sayi_boy, Tema.renk("mavi_ok_cekirdek"))
	# Dolunca kopan mavi ok: ok başından stok sayacına kavisli yol.
	if _faz == FAZ_UCUS:
		var t: float = clampf(_ucus_t, 0.0, 1.0)
		var govde: float = float(o["govde"])
		var kontrol: Vector2 = (_ucus_bas + _ucus_son) * 0.5 + Vector2(0.0, -govde * 2.2)
		var p: Vector2 = _ucus_bas.lerp(kontrol, t).lerp(kontrol.lerp(_ucus_son, t), t)
		var isima: float = Tema.efekt("isima")
		if isima > 0.0:
			var iz_rengi: Color = Tema.renk("mavi_ok_parilti")
			iz_rengi.a = 0.5 * isima
			Isima.parilti(self, p, govde * 1.4, iz_rengi)
		MaviOkCizim.ikon_ciz(self, p, govde * 1.1, _anim_t, 1.0)
