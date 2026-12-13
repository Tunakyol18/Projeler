class_name RushECalar
extends Node

# Rush E ses çaları (docs/superpowers/plans/2026-12-13-rush-e-modu.md, Task 5): eşlik + hayalet
# melodi sürekli çalar, ok bloklanınca o perdenin piyano notası çalar. Şarkı saati `ilerle(delta)`
# ile akar (duraklatmada donar), çalan sesin konumuna doğru yumuşakça düzeltilir; böylece kare
# takılması ve çıkış gecikmesi okları şarkıdan kaydırmaz. Oynatıcılar _init'te kurulur, play
# yalnızca ağaçtayken olur (mantık ağaçsız test edilir).

const NOTA_HAVUZU := 16
const SAAT_DUZELTME := 0.1     # Sapmanın her karede kapatılan payı.
const SAAT_ESIGI := 0.04       # Bundan küçük sapma düzeltilmez (konum raporu kaba taneli).
const NOTA_DB := 0.0
const ESLIK_DB := 0.0
const HAYALET_DB := 0.0
const ARKA_DB := -22.0          # Karaoke modu: vurulmayan melodi parçalarının kısık düzeyi.
const ACMA_HIZI := 240.0        # dB/sn: vurunca ses çabuk açılır,
const KAPAMA_HIZI := 70.0       # dB/sn: parça bitince yumuşakça kısılır.
const DILIM_PAYI := 0.06        # Parça bitiminden sonra bu kadar daha açık kalır (sn).

var son_nota := 0       # En son çalınan perde (test için).
var dilim_modu := false # Orijinal şarkı çalar; sesi vuruşla açılıp kısılır.
var hedef_db := ARKA_DB # Dilim modunda şarkının hedef düzeyi.
var _saat := 0.0
var _basladi := false   # Şarkı akışları çalmaya başladı mı.
var _calisiyor := false
var _durdu := false
var _eslik := AudioStreamPlayer.new()
var _hayalet := AudioStreamPlayer.new()
var _notalar: Array[AudioStreamPlayer] = []
var _akimlar: Dictionary = {}
var _en_eski := 0
var _giris := 0.0
var _acik_kalan := 0.0   # Dilim modunda şarkının açık kalacağı süre (sn).
var _db := ARKA_DB


func _init() -> void:
	_eslik.volume_db = ESLIK_DB
	_hayalet.volume_db = HAYALET_DB
	add_child(_eslik)
	add_child(_hayalet)
	for i in NOTA_HAVUZU:
		var oynatici := AudioStreamPlayer.new()
		oynatici.volume_db = NOTA_DB
		add_child(oynatici)
		_notalar.append(oynatici)


# Ses dosyaları üretilmemişse false (menü düğmesi gizlenir).
static func hazir_mi() -> bool:
	return not RushE.sarkilar().is_empty()


func yukle() -> bool:
	if not ResourceLoader.exists(RushE.klasor() + "eslik.ogg") or not FileAccess.file_exists(RushE.klasor() + "harita.json"):
		return false
	_akimlar.clear()  # Şarkı değişince notalar baştan yüklenir.
	dilim_modu = ResourceLoader.exists(RushE.klasor() + "melodi.ogg")  # Karaoke: eşlik + gerçek melodi kaydı.
	if dilim_modu:
		_eslik.stream = load(RushE.klasor() + "eslik.ogg")
		_hayalet.stream = load(RushE.klasor() + "melodi.ogg")
		return _eslik.stream != null and _hayalet.stream != null
	_eslik.stream = load(RushE.klasor() + "eslik.ogg")
	_hayalet.stream = load(RushE.klasor() + "hayalet.ogg")
	return _eslik.stream != null and _hayalet.stream != null


# giris: dilim modunda ilk oktan önceki bölüm (sn); o süre şarkı kendiliğinden açık çalar.
func baslat(giris := 0.0) -> void:
	durdur()
	_giris = giris
	_acik_kalan = 0.0
	hedef_db = ARKA_DB
	_saat = -RushE.ON_BOSLUK
	_calisiyor = true
	_durdu = false
	_basladi = false


func durdur() -> void:
	_calisiyor = false
	_basladi = false
	_eslik.stop()
	_hayalet.stop()
	for oynatici in _notalar:
		oynatici.stop()


func duraklat(b: bool) -> void:
	_durdu = b
	for oynatici in [_eslik, _hayalet] + _notalar:
		oynatici.stream_paused = b


# Şarkı saniyesi: başlamadan önce negatif (ön boşluk).
func saat() -> float:
	return _saat


func ilerle(delta: float) -> void:
	if not _calisiyor or _durdu:
		return
	_saat += delta
	if dilim_modu and _basladi:
		_dilim_ses(delta)
	if not _basladi and _saat >= 0.0:
		_basladi = true
		if dilim_modu:
			_acik_kalan = _giris + DILIM_PAYI
			_db = 0.0
			_hayalet.volume_db = 0.0
		if is_inside_tree() and _eslik.stream != null:
			_eslik.play()
			if _hayalet.stream != null:
				_hayalet.play()
	elif _basladi and _eslik.playing:
		var duyulan := _eslik.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
		if duyulan > 0.05 and absf(duyulan - _saat) > SAAT_ESIGI:
			_saat += (duyulan - _saat) * SAAT_DUZELTME


# Dilim modu: bloklanan okun şarkı parçası açılır (sure sn), sonra yumuşakça kısılır.
func dilim_ac(sure: float) -> void:
	_acik_kalan = maxf(_acik_kalan, sure + DILIM_PAYI)
	hedef_db = 0.0


func _dilim_ses(delta: float) -> void:
	if _acik_kalan > 0.0:
		_acik_kalan -= delta
		hedef_db = 0.0
	else:
		hedef_db = ARKA_DB
	var hiz := ACMA_HIZI if hedef_db > _db else KAPAMA_HIZI
	_db = move_toward(_db, hedef_db, hiz * delta)
	_hayalet.volume_db = _db  # Yalnız melodi kaydı vuruşla açılır; eşlik hep çalar.


func nota_cal(perde: int) -> void:
	son_nota = perde
	var akim := _nota_akimi(perde)
	if akim == null:
		return
	var ses: Node = get_node_or_null("/root/Ses") if is_inside_tree() else null
	if ses != null and not ses.acik:
		return
	var secilen := -1
	for i in _notalar.size():
		if not _notalar[i].playing:
			secilen = i
			break
	if secilen < 0:
		secilen = _en_eski
		_en_eski = (_en_eski + 1) % _notalar.size()
	var oynatici := _notalar[secilen]
	oynatici.stream = akim
	if ses != null:
		oynatici.volume_db = NOTA_DB + linear_to_db(maxf(ses.duzey, 0.0001))
	if is_inside_tree():
		oynatici.play()


func _nota_akimi(perde: int) -> AudioStream:
	if not _akimlar.has(perde):
		var yol := RushE.klasor() + "nota_%d.ogg" % perde
		_akimlar[perde] = load(yol) if ResourceLoader.exists(yol) else null
	return _akimlar[perde]
