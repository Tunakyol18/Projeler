extends TestTemel

# Ritim modu denemesi (deneme/ritim/) testleri.
#   godot --headless --path . --script res://testler/calistir.gd -- test_ritim
# Sentetik sinyaller testin içinde üretilir; dosya gerekmez.

const VB_YOL := "res://deneme/ritim/vurus_bulucu.gd"
const RH_YOL := "res://deneme/ritim/ritim_haritasi.gd"
const RA_YOL := "res://deneme/ritim/ritim_akisi.gd"
const HIZ := 22050          # vurus_bulucu çıktı hızı
const TOLERANS := 0.05      # vuruş zamanı eşleşme penceresi (sn)


# --- yardımcılar ---

# Test için elle ilerletilen şarkı saati.
class SahteSaat:
	var an := 0.0

	func oku() -> float:
		return an


func _betik(yol: String) -> Object:
	if not ResourceLoader.exists(yol):
		dogrula(false, "Script bulunamadı: " + yol)
		return null
	return load(yol)


func _vb() -> Object:
	return _betik(VB_YOL)


func _rh() -> Object:
	return _betik(RH_YOL)


func _ra() -> Object:
	return _betik(RA_YOL)


# Sentetik davul: her vuruşta kick (60 Hz), yarım vuruşun ortasında hi-hat.
func _davul(bpm: float, sure: float) -> PackedFloat32Array:
	var n := int(round(sure * HIZ))
	var x := PackedFloat32Array()
	x.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 424242
	var periyot := 60.0 / bpm
	var t := 0.5
	while t < sure - 0.3:
		_kick_ekle(x, t)
		_hat_ekle(x, t + periyot * 0.5, rng)
		t += periyot
	return x


func _kick_ekle(x: PackedFloat32Array, t: float) -> void:
	var i0 := int(round(t * HIZ))
	var n := int(round(0.12 * HIZ))
	for i in n:
		var j := i0 + i
		if j < 0 or j >= x.size():
			continue
		var z := float(i) / HIZ
		x[j] += 0.8 * sin(TAU * 60.0 * z) * exp(-z / 0.03)


func _hat_ekle(x: PackedFloat32Array, t: float, rng: RandomNumberGenerator) -> void:
	var i0 := int(round(t * HIZ))
	var n := int(round(0.03 * HIZ))
	var onceki := 0.0
	for i in n:
		var j := i0 + i
		var g := rng.randf_range(-1.0, 1.0) * 0.3
		var f := g - onceki
		onceki = g
		if j < 0 or j >= x.size():
			continue
		var z := float(i) / HIZ
		x[j] += f * 0.5 * exp(-z / 0.01)


func _kick_zamanlari(bpm: float, sure: float) -> Array[float]:
	var out: Array[float] = []
	var periyot := 60.0 / bpm
	var t := 0.5
	while t < sure - 0.3:
		out.append(t)
		t += periyot
	return out


func _hat_zamanlari(bpm: float, sure: float) -> Array[float]:
	var out: Array[float] = []
	var periyot := 60.0 / bpm
	var t := 0.5 + periyot * 0.5
	while t < sure - 0.3:
		out.append(t)
		t += periyot
	return out


# Döner: [geri çağırma, kesinlik].
func _eslesme(bulunan: Array, beklenen: Array, tolerans: float) -> Array:
	var eslenen := {}
	var eslesti := 0
	for b in bulunan:
		for k in range(beklenen.size()):
			if eslenen.has(k):
				continue
			if absf(float(b) - float(beklenen[k])) <= tolerans:
				eslenen[k] = true
				eslesti += 1
				break
	var geri := float(eslesti) / float(maxi(beklenen.size(), 1))
	var kesin := float(eslesti) / float(maxi(bulunan.size(), 1))
	return [geri, kesin]


func _bir_ogg_bul(dizin: String) -> String:
	var d := DirAccess.open(dizin)
	if d == null:
		return ""
	for f in d.get_files():
		if f.ends_with(".ogg"):
			return dizin.path_join(f)
	for alt in d.get_directories():
		var r := _bir_ogg_bul(dizin.path_join(alt))
		if r != "":
			return r
	return ""


# --- Görev 1: vuruş bulucu ---

func test_bas_vuruslari_bulunur() -> void:
	var vb := _vb()
	if vb == null:
		return
	var vuruslar: Array = vb.vuruslari_bul(_davul(120.0, 20.0), HIZ)
	var bulunan: Array = []
	for v in vuruslar:
		if int(v["bant"]) == 0:
			bulunan.append(float(v["zaman"]))
	var o := _eslesme(bulunan, _kick_zamanlari(120.0, 20.0), TOLERANS)
	dogrula(o[0] >= 0.9, "bas vuruşlarının %%90'ı bulunmalı (bulunan %.2f)" % o[0])
	dogrula(o[1] >= 0.9, "bas vuruşlarının %%90'ı gerçek olmalı (kesinlik %.2f)" % o[1])


func test_tiz_vuruslari_offbeatte() -> void:
	var vb := _vb()
	if vb == null:
		return
	var vuruslar: Array = vb.vuruslari_bul(_davul(120.0, 20.0), HIZ)
	var bulunan: Array = []
	for v in vuruslar:
		if int(v["bant"]) == 2:
			bulunan.append(float(v["zaman"]))
	var o := _eslesme(bulunan, _hat_zamanlari(120.0, 20.0), TOLERANS)
	dogrula(o[0] >= 0.9, "tiz vuruşlarının %%90'ı bulunmalı (bulunan %.2f)" % o[0])
	dogrula(o[1] >= 0.9, "tiz vuruşlarının %%90'ı gerçek olmalı (kesinlik %.2f)" % o[1])


func test_tempo_120() -> void:
	var vb := _vb()
	if vb == null:
		return
	var vuruslar: Array = vb.vuruslari_bul(_davul(120.0, 20.0), HIZ)
	var tempo: Dictionary = vb.tempo_bul(vuruslar)
	var bpm := float(tempo["bpm"])
	dogrula(bpm >= 118.0 and bpm <= 122.0, "tempo ~120 olmalı (%.1f)" % bpm)


