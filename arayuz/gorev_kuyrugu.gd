class_name GorevKuyrugu
extends Control

# Bitiş ekranının sol üst köşesindeki "Görev Tamam" kuyruğu (2026-12-12). Bu koşuda biten görevler
# (ve bölüm zaferinde açılan başarımlar) kutucuklar hâlinde sırayla belirir: en fazla ikisi görünür,
# üstteki KALMA süresi sonunda yukarı kayıp söner, alttaki üst yuvaya kayar ve sıradaki aşağıdan gelir.
# Kuyruk dokunmayı yutmaz; her kutu belirirken yükselen bir nota çalar.

signal kutu_belirdi

const GORUNEN_EN_FAZLA := 2   # Aynı anda görünen kutu sayısı.
const KALMA := 1.8            # Bir kutunun üst yuvada kalma süresi (sn).
const KAYMA := 0.3            # Giriş/çıkış ve yuva kayması süresi (sn).
const BASLAMA_GECIKMESI := 0.6  # Ekran açıldıktan sonra kuyruğun başlaması (sn).
const GIRIS_ARASI := 0.15     # Kutuların art arda belirme arası (sn).
# Ölçüler: kısa kenara oran (sabit piksel yok).
const KUTU_EN_ORANI := 0.30   # Kutunun eni / kısa kenar (2026-12-13: 0.36'dan küçüldü).
const BASLIK_ORANI := 0.022   # "Görev Tamam" yazısı / kısa kenar.
const AD_ORANI := 0.028       # Görev adı / kısa kenar.
const IKON_ORANI := 0.042     # Tik ikonu / kısa kenar.
const PAY_ORANI := 0.014      # İç boşluk / kısa kenar.
const SIGDIRMA_ALT := 0.65    # Sığmayan yazı en çok bu orana kadar küçülür, sonra "…" ile kırpılır.
const ARALIK_ORANI := 0.010   # Kutular arası boşluk / kısa kenar.
# Bitiş ekranının "tamam" rengi (BitisEkrani.durum_renk_anahtari("tamam") ile aynı).
const TAMAM_RENK_ANAHTARI := "siradaki_ok_1"

const FAZ_GIRIS := 0
const FAZ_BEKLE := 1
const FAZ_CIKIS := 2


# Kutunun zemini ve ışıması (Control kendi çizer: kapsayıcı yerleşimi beklemeden çalışır).
class KutuGorseli extends Control:
	var stil: StyleBoxFlat

	func _draw() -> void:
		if stil != null:
			draw_style_box(stil, Rect2(Vector2.ZERO, size))


var kisa_kenar: float = 1000.0
var sagdan := false  # Dikey bitiş ekranında kutular sağdaki boşluğa sağdan kayarak girer (2026-12-13).

var _bekleyen: Array[String] = []
var _kutular: Array[Dictionary] = []
var _gecikme: float = 0.0
var _giris_bekleme: float = 0.0
var _slot0_t: float = 0.0
var _en: float = 0.0
var _kutu_h: float = 0.0
var _aralik: float = 0.0
var _calinan: int = 0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	set_process(false)


# Kuyruğu baştan kurar: ekran her açıldığında sıfırdan oynar.
func baslat(idler: Array[String], kisa_kenar_: float) -> void:
	sifirla()
	kisa_kenar = maxf(kisa_kenar_, 200.0)
	_en = kisa_kenar * KUTU_EN_ORANI
	_aralik = maxf(kisa_kenar * ARALIK_ORANI, 4.0)
	for id: String in idler:
		if not id.is_empty():
			_bekleyen.append(id)
	if _bekleyen.is_empty():
		return
	visible = true
	_gecikme = BASLAMA_GECIKMESI
	_giris_bekleme = 0.0
	_slot0_t = 0.0
	_calinan = 0
	set_process(true)


