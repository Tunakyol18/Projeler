extends Node2D

# Ritim denemesi: vuruş anının "hissi" (kullanıcı 2026-12-11: "efekt geri dönüşleri eksik").
# Oksuz modda ok kırılmadığı için ana oyunun blok efektleri hiç tetiklenmiyordu. Burada:
# - isabette kıvılcım + kalkan skinine özel darbe + kalkan parlaması (yargıya göre büyüklük),
# - ıska/koptuda kalkan çizgisinde kısa kırmızımsı titreme,
# - uzun nota tutulurken her vuruşta değme noktasından kıvılcım, TUTTU'da merkezden halka,
# - kombo sayacı (zıplar; 25/50/100'de kutlama), her vuruşta çekirdekten nabız halkası,
# - vuruş sesi: tonsuz, yumuşak bir bas "tump" (kullanıcı: osu!'nun "tss çss" sesleri rahatsız
#   ediyordu; şarkıyla çakışmayan bir bas). Kodla üretilir; dosya yok.
# Renkler temadan, boyutlar kısa kenardan. Oynanışı etkilemez.

const MUKEMMEL_KIVILCIM := 1.0      # Tema kıvılcım sayısının katı.
const IYI_KIVILCIM := 0.5
const KIVILCIM_HIZ := [0.5, 1.2]    # Kısa kenar / sn.
const KIVILCIM_OMUR := [0.16, 0.3]
const KIVILCIM_YAYILMA := 1.0       # Dış yönün ± bu kadar radyanı.
const TUTMA_KIVILCIM := 3           # Tutarken her vuruşta saçılan kıvılcım.
const DARBE_OLCEK := {"MÜKEMMEL": 1.1, "İYİ": 0.7}
const HATA_SURESI := 0.22           # Iska/koptu titremesinin süresi (sn).
const HATA_TITREME := 0.012         # Titreme genliği (kısa kenar oranı).
const HATA_KALINLIK_ORANI := 0.02
const NABIZ_SURESI := 0.32          # Vuruş halkasının ömrü (sn).
const NABIZ_ALFA := 0.22
const NABIZ_KALINLIK_ORANI := 0.004
const KOMBO_YUKSEKLIK_ORANI := 0.36 # Kombo yazısının merkezden yukarı uzaklığı (kısa kenar oranı).
const KOMBO_BOYU_ORANI := 0.05
const KOMBO_EN_AZ := 3              # Bundan küçük kombo gösterilmez.
const KOMBO_ZIPLAMA := 0.12         # Zıplama süresi (sn).
const KOMBO_ZIPLAMA_OLCEK := 1.35
const KOMBO_KUTLAMA := [25, 50, 100]
const KUTLAMA_SURESI := 0.6
const KUTLAMA_OLCEK := 1.8
# Bas vuruş sesi: perdesi düşen sinüs + tablet hoparlöründe duyulsun diye ikinci harmonik.
const BAS_SURE := 0.2               # sn
const BAS_FREKANS := [120.0, 62.0]  # Hz: başlangıç → bitiş.
const BAS_HARMONIK := 0.35
const BAS_SONUM := 18.0             # Genlik e^(-t × bu) ile söner.
const BAS_ORNEKLEME := 44100
const BAS_DUZEY := {"MÜKEMMEL": -6.0, "İYİ": -10.0, "ERKEN": -16.0, "TUTTU": -6.0}  # dB
const BAS_OYNATICI := 4

var kombo := 0
var _oyun: Node
var _yay: Node
var _saat: Callable
var _vuruslar := PackedFloat64Array()
var _vurus_sira := 0
var _son_nabiz := -100.0
var _hata_yon := -1
var _hata_zamani := -100.0
var _kombo_zamani := -100.0
var _kutlama_zamani := -100.0
var _oynaticilar: Array[AudioStreamPlayer] = []
var _siradaki_oynatici := 0
var _rng := RandomNumberGenerator.new()


func kur(oyun: Node, yay: Node, saat: Callable, vuruslar: PackedFloat64Array) -> void:
	_oyun = oyun
	_yay = yay
	_saat = saat
	_vuruslar = vuruslar
	z_index = 99
	yay.yargi_verildi.connect(_yargi)
	var ses := bas_sesi()
	for i in BAS_OYNATICI:
		var o := AudioStreamPlayer.new()
		o.stream = ses
		add_child(o)
		_oynaticilar.append(o)