func test_tempo_95() -> void:
	var vb := _vb()
	if vb == null:
		return
	var vuruslar: Array = vb.vuruslari_bul(_davul(95.0, 20.0), HIZ)
	var tempo: Dictionary = vb.tempo_bul(vuruslar)
	var bpm := float(tempo["bpm"])
	dogrula(bpm >= 93.0 and bpm <= 97.0, "tempo ~95 olmalı (%.1f)" % bpm)


# Tempo 10 ms'lik zarf adımına kilitlenmemeli: 132 BPM 133,3'e, 89 BPM 89,6'ya düşmemeli
# (uzun şarkıda ızgara kayar, oklar yanlış yere "düzeltilir").
func test_tempo_hassas_132_ve_89() -> void:
	var vb := _vb()
	if vb == null:
		return
	for hedef in [132.0, 89.0]:
		var vuruslar: Array = vb.vuruslari_bul(_davul(hedef, 30.0), HIZ)
		var bpm := float(vb.tempo_bul(vuruslar)["bpm"])
		dogrula(absf(bpm - hedef) <= 0.2, "tempo %.1f olmalı (%.2f)" % [hedef, bpm])
		dogrula(float(vb.tempo_bul(vuruslar)["guven"]) >= VurusBulucu.IZGARA_GUVEN, "net davulda tempo güvenilir olmalı")


# Güvensiz tempoda (ör. reggaeton) ızgara uygulanmaz; güvenlide uygulanır.
func test_izgara_guvensiz_tempoda_dokunmaz() -> void:
	var vuruslar: Array[Dictionary] = [{ "zaman": 1.03, "bant": 0, "guc": 1.0 }]
	var dusuk := VurusBulucu.izgara_uygula(vuruslar, { "bpm": 120.0, "faz": 0.5, "guven": 0.1 })
	dogrula(is_equal_approx(float(dusuk[0]["zaman"]), 1.03), "güvensiz tempoda vuruş yerinde kalmalı")
	var yuksek := VurusBulucu.izgara_uygula(vuruslar, { "bpm": 120.0, "faz": 0.5, "guven": 0.9 })
	dogrula(is_equal_approx(float(yuksek[0]["zaman"]), 1.0), "güvenli tempoda ızgaraya oturmalı")


func test_izgara_kaymis_vurusu_duzeltir() -> void:
	var vb := _vb()
	if vb == null:
		return
	var giris: Array[Dictionary] = [
		{"zaman": 1.03, "bant": 0, "guc": 0.5},
		{"zaman": 1.27, "bant": 0, "guc": 0.5},
		{"zaman": 1.40, "bant": 0, "guc": 0.5},
	]
	var cikti: Array = vb.izgaraya_oturt(giris, 120.0, 0.5)
	dogrula(cikti.size() == 3, "üç vuruş da dönmeli (%d)" % cikti.size())
	if cikti.size() != 3:
		return
	dogrula(absf(float(cikti[0]["zaman"]) - 1.0) <= 0.001, "1.03 → 1.0 olmalı (%.3f)" % float(cikti[0]["zaman"]))
	dogrula(absf(float(cikti[1]["zaman"]) - 1.25) <= 0.001, "1.27 → 1.25 olmalı (%.3f)" % float(cikti[1]["zaman"]))
	dogrula(absf(float(cikti[2]["zaman"]) - 1.40) <= 0.001, "1.40 yerinde kalmalı (%.3f)" % float(cikti[2]["zaman"]))


func test_sessizlik_vurus_vermez() -> void:
	var vb := _vb()
	if vb == null:
		return
	var x := PackedFloat32Array()
	x.resize(int(5.0 * HIZ))
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	for i in x.size():
		x[i] = rng.randf_range(-0.001, 0.001)
	var vuruslar: Array = vb.vuruslari_bul(x, HIZ)
	dogrula(vuruslar.is_empty(), "sessizlikte vuruş bulunmamalı (%d bulundu)" % vuruslar.size())


func test_pcm_coz_ogg() -> void:
	var vb := _vb()
	if vb == null:
		return
	var yol := _bir_ogg_bul("res://sesler")
	if yol == "":
		dogrula(false, "res://sesler altında .ogg bulunamadı")
		return
	var ses = vb.dosya_yukle(yol)
	if ses == null:
		dogrula(false, "dosya_yukle null döndü: " + yol)
		return
	var cozum: Dictionary = vb.pcm_coz(ses)
	dogrula(int(cozum["hiz"]) == HIZ, "hiz 22050 olmalı (%d)" % int(cozum["hiz"]))
	var ornekler: PackedFloat32Array = cozum["ornekler"]
	var beklenen: float = ses.get_length() * HIZ
	dogrula(ornekler.size() > 0, "çözülen örnek olmalı")
	dogrula(absf(ornekler.size() - beklenen) <= beklenen * 0.02,
		"örnek sayısı beklenene yakın olmalı (%d ~ %.0f)" % [ornekler.size(), beklenen])


func test_pcm_coz_dongulu_akis_biter() -> void:
	var vb := _vb()
	if vb == null:
		return
	var yol := _bir_ogg_bul("res://sesler")
	if yol == "":
		dogrula(false, "res://sesler altında .ogg bulunamadı")
		return
	var ses = vb.dosya_yukle(yol)
	if ses == null:
		dogrula(false, "dosya_yukle null döndü: " + yol)
		return
	ses.loop = true
	var uzunluk: float = ses.get_length()
	var cozum: Dictionary = vb.pcm_coz(ses)
	var ornekler: PackedFloat32Array = cozum["ornekler"]
	var beklenen: float = uzunluk * HIZ
	dogrula(ornekler.size() > 0, "döngülü akış da çözülmeli")
	dogrula(absf(ornekler.size() - beklenen) <= beklenen * 0.02,
		"döngülü akışta uzunluk beklenene yakın olmalı (%d ~ %.0f)" % [ornekler.size(), beklenen])
	dogrula(ses.loop == false, "pcm_coz akışın döngüsünü kapatmalı")