# Kuyruğu temizler (ekran kapanınca/yeniden açılınca).
func sifirla() -> void:
	for k: Dictionary in _kutular:
		var dugum: Control = k["dugum"]
		if is_instance_valid(dugum):
			dugum.queue_free()
	_kutular.clear()
	_bekleyen.clear()
	_gecikme = 0.0
	_giris_bekleme = 0.0
	_slot0_t = 0.0
	_kutu_h = 0.0
	_calinan = 0
	set_process(false)
	visible = false


# Kuyrukta gösterilecek/bitmeyen bir şey var mı?
func aktif() -> bool:
	return visible and (_gecikme > 0.0 or not _bekleyen.is_empty() or not _kutular.is_empty())


func gorunen_kutu_sayisi() -> int:
	return _kutular.size()


# Kutunun üst yazısı ("Görev Tamam" / "Başarım Açıldı").
func baslik_metni(i: int) -> String:
	return _metin(i, "baslik")


# Kutudaki görev/başarım adı.
func id_metni(i: int) -> String:
	return _metin(i, "ad")


# Kutunun görev id'si.
func kutu_id(i: int) -> String:
	if i < 0 or i >= _kutular.size():
		return ""
	return String(_kutular[i]["id"])


# Kutunun bulunduğu yer (test ve yerleşim denetimi için).
func kutu_y(i: int) -> float:
	if i < 0 or i >= _kutular.size():
		return 0.0
	return (_kutular[i]["dugum"] as Control).position.y


func _metin(i: int, anahtar: String) -> String:
	if i < 0 or i >= _kutular.size():
		return ""
	var dugum: Control = _kutular[i]["dugum"]
	var etiket := dugum.get_node_or_null("Metin/" + anahtar.capitalize()) as Label
	return etiket.text if etiket != null else ""


func _process(delta: float) -> void:
	if not visible:
		set_process(false)
		return
	if _gecikme > 0.0:
		_gecikme = maxf(_gecikme - delta, 0.0)
		if _gecikme > 0.0:
			return
	if _kutular.is_empty() and _bekleyen.is_empty():
		set_process(false)
		return
	_giris_bekleme = maxf(_giris_bekleme - delta, 0.0)
	if not _bekleyen.is_empty() and _giris_bekleme <= 0.0 and _kutular.size() < GORUNEN_EN_FAZLA:
		_kutu_ekle()
		_giris_bekleme = GIRIS_ARASI
	for i in range(_kutular.size()):
		var k: Dictionary = _kutular[i]
		var dugum: Control = k["dugum"]
		if not is_instance_valid(dugum):
			continue
		match int(k["faz"]):
			FAZ_GIRIS:
				k["t"] = minf(float(k["t"]) + delta / KAYMA, 1.0)
				var t: float = float(k["t"])
				dugum.position.x = (_en if sagdan else -_en) * (1.0 - t)
				dugum.modulate.a = t
				if t >= 1.0:
					k["faz"] = FAZ_BEKLE
					dugum.position.x = 0.0
			FAZ_BEKLE:
				dugum.position.y = move_toward(dugum.position.y, _yuva_y(i), _kayma_hizi() * delta)
				if i == 0:
					_slot0_t += delta
					if _slot0_t >= KALMA:
						k["faz"] = FAZ_CIKIS
						k["t"] = 0.0
			FAZ_CIKIS:
				k["t"] = minf(float(k["t"]) + delta / KAYMA, 1.0)
				var tc: float = float(k["t"])
				dugum.position.y = _yuva_y(i) - _kutu_h * tc
				dugum.modulate.a = 1.0 - tc
	# Çıkışı tamamlanan kutular kaldırılır; kalanlar bir yuva yukarı kayar.
	for i in range(_kutular.size() - 1, -1, -1):
		var k: Dictionary = _kutular[i]
		if int(k["faz"]) == FAZ_CIKIS and float(k["t"]) >= 1.0:
			var dugum: Control = k["dugum"]
			if is_instance_valid(dugum):
				dugum.queue_free()
			_kutular.remove_at(i)
			if i == 0:
				_slot0_t = 0.0


