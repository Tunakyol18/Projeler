class_name BolumTablolari

# Bölüm 2.0 seviye tabloları (PLAN.md §40). Her saldırının 7 seviyesi + 3 aşamalı boss'u var;
# motor (BolumAkisi) ortaktır. Zorluk eğrisi (kullanıcı, 2026-12-11): 1–3 ısınma, 3'ten sonra
# belirgin zorlaşır, 5'ten sonra ana oyunun tavanını aşar ("illallah").
#
# Satır: { "hiz": float, "asiri": float, "saldiri_sayisi": int, "serbest": float,
#          "saldiri": Dictionary, "hak": bool }
#   hiz          → ana oyunun o saniyesindeki varış/aralık eğrisi (Zorluk, 0–160).
#   asiri        → 0–1, tavanın ötesi (Zorluk.VARIS_ASIRI / ARALIK_ASIRI'ya doğru).
#   serbest      → seviye başındaki serbest bölüm süresi (sn).
#   saldiri      → saldırı tanımının üstüne yazılan alanlar (adimlar, kenar, adet, duyuru_* ...).
#   hak          → seviye başında ayna kalkanı hakkı verilsin mi (cifte_kalkan saldırıları).
# Boss: { "hiz", "nefes", "asamalar": [ { "asiri": float, "dalgalar": [Dictionary, ...] }, ... ] }.
#
# Tüm sayılar burada; hissi değiştirmek için yalnızca bu dosya değişir.

const R := Saldirilar.RASTGELE
const E := Saldirilar.EKSEN

# Ortak seviye iskeleti: [hiz, asiri, saldiri_sayisi, serbest].
const ISKELET := [
	[0.0, 0.0, 3, 6.0],
	[30.0, 0.0, 3, 6.0],
	[60.0, 0.0, 4, 5.0],
	[110.0, 0.0, 4, 5.0],
	[160.0, 0.0, 5, 4.0],
	[160.0, 0.35, 5, 4.0],
	[160.0, 0.65, 6, 3.0],
]  # Kullanıcı (2026-12-18): ustalıklar çok uzundu, 8. seviye kaldırıldı (7 seviye + boss).
const BOSS_HIZ := 160.0
const BOSS_NEFES := 0.9
const BOSS_ASIRI := [0.5, 0.8, 1.0]  # Aşama başına.
# Kullanıcı (2026-12-18): boss'lar yarıya indi. Aşama başına tutulan dalga sayısı; her aşamanın son
# (en sert) dalgaları tutulur → 9 yerine 4 dalga, final dalgası korunur.
const BOSS_DALGA_SAYISI := [1, 1, 2]
const DEVAM_BEDELLERI := [1, 1, 1, 2, 2, 2, 3, 4]  # Kullanıcı: bölümler zaten zor, bedeller düşük kalsın.

static var _onbellek := {}


static func tablo(ad: String) -> Dictionary:
	if not _onbellek.has(ad):
		var seviyeler := _seviye_tanimlari(ad)
		_onbellek[ad] = varsayilan_tablo(ad) if seviyeler.is_empty() else _kur(ad, seviyeler, _boss_tanimlari(ad))
	return _onbellek[ad]


# Tablosu olmayan (ileride eklenecek) saldırı: eski bölüm gibi 4 seviye, boss yok.
static func varsayilan_tablo(ad: String) -> Dictionary:
	var tanim := Saldirilar.bul(ad)
	var seviyeler := []
	for hiz in [0.0, 40.0, 100.0, 160.0]:
		seviyeler.append({
			"hiz": hiz, "asiri": 0.0, "saldiri_sayisi": 2, "serbest": 0.0, "saldiri": {},
			"hak": bool(tanim.get("cifte_kalkan", false)),
		})
	return {"seviyeler": seviyeler, "boss": {}, "devam_bedelleri": [1, 1, 2, 2]}


static func seviye_sayisi(ad: String) -> int:
	return tablo(ad)["seviyeler"].size()