# --- Görev 2: harita (vuruşlar → yönlü oklar) ---

func test_harita_asgari_bosluk() -> void:
	var rh := _rh()
	if rh == null:
		return
	var vuruslar: Array[Dictionary] = []
	var t := 1.0
	var i := 0
	while t < 20.0:
		vuruslar.append({"zaman": t, "bant": i % 3, "guc": 0.3 + 0.7 * float(i % 7) / 7.0})
		t += 0.1
		i += 1
	var harita: Array = rh.olustur(vuruslar, rh.ORTA)
	dogrula(harita.size() > 3, "sık vuruşlardan ok çıkmalı (%d)" % harita.size())
	for k in range(1, harita.size()):
		var fark := float(harita[k]["zaman"]) - float(harita[k - 1]["zaman"])
		var ters: bool = int(harita[k]["yon"]) == Yon.ters(int(harita[k - 1]["yon"]))
		var gereken := 0.35 if ters else 0.25
		dogrula(fark >= gereken - 0.0001, "ardışık oklar arası en az %.2f olmalı (%.3f)" % [gereken, fark])


func test_harita_zorluk_sayisi() -> void:
	var rh := _rh()
	if rh == null:
		return
	var vuruslar: Array[Dictionary] = []
	for i in 100:
		vuruslar.append({"zaman": 1.0 + i * 0.5, "bant": 0, "guc": 0.01 + 0.99 * float(i) / 99.0})
	var kolay: Array = rh.olustur(vuruslar, rh.KOLAY)
	var orta: Array = rh.olustur(vuruslar, rh.ORTA)
	var zor: Array = rh.olustur(vuruslar, rh.ZOR)
	dogrula(kolay.size() < orta.size(), "KOLAY (%d) < ORTA (%d) olmalı" % [kolay.size(), orta.size()])
	dogrula(orta.size() < zor.size(), "ORTA (%d) < ZOR (%d) olmalı" % [orta.size(), zor.size()])


func test_harita_ayni_yon_en_cok_3() -> void:
	var rh := _rh()
	if rh == null:
		return
	var vuruslar: Array[Dictionary] = []
	var t := 1.0
	while t < 30.0:
		vuruslar.append({"zaman": t, "bant": 0, "guc": 0.8})
		t += 0.26
	var harita: Array = rh.olustur(vuruslar, rh.ZOR)
	dogrula(harita.size() > 10, "uzun dizi haritaya dönüşmeli (%d)" % harita.size())
	var ardisik := 1
	for k in range(1, harita.size()):
		if int(harita[k]["yon"]) == int(harita[k - 1]["yon"]):
			ardisik += 1
		else:
			ardisik = 1
		dogrula(ardisik <= 3, "%d. okta 4 ardışık aynı yön var" % k)


func test_harita_ayni_tohum_ayni() -> void:
	var rh := _rh()
	if rh == null:
		return
	var vuruslar: Array[Dictionary] = []
	var t := 1.0
	var i := 0
	while t < 20.0:
		vuruslar.append({"zaman": t, "bant": i % 3, "guc": 0.2 + 0.8 * float((i * 37) % 11) / 11.0})
		t += 0.17
		i += 1
	var a: Array = rh.olustur(vuruslar, rh.ORTA, 7)
	var b: Array = rh.olustur(vuruslar, rh.ORTA, 7)
	dogrula(a.size() == b.size(), "aynı tohum aynı sayıda ok vermeli (%d / %d)" % [a.size(), b.size()])
	for k in range(mini(a.size(), b.size())):
		dogrula(absf(float(a[k]["zaman"]) - float(b[k]["zaman"])) <= 0.0001 and int(a[k]["yon"]) == int(b[k]["yon"]),
			"%d. ok iki çağrıda aynı olmalı" % k)


func test_harita_bos_girdi() -> void:
	var rh := _rh()
	if rh == null:
		return
	var harita: Array = rh.olustur([] as Array[Dictionary], rh.ORTA)
	dogrula(harita.is_empty(), "boş girdi boş harita vermeli (%d)" % harita.size())


func test_harita_sik_bas_dusmez() -> void:
	var rh := _rh()
	if rh == null:
		return
	var vuruslar: Array[Dictionary] = []
	var t := 1.0
	while t < 20.0:
		vuruslar.append({"zaman": t, "bant": 0, "guc": 0.95})
		t += 0.26
	var harita: Array = rh.olustur(vuruslar, rh.ZOR)
	var oran := float(harita.size()) / float(vuruslar.size())
	dogrula(oran >= 0.9, "sık bas vuruşlarının %%90'ı haritada olmalı (%.2f)" % oran)


# --- Görev 3: ritim akışı (koreografi olaylarını ses saatine bağlar) ---

func _ok_olayi(zaman: float, yon: int, varis: float = 1.0) -> Dictionary:
	return {
		"tur": "ok", "zaman": zaman, "varis": varis, "yon": yon, "yol": OkYolu.DUZ,
		"sapma": 0.0, "isirik": false, "cift": -1, "yalanci": false, "aldatmaca": false,
		"pingpong_ses": "", "bolum": 0, "saldiri": "YAGMUR",
	}


# Akışı varış anına kadar çalıştırır; döner: [gönderim saati, sure].
func _olayi_bekle(akis: Object, saat: SahteSaat, bitis: float, adim: float) -> Array:
	while saat.an <= bitis:
		var olaylar: Array = akis.ilerle(adim, saat.an)
		if not olaylar.is_empty():
			return [saat.an, float(olaylar[0]["sure"])]
		saat.an += adim
	return [-1.0, 0.0]