func _kayma_hizi() -> float:
	return (_kutu_h + _aralik) / maxf(KAYMA, 0.01)


func _yuva_y(yuva: int) -> float:
	return float(yuva) * (_kutu_h + _aralik)


func _kutu_ekle() -> void:
	var id: String = _bekleyen.pop_front()
	var olcu: Dictionary = _kutu_olcu()
	var panel := KutuGorseli.new()
	panel.name = "Kutu" + str(_calinan)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.stil = _kutu_stili()
	panel.size = Vector2(_en, float(olcu["h"]))
	add_child(panel)

	var pad: float = float(olcu["pad"])
	var ikon_boy: float = float(olcu["ikon"])
	var baslik_boy: int = int(olcu["baslik_boy"])
	var ad_boy: int = int(olcu["ad_boy"])
	var ara: float = float(olcu["ara"])

	var ikon := Control.new()
	ikon.name = "Ikon"
	ikon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ikon.size = Vector2(ikon_boy, ikon_boy)
	ikon.position = Vector2(pad, (panel.size.y - ikon_boy) * 0.5)
	ikon.draw.connect(func():
		IkonCizim.ciz(ikon, "tik", ikon.size * 0.5, ikon_boy * 0.9, Tema.renk(TAMAM_RENK_ANAHTARI)))
	panel.add_child(ikon)

	var metin := Control.new()
	metin.name = "Metin"
	metin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var x: float = pad + ikon_boy + ara
	metin.position = Vector2(x, pad)
	metin.size = Vector2(maxf(panel.size.x - x - pad, 1.0), panel.size.y - pad * 2.0)
	panel.add_child(metin)

	var baslik := Label.new()
	baslik.name = "Baslik"
	baslik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bs: Dictionary = sigdir(_baslik(id), ArayuzStil.BASLIK_FONTU, baslik_boy, metin.size.x)
	baslik.text = bs["metin"]
	baslik.clip_text = true
	ArayuzStil.yazi(baslik, int(bs["boy"]), true, TAMAM_RENK_ANAHTARI)
	baslik.position = Vector2.ZERO
	baslik.size = Vector2(metin.size.x, baslik.get_minimum_size().y)
	metin.add_child(baslik)

	var ad := Label.new()
	ad.name = "Ad"
	ad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ads: Dictionary = sigdir(tr(Gorevler.ceviri_ad(id)), ArayuzStil.BASLIK_FONTU, ad_boy, metin.size.x)
	ad.text = ads["metin"]
	ad.clip_text = true
	ArayuzStil.yazi(ad, int(ads["boy"]), true, "yazi")
	ad.position = Vector2(0.0, baslik.size.y + pad * 0.2)
	ad.size = Vector2(metin.size.x, ad.get_minimum_size().y)
	metin.add_child(ad)

	panel.position = Vector2(_en if sagdan else -_en, _yuva_y(_kutular.size()))
	panel.modulate.a = 0.0
	_kutu_h = maxf(_kutu_h, panel.size.y)
	_kutular.append({"dugum": panel, "id": id, "faz": FAZ_GIRIS, "t": 0.0})
	Ses.cubuk_tiki(_calinan)
	_calinan += 1
	kutu_belirdi.emit()


# Kutunun üst yazısı: başarımsa "Başarım Açıldı", görevse "Görev Tamam".
func _baslik(id: String) -> String:
	return tr(baslik_anahtari(id))


static func baslik_anahtari(id: String) -> String:
	var tanim: Dictionary = Gorevler.bul(id)
	return "BASARIM_TAMAM" if String(tanim.get("tur", "")) == "basarim" else "GOREV_TAMAM"