static func boss_var(ad: String) -> bool:
	return not tablo(ad)["boss"].is_empty()


# seviye 0 tabanlı; seviye == seviye_sayisi() boss demek.
static func devam_bedeli(ad: String, seviye: int) -> int:
	var bedeller: Array = tablo(ad)["devam_bedelleri"]
	return int(bedeller[clampi(seviye, 0, bedeller.size() - 1)])


# Saldırının ana oyun tanımının üstüne tablo satırındaki alanları yazar. Tablo bir şey yazıyorsa
# ana oyunun hıza bağlı "haller"i silinir (yoksa Kuşatma'nın halleri tablonun adımlarını ezer).
static func saldiri_tanimi(ad: String, ek: Dictionary) -> Dictionary:
	var tanim := Saldirilar.bul(ad).merged(ek, true)
	if not ek.is_empty():
		tanim["haller"] = []
		tanim.erase("cesitli_den")
	return tanim


static func _kur(ad: String, seviyeler: Array, boss_dalgalari: Array) -> Dictionary:
	var hak := bool(Saldirilar.bul(ad).get("cifte_kalkan", false))
	var satirlar := []
	for i in ISKELET.size():
		var k: Array = ISKELET[i]
		satirlar.append({
			"hiz": k[0], "asiri": k[1], "saldiri_sayisi": k[2], "serbest": k[3],
			"saldiri": seviyeler[i], "hak": hak,
		})
	var asamalar := []
	for i in boss_dalgalari.size():
		var dalgalar: Array = boss_dalgalari[i]
		var tut: int = mini(BOSS_DALGA_SAYISI[i], dalgalar.size())
		asamalar.append({"asiri": BOSS_ASIRI[i], "dalgalar": dalgalar.slice(dalgalar.size() - tut)})
	return {
		"seviyeler": satirlar,
		"boss": {"hiz": BOSS_HIZ, "nefes": BOSS_NEFES, "asamalar": asamalar},
		"devam_bedelleri": DEVAM_BEDELLERI.duplicate(),
	}


# Her saldırının 7 seviyelik tanım farkları.
static func _seviye_tanimlari(ad: String) -> Array:
	match ad:
		"YAGMUR":
			return [
				_yagmur(9, 0.35, [0]), _yagmur(11, 0.33, [0]), _yagmur(13, 0.30, [0]),
				_yagmur(15, 0.28, [0]), _yagmur(17, 0.26, [0]), _yagmur(18, 0.25, [0]),
				_yagmur(20, 0.24, [0, 2]),
			]
		"FIRTINA":
			return [
				_firtina(5, 2, 3, 0.35, 0.9), _firtina(6, 2, 3, 0.33, 0.85), _firtina(6, 2, 4, 0.32, 0.8),
				_firtina(7, 3, 4, 0.30, 0.7), _firtina(8, 3, 4, 0.28, 0.65), _firtina(8, 3, 5, 0.26, 0.6),
				_firtina(9, 3, 5, 0.25, 0.55),
			]
		"PINGPONG":
			return [
				_pingpong("eksen", 3, 3, 0.40), _pingpong("eksen", 4, 4, 0.40), _pingpong("eksen", 5, 6, 0.36),
				_pingpong("dort", 4, 5, 0.36), _pingpong("dort", 5, 6, 0.32), _pingpong("dort", 6, 8, 0.30),
				_pingpong("dort", 8, 9, 0.28),
			]
		"GIRDAP":
			return [
				_girdap(6, 0.70, 1.5, "sag"), _girdap(7, 0.65, 1.5, "sag"), _girdap(8, 0.60, 1.4, "sol"),
				_girdap(9, 0.55, 1.4, "karisik"), _girdap(10, 0.50, 1.3, "karisik"),
				_girdap(12, 0.48, 1.3, "karisik"), _girdap(14, 0.46, 1.25, "karisik"),
			]
		"ALDATMACA":
			return [
				_aldatmaca(2, 3, 0.35, 3.2), _aldatmaca(2, 3, 0.33, 3.2), _aldatmaca(3, 3, 0.32, 3.2),
				_aldatmaca(3, 4, 0.30, 3.0), _aldatmaca(3, 4, 0.28, 3.0), _aldatmaca(4, 4, 0.26, 3.0),
				_aldatmaca(4, 5, 0.25, 2.8),
			]
		"KISKAC":
			return [
				_kiskac(0.80, 0.5), _kiskac(0.75, 0.5), _kiskac(0.70, 0.45), _kiskac(0.62, 0.4),
				_kiskac(0.55, 0.35), _kiskac(0.50, 0.3), _kiskac(0.45, 0.3),
			]
		"KUSATMA":
			return [
				_kusatma(7, 0.65, 1.5, false), _kusatma(8, 0.62, 1.6, false), _kusatma(9, 0.60, 1.8, false),
				_kusatma(10, 0.58, 2.0, false), _kusatma(11, 0.55, 2.4, true), _kusatma(12, 0.52, 2.6, true),
				_kusatma(13, 0.50, 2.8, true),
			]
		"BUMERANG":
			return [
				_bumerang(1, 1, ["A", "C"], 1.0),
				_bumerang(1, 2, ["A", "B", "C"], 1.0),
				_bumerang(2, 2, ["A", "B", "C"], 1.0),
				_bumerang(2, 3, ["A", "B", "C"], 0.98),
				_bumerang(3, 3, ["A", "B", "C"], 0.95),
				_bumerang(3, 4, ["A", "B", "C"], 0.92),
				_bumerang(4, 4, ["A", "B", "C"], 0.88),
			]
	return []