func test_akis_ok_varis_vurusa_denk() -> void:
	var ra := _ra()
	if ra == null:
		return
	var saat := SahteSaat.new()
	var varis := 1.0
	var olaylar: Array[Dictionary] = [_ok_olayi(3.0, Yon.SAG, varis)]
	var akis = ra.new(olaylar, saat.oku, func() -> float: return varis)
	var o := _olayi_bekle(akis, saat, 3.0, 1.0 / 60.0)
	dogrula(o[0] >= 0.0, "olay gelmeli")
	if o[0] < 0.0:
		return
	var varis_ani: float = float(o[0]) + 0.3 + varis * float(o[1])
	dogrula(absf(varis_ani - 3.0) <= 0.001, "ok vuruş anında varmalı (%.4f, olması gereken 3.0)" % varis_ani)


func test_akis_gec_kare_varis_kaymaz() -> void:
	var ra := _ra()
	if ra == null:
		return
	var saat := SahteSaat.new()
	var olaylar: Array[Dictionary] = [_ok_olayi(3.0, Yon.SAG, 1.0)]
	var akis = ra.new(olaylar, saat.oku, func() -> float: return 1.0)
	saat.an = 1.65
	dogrula(akis.ilerle(0.1, saat.an).is_empty(), "1,65'te henüz olay olmamalı")
	saat.an = 1.75  # Geç kare: tek adımda sıçradı.
	var gelen: Array = akis.ilerle(0.1, saat.an)
	dogrula(gelen.size() == 1, "geç karede de olay gelmeli (%d)" % gelen.size())
	if gelen.is_empty():
		return
	var varis_ani: float = saat.an + 0.3 + 1.0 * float(gelen[0]["sure"])
	dogrula(absf(varis_ani - 3.0) <= 0.001, "geç karede varış kaymamalı (%.4f)" % varis_ani)


func test_akis_ayni_karede_iki_ok() -> void:
	var ra := _ra()
	if ra == null:
		return
	var saat := SahteSaat.new()
	var olaylar: Array[Dictionary] = [
		_ok_olayi(3.0, Yon.SAG),
		_ok_olayi(3.05, Yon.YUKARI),
	]
	var akis = ra.new(olaylar, saat.oku, func() -> float: return 1.0)
	saat.an = 1.80
	var gelen: Array = akis.ilerle(1.0 / 60.0, saat.an)
	dogrula(gelen.size() == 2, "aynı karede iki olay gelmeli (%d)" % gelen.size())
	if gelen.size() != 2:
		return
	for o in gelen:
		var varis_ani: float = saat.an + 0.3 + 1.0 * float(o["sure"])
		var beklenen := 3.0 if int(o["yon"]) == Yon.SAG else 3.05
		dogrula(absf(varis_ani - beklenen) <= 0.001, "her ok kendi vuruşunda varmalı (%.4f ~ %.2f)" % [varis_ani, beklenen])


func test_akis_bitti() -> void:
	var ra := _ra()
	if ra == null:
		return
	var saat := SahteSaat.new()
	var olaylar: Array[Dictionary] = [_ok_olayi(1.0, Yon.SOL)]
	var akis = ra.new(olaylar, saat.oku, func() -> float: return 1.0)
	dogrula(not akis.bitti(), "başta bitmiş olmamalı")
	saat.an = 0.5
	var gelen: Array = akis.ilerle(1.0 / 60.0, saat.an)
	dogrula(gelen.size() == 1, "olay gelmeli (%d)" % gelen.size())
	dogrula(akis.bitti(), "son olaydan sonra bitti() true olmalı")
	saat.an = 2.0
	dogrula(akis.ilerle(1.0 / 60.0, saat.an).is_empty(), "bittikten sonra olay gelmemeli")


func test_akis_duyuru_zamaninda() -> void:
	var ra := _ra()
	if ra == null:
		return
	var saat := SahteSaat.new()
	var olaylar: Array[Dictionary] = [
		{"tur": "duyuru", "zaman": 2.0, "yon": Yon.SOL, "a": true, "bolum": 0},
	]
	var akis = ra.new(olaylar, saat.oku, func() -> float: return 1.0)
	saat.an = 1.9
	dogrula(akis.ilerle(1.0 / 60.0, saat.an).is_empty(), "2,0'den önce ışık yanmamalı")
	saat.an = 2.0
	var gelen: Array = akis.ilerle(1.0 / 60.0, saat.an)
	dogrula(gelen.size() == 1, "duyuru olayı gelmeli (%d)" % gelen.size())
	if gelen.is_empty():
		return
	dogrula(str(gelen[0]["tur"]) == "duyuru", "olay türü duyuru olmalı")
	dogrula(int(gelen[0]["yon"]) == Yon.SOL, "ışık yönü aynı olmalı")
	dogrula(bool(gelen[0]["a"]), "A tarafı bilgisi korunmalı")


func test_akis_ayna_sinyali() -> void:
	var ra := _ra()
	if ra == null:
		return
	var saat := SahteSaat.new()
	var olaylar: Array[Dictionary] = [{"tur": "ayna_hakki", "zaman": 1.5, "bolum": 0}]
	var akis = ra.new(olaylar, saat.oku, func() -> float: return 1.0)
	var kutu := [0]
	akis.ayna_hakki_geldi.connect(func() -> void: kutu[0] += 1)
	saat.an = 1.4
	akis.ilerle(1.0 / 60.0, saat.an)
	dogrula(kutu[0] == 0, "1,5'ten önce ayna hakkı gelmemeli")
	saat.an = 1.5
	akis.ilerle(1.0 / 60.0, saat.an)
	dogrula(kutu[0] == 1, "ayna hakkı sinyali gelmeli (%d)" % kutu[0])


