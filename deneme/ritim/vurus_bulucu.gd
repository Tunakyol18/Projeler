class_name VurusBulucu
extends RefCounted

# Şarkı dosyasını çözer, üç bantta (bas / orta / tiz) vuruş başlangıçlarını (onset) bulur,
# tempo ve ızgarayı çıkarır. Hepsi statik: durum tutmaz, dosya yazmaz.
# Sayılar tek yerde: aşağıdaki sabitler.

const HEDEF_HIZ := 22050          # Çözümlemeden sonra örnek hızı (sn başına örnek).
const PENCERE := 1024             # Onset analizi penceresi (örnek; 22050'de ~46 ms).
const ATLAMA := 256               # Pencereler arası atlama (örnek; ~11,6 ms).
const BAS_FC := 150.0             # Bas bandı: alçak geçiren kesim (Hz).
const TIZ_FC := 4000.0            # Tiz bandı: yüksek geçiren kesim (Hz).
const TEPE_YARICAP := 3           # Yerel tepe komşuluğu (pencere).
const ESIK_PENCERE := 0.5         # Eşik istatistiği penceresi (sn, iki yana).
const ESIK_K := 1.5               # Eşik = ortalama + K · standart sapma.
const ASGARI_VURUS_ARASI := 0.10  # Aynı bantta iki vuruş arası en az (sn).
const ENERJI_BAKIS := 6           # Sessizlik tabanı için onset sonrası bakılan pencere sayısı.
const MUTLAK_ENERJI := 1e-5       # Bunun altındaki bant enerjisi vuruş sayılmaz (sessizlik).
const ORANSAL_ENERJI := 0.01      # Şarkının en yüksek bant enerjisinin %1'i.
const TEMPO_ALT := 70.0           # Tempo arama aralığı (BPM).
const TEMPO_UST := 180.0
const ZARF_ADIMI := 0.01          # Tempo zarfı adımı (sn).
const TEMPO_AGIRLIKLI_ALT := 90.0 # Bu aralıktaki tempolar 1,2 kat ağırlıklı.
const TEMPO_AGIRLIKLI_UST := 140.0
const TEMPO_AGIRLIK := 1.2
const FAZ_ADIMI := 0.005          # Faz arama adımı (sn).
const INCELTME_ORANI := 0.02      # Kaba tempo, ±bu oranda inceltilir (zarf adımı tempoyu basamaklandırır).
const INCELTME_ADIMI := 0.02      # İnceltme adımı (BPM).
const IZGARA_GUVEN := 0.3         # Tempo güveni bunun altındaysa ızgaraya oturtulmaz (yanlış ızgara vuruşları bozar).
const FAZ_TOLERANS := 0.025       # Onset ızgara noktasına bu kadar yakınsa sayılır (sn).
const IZGARA_TOLERANS := 0.05     # Izgaraya oturtma eşiği (sn).
const COZME_PARCA := 4096         # pcm_coz'da tek seferde istenen kare.


# Şarkı dosyasını uzantısına göre yükler; olmazsa null.
static func dosya_yukle(yol: String) -> AudioStream:
	if yol == "" or not FileAccess.file_exists(yol):
		return null
	var ses: AudioStream = null
	match yol.get_extension().to_lower():
		"ogg":
			ses = AudioStreamOggVorbis.load_from_file(yol)
		"mp3":
			ses = AudioStreamMP3.load_from_file(yol)
		"wav":
			ses = AudioStreamWAV.load_from_file(yol)
		_:
			return null
	return ses


static func _donguyu_kapat(akis: AudioStream) -> void:
	if "loop" in akis:
		akis.loop = false
	elif "loop_mode" in akis:
		akis.loop_mode = AudioStreamWAV.LOOP_DISABLED


# Akışı baştan sona çözer: mono, -1..1, 22050 Hz. Döner: { "ornekler", "hiz" }.
# Döngü, uzunluk kadar karede ya da boş parça gelince biter (döngülü akış sonsuza dek sürmez).
static func pcm_coz(akis: AudioStream) -> Dictionary:
	var bos := {"ornekler": PackedFloat32Array(), "hiz": HEDEF_HIZ}
	if akis == null:
		return bos
	_donguyu_kapat(akis)
	var hiz := AudioServer.get_mix_rate()
	if hiz <= 0.0:
		hiz = 44100.0
	var calan := akis.instantiate_playback()
	if calan == null:
		return bos
	calan.start(0.0)
	var toplam := int(ceil(akis.get_length() * hiz))
	var mono := PackedFloat32Array()
	var alinan := 0
	while alinan < toplam:
		var parca = calan.mix_audio(1.0, COZME_PARCA)
		if parca is PackedVector2Array:
			var adet: int = parca.size()
			if adet <= 0:
				break
			var eski := mono.size()
			mono.resize(eski + adet)
			var k := eski
			for v in parca:
				mono[k] = (v.x + v.y) * 0.5
				k += 1
			alinan += adet
		elif parca is PackedFloat32Array:
			var adet: int = parca.size()
			if adet <= 0:
				break
			mono.append_array(parca)
			alinan += adet
		else:
			break
	calan.stop()
	if mono.is_empty():
		return bos
	# 22050'ye indir (doğrusal ara değer).
	var oran := hiz / float(HEDEF_HIZ)
	var hedef_adet := int(round(mono.size() / oran))
	var inmis := PackedFloat32Array()
	inmis.resize(hedef_adet)
	var son := mono.size() - 1
	for i in hedef_adet:
		var konum := i * oran
		var i0 := int(konum)
		var i1 := mini(i0 + 1, son)
		inmis[i] = lerpf(mono[i0], mono[i1], konum - float(i0))
	return {"ornekler": inmis, "hiz": HEDEF_HIZ}