# Boss: 3 aşama × 3 dalga tanımlı; BOSS_DALGA_SAYISI kadarı (son dalgalar) oynar.
static func _boss_tanimlari(ad: String) -> Array:
	match ad:
		"YAGMUR":
			return [
				[_yagmur(18, 0.25, [0]), _yagmur(20, 0.25, [0, 2]), _yagmur(20, 0.24, [0, 2])],
				[_yagmur(22, 0.23, [0, 2]), _yagmur(22, 0.23, [0]), _yagmur(24, 0.22, [0, 2])],
				[_yagmur(24, 0.22, [0, 2]), _yagmur(26, 0.21, [0, 2]), _yagmur(30, 0.20, [0, 2])],
			]
		"FIRTINA":
			return [
				[_firtina(9, 3, 5, 0.26, 0.6), _firtina(9, 3, 5, 0.26, 0.6), _firtina(9, 3, 5, 0.26, 0.6)],
				[_firtina(10, 4, 5, 0.24, 0.5), _firtina(10, 4, 5, 0.24, 0.5), _firtina(10, 4, 5, 0.24, 0.5)],
				[_firtina(11, 4, 6, 0.22, 0.45), _firtina(11, 4, 6, 0.22, 0.45), _firtina(14, 4, 6, 0.22, 0.4)],
			]
		"PINGPONG":
			return [
				[_pingpong("dort", 7, 8, 0.30), _pingpong("dort", 7, 8, 0.30), _pingpong("dort", 7, 8, 0.30)],
				[_pingpong("dort", 8, 9, 0.28), _pingpong("dort", 8, 9, 0.28), _pingpong("dort", 8, 9, 0.28)],
				[_pingpong("dort", 9, 10, 0.26), _pingpong("dort", 9, 10, 0.26), _pingpong("dort", 11, 12, 0.26)],
			]
		"GIRDAP":
			return [
				[_girdap(12, 0.48, 1.3, "karisik"), _girdap(12, 0.48, 1.3, "sol"), _girdap(12, 0.48, 1.3, "karisik")],
				[_girdap(14, 0.46, 1.25, "karisik"), _girdap(14, 0.46, 1.25, "sag"), _girdap(16, 0.46, 1.25, "karisik")],
				[_girdap(16, 0.45, 1.2, "karisik"), _girdap(16, 0.45, 1.2, "sol"), _girdap(20, 0.45, 1.2, "karisik")],
			]
		"ALDATMACA":
			return [
				[_aldatmaca(4, 4, 0.26, 3.0), _aldatmaca(4, 4, 0.26, 3.0), _aldatmaca(4, 4, 0.26, 3.0)],
				[_aldatmaca(4, 5, 0.25, 2.8), _aldatmaca(4, 5, 0.25, 2.8), _aldatmaca(4, 5, 0.25, 2.8)],
				[_aldatmaca(5, 5, 0.24, 2.8), _aldatmaca(5, 5, 0.24, 2.8), _aldatmaca(6, 5, 0.22, 2.8)],
			]
		"KISKAC":
			return [
				[_kiskac(0.50, 0.3), _kiskac(0.50, 0.3), _kiskac(0.50, 0.3)],
				[_kiskac(0.45, 0.28), _kiskac(0.45, 0.28), _kiskac(0.45, 0.28)],
				[_kiskac(0.40, 0.25), _kiskac(0.40, 0.25), _kiskac(0.36, 0.25)],
			]
		"KUSATMA":
			return [
				[_kusatma(12, 0.52, 2.6, true), _kusatma(12, 0.52, 2.6, true), _kusatma(12, 0.52, 2.6, true)],
				[_kusatma(13, 0.50, 2.8, true), _kusatma(13, 0.50, 2.8, true), _kusatma(13, 0.50, 2.8, true)],
				[_kusatma(14, 0.48, 3.0, true), _kusatma(14, 0.48, 3.0, true), _kusatma(18, 0.45, 3.0, true)],
			]
		"BUMERANG":
			return [
				[_bumerang_sira(["A", "B", "A"], 0.95), _bumerang_sira(["C", "B", "C"], 0.95), _bumerang_sira(["B", "A", "C", "B"], 0.92)],
				[_bumerang_sira(["B", "C", "B", "C"], 0.90), _bumerang_sira(["C", "B", "A", "B"], 0.90), _bumerang_sira(["B", "B", "C", "B"], 0.88)],
				[_bumerang_sira(["B", "C", "B", "C", "B"], 0.85), _bumerang_sira(["C", "B", "C", "B", "C"], 0.85), _bumerang_sira(["B", "C", "A", "B", "C", "B"], 0.82)],
			]
	return []