func test_akis_bolum_sinyali() -> void:
	var ra := _ra()
	if ra == null:
		return
	var saat := SahteSaat.new()
	var olaylar: Array[Dictionary] = [
		{"tur": "bolum", "zaman": 0.5, "bolum": 2, "saldiri": "KISKAC"},
	]
	var akis = ra.new(olaylar, saat.oku, func() -> float: return 1.0)
	var kutu := []
	akis.bolum_basladi.connect(func(no: int, saldiri: String) -> void: kutu.append([no, saldiri]))
	saat.an = 0.4
	akis.ilerle(1.0 / 60.0, saat.an)
	dogrula(kutu.is_empty(), "0,5'ten önce bölüm sinyali gelmemeli")
	saat.an = 0.5
	akis.ilerle(1.0 / 60.0, saat.an)
	dogrula(kutu.size() == 1, "bölüm sinyali gelmeli (%d)" % kutu.size())
	if kutu.is_empty():
		return
	dogrula(int(kutu[0][0]) == 2, "bölüm numarası aynı olmalı")
	dogrula(str(kutu[0][1]) == "KISKAC", "saldırı adı aynı olmalı")


# Bölüm/ayna sinyali henüz gelmediyse bile, ondan önce yola çıkması gereken ok gecikmemeli.
func test_akis_sinyal_oku_geciktirmez() -> void:
	var ra := _ra()
	if ra == null:
		return
	var saat := SahteSaat.new()
	var olaylar: Array[Dictionary] = [
		{"tur": "bolum", "zaman": 5.0, "bolum": 0, "saldiri": "YAGMUR"},
		_ok_olayi(5.0, Yon.SAG, 1.0),
	]
	var akis = ra.new(olaylar, saat.oku, func() -> float: return 1.0)
	saat.an = 3.7  # okun uyarı anı: 5,0 - 1,0 - 0,3
	var gelen: Array = akis.ilerle(1.0 / 60.0, saat.an)
	dogrula(gelen.size() == 1, "sinyal beklemeden ok uyarısı gelmeli (%d)" % gelen.size())
	if gelen.is_empty():
		return
	dogrula(str(gelen[0]["tur"]) == "uyari", "olay uyarı olmalı")
	var varis_ani: float = saat.an + 0.3 + 1.0 * float(gelen[0]["sure"])
	dogrula(absf(varis_ani - 5.0) <= 0.001, "ok vuruş anında varmalı (%.4f)" % varis_ani)




# --- Yaklaşma yayı ve dönüş zamanlaması (RitimYay) ---

func test_yay_kalkana_varista_degiyor() -> void:
	# Varış anında yay kalkan yarıçapında, YAY_SURESI önce en dışta, arada küçülüyor.
	var ic := 10.0
	var dis := 30.0
	dogrula(absf(RitimYay.yay_yaricapi(0.0, ic, dis) - ic) < 0.001, "varışta yay kalkanda olmalı")
	dogrula(absf(RitimYay.yay_yaricapi(RitimYay.YAY_SURESI, ic, dis) - dis) < 0.001, "başta yay en dışta olmalı")
	var orta := RitimYay.yay_yaricapi(RitimYay.YAY_SURESI * 0.5, ic, dis)
	dogrula(orta > ic and orta < dis, "yay arada küçülmeli (%f)" % orta)
	dogrula(absf(RitimYay.yay_yaricapi(-0.05, ic, dis) - ic) < 0.001, "varıştan sonra kalkandan içeri girmemeli")


func test_donus_zamanlamasi_yargisi() -> void:
	dogrula(RitimYay.yargi(0.0) == RitimYay.MUKEMMEL, "tam anında mükemmel")
	dogrula(RitimYay.yargi(-0.06) == RitimYay.MUKEMMEL, "60 ms erken mükemmel")
	dogrula(RitimYay.yargi(0.06) == RitimYay.MUKEMMEL, "60 ms geç mükemmel")
	dogrula(RitimYay.yargi(-0.12) == RitimYay.IYI, "120 ms erken iyi")
	dogrula(RitimYay.yargi(0.12) == RitimYay.IYI, "120 ms geç iyi")
	dogrula(RitimYay.yargi(-0.3) == RitimYay.ERKEN, "300 ms erken: erken")
	dogrula(RitimYay.yargi(0.2) == RitimYay.GEC, "200 ms geç: geç")


# Oksuz mod (kullanıcı 2026-12-11): ok yok, yalnız yay. Yargı dönüş anında / pencere sonunda verilir.
func _yay_kur(olaylar: Array) -> RitimYay:
	var yay := RitimYay.new()
	var harita: Array[Dictionary] = []
	for o in olaylar:
		harita.append(o)
	yay.kur(null, harita, Callable())
	return yay


func test_yay_tam_aninda_donus_mukemmel() -> void:
	var yay := _yay_kur([{"tur": "ok", "zaman": 1.0, "yon": Yon.SAG}])
	yay.donus(Yon.SAG, 0.98)
	dogrula(yay.sayilar[RitimYay.MUKEMMEL] == 1, "tam anında dönüş hemen mükemmel sayılmalı")
	yay.ilerle(2.0, Yon.SAG)
	dogrula(yay.sayilar[RitimYay.MUKEMMEL] == 1 and yay.sayilar[RitimYay.ISKA] == 0, "ikinci kez sayılmamalı")
	yay.free()


func test_yay_erken_donus_erken() -> void:
	var yay := _yay_kur([{"tur": "ok", "zaman": 1.0, "yon": Yon.SAG}])
	yay.donus(Yon.SAG, 0.5)
	yay.ilerle(1.0, Yon.SAG)
	dogrula(yay.sayilar[RitimYay.ERKEN] == 0, "pencere bitmeden yargı yok")
	yay.ilerle(1.2, Yon.SAG)
	dogrula(yay.sayilar[RitimYay.ERKEN] == 1, "erken dönüp bekleyen: erken")
	yay.free()


func test_yay_donmezse_iska() -> void:
	var yay := _yay_kur([{"tur": "ok", "zaman": 1.0, "yon": Yon.SAG}])
	yay.ilerle(1.2, Yon.YUKARI)
	dogrula(yay.sayilar[RitimYay.ISKA] == 1, "o yöne hiç dönmeyen: ıska")
	yay.donus(Yon.SAG, 1.3)
	dogrula(yay.sayilar[RitimYay.GEC] == 0 and yay.sayilar[RitimYay.IYI] == 0, "pencere geçince dönüş sayılmaz")
	yay.free()


