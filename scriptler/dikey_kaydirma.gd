class_name DikeyKaydirma
extends RefCounted

# Dikey sürükleme / fiske / lastik yardımcısı (ham dokunma olaylarıyla kullanılır).
# İşaret kuralı: içerik yukarı çıkınca `konum` ARTAR (parmak yukarı = y azalır = konum artar).
# Fiske hızı da aynı kuralla: negatif y hızı (yukarı fiske) konumu artırır.

const ESIK := 0.03          # Parmağın sürükleme sayılması için gereken yol (kısa kenar oranı).
const LASTIK := 0.35        # Uçtan taşan kaymanın uygulanan oranı.
const SURTUNME := 4.0       # 1/sn: fiske hızının sönme katsayısı.
const FISKE_ESIGI := 0.6    # Kısa kenar/sn: bundan yavaş bırakış fiske sayılmaz.
const GERI_DONUS := 12.0    # 1/sn: sınır dışından sınıra yumuşak dönüş hızı.
const DURMA_HIZI := 1.0     # Piksel/sn: bunun altındaki fiske hızı sıfırlanır.
const DONUS_ESIGI := 0.5    # Piksel: sınıra bu kadar kalınca tam oturur (lastik payı sıfırlanır).
const HAREKET_ESIGI := 30.0 # Piksel/sn: bundan yavaş fiske "durmuş" sayılır.
const TASMA_ESIGI := 0.5    # Piksel: bundan az taşma görünmez sayılır.

var konum := 0.0            # Piksel, 0 = en üst.
var en_cok := 0.0           # İçerik boyu - görünen boy (>= 0).
var surukleniyor := false

var _parmakta := false
var _bas_y := 0.0
var _bas_konum := 0.0
var _hiz := 0.0             # Piksel/sn, konum yönünde.


static func lastikli(ham: float, en_cok_: float) -> float:
	if ham < 0.0:
		return ham * LASTIK
	if ham > en_cok_:
		return en_cok_ + (ham - en_cok_) * LASTIK
	return ham


# Sınır dışına taşan miktar (piksel); ekranda lastik payı olarak uygulanır.
static func tasma(konum_: float, en_cok_: float) -> float:
	return konum_ - clampf(konum_, 0.0, maxf(en_cok_, 0.0))


# Liste hareket halinde mi: fiske sürüyor ya da lastik sınıra geri dönüyor.
func hareketli() -> bool:
	return absf(_hiz) > HAREKET_ESIGI or absf(tasma(konum, en_cok)) > TASMA_ESIGI


func basla(y: float) -> void:
	_parmakta = true
	surukleniyor = false
	_bas_y = y
	_bas_konum = konum
	_hiz = 0.0


func hareket(y: float, kisa_kenar: float) -> bool:
	var fark := y - _bas_y
	if not surukleniyor and absf(fark) >= ESIK * kisa_kenar:
		surukleniyor = true
		_bas_y = y  # Eşik yolu yutulur: kaydırma sıçramadan, parmakla 1:1 başlar.
		_bas_konum = konum
		fark = 0.0
	if surukleniyor:
		konum = lastikli(_bas_konum - fark, maxf(en_cok, 0.0))
	return surukleniyor


func birak(hiz_y: float, kisa_kenar: float) -> void:
	_parmakta = false
	if surukleniyor and kisa_kenar > 0.0 and absf(hiz_y) / kisa_kenar >= FISKE_ESIGI:
		_hiz = -hiz_y
	surukleniyor = false


func ilerle(delta: float) -> void:
	if _parmakta:
		return
	var ust := maxf(en_cok, 0.0)
	if konum < 0.0 or konum > ust:
		_hiz = 0.0
		var hedef := 0.0 if konum < 0.0 else ust
		konum += (hedef - konum) * (1.0 - exp(-GERI_DONUS * delta))
		if absf(hedef - konum) < DONUS_ESIGI:
			konum = hedef  # Tam otur: lastik payı sıfırlansın.
		return
	if _hiz == 0.0:
		return
	konum += _hiz * delta
	_hiz *= exp(-SURTUNME * delta)
	if konum <= 0.0 or konum >= ust:
		konum = clampf(konum, 0.0, ust)
		_hiz = 0.0
	elif absf(_hiz) < DURMA_HIZI:
		_hiz = 0.0