# --- Saldırı başına tanım üreticileri ---

# Yağmur: sayi ok, "taraflar" sırasıyla eşit parçalara bölünmüş kenarlardan (göreli yön).
static func _yagmur(sayi: int, ara: float, taraflar: Array) -> Dictionary:
	var adimlar := []
	for i in sayi:
		adimlar.append([taraflar[i * taraflar.size() / sayi], ara])
	return {"adimlar": adimlar}


static func _firtina(sayi: int, en_az: int, en_cok: int, ici: float, arasi: float) -> Dictionary:
	return {"saganak": {"sayi": sayi, "boyut": [en_az, en_cok], "ici": ici, "arasi": arasi}}


# Ping-Pong: 12 eksen adımı (adet ilk N'ini seçer); kenar "dort" yönü dört kenara açar.
static func _pingpong(kenar: String, en_az: int, en_cok: int, duyuru: float, serbest := false) -> Dictionary:
	var adimlar := []
	for ara in [0.45, 0.40, 0.35, 0.30, 0.25, 0.25, 0.25, 0.25, 0.25, 0.25, 0.25, 0.25]:
		adimlar.append([E, ara, 0.65])
	var tanim := {"adimlar": adimlar, "kenar": kenar, "adet": [en_az, en_cok], "duyuru_araligi": duyuru}
	if serbest:
		tanim["duyuru_serbest"] = true
	return tanim