# Şarkıdaki vuruşlar: { "zaman": sn, "bant": 0/1/2, "guc": 0..1 }, zamana göre sıralı.
static func vuruslari_bul(ornekler: PackedFloat32Array, hiz: int) -> Array[Dictionary]:
	var sonuc: Array[Dictionary] = []
	if ornekler.is_empty() or hiz <= 0 or ornekler.size() < PENCERE:
		return sonuc
	var enerjiler := _bant_enerjileri(ornekler, hiz)
	var ham: Array[Dictionary] = []
	for bant in 3:
		ham.append_array(_bant_tepeleri(enerjiler[bant], hiz, bant))
	var en_buyuk := 0.0
	for v in ham:
		en_buyuk = maxf(en_buyuk, float(v["guc"]))
	if en_buyuk > 0.0:
		for v in ham:
			v["guc"] = float(v["guc"]) / en_buyuk
	ham.sort_custom(func(a, b): return float(a["zaman"]) < float(b["zaman"]))
	return ham


# Üç bandın pencere enerjileri (kareler ortalaması). Tek geçiş: süzgeç + kayan toplam.
static func _bant_enerjileri(ornekler: PackedFloat32Array, hiz: int) -> Array:
	var pencere_sayisi := (ornekler.size() - PENCERE) / ATLAMA + 1
	var sonuc: Array = []
	for b in 3:
		var dizi := PackedFloat32Array()
		dizi.resize(pencere_sayisi)
		sonuc.append(dizi)
	var alfa_bas := exp(-TAU * BAS_FC / float(hiz))
	var alfa_tiz := exp(-TAU * TIZ_FC / float(hiz))
	var kalan_bas := 1.0 - alfa_bas
	var kalan_tiz := 1.0 - alfa_tiz
	var bas_y := 0.0
	var tiz_y := 0.0
	var blok_bas := [0.0, 0.0, 0.0, 0.0]
	var blok_orta := [0.0, 0.0, 0.0, 0.0]
	var blok_tiz := [0.0, 0.0, 0.0, 0.0]
	var e_bas: PackedFloat32Array = sonuc[0]
	var e_orta: PackedFloat32Array = sonuc[1]
	var e_tiz: PackedFloat32Array = sonuc[2]
	var pi := 0
	for n in ornekler.size():
		var x := ornekler[n]
		if n % ATLAMA == 0:
			var r0 := (n / ATLAMA) & 3
			blok_bas[r0] = 0.0
			blok_orta[r0] = 0.0
			blok_tiz[r0] = 0.0
		bas_y = alfa_bas * bas_y + kalan_bas * x
		tiz_y = alfa_tiz * tiz_y + kalan_tiz * x
		var tiz := x - tiz_y
		var orta := x - bas_y - tiz
		var r := (n / ATLAMA) & 3
		blok_bas[r] += bas_y * bas_y
		blok_orta[r] += orta * orta
		blok_tiz[r] += tiz * tiz
		if (n + 1) % ATLAMA == 0 and n >= PENCERE - 1 and pi < pencere_sayisi:
			e_bas[pi] = (blok_bas[0] + blok_bas[1] + blok_bas[2] + blok_bas[3]) / PENCERE
			e_orta[pi] = (blok_orta[0] + blok_orta[1] + blok_orta[2] + blok_orta[3]) / PENCERE
			e_tiz[pi] = (blok_tiz[0] + blok_tiz[1] + blok_tiz[2] + blok_tiz[3]) / PENCERE
			pi += 1
	return sonuc