# Yazıyı `en` genişliğine sığdırır: önce boyu en çok SIGDIRMA_ALT oranına kadar küçültür, yine sığmazsa
# sonunu "…" ile kırpar. {"metin", "boy"} döndürür. (Bitiş kutuları ve oyun içi bildirim ortak kullanır.)
static func sigdir(metin: String, font: Font, boy: int, en: float) -> Dictionary:
	var sinir: float = maxf(en, 1.0)
	var olcu: float = font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x
	if olcu <= sinir:
		return {"metin": metin, "boy": boy}
	var alt: int = maxi(int(ceil(float(boy) * SIGDIRMA_ALT)), 8)
	var yeni: int = clampi(int(floor(float(boy) * sinir / maxf(olcu, 1.0))), alt, boy)
	if font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, yeni).x <= sinir:
		return {"metin": metin, "boy": yeni}
	var kirpik: String = metin
	while kirpik.length() > 1 and \
			font.get_string_size(kirpik.strip_edges() + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, yeni).x > sinir:
		kirpik = kirpik.left(kirpik.length() - 1)
	return {"metin": kirpik.strip_edges() + "…", "boy": yeni}


func _kutu_olcu() -> Dictionary:
	var pad: float = maxf(kisa_kenar * PAY_ORANI, 6.0)
	var ikon: float = maxf(kisa_kenar * IKON_ORANI, 14.0)
	var baslik_boy: int = maxi(roundi(kisa_kenar * BASLIK_ORANI), 9)
	var ad_boy: int = maxi(roundi(kisa_kenar * AD_ORANI), 11)
	var ara: float = pad * 0.9
	var font: Font = ArayuzStil.BASLIK_FONTU
	var baslik_y: float = font.get_height(baslik_boy)
	var ad_y: float = font.get_height(ad_boy)
	var h: float = pad * 2.0 + baslik_y + ad_y + pad * 0.2
	return {
		"pad": pad, "ikon": ikon, "ara": ara,
		"baslik_boy": baslik_boy, "ad_boy": ad_boy,
		"h": maxf(h, ikon + pad * 2.0),
	}


# Kuyruğun kapladığı yükseklik (iki kutu) — bitiş ekranı yerleşimi bunu üstte boş bırakır.
static func kaplanan_yukseklik(kisa: float) -> float:
	var k: float = maxf(kisa, 200.0)
	var pad: float = maxf(k * PAY_ORANI, 6.0)
	var ikon: float = maxf(k * IKON_ORANI, 14.0)
	var baslik_boy: int = maxi(roundi(k * BASLIK_ORANI), 9)
	var ad_boy: int = maxi(roundi(k * AD_ORANI), 11)
	var font: Font = ArayuzStil.BASLIK_FONTU
	var h: float = pad * 2.0 + font.get_height(baslik_boy) + font.get_height(ad_boy) + pad * 0.2
	h = maxf(h, ikon + pad * 2.0)
	return float(GORUNEN_EN_FAZLA) * (h + maxf(k * ARALIK_ORANI, 4.0))


func _kutu_stili() -> StyleBoxFlat:
	return kutu_stili(kisa_kenar)


# Görev Tamam kutusunun zemini (bitiş kuyruğu ve oyun içi bildirim aynı görünür).
static func kutu_stili(kisa_kenar: float) -> StyleBoxFlat:
	var kutu := StyleBoxFlat.new()
	var zemin: Color = Tema.renk("arka_plan_ic")
	zemin.a = 0.9
	kutu.bg_color = zemin
	var kenar: Color = Tema.renk(TAMAM_RENK_ANAHTARI)
	kutu.border_color = kenar
	kutu.set_border_width_all(maxi(1, roundi(kisa_kenar * 0.0025)))
	kutu.set_corner_radius_all(maxi(6, roundi(kisa_kenar * 0.020)))
	kutu.anti_aliasing = true
	if Tema.parlama:
		kutu.shadow_color = Color(kenar, 0.28)
		kutu.shadow_size = int(maxf(kisa_kenar * 0.012, 4.0))
	return kutu