func test_yay_erken_donup_ayrilan_iska() -> void:
	var yay := _yay_kur([{"tur": "ok", "zaman": 1.0, "yon": Yon.SAG}])
	yay.donus(Yon.SAG, 0.5)
	yay.donus(Yon.SOL, 0.7)
	yay.ilerle(1.2, Yon.SOL)
	dogrula(yay.sayilar[RitimYay.ISKA] == 1, "varışta o yöne bakmayan: ıska")
	yay.free()


func test_yay_gec_donus_iyi() -> void:
	var yay := _yay_kur([{"tur": "ok", "zaman": 1.0, "yon": Yon.SAG}, {"tur": "ok", "zaman": 2.0, "yon": Yon.SOL}])
	yay.donus(Yon.SAG, 1.11)
	dogrula(yay.sayilar[RitimYay.IYI] == 1, "110 ms geç dönüş iyi")
	yay.donus(Yon.SOL, 2.0)
	dogrula(yay.sayilar[RitimYay.MUKEMMEL] == 1, "sıradaki yay ayrı yargılanmalı")
	yay.free()


# Yay tempoya bağlı: süre verilirse (2 vuruş) o kadar önce en dışta.
func test_yay_suresi_tempoya_bagli() -> void:
	var sure := 2.0 * 60.0 / 132.0
	dogrula(absf(RitimYay.yay_yaricapi(sure, 10.0, 30.0, sure) - 30.0) < 0.001, "2 vuruş önce en dışta")
	dogrula(absf(RitimYay.yay_yaricapi(sure * 0.5, 10.0, 30.0, sure) - 20.0) < 0.001, "1 vuruş önce yarıda")


# --- Uzun notalar: kuyruk ve tutma (A: düz tutma) ---

func test_uzun_tuttu() -> void:
	var yay := _yay_kur([{"tur": "ok", "zaman": 1.0, "yon": Yon.SAG, "bitis": 3.0}])
	yay.donus(Yon.SAG, 1.0)
	dogrula(yay.sayilar[RitimYay.MUKEMMEL] == 1, "baş mükemmel sayılmalı")
	yay.tut(1.5, Yon.SAG, true)
	dogrula(yay.sayilar[RitimYay.KOPTU] == 0, "tutma sürerken kopma olmamalı")
	dogrula(yay.sayilar[RitimYay.TUTTU] == 0, "bitişten önce TUTTU sayılmamalı")
	yay.tut(3.0 - RitimYay.IYI_PENCERE, Yon.SAG, true)
	dogrula(yay.sayilar[RitimYay.TUTTU] == 1, "bitişe kadar tutuldu: TUTTU (%d)" % int(yay.sayilar[RitimYay.TUTTU]))
	yay.free()


func test_uzun_koptu_birakinca() -> void:
	var yay := _yay_kur([{"tur": "ok", "zaman": 1.0, "yon": Yon.SAG, "bitis": 3.0}])
	yay.donus(Yon.SAG, 1.0)
	yay.tut(2.0, Yon.SAG, false)
	dogrula(yay.sayilar[RitimYay.KOPTU] == 1, "bırakınca KOPTU (%d)" % int(yay.sayilar[RitimYay.KOPTU]))
	dogrula(yay.sayilar[RitimYay.TUTTU] == 0, "kopunca TUTTU olmamalı")
	yay.tut(2.9, Yon.SAG, true)
	dogrula(yay.sayilar[RitimYay.TUTTU] == 0 and yay.sayilar[RitimYay.KOPTU] == 1, "kopma bir kez sayılmalı")
	yay.free()


func test_uzun_koptu_yon_degisince() -> void:
	var yay := _yay_kur([{"tur": "ok", "zaman": 1.0, "yon": Yon.SAG, "bitis": 3.0}])
	yay.donus(Yon.SAG, 1.0)
	yay.tut(1.2, Yon.SOL, true)
	dogrula(yay.sayilar[RitimYay.KOPTU] == 1, "yön değişince KOPTU (%d)" % int(yay.sayilar[RitimYay.KOPTU]))
	yay.free()


func test_uzun_basi_iska_kuyruk_sayilmaz() -> void:
	var yay := _yay_kur([
		{"tur": "ok", "zaman": 1.0, "yon": Yon.SAG, "bitis": 3.0},
		{"tur": "ok", "zaman": 3.5, "yon": Yon.SOL},
	])
	yay.ilerle(1.2, Yon.YUKARI)
	dogrula(yay.sayilar[RitimYay.ISKA] == 1, "baş ıska sayılmalı (%d)" % int(yay.sayilar[RitimYay.ISKA]))
	yay.tut(1.4, Yon.SAG, true)
	yay.tut(2.9, Yon.SAG, true)
	dogrula(yay.sayilar[RitimYay.TUTTU] == 0,
		"ıskalanan uzun notanın kuyruğu sayılmamalı (%d)" % int(yay.sayilar[RitimYay.TUTTU]))
	dogrula(yay.sayilar[RitimYay.KOPTU] == 0,
		"ıskalanan uzun notada kopma olmamalı (%d)" % int(yay.sayilar[RitimYay.KOPTU]))
	yay.free()