# Bir bandın onset gücünden tepe seçimi. guc alanı ham onset gücüdür (sonra normalize edilir).
static func _bant_tepeleri(enerji: PackedFloat32Array, hiz: int, bant: int) -> Array[Dictionary]:
	var sonuc: Array[Dictionary] = []
	var n := enerji.size()
	if n < 3:
		return sonuc
	var log_e := PackedFloat64Array()
	log_e.resize(n)
	var en_yuksek := 0.0
	for i in n:
		en_yuksek = maxf(en_yuksek, enerji[i])
		log_e[i] = log(1e-9 + enerji[i])
	var esik_enerji := maxf(MUTLAK_ENERJI, en_yuksek * ORANSAL_ENERJI)
	var guc := PackedFloat64Array()
	guc.resize(n)
	for i in range(1, n):
		guc[i] = maxf(0.0, log_e[i] - log_e[i - 1])
	var toplam := PackedFloat64Array()
	var kare := PackedFloat64Array()
	toplam.resize(n + 1)
	kare.resize(n + 1)
	for i in n:
		toplam[i + 1] = toplam[i] + guc[i]
		kare[i + 1] = kare[i] + guc[i] * guc[i]
	var w := int(round(ESIK_PENCERE * hiz / float(ATLAMA)))
	for i in range(1, n):
		if guc[i] <= 0.0:
			continue
		# Vuruşun kendi enerjisi: onset penceresi vuruşun ilk dilimini görür, birkaç pencere sonrası
		# tam enerji gelir. Sessizlik tabanı bu pencerelerin en büyüğüne bakar.
		var tepe_enerji := 0.0
		for j in range(i, mini(i + ENERJI_BAKIS, n)):
			tepe_enerji = maxf(tepe_enerji, enerji[j])
		if tepe_enerji < esik_enerji:
			continue
		var tepe := true
		var alt := maxi(i - TEPE_YARICAP, 1)
		var ust := mini(i + TEPE_YARICAP, n - 1)
		for j in range(alt, ust + 1):
			if j != i and guc[j] > guc[i]:
				tepe = false
				break
		if not tepe:
			continue
		var lo := maxi(i - w, 0)
		var hi := mini(i + w, n - 1)
		var adet := float(hi - lo + 1)
		var ort := (toplam[hi + 1] - toplam[lo]) / adet
		var varyans := (kare[hi + 1] - kare[lo]) / adet - ort * ort
		var sapma := sqrt(maxf(varyans, 0.0))
		if guc[i] <= ort + ESIK_K * sapma:
			continue
		sonuc.append({
			"zaman": (i * ATLAMA + PENCERE) / float(hiz),
			"bant": bant,
			"guc": guc[i],
		})
	# Aynı bantta çok yakın vuruşlar: güçlü olan kalır.
	var seyrek: Array[Dictionary] = []
	for v in sonuc:
		if not seyrek.is_empty():
			var onceki: Dictionary = seyrek[-1]
			if float(v["zaman"]) - float(onceki["zaman"]) < ASGARI_VURUS_ARASI:
				if float(v["guc"]) > float(onceki["guc"]):
					seyrek[-1] = v
				continue
		seyrek.append(v)
	return seyrek


# Bas + orta onset zarfının özilintisinden tempo ve faz. Döner: { "bpm", "faz" }.
static func tempo_bul(vuruslar: Array[Dictionary]) -> Dictionary:
	var sonuc := {"bpm": 0.0, "faz": 0.0}
	if vuruslar.is_empty():
		return sonuc
	var bitis := 0.0
	for v in vuruslar:
		bitis = maxf(bitis, float(v["zaman"]))
	var n := int(ceil((bitis + 0.5) / ZARF_ADIMI)) + 1
	var zarf := PackedFloat64Array()
	zarf.resize(n)
	for v in vuruslar:
		if int(v["bant"]) == 2:
			continue
		var i := int(round(float(v["zaman"]) / ZARF_ADIMI))
		if i >= 0 and i < n:
			zarf[i] = maxf(zarf[i], float(v["guc"]))
	var gecikme_alt := maxi(int(floor(60.0 / TEMPO_UST / ZARF_ADIMI)), 1)
	var gecikme_ust := int(ceil(60.0 / TEMPO_ALT / ZARF_ADIMI))
	if gecikme_ust <= gecikme_alt:
		return sonuc
	var en_iyi := -1.0
	var en_iyi_gecikme := 0
	for g in range(gecikme_alt, gecikme_ust + 1):
		if g >= n:
			break
		var pay := 0.0
		var pay_a := 0.0
		var pay_b := 0.0
		for i in range(0, n - g):
			var a := zarf[i]
			var b := zarf[i + g]
			pay += a * b
			pay_a += a * a
			pay_b += b * b
		if pay <= 0.0 or pay_a <= 0.0 or pay_b <= 0.0:
			continue
		var r := pay / sqrt(pay_a * pay_b)
		var bpm := 60.0 / (g * ZARF_ADIMI)
		if bpm >= TEMPO_AGIRLIKLI_ALT and bpm <= TEMPO_AGIRLIKLI_UST:
			r *= TEMPO_AGIRLIK
		if r > en_iyi:
			en_iyi = r
			en_iyi_gecikme = g
	if en_iyi_gecikme <= 0:
		return sonuc
	var ince := _tempo_incelt(vuruslar, 60.0 / (en_iyi_gecikme * ZARF_ADIMI))
	var periyot := 60.0 / float(ince["bpm"])
	var faz := _faz_bul(vuruslar, periyot)
	return {"bpm": 60.0 / periyot, "faz": faz, "guven": float(ince["guven"])}