# Girdap: sarmal yol; desen yön değişimini belirler. sag 0,1,2,3…  sol 0,3,2,1…
# karisik 4'te bir yön değiştirir; zikzak +1,+2,-1,+2 adımlarıyla atlar.
static func _girdap(sayi: int, ara: float, sure: float, desen: String) -> Dictionary:
	var adimlar := []
	var yon := 0
	for i in sayi:
		adimlar.append([yon, ara, sure])
		match desen:
			"sag":
				yon += 1
			"sol":
				yon -= 1
			"karisik":
				yon += 1 if (i / 4) % 2 == 0 else -1
			"zikzak":
				yon += [1, 2, -1, 2][i % 4]
		yon = posmod(yon, 4)
	return {"adimlar": adimlar}


# Aldatmaca: tur başına bir yavaş ok (sarı onda kalır) + onu sollayan "hizli" normal ok.
# İlk hızlı, yavaş ok yolun 1/4'ündeyken çıkar; sonraki turun yavaşı öncekinin 3/4'ünde.
# rng verilirse (sonsuz mod 500+) sonraki tur tarafları ve hızlı ok tarafları rastgele seçilir.
static func _aldatmaca(tur: int, hizli: int, ara: float, yavas: float, rng: RandomNumberGenerator = null) -> Dictionary:
	var adimlar := []
	var onceki_yavas := -1
	var onceki_taraf := -1
	for k in tur:
		var taraf: int
		if rng == null:
			taraf = [0, 2, 1, 3][k % 4]
		elif k == 0:
			taraf = 0
		else:
			taraf = rng.randi_range(0, 3)
			while taraf == onceki_taraf:
				taraf = rng.randi_range(0, 3)
		onceki_taraf = taraf
		var yavas_no := adimlar.size()
		var yavas_adim := [taraf, 0.0, yavas]
		if onceki_yavas >= 0:
			yavas_adim.append([onceki_yavas, 0.75])
		adimlar.append(yavas_adim)
		for j in hizli:
			var hizli_taraf: int
			if rng == null:
				hizli_taraf = (taraf + [0, 2, 1, 3][j % 4]) % 4
			elif j == 0:
				hizli_taraf = taraf
			else:
				hizli_taraf = rng.randi_range(0, 3)
			var bekle := ara if j < hizli - 1 else 0.0
			if j == 0:
				adimlar.append([hizli_taraf, bekle, 1.0, [yavas_no, 0.25]])
			else:
				adimlar.append([hizli_taraf, bekle, 1.0])
		onceki_yavas = yavas_no
	return {"adimlar": adimlar}


# Kıskaç: ayna en çok 6 ısırık karşılar; 10 ısırık ki saldırıyı ayna bitirsin.
static func _kiskac(ara: float, kart_sonrasi: float) -> Dictionary:
	var adimlar := []
	for i in 10:
		adimlar.append([R, ara])
	return {"adimlar": adimlar, "kart_sonrasi": kart_sonrasi}


# Kuşatma: yavaş ve çok ok; rastgele değilse 0,2,1,3 sırasıyla döner.
static func _kusatma(sayi: int, ara: float, sure: float, rastgele: bool) -> Dictionary:
	var adimlar := []
	for i in sayi:
		adimlar.append([R if rastgele else [0, 2, 1, 3][i % 4], ara, sure])
	return {"adimlar": adimlar}


# Bumerang: figür aralığı + izin verilen figür havuzu + aralık çarpanı (adillik her zaman korunur).
static func _bumerang(en_az: int, en_cok: int, figurler: Array, aralik_carpani: float) -> Dictionary:
	return {
		"bumerang_figur_sayisi": [en_az, en_cok],
		"bumerang_figurler": figurler,
		"bumerang_aralik_carpani": aralik_carpani,
	}


# Bumerang boss dalgaları: sabit figür dizisi (ör. Örgü + Yankı + Çağrı/cevap).
static func _bumerang_sira(sira: Array, aralik_carpani: float) -> Dictionary:
	return {
		"bumerang_sira": sira,
		"bumerang_aralik_carpani": aralik_carpani,
	}