# Kombo kuralı: isabet (erken dahil, yumuşak) ve TUTTU artırır; ıska, geç ve KOPTU sıfırlar.
static func kombo_guncelle(onceki: int, sonuc: String) -> int:
	match sonuc:
		"MÜKEMMEL", "İYİ", "ERKEN", "TUTTU":
			return onceki + 1
		"ISKA", "GEÇ", "KOPTU":
			return 0
	return onceki


static func bas_sesi() -> AudioStreamWAV:
	var n := int(BAS_SURE * BAS_ORNEKLEME)
	var veri := PackedByteArray()
	veri.resize(n * 2)
	var faz := 0.0
	for i in n:
		var t := float(i) / BAS_ORNEKLEME
		var f := lerpf(BAS_FREKANS[0], BAS_FREKANS[1], t / BAS_SURE)
		faz += TAU * f / BAS_ORNEKLEME
		var atak := minf(t / 0.003, 1.0)  # Tık olmasın diye 3 ms yumuşak başlangıç.
		var x := (sin(faz) + BAS_HARMONIK * sin(2.0 * faz)) * atak * exp(-t * BAS_SONUM)
		veri.encode_s16(i * 2, int(tanh(x * 1.2) * 30000.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = BAS_ORNEKLEME
	wav.stereo = false
	wav.data = veri
	return wav


func _yargi(sonuc: String, yon: int) -> void:
	var onceki := kombo
	kombo = kombo_guncelle(kombo, sonuc)
	var simdi: float = _saat.call()
	if kombo > onceki:
		_kombo_zamani = simdi
		if kombo in KOMBO_KUTLAMA:
			_kutlama_zamani = simdi
			_halka(_oyun.arena.merkez)
	if BAS_DUZEY.has(sonuc):
		_cal(float(BAS_DUZEY[sonuc]))
	var arena: Arena = _oyun.arena
	var aci := Yon.aci(yon)
	var nokta := arena.merkez + Vector2.from_angle(aci) * arena.kalkan_yaricapi
	match sonuc:
		"MÜKEMMEL", "İYİ":
			var kat: float = MUKEMMEL_KIVILCIM if sonuc == "MÜKEMMEL" else IYI_KIVILCIM
			_kivilcim(nokta, aci, maxi(2, int(round(Tema.efekt("kivilcim") * kat))))
			# Ana oyunun kalkan skinine özel darbe imzası (efektler.gd, yalnız görüntü).
			_oyun.efektler._kalkan_darbesi(nokta, aci, arena.kisa_kenar, Kayit.kalkan_skin,
				float(DARBE_OLCEK[sonuc]))
			_oyun.kalkan.parla()
		"ERKEN":
			_oyun.kalkan.parla()
		"TUTTU":
			_halka(arena.merkez)
			_oyun.kalkan.parla()
		"ISKA", "KOPTU", "GEÇ":
			_hata_yon = yon
			_hata_zamani = simdi


func _cal(db: float) -> void:
	if not Ses.acik or _oynaticilar.is_empty():
		return
	var o := _oynaticilar[_siradaki_oynatici]
	_siradaki_oynatici = (_siradaki_oynatici + 1) % _oynaticilar.size()
	o.volume_db = db + linear_to_db(maxf(Ses.duzey, 0.001))
	o.play()


func _kivilcim(nokta: Vector2, aci: float, adet: int) -> void:
	var ef: Node2D = _oyun.efektler
	var kk: float = _oyun.arena.kisa_kenar
	ef._kisa_kenar = kk
	var renkler: Array[String] = ["vurgu", "kalkan", "yazi"]
	for i in adet:
		var a := aci + _rng.randf_range(-KIVILCIM_YAYILMA, KIVILCIM_YAYILMA)
		ef.kivilcimlar.append({
			"konum": nokta,
			"hiz": Vector2.from_angle(a) * kk * _rng.randf_range(KIVILCIM_HIZ[0], KIVILCIM_HIZ[1]),
			"yas": 0.0,
			"omur": _rng.randf_range(KIVILCIM_OMUR[0], KIVILCIM_OMUR[1]),
			"renk": renkler[i % renkler.size()],
			"kalinlik": 1.0,
		})
	ef.queue_redraw()


func _halka(merkez: Vector2) -> void:
	var ef: Node2D = _oyun.efektler
	var kk: float = _oyun.arena.kisa_kenar
	ef._kisa_kenar = kk
	ef.halkalar.append({
		"konum": merkez, "yas": 0.0, "omur": 0.5,
		"bas_r": kk * 0.04, "son_r": kk * 0.26, "bas_aci": 0.0, "son_aci": TAU,
		"renk": "vurgu", "hale_renk": "vurgu", "kalinlik": 0.011,
	})
	_kivilcim_cember(merkez, 14)
	ef.queue_redraw()


func _kivilcim_cember(merkez: Vector2, adet: int) -> void:
	for i in adet:
		_kivilcim(merkez, TAU * float(i) / float(adet), 1)


func _process(_delta: float) -> void:
	if _oyun == null or _oyun.arena == null:
		return
	var simdi: float = _saat.call()
	# Vuruş: nabız halkası; uzun nota tutuluyorsa değme noktasından kıvılcım.
	var yeni_vurus := false
	while _vurus_sira < _vuruslar.size() and _vuruslar[_vurus_sira] <= simdi:
		_vurus_sira += 1
		yeni_vurus = true
	if yeni_vurus and simdi - _vuruslar[_vurus_sira - 1] < 0.1:
		_son_nabiz = simdi
		var tut_yon: int = _yay.tutulan_yon()
		if tut_yon >= 0:
			var arena: Arena = _oyun.arena
			# Kıvrık tutmada kıvılcım yolun şimdiki açısından çıkar (düz tutmada yön açısı).
			var aci: float = _yay.tutulan_aci()
			if is_nan(aci):
				aci = Yon.aci(tut_yon)
			_kivilcim(arena.merkez + Vector2.from_angle(aci) * arena.kalkan_yaricapi, aci, TUTMA_KIVILCIM)
			_oyun.kalkan.parla()
	queue_redraw()


func _draw() -> void:
	if _oyun == null or _oyun.arena == null:
		return
	var arena: Arena = _oyun.arena
	var kk := arena.kisa_kenar
	var simdi: float = _saat.call()
	# Nabız: çekirdekten kalkana doğru açılıp sönen ince halka.
	var n := (simdi - _son_nabiz) / NABIZ_SURESI
	if n >= 0.0 and n < 1.0:
		var r := lerpf(arena.kalp_yaricapi, arena.kalkan_yaricapi, 1.0 - (1.0 - n) * (1.0 - n))
		var c := Tema.renk("kalkan")
		c.a = NABIZ_ALFA * (1.0 - n)
		draw_arc(arena.merkez, r, 0.0, TAU, 48, c, kk * NABIZ_KALINLIK_ORANI, true)
	# Iska/koptu: kalkan çizgisinde o yönde titreyen kırmızımsı yay.
	var h := (simdi - _hata_zamani) / HATA_SURESI
	if _hata_yon >= 0 and h >= 0.0 and h < 1.0:
		var aci := Yon.aci(_hata_yon)
		var titreme := Vector2.from_angle(aci + PI * 0.5) * sin(h * 40.0) * kk * HATA_TITREME * (1.0 - h)
		var c := Tema.renk("kalp")
		c.a = 1.0 - h
		var yarim := deg_to_rad(35.0)
		draw_arc(arena.merkez + titreme, arena.kalkan_yaricapi, aci - yarim, aci + yarim, 20, c,
			kk * HATA_KALINLIK_ORANI, true)
	# Kombo.
	if kombo >= KOMBO_EN_AZ:
		var olcek := 1.0
		var z := (simdi - _kombo_zamani) / KOMBO_ZIPLAMA
		if z >= 0.0 and z < 1.0:
			olcek = lerpf(KOMBO_ZIPLAMA_OLCEK, 1.0, z)
		var k := (simdi - _kutlama_zamani) / KUTLAMA_SURESI
		var renk := Tema.renk("yazi")
		if k >= 0.0 and k < 1.0:
			olcek = maxf(olcek, lerpf(KUTLAMA_OLCEK, 1.0, k))
			renk = Tema.renk("vurgu")
		var metin := "×%d" % kombo
		var boy := int(kk * KOMBO_BOYU_ORANI * olcek)
		var font := ThemeDB.fallback_font
		var genislik := font.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x
		draw_string(font, arena.merkez + Vector2(-genislik * 0.5, -kk * KOMBO_YUKSEKLIK_ORANI), metin,
			HORIZONTAL_ALIGNMENT_LEFT, -1, boy, renk)
