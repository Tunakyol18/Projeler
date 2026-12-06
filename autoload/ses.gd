extends Node

# Ses efektleri. Konumsal olmayan küçük bir oynatıcı havuzu kullanır; böylece art arda
# gelen sesler birbirini kesmez. Hepsi doluysa en eski çalan kesilir.

const HAVUZ_BOYUTU := 4

# Ayrı halka sesi dosyası yok: blok sesi farklı perdelerle kullanılıyor.
const SESLER := {
	"blok": { "dosya": "res://sesler/blok.wav", "perde": 1.0 },
	"olum": { "dosya": "res://sesler/olum.wav", "perde": 1.0 },
	"halka": { "dosya": "res://sesler/blok.wav", "perde": 0.6 },
	"halka_kazan": { "dosya": "res://sesler/blok.wav", "perde": 1.5 },
	"tik": { "dosya": "res://sesler/tik.wav", "perde": 1.0 },
	"cifte_ac": { "dosya": "res://sesler/blok.wav", "perde": 1.25 },
	"duyuru_a": { "dosya": "res://sesler/tik.wav", "perde": 0.8 },
	"duyuru_b": { "dosya": "res://sesler/tik.wav", "perde": 1.6 },
}

var _oynaticilar: Array[AudioStreamPlayer] = []
var _akislar := {}
var _en_eski := 0


func _ready() -> void:
	for i in HAVUZ_BOYUTU:
		var oynatici := AudioStreamPlayer.new()
		add_child(oynatici)
		_oynaticilar.append(oynatici)
	for ad in SESLER:
		_akislar[ad] = load(SESLER[ad]["dosya"])


func cal(ad: String) -> void:
	if not _akislar.has(ad) or _oynaticilar.is_empty():
		return
	var caliyor: Array[bool] = []
	for oynatici in _oynaticilar:
		caliyor.append(oynatici.playing)
	var secilen := oynatici_sec(caliyor, _en_eski)
	if caliyor[secilen]:
		_en_eski = (_en_eski + 1) % _oynaticilar.size()
	var oynatici := _oynaticilar[secilen]
	oynatici.stream = _akislar[ad]
	oynatici.pitch_scale = SESLER[ad]["perde"]
	oynatici.play()


# İlk boştaki oynatıcı; hepsi çalıyorsa en eskisi.
static func oynatici_sec(caliyor: Array, en_eski: int) -> int:
	for i in caliyor.size():
		if not caliyor[i]:
			return i
	return en_eski
