class_name RitimHaritasi
extends RefCounted

# Vuruşları adil, yönlü oklara çevirir: güçlü vuruşlar seçilir, aralarında en az boşluk kalır,
# yön banttan ve önceki oktan türer. Aynı şarkı + aynı tohum = aynı harita.
# Sayılar tek yerde: aşağıdaki sabitler.

const KOLAY := 0
const ORTA := 1
const ZOR := 2

const GUC_ORANLARI: Array[float] = [0.35, 0.60, 0.85]  # Zorluğa göre en güçlü vuruş oranı.
const ASGARI_BOSLUK := 0.25      # Ardışık oklar arası en az (sn).
const TERS_BOSLUK := 0.35        # Ters yön (180°) için en az (sn).
const EKSEN_DEGISTIR := 0.35     # Aynı eksende öbür uca geçmek için en az (sn).
const VURGU_ESIGI := 0.9         # Bu güçteki vuruş önceki okun tersine sıçrar.
const AYNI_YON_EN_COK := 3       # Aynı yön art arda en çok.
const GUC_TOLERANS := 0.000001   # Eşik karşılaştırmasında kayan nokta payı.


# Vuruşlardan harita: { "zaman": sn, "yon": Yon.* }, zamana göre sıralı.
static func olustur(vuruslar: Array[Dictionary], zorluk: int, tohum: int = 1) -> Array[Dictionary]:
	var sonuc: Array[Dictionary] = []
	if vuruslar.is_empty():
		return sonuc
	var esik := _guc_esigi(vuruslar, zorluk)
	var rng := RandomNumberGenerator.new()
	rng.seed = tohum
	for v in vuruslar:
		var guc := float(v["guc"])
		if guc < esik - GUC_TOLERANS:
			continue
		var zaman := float(v["zaman"])
		var bant := int(v["bant"])
		var onceki: Dictionary = sonuc[-1] if not sonuc.is_empty() else {}
		var dt := 1e9
		if not onceki.is_empty():
			dt = zaman - float(onceki["zaman"])
		var yon := _yon_sec(bant, guc, onceki, dt, rng)
		if _ardisik(sonuc, yon) >= AYNI_YON_EN_COK:
			yon = (yon + 1) % 4  # Saat yönündeki komşu.
		if not onceki.is_empty():
			if dt < _gereken(int(onceki["yon"]), yon):
				# Çakışmada güçlü vuruş kalır: yeni vuruş daha güçlüyse ve bir öncekine de uyuyorsa yer değiştirir.
				if guc > float(onceki["guc"]) \
						and (sonuc.size() < 2 or zaman - float(sonuc[-2]["zaman"]) >= _gereken(int(sonuc[-2]["yon"]), yon)):
					sonuc[-1] = {"zaman": zaman, "yon": yon, "guc": guc}
				continue
		sonuc.append({"zaman": zaman, "yon": yon, "guc": guc})
	for v in sonuc:
		v.erase("guc")
	return sonuc


# Zorluğa göre güç eşiği: vuruşların en güçlü %35 / %60 / %85'i.
static func _guc_esigi(vuruslar: Array[Dictionary], zorluk: int) -> float:
	var oran: float = GUC_ORANLARI[clampi(zorluk, KOLAY, ZOR)]
	var gucler: Array[float] = []
	for v in vuruslar:
		gucler.append(float(v["guc"]))
	gucler.sort()
	var i := int(floor((1.0 - oran) * gucler.size()))
	return gucler[clampi(i, 0, gucler.size() - 1)]


# Bandın ekseni: 0 yatay (bas), 1 dikey (tiz), -1 orta (eksen yok).
static func _bant_ekseni(bant: int) -> int:
	if bant == 0:
		return 0
	if bant == 2:
		return 1
	return -1


static func _eksen(yon: int) -> int:
	return 0 if (yon == Yon.SAG or yon == Yon.SOL) else 1


static func _gereken(onceki_yon: int, yon: int) -> float:
	return TERS_BOSLUK if yon == Yon.ters(onceki_yon) else ASGARI_BOSLUK


# Sonuçta sondan kaç tane `yon` var (yeni ok eklenirse kaçıncı olur).
static func _ardisik(sonuc: Array[Dictionary], yon: int) -> int:
	var sayi := 0
	for i in range(sonuc.size() - 1, -1, -1):
		if int(sonuc[i]["yon"]) == yon:
			sayi += 1
		else:
			break
	return sayi


static func _yon_sec(bant: int, guc: float, onceki: Dictionary, dt: float, rng: RandomNumberGenerator) -> int:
	if onceki.is_empty():
		return _ilk_yon(bant, rng)
	var onceki_yon := int(onceki["yon"])
	# Vurgulu vuruş: önceki okun tersine sıçra; ters yön boşluğu yetmiyorsa komşuya git.
	if guc >= VURGU_ESIGI:
		if dt >= TERS_BOSLUK:
			return Yon.ters(onceki_yon)
		return (onceki_yon + 1) % 4
	if bant == 1:
		return (onceki_yon + 1) % 4  # Orta bant: önceki okun saat yönü komşusu.
	var eksen := _bant_ekseni(bant)
	if _eksen(onceki_yon) == eksen:
		if dt >= EKSEN_DEGISTIR:
			return Yon.ters(onceki_yon)  # Eksenin öbür ucu.
		return onceki_yon  # Sık vuruş: aynı yönde kal (ters yön kuralına takılmasın).
	return (onceki_yon + 1) % 4  # Önceki ok bu eksende değil: saat yönü komşusu.


static func _ilk_yon(bant: int, rng: RandomNumberGenerator) -> int:
	if bant == 0:
		return Yon.SAG if rng.randi_range(0, 1) == 0 else Yon.SOL
	if bant == 2:
		return Yon.YUKARI if rng.randi_range(0, 1) == 0 else Yon.ASAGI
	return Yon.HEPSI[rng.randi_range(0, 3)]