func test_uzun_sonrasi_sirada_yay_yargilanir() -> void:
	var yay := _yay_kur([
		{"tur": "ok", "zaman": 1.0, "yon": Yon.SAG, "bitis": 2.0},
		{"tur": "ok", "zaman": 2.5, "yon": Yon.SOL},
	])
	yay.donus(Yon.SAG, 1.0)
	# Tutma sürerken sıradaki yay yargılanamaz (ne ıska ne mükemmel).
	yay.ilerle(2.1, Yon.SOL)
	yay.donus(Yon.SOL, 2.1)
	dogrula(yay.sayilar[RitimYay.ISKA] == 0, "tutma sürerken ıska sayılmamalı (%d)" % int(yay.sayilar[RitimYay.ISKA]))
	dogrula(yay.sayilar[RitimYay.MUKEMMEL] == 1, "tutma sürerken sıradaki yay yargılanmamalı (%d)"
		% int(yay.sayilar[RitimYay.MUKEMMEL]))
	yay.tut(2.0 - RitimYay.IYI_PENCERE, Yon.SAG, true)
	dogrula(yay.sayilar[RitimYay.TUTTU] == 1, "tutma tamamlanmalı (%d)" % int(yay.sayilar[RitimYay.TUTTU]))
	yay.donus(Yon.SOL, 2.5)
	dogrula(yay.sayilar[RitimYay.MUKEMMEL] == 2, "tutma bitince sıradaki yay yargılanmalı (%d)"
		% int(yay.sayilar[RitimYay.MUKEMMEL]))
	yay.free()


# --- Kıvrık tutma (B: açılı sürükleme) ---

func _kivrik_ok(zaman: float, yon: int, bitis: float, kivrim: float) -> Dictionary:
	return {"tur": "ok", "zaman": zaman, "yon": yon, "bitis": bitis, "kivrim": kivrim}


# Yolu adım adım izleyen `bakilan_aci` ile sonuna kadar tutulursa TUTTU.
func test_kivrik_tuttu() -> void:
	var ok := _kivrik_ok(1.0, Yon.SAG, 3.0, PI * 0.5)
	var yay := _yay_kur([ok])
	yay.donus(Yon.SAG, 1.0)
	dogrula(yay.sayilar[RitimYay.MUKEMMEL] == 1, "kıvrık notanın başı mükemmel sayılmalı")
	dogrula(not is_nan(yay.tutulan_aci()), "tutulurken yol açısı NAN olmamalı")
	var t := 1.0
	while t < 3.0 - RitimYay.IYI_PENCERE:
		yay.tut(t, Yon.SAG, true, RitimKoreografi.yol_acisi(ok, t))
		t += 0.02
	yay.tut(3.0 - RitimYay.IYI_PENCERE, Yon.SAG, true, RitimKoreografi.yol_acisi(ok, 3.0))
	dogrula(yay.sayilar[RitimYay.TUTTU] == 1, "yolu izleyen tutma TUTTU olmalı (%d)"
		% int(yay.sayilar[RitimYay.TUTTU]))
	dogrula(yay.sayilar[RitimYay.KOPTU] == 0, "kopma olmamalı (%d)" % int(yay.sayilar[RitimYay.KOPTU]))
	yay.free()


# 60° sapma 0,2 sn sürerse KOPTU (ilk 0,15 sn affedilir).
func test_kivrik_sapinca_koptu() -> void:
	var ok := _kivrik_ok(1.0, Yon.SAG, 3.0, PI * 0.5)
	var yay := _yay_kur([ok])
	yay.donus(Yon.SAG, 1.0)
	yay.tut(1.2, Yon.SAG, true, RitimKoreografi.yol_acisi(ok, 1.2) + deg_to_rad(60.0))
	dogrula(yay.sayilar[RitimYay.KOPTU] == 0, "kısa sapma affedilmeli (%d)"
		% int(yay.sayilar[RitimYay.KOPTU]))
	yay.tut(1.4, Yon.SAG, true, RitimKoreografi.yol_acisi(ok, 1.4) + deg_to_rad(60.0))
	dogrula(yay.sayilar[RitimYay.KOPTU] == 1, "0,2 sn sapma KOPTU olmalı (%d)"
		% int(yay.sayilar[RitimYay.KOPTU]))
	yay.free()


# 0,1 sn sapmadan sonra yola dönülürse tutma sürer.
func test_kivrik_kisa_sapma_affedilir() -> void:
	var ok := _kivrik_ok(1.0, Yon.SAG, 3.0, PI * 0.5)
	var yay := _yay_kur([ok])
	yay.donus(Yon.SAG, 1.0)
	yay.tut(1.2, Yon.SAG, true, RitimKoreografi.yol_acisi(ok, 1.2) + deg_to_rad(60.0))
	yay.tut(1.3, Yon.SAG, true, RitimKoreografi.yol_acisi(ok, 1.3))
	dogrula(yay.sayilar[RitimYay.KOPTU] == 0, "0,1 sn sapma affedilmeli (%d)"
		% int(yay.sayilar[RitimYay.KOPTU]))
	var t := 1.32
	while t < 3.0 - RitimYay.IYI_PENCERE:
		yay.tut(t, Yon.SAG, true, RitimKoreografi.yol_acisi(ok, t))
		t += 0.02
	yay.tut(3.0 - RitimYay.IYI_PENCERE, Yon.SAG, true, RitimKoreografi.yol_acisi(ok, 3.0))
	dogrula(yay.sayilar[RitimYay.TUTTU] == 1, "sapmadan sonra tutma TUTTU olmalı (%d)"
		% int(yay.sayilar[RitimYay.TUTTU]))
	yay.free()


# Klavyede açı yoktur (NAN): yönün tuşu basılıysa kalkan yolu kendisi izler.
func test_kivrik_klavye_aci_yok() -> void:
	var ok := _kivrik_ok(1.0, Yon.SAG, 3.0, PI * 0.5)
	var yay := _yay_kur([ok])
	yay.donus(Yon.SAG, 1.0)
	var t := 1.0
	while t < 3.0 - RitimYay.IYI_PENCERE:
		yay.tut(t, Yon.SAG, true)
		t += 0.02
	yay.tut(3.0 - RitimYay.IYI_PENCERE, Yon.SAG, true)
	dogrula(yay.sayilar[RitimYay.TUTTU] == 1, "klavyede kıvrık tutma TUTTU olmalı (%d)"
		% int(yay.sayilar[RitimYay.TUTTU]))
	dogrula(yay.sayilar[RitimYay.KOPTU] == 0, "klavyede kopma olmamalı (%d)"
		% int(yay.sayilar[RitimYay.KOPTU]))
	yay.free()