# Zarf adımı (10 ms) tempoyu basamaklandırır (132 → 133,3). Kaba tempo çevresinde, vuruşların
# periyoda göre açılarının güç ağırlıklı vektör toplamını en büyük yapan tempo seçilir: yanlış
# periyotta açılar şarkı boyunca kayıp birbirini götürür, doğru periyotta üst üste biner.
# "guven" = vektör büyüklüğü / toplam güç (0..1): net tempoda yüksek (davul ~0,9), reggaeton gibi
# vuruşu desene bölünmüş şarkılarda düşük.
static func _tempo_incelt(vuruslar: Array[Dictionary], kaba_bpm: float) -> Dictionary:
	var en_iyi_bpm := kaba_bpm
	var en_iyi := -1.0
	var toplam := 0.0
	for v in vuruslar:
		if int(v["bant"]) != 2:
			toplam += float(v["guc"])
	var adim_sayisi := int(round(kaba_bpm * INCELTME_ORANI / INCELTME_ADIMI))
	for k in range(-adim_sayisi, adim_sayisi + 1):
		var bpm := kaba_bpm + k * INCELTME_ADIMI
		var w := TAU * bpm / 60.0
		var x := 0.0
		var y := 0.0
		for v in vuruslar:
			if int(v["bant"]) == 2:
				continue
			var a := w * float(v["zaman"])
			x += float(v["guc"]) * cos(a)
			y += float(v["guc"]) * sin(a)
		var buyukluk := x * x + y * y
		if buyukluk > en_iyi:
			en_iyi = buyukluk
			en_iyi_bpm = bpm
	var guven := sqrt(maxf(en_iyi, 0.0)) / toplam if toplam > 0.0 else 0.0
	return {"bpm": en_iyi_bpm, "guven": guven}


# Tempo güvenilirse ızgaraya oturtur; değilse vuruşlar bulundukları yerde kalır.
static func izgara_uygula(vuruslar: Array[Dictionary], tempo: Dictionary) -> Array[Dictionary]:
	if float(tempo.get("guven", 0.0)) < IZGARA_GUVEN:
		return vuruslar
	return izgaraya_oturt(vuruslar, float(tempo.get("bpm", 0.0)), float(tempo.get("faz", 0.0)))


# Izgara noktalarındaki onset gücü toplamını en çok yapan kayma (0..periyot).
static func _faz_bul(vuruslar: Array[Dictionary], periyot: float) -> float:
	if periyot <= 0.0:
		return 0.0
	var en_iyi := -1.0
	var en_iyi_faz := 0.0
	var adim_sayisi := maxi(int(round(periyot / FAZ_ADIMI)), 1)
	for k in adim_sayisi:
		var faz := k * FAZ_ADIMI
		var puan := 0.0
		for v in vuruslar:
			if int(v["bant"]) == 2:
				continue
			var t := float(v["zaman"])
			var kare: float = round((t - faz) / periyot)
			var nokta: float = faz + kare * periyot
			if absf(t - nokta) <= FAZ_TOLERANS:
				puan += float(v["guc"])
		if puan > en_iyi:
			en_iyi = puan
			en_iyi_faz = faz
	return en_iyi_faz


# Vuruşları yarım vuruş ızgarasına oturtur: 0,05 sn'den yakınsa taşınır, değilse yerinde kalır.
static func izgaraya_oturt(vuruslar: Array[Dictionary], bpm: float, faz: float) -> Array[Dictionary]:
	if bpm <= 0.0 or vuruslar.is_empty():
		return vuruslar
	var yarim := 30.0 / bpm  # yarım vuruş (sn)
	var sonuc: Array[Dictionary] = []
	for v in vuruslar:
		var t := float(v["zaman"])
		var kare: float = round((t - faz) / yarim)
		var nokta: float = faz + kare * yarim
		var yeni := v.duplicate()
		if absf(t - nokta) <= IZGARA_TOLERANS:
			yeni["zaman"] = nokta
		sonuc.append(yeni)
	sonuc.sort_custom(func(a, b): return float(a["zaman"]) < float(b["zaman"]))
	return sonuc
