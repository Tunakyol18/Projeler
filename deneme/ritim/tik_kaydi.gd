extends SceneTree

# Kulak kontrolü aracı (başsız): şarkıyı Görev 1–2 ile işler, harita oklarının zamanlarına kısa tık
# bindirip WAV olarak yazar. Kullanıcı WAV'ı dinleyip "tıklar müziğe oturuyor mu?" diye karar verir.
#   godot --headless --path . --script res://deneme/ritim/tik_kaydi.gd -- <şarkı yolu> [kolay|orta|zor]
# Çıktı: build/ritim/<ad>_tik.wav (22050 Hz, 16 bit) ve build/ritim/<ad>_vuruslar.txt (zaman bant guc yon).

const CIKTI_KLASORU := "res://build/ritim/"
const TIK_HZ := 1500.0     # Tık sesi (Hz).
const TIK_SURE := 0.015    # Tık uzunluğu (sn).
const TIK_GUC := 0.5       # Tık genliği (0..1).
const TIK_SONME := 0.005   # Tık sonundaki yumuşak sönüm (sn); sonda tık sesi (klik) olmasın.
const ES_OLCU := 0.05      # Vuruş eşleştirme penceresi (sn).


func _initialize() -> void:
	var argumanlar := OS.get_cmdline_user_args()
	if argumanlar.is_empty():
		print("kullanım: ... tik_kaydi.gd -- <şarkı yolu> [kolay|orta|zor]")
		quit(1)
		return
	var yol := argumanlar[0]
	var zorluk := RitimHaritasi.ORTA
	if argumanlar.size() > 1:
		match argumanlar[1].to_lower():
			"kolay":
				zorluk = RitimHaritasi.KOLAY
			"zor":
				zorluk = RitimHaritasi.ZOR
	_calistir(yol, zorluk)
	quit()


func _calistir(yol: String, zorluk: int) -> void:
	var t0 := Time.get_ticks_msec()
	var ses := VurusBulucu.dosya_yukle(yol)
	if ses == null:
		print("HATA: dosya açılamadı: ", yol)
		return
	var cozum := VurusBulucu.pcm_coz(ses)
	var ornekler: PackedFloat32Array = cozum["ornekler"]
	var hiz := int(cozum["hiz"])
	if ornekler.is_empty():
		print("HATA: ses çözülemedi: ", yol)
		return
	var t1 := Time.get_ticks_msec()
	var vuruslar := VurusBulucu.vuruslari_bul(ornekler, hiz)
	var t2 := Time.get_ticks_msec()
	if vuruslar.is_empty():
		print("HATA: vuruş bulunamadı: ", yol)
		return
	var tempo := VurusBulucu.tempo_bul(vuruslar)
	var bpm := float(tempo["bpm"])
	var izgara := VurusBulucu.izgara_uygula(vuruslar, tempo)
	print("tempo güveni %.2f (ızgara %s)" % [float(tempo["guven"]), "açık" if float(tempo["guven"]) >= VurusBulucu.IZGARA_GUVEN else "kapalı"])
	var harita := RitimHaritasi.olustur(izgara, zorluk)
	var t3 := Time.get_ticks_msec()
	# Tıkları karışıma bindir.
	var karisim := ornekler.duplicate()
	var tik := _tik_ornekleri(hiz)
	for ok in harita:
		var i0 := int(round(float(ok["zaman"]) * hiz))
		for i in tik.size():
			var j := i0 + i
			if j < 0 or j >= karisim.size():
				continue
			karisim[j] = clampf(karisim[j] + tik[i], -1.0, 1.0)
	var ad := yol.get_file().get_basename()
	DirAccess.make_dir_recursive_absolute(CIKTI_KLASORU)
	var wav_yolu := CIKTI_KLASORU + ad + "_tik.wav"
	var yazildi := _wav_yaz(karisim, hiz, wav_yolu)
	var metin := ""
	for ok in harita:
		var kaynak := _en_yakin_vurus(izgara, float(ok["zaman"]))
		metin += "%.3f %d %.3f %d\n" % [float(ok["zaman"]), int(kaynak.get("bant", -1)),
			float(kaynak.get("guc", 0.0)), int(ok["yon"])]
	var txt_dosya := FileAccess.open(CIKTI_KLASORU + ad + "_vuruslar.txt", FileAccess.WRITE)
	if txt_dosya != null:
		txt_dosya.store_string(metin)
		txt_dosya.close()
	print("%s | ses %.2f sn | BPM %.1f | vuruş %d | ok %d | çözme %d ms, vuruş %d ms, tempo+harita %d ms" % [
		ad, ses.get_length(), bpm, vuruslar.size(), harita.size(), t1 - t0, t2 - t1, t3 - t2])
	print("yazıldı: %s (hata=%d), %s_vuruslar.txt (%d satır)" % [wav_yolu, yazildi, ad, harita.size()])


func _tik_ornekleri(hiz: int) -> PackedFloat32Array:
	var n := int(round(TIK_SURE * hiz))
	var sonme := int(round(TIK_SONME * hiz))
	var tik := PackedFloat32Array()
	tik.resize(n)
	for i in n:
		var t := float(i) / float(hiz)
		var zarf := 1.0
		var kalan := n - i
		if kalan < sonme:
			zarf = float(kalan) / float(maxi(sonme, 1))
		tik[i] = TIK_GUC * sin(TAU * TIK_HZ * t) * zarf
	return tik


func _en_yakin_vurus(vuruslar: Array[Dictionary], zaman: float) -> Dictionary:
	var en_yakin: Dictionary = {}
	var en_iyi := ES_OLCU
	for v in vuruslar:
		var fark := absf(float(v["zaman"]) - zaman)
		if fark <= en_iyi:
			en_iyi = fark
			en_yakin = v
	return en_yakin


func _wav_yaz(ornekler: PackedFloat32Array, hiz: int, yol: String) -> int:
	var n := ornekler.size()
	var veri := PackedByteArray()
	veri.resize(n * 2)
	for i in n:
		var v := int(clampf(roundf(ornekler[i] * 32767.0), -32768.0, 32767.0))
		if v < 0:
			v += 65536
		veri[i * 2] = v & 0xFF
		veri[i * 2 + 1] = (v >> 8) & 0xFF
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = hiz
	w.stereo = false
	w.data = veri
	return w.save_to_wav(yol)