func test_kivrik_birakinca_koptu() -> void:
	var ok := _kivrik_ok(1.0, Yon.SAG, 3.0, PI * 0.5)
	var yay := _yay_kur([ok])
	yay.donus(Yon.SAG, 1.0)
	yay.tut(1.5, Yon.SAG, false, RitimKoreografi.yol_acisi(ok, 1.5))
	dogrula(yay.sayilar[RitimYay.KOPTU] == 1, "parmak bırakılınca KOPTU olmalı (%d)"
		% int(yay.sayilar[RitimYay.KOPTU]))
	yay.free()


# --- Joystick girdisi (B: açılı sürükleme) ---

const _DENEME := preload("res://deneme/ritim/ritim_deneme.gd")


func test_joystick_acisi() -> void:
	var esik := 10.0
	var referans := Vector2(100.0, 100.0)
	dogrula(is_nan(_DENEME.joystick_acisi(referans, referans, esik)), "hareketsiz parmak NAN olmalı")
	dogrula(is_nan(_DENEME.joystick_acisi(referans, Vector2(105.0, 100.0), esik)),
		"eşik altı sürükleme NAN olmalı")
	var saga: float = _DENEME.joystick_acisi(referans, Vector2(130.0, 100.0), esik)
	dogrula(absf(saga) <= 1e-5, "sağa sürükleme 0 radyan olmalı (%.4f)" % saga)
	var asagi: float = _DENEME.joystick_acisi(referans, Vector2(100.0, 130.0), esik)
	dogrula(absf(asagi - PI * 0.5) <= 1e-5, "aşağı sürükleme +90° olmalı (%.4f)" % asagi)
	var yukari: float = _DENEME.joystick_acisi(referans, Vector2(100.0, 70.0), esik)
	dogrula(absf(yukari + PI * 0.5) <= 1e-5, "yukarı sürükleme -90° olmalı (%.4f)" % yukari)
	var sol: float = _DENEME.joystick_acisi(referans, Vector2(70.0, 100.0), esik)
	dogrula(absf(absf(sol) - PI) <= 1e-5, "sola sürükleme ±180° olmalı (%.4f)" % sol)


const _GERIBILDIRIM := preload("res://deneme/ritim/ritim_geribildirim.gd")


# Kombo: isabet (erken dahil) ve TUTTU artırır; ıska, geç, KOPTU sıfırlar.
func test_kombo_kurali() -> void:
	var k := 0
	for s in ["MÜKEMMEL", "İYİ", "ERKEN", "TUTTU"]:
		k = _GERIBILDIRIM.kombo_guncelle(k, s)
	dogrula(k == 4, "dört isabet = 4 kombo (%d)" % k)
	for s in ["ISKA", "GEÇ", "KOPTU"]:
		dogrula(_GERIBILDIRIM.kombo_guncelle(7, s) == 0, "%s komboyu sıfırlar" % s)


# Bas vuruş sesi kodla üretilir: dolu, 16 bit, ~0,2 sn.
func test_bas_sesi_uretilir() -> void:
	var wav: AudioStreamWAV = _GERIBILDIRIM.bas_sesi()
	dogrula(wav.format == AudioStreamWAV.FORMAT_16_BITS, "16 bit olmalı")
	dogrula(absf(wav.get_length() - _GERIBILDIRIM.BAS_SURE) < 0.01, "süre ~0,2 sn (%.3f)" % wav.get_length())
	var en := 0
	for i in range(0, wav.data.size(), 2):
		en = maxi(en, absi(wav.data.decode_s16(i)))
	dogrula(en > 10000, "ses duyulur genlikte olmalı (%d)" % en)


# Yay her yargıda sinyal verir (geri bildirim buna bağlanır).
func test_yay_yargi_sinyali() -> void:
	var yay := _yay_kur([{"tur": "ok", "zaman": 10.0, "yon": Yon.SAG}])
	var gelen: Array = []
	yay.yargi_verildi.connect(func(s, y): gelen.append([s, y]))
	yay.donus(Yon.SAG, 10.0)
	dogrula(gelen.size() == 1 and gelen[0][0] == RitimYay.MUKEMMEL, "mükemmel sinyali gelmeli (%s)" % str(gelen))
	yay.free()


func test_dokunma_modu_ayni_yone_dokunus_sayilir() -> void:
	var yay := _yay_kur([{"tur": "ok", "zaman": 10.0, "yon": Yon.SAG}, {"tur": "ok", "zaman": 11.0, "yon": Yon.SAG}])
	yay.dokunma_modu = true
	yay.dokunus(Yon.SAG, 10.02)
	dogrula(yay.sayilar[RitimYay.MUKEMMEL] == 1, "zaten bakılan yöne dokunuş da yargılanmalı")
	yay.ilerle(11.5, Yon.SAG)  # İkinci yaya dokunulmadı: bakmak yetmez.
	dogrula(yay.sayilar[RitimYay.ISKA] == 1, "dokunuşsuz yay ıska sayılmalı (%s)" % str(yay.sayilar))
	yay.free()


# Hata (2026-12-11, tablette donma): penceresi kapanan uzun nota ERKEN yargılanınca tutma başlar ama
# sıra ilerlemez; `ilerle` döngüsü aynı notayı sonsuza dek yargılıyor, bellek patlıyordu.
func test_gec_kalan_uzun_nota_erken_tek_sefer() -> void:
	var yay := _yay_kur([{"tur": "ok", "zaman": 10.0, "yon": Yon.SAG, "bitis": 12.0}])
	yay.ilerle(10.5, Yon.SAG)
	dogrula(yay.sayilar[RitimYay.ERKEN] == 1, "uzun nota bir kez ERKEN sayılmalı (%s)" % str(yay.sayilar))
	dogrula(yay.tutulan_yon() == Yon.SAG, "tutma başlamalı")
	yay.free()
