class_name SaldiriAkisi
extends RefCounted

# Oyunun ok akışını zamanlar: serbest bölüm (rastgele tekli oklar) → isim kartı → saldırı → ...
# Olay üretir, ok üretmez: { "tur": "uyari", "yon": int, "sure": float, "yol": int, "sapma": float,
# "yalanci": bool, "aldatmaca": bool },
# { "tur": "kart", "ad": String } ve duyurulu saldırılarda { "tur": "duyuru",
# "yon": int, "a": bool }. Zaman yalnızca ilerle() ile akar; oyun duraklayınca akış da durur.
# Adillik varışa göre: bir okun kalbe varışı yoldaki bir okun varışına sınır altında yakınsa
# (farklı yön 0,25 / aynı yön 0,12 sn) o okun doğuşu gerektiği kadar ertelenir.

enum Asama { SERBEST, KART, SALDIRI, DUYURU }
enum Ayna { GONDER, BEKLE, BITIR }  # Kıskaç ısırığı için ayna kalkanının durumu.

const ILK_SERBEST := 10.0
const SERBEST_BASLANGIC := 8.0
const SERBEST_TABAN := 3.0
const KART_SURESI := 1.0
const ILK_TEKLI_GECIKME := 0.6
const UYARI_SURESI := 0.3  # Uyarı parıltısından okun doğuşuna kadar geçen süre.
const DUYURU_ARALIGI := 0.4  # Ping-Pong duyurusunda ışıklar arası.
const DUYURU_SONRASI := 0.6  # Son duyuru ışığından ilk oka kadar.
const AYNA_YOKLAMA := 0.1    # Kıskaç aynayı beklerken ne sıklıkla yeniden bakar.
const AYNA_PAYI := 0.1       # Çift kalkana değdikten sonra bu kadar daha yolda sayılır (blok o karede
                             # sayılmamış olabilir; payın yokluğu kapanacak aynaya fazladan çift yollardı).
const MAVI_OLASILIK: Array[float] = [0.005, 0.015, 0.03, 0.05]  # Hız kademesine göre serbest tekli okta mavi şansı.
const MAVI_SOGUMA: float = 15.0        # İki mavi ok arası asgari bekleme (sn).
const MAVI_SURE_CARPANI: float = 1.55  # Mavi ok normal oktan %55 daha yavaş gelir.

var asama: int = Asama.SERBEST
var aktif_ad := ""
var ogretici_bekle: Callable  # func(ad: String) -> bool; true ise alan boşalana dek kartı tutar.
var mavi_ok_acik: bool = false  # Yalnızca ana sonsuz modda true; demo/bölüm/testlerde kapalı.
var mavi_ogretici_bekle: Callable  # func() -> bool; true ise ilk mavi oktan önce hologram öğretici açılır.
# Bölüm kancaları: boş değilse serbest bölüm sonunda Saldiri.sec yerine bu tanım kurulur.
var zorunlu_tanim: Dictionary = {}
# >= 0 ise saldırı bitince serbest süre serbest_suresi(t) yerine buna eşitlenir.
var serbest_sabit: float = -1.0
# Ulti nefesi (yetenekler spec §6.4): true iken ilerle() hiç olay üretmez, yalnız saat akar (bekle gibi).
var uretim_durdu := false

var _rng: RandomNumberGenerator
var _bekleyen_tanim := {}     # Serbest bölüm sonunda bir kez seçilen, alanı bekleyen saldırı.
var _serbest_kalan := ILK_SERBEST
var _tekli_sayac := ILK_TEKLI_GECIKME
var _sayac := 0.0          # KART: kalan süre; DUYURU/SALDIRI: bir sonraki ışığa/adıma kalan süre
var _adimlar: Array = []
var _adim_no := 0
var _a_tarafi := 0
var _duyurulu := false
var _duyuru_araligi := DUYURU_ARALIGI  # Saldırı tanımından; yoksa bugünkü 0,4 sn.
var _duyuru_serbest := false          # Duyuru sürerken normal tekli oklar da gelsin mi.
var _duyuru_tekli_sayac := 0.0        # Duyuru sürerken tekli okların kendi sayacı.
var _duyuru_no := 0
var _saat := 0.0           # Akışın kendi saati (yalnızca ilerle() ile akar)
var _varislar: Array = []  # Yoldaki okların kalbe varışları: { "an": float, "yon": int }
var _saldiri_son_varis := 0.0  # Yalnızca DUYURU/SALDIRI aşamalarında doğan saldırı oklarının en geç varışı.
var _bumerang_bitis_an := 0.0  # Aktif bumerang saldırısındaki son bumerangın ikinci varış anı (dolmadan serbest başlamaz).
var _bekleyen_tekli_yon := Yon.YOK  # Ertelenen tekli okun yönü (yeniden çekilmesin)
var _bekleyen_tekli_yol := [OkYolu.DUZ, 0.0]  # ve yolu/sapması
var _bekleyen_tekli_mavi: bool = false
var _mavi_soguma_bitis: float = 0.0
var _mavi_varis: float = 0.0
var _mavi_ogretici_bekliyor: bool = false
var _mavi_ogretici_oynuyor: bool = false
var _zorunlu_mavi: bool = false
var _ayna: CifteKalkan = null  # Oyunun ayna kalkanı (Kıskaç ısırıkları ona göre gelir).
var _cift_no := 0          # Isırık numarası (iki ok eşini bununla bulur).
var _ayna_kullanildi := false  # Bu Kıskaç'ta açık ayna ısırık karşıladı mı (bitince saldırı biter).
var _ayna_ciftleri: Array = []  # Yoldaki ısırıklar: { "kalkan": kalkana değme anı + AYNA_PAYI, "kalp": varış }
var _dogumlar := {}        # Saldırıda çıkan oklar: adım no → { "an": uyarı anı, "yol": kalbe varış süresi }


func _init(rng: RandomNumberGenerator, ilk_serbest: float = ILK_SERBEST) -> void:
	_rng = rng
	_serbest_kalan = ilk_serbest


static func serbest_suresi(t: float) -> float:
	var ilerleme := smoothstep(0.0, 1.0, clampf(t / Zorluk.TABAN_SURESI, 0.0, 1.0))
	return lerpf(SERBEST_BASLANGIC, SERBEST_TABAN, ilerleme)


# Yoldaki okların en geç varışına kalan süre (yolda ok yoksa 0). Bölüm, kademeyi bitirmek için
# son okun kalbe varmasını bununla bekler.
func kalan_varis() -> float:
	var en_gec := 0.0
	for v in _varislar:
		en_gec = maxf(en_gec, v["an"] - _saat)
	return en_gec


# Yalnızca aktif/son saldırının kendi oklarının en geç varışına kalan süre (serbest okları beklemez).
func saldiri_kalan_varis() -> float:
	return maxf(_saldiri_son_varis - _saat, 0.0)


func ayna_bagla(ayna: CifteKalkan) -> void:
	_ayna = ayna


# Kıskaç ısırığı (varışı varis_suresi_ sonra olacak karşılıklı çift) için ayna durumu.
# Kullanıcı (2026-12-06): Kıskaç'ta aynayı kullanmazsan ölürsün; ayna bitince Kıskaç biter.
#   GONDER: açık ayna bu çiftin varışına kadar açık kalıyor ve henüz kalkana değmemiş çiftlere ek
#           bir bloğu daha var; ya da bu saldırıda ayna hiç açılmadı (ısırıklar sürer).
#   BITIR:  bu saldırıda açılan ayna doldu / süresi yetmiyor.
#   BEKLE:  önceki saldırıdan kalan ayna hâlâ açık ama yetmiyor; kapanınca ısırıklar başlar.
func ayna_durumu(varis_suresi_: float) -> int:
	if _ayna == null:
		return Ayna.BITIR
	var bloklanmamis := _ayna_ciftleri.filter(func(cift): return cift["kalkan"] >= _saat).size()
	if _ayna.acik and _ayna.kalan_sure > varis_suresi_ and _ayna.kalan_blok > bloklanmamis:
		_ayna_kullanildi = true
		return Ayna.GONDER
	if _ayna_kullanildi:
		return Ayna.BITIR
	if _ayna.acik:
		return Ayna.BEKLE
	return Ayna.GONDER


# Ok üretmeden saati ilerletir (bölümde saldırılar arası bekleme); varışlar gerçek zamanla
# uyumlu kalır.
func bekle(delta: float) -> void:
	_saat += delta


# Serbest bölümü verilen süreyle baştan başlatır (bölüm motoru seviye başında çağırır).
func serbest_baslat(sure: float) -> void:
	asama = Asama.SERBEST
	_serbest_kalan = sure
	_tekli_sayac = ILK_TEKLI_GECIKME
	_bekleyen_tanim = {}


# Öğretici bitince bekleyen gerçek saldırıyı iptal eder ve serbest aralıktan devam eder (PLAN.md §57 C).
func saldiri_iptal(t: float) -> void:
	if _ayna != null and aktif_ad == "KISKAC":
		_ayna.hak_sil()
	aktif_ad = ""
	_adimlar.clear()
	_adim_no = 0
	_dogumlar.clear()
	_saldiri_son_varis = 0.0
	_bumerang_bitis_an = 0.0
	_ayna_kullanildi = false
	_duyurulu = false
	_duyuru_serbest = false
	_duyuru_no = 0
	serbest_baslat(serbest_sabit if serbest_sabit >= 0.0 else serbest_suresi(t))


func kalan_adim() -> int:
	return _adimlar.size() - _adim_no if asama == Asama.SALDIRI else 0


func ilerle(delta: float, t: float) -> Array:
	if uretim_durdu:
		_saat += delta
		return []
	_varislar = _varislar.filter(func(v): return v["an"] >= _saat)
	_ayna_ciftleri = _ayna_ciftleri.filter(func(cift): return cift["kalp"] >= _saat)
	var olaylar := []
	match asama:
		Asama.SERBEST:
			_serbest_ilerle(delta, t, olaylar)
		Asama.KART:
			_sayac -= delta
			if _sayac <= 0.0:
				if _duyurulu:
					asama = Asama.DUYURU
					if _duyuru_serbest:
						_duyuru_tekli_sayac = Zorluk.aralik(t) * 0.5
					_duyuru_ilerle(0.0, t, olaylar)  # İlk ışık kart biter bitmez.
				else:
					asama = Asama.SALDIRI
					_saldiri_ilerle(0.0, t, olaylar)  # İlk adım kart biter bitmez.
		Asama.DUYURU:
			_duyuru_ilerle(delta, t, olaylar)
			if _duyuru_serbest and asama == Asama.DUYURU:
				_duyuru_tekli_ilerle(delta, t, olaylar)
		Asama.SALDIRI:
			_saldiri_ilerle(delta, t, olaylar)
	_saat += delta
	return olaylar


# Oku şimdi doğurmayı dener. Varışı adilse olayı ekler ve 0 döner; değilse gereken
# ertelemeyi döner (olay eklenmez). Bumerang oku hem ilk hem ikinci varışını kaydeder.
func _uyari_dene(yon: int, sure: float, t: float, olaylar: Array, yol := OkYolu.DUZ, sapma := 0.0, yalanci := false, aldatmaca := false, mavi: bool = false, pingpong_ses: String = "", bumerang: bool = false) -> float:
	var bumerang_aktif := bumerang and not mavi
	var ok_varis := Zorluk.varis_suresi(t) * sure
	var varis := _saat + UYARI_SURESI + ok_varis * Arena.KALP_YOL_ORANI
	var varis2 := _saat + UYARI_SURESI + Bumerang.ikinci_varis_suresi(ok_varis) if bumerang_aktif else varis
	var gecikme := 0.0
	if bumerang_aktif:
		var ikinci_fark := varis2 - varis
		while true:
			var g1 := Saldiri.gereken_gecikme(varis + gecikme, yon, _varislar, false)
			if g1 > 0.0:
				gecikme += g1
				continue
			var g2 := Saldiri.gereken_gecikme(varis + gecikme + ikinci_fark, yon, _varislar, false)
			if g2 > 0.0:
				gecikme += g2
				continue
			break
	else:
		gecikme = Saldiri.gereken_gecikme(varis, yon, _varislar, mavi)
	if gecikme > 0.0:
		return gecikme
	_varislar.append({ "an": varis, "yon": yon, "mavi": mavi })
	if bumerang_aktif:
		_varislar.append({ "an": varis2, "yon": yon, "mavi": false })
		if asama == Asama.SALDIRI or asama == Asama.DUYURU:
			_bumerang_bitis_an = maxf(_bumerang_bitis_an, varis2)
	if mavi:
		_mavi_varis = varis
		_mavi_soguma_bitis = _saat + MAVI_SOGUMA
	if asama == Asama.SALDIRI or asama == Asama.DUYURU:
		_saldiri_son_varis = maxf(_saldiri_son_varis, varis2 if bumerang_aktif else varis)
	olaylar.append({
		"tur": "uyari", "yon": yon, "sure": sure, "yol": yol, "sapma": sapma, "yalanci": yalanci,
		"aldatmaca": aldatmaca, "mavi": mavi, "pingpong_ses": pingpong_ses, "bumerang": bumerang_aktif,
	})
	return 0.0


# Kıskaç ısırığı: iki ok karşılıklı taraflardan, aynı sapmayla (tam 180° simetrik) aynı anda doğar
# ve aynı anda varır (birbirine karşı adillikten muaf; ayna karşılar). İkisi de diğer oklara karşı denetlenir; biri ertelenmeliyse
# ikisi birlikte ertelenir.
func _isirik_dene(adim: Dictionary, t: float, olaylar: Array) -> float:
	var varis := _saat + UYARI_SURESI + Zorluk.varis_suresi(t) * Arena.KALP_YOL_ORANI
	var gecikme := maxf(Saldiri.gereken_gecikme(varis, adim["yon"], _varislar),
		Saldiri.gereken_gecikme(varis, adim["karsi"], _varislar))
	if gecikme > 0.0:
		return gecikme
	_varislar.append({ "an": varis, "yon": adim["yon"] })
	_varislar.append({ "an": varis, "yon": adim["karsi"] })
	if asama == Asama.SALDIRI or asama == Asama.DUYURU:
		_saldiri_son_varis = maxf(_saldiri_son_varis, varis)
	_cift_no += 1
	_ayna_ciftleri.append({
		"kalkan": _saat + UYARI_SURESI + Zorluk.varis_suresi(t) * (1.0 - Arena.KALKAN_VARIS_ORANI) + AYNA_PAYI,
		"kalp": varis,
	})
	for yon in [adim["yon"], adim["karsi"]]:
		olaylar.append({
			"tur": "uyari", "yon": yon, "sure": 1.0, "yol": adim["yol"], "sapma": adim["sapma"],
			"yalanci": false, "aldatmaca": false, "isirik": true, "cift": _cift_no,
		})
	return 0.0


const MAVI_KADEME_ESIKLERI: Array[float] = [0.0, 40.0, 100.0, 160.0]


func _mavi_olasilik(t: float) -> float:
	var idx: int = 0
	for i in range(1, MAVI_KADEME_ESIKLERI.size()):
		if t >= MAVI_KADEME_ESIKLERI[i]:
			idx = i
	return MAVI_OLASILIK[clampi(idx, 0, MAVI_OLASILIK.size() - 1)]


func _serbest_ilerle(delta: float, t: float, olaylar: Array) -> void:
	if _mavi_ogretici_oynuyor:
		if mavi_ogretici_bekle.is_valid() and mavi_ogretici_bekle.call():
			return
		_mavi_ogretici_oynuyor = false
	_serbest_kalan -= delta
	if _mavi_ogretici_bekliyor:
		# Alan boşalırken öğretici artık istenmiyorsa (ör. ulti ya da nefes sürüyor, yetenekler spec §8 #7)
		# bekleme bırakılır ve akış normal sürer; mavi öğretici sonraki mavi okta yine istenir.
		if mavi_ogretici_bekle.is_valid() and not mavi_ogretici_bekle.call():
			_mavi_ogretici_bekliyor = false
		elif kalan_varis() <= 0.0:
			_mavi_ogretici_bekliyor = false
			_mavi_ogretici_oynuyor = true
			_zorunlu_mavi = true
			_tekli_sayac = 0.0
			olaylar.append({ "tur": "mavi_ogretici" })
		return
	_tekli_sayac -= delta
	while _tekli_sayac <= 0.0 and (_serbest_kalan > 0.0 or _mavi_varis > _saat or _zorunlu_mavi or _bekleyen_tekli_mavi):
		if _bekleyen_tekli_yon == Yon.YOK:
			_bekleyen_tekli_yon = Yon.HEPSI[_rng.randi_range(0, 3)]
			var mavi_secildi: bool = false
			if _zorunlu_mavi:
				_zorunlu_mavi = false
				mavi_secildi = true
			elif mavi_ok_acik and _saat >= _mavi_soguma_bitis and _saat >= _mavi_varis:
				mavi_secildi = _rng.randf() < _mavi_olasilik(t)
			if mavi_secildi and mavi_ogretici_bekle.is_valid() and mavi_ogretici_bekle.call():
				_bekleyen_tekli_yon = Yon.YOK
				_bekleyen_tekli_mavi = false
				_mavi_ogretici_bekliyor = true
				if kalan_varis() <= 0.0:
					_mavi_ogretici_bekliyor = false
					_mavi_ogretici_oynuyor = true
					_zorunlu_mavi = true
					_tekli_sayac = 0.0
					olaylar.append({ "tur": "mavi_ogretici" })
				return
			_bekleyen_tekli_mavi = mavi_secildi
			_bekleyen_tekli_yol = [OkYolu.DUZ, 0.0] if mavi_secildi else Saldiri.hafif_acili(_rng)
		var sure_carpani: float = MAVI_SURE_CARPANI if _bekleyen_tekli_mavi else 1.0
		var gecikme := _uyari_dene(_bekleyen_tekli_yon, sure_carpani, t, olaylar,
			_bekleyen_tekli_yol[0], _bekleyen_tekli_yol[1], false, false, _bekleyen_tekli_mavi)
		if gecikme > 0.0:
			_tekli_sayac = gecikme
			break
		_bekleyen_tekli_yon = Yon.YOK
		_bekleyen_tekli_mavi = false
		_tekli_sayac += Zorluk.aralik(t)
	if _serbest_kalan <= 0.0 and _saat >= _mavi_varis and not _mavi_ogretici_bekliyor and not _mavi_ogretici_oynuyor and not _zorunlu_mavi and not _bekleyen_tekli_mavi:
		if _bekleyen_tanim.is_empty():
			if not zorunlu_tanim.is_empty():
				_bekleyen_tanim = zorunlu_tanim
			else:
				# Ana oyunda Kıskaç her zaman seçilebilir: ayna hakkını Kıskaç'ın kendisi verir (§43).
				_bekleyen_tanim = Saldiri.sec(t, aktif_ad, _rng, true)
		if ogretici_bekle.is_valid() and ogretici_bekle.call(_bekleyen_tanim["ad"]) and kalan_varis() > 0.0:
			return
		var tanim := _bekleyen_tanim
		_bekleyen_tanim = {}
		olaylar.append_array(saldiri_kur(tanim, t))


# Verilen saldırıyı başlatır (isim kartı aşamasına geçer) ve "kart" olayını döner. Serbest bölüm
# bunu havuzdan seçtiği saldırıyla çağırır; testler (ileride iki kişilik modda saldıran oyuncu)
# doğrudan çağırabilir.
func saldiri_kur(tanim: Dictionary, t: float) -> Array:
	_bekleyen_tanim = {}
	tanim = Saldiri.hal(tanim, t)
	tanim = Saldiri.varyant(tanim, t, _rng)
	# Kıskaç ayna hakkını verir; başka bir saldırıya geçilince kullanılmamış hak silinir (§43).
	var yeni_ad := String(tanim["ad"])
	if _ayna != null and aktif_ad == "KISKAC" and yeni_ad != "KISKAC":
		_ayna.hak_sil()
	aktif_ad = yeni_ad
	if _ayna != null and yeni_ad == "KISKAC":
		_ayna.hak_ver()
	_a_tarafi = _rng.randi_range(0, 3)
	_adimlar = Saldiri.ac(tanim, _a_tarafi, _rng.randi_range(0, 1) == 0, _rng)
	_adim_no = 0
	_dogumlar.clear()
	_saldiri_son_varis = 0.0
	_bumerang_bitis_an = 0.0
	_ayna_kullanildi = false
	_duyurulu = tanim.get("duyuru", false)
	_duyuru_araligi = float(tanim.get("duyuru_araligi", DUYURU_ARALIGI))
	_duyuru_serbest = bool(tanim.get("duyuru_serbest", false))
	_duyuru_tekli_sayac = 0.0
	_duyuru_no = 0
	_bekleyen_tekli_yon = Yon.YOK
	_bekleyen_tekli_mavi = false
	_sayac = KART_SURESI + tanim.get("kart_sonrasi", 0.0)
	asama = Asama.KART
	return [{ "tur": "kart", "ad": aktif_ad }]


# Ping-Pong duyurusu: her adımın tarafı sırayla bir ışık + sesle bildirilir; yeni ok doğmaz.
func _duyuru_ilerle(delta: float, t: float, olaylar: Array) -> void:
	_sayac -= delta
	while _sayac <= 0.0 and asama == Asama.DUYURU:
		if _duyuru_no < _adimlar.size():
			var yon: int = _adimlar[_duyuru_no]["yon"]
			olaylar.append({ "tur": "duyuru", "yon": yon, "a": yon == _a_tarafi })
			_duyuru_no += 1
			_sayac += _duyuru_araligi if _duyuru_no < _adimlar.size() else DUYURU_SONRASI
		else:
			asama = Asama.SALDIRI
			_saldiri_ilerle(0.0, t, olaylar)


# Duyuru sürerken normal tekli okları doğurur (bölüm tablosunda duyuru_serbest). Mavi ok yok;
# adillik _uyari_dene ile aynen korunur.
func _duyuru_tekli_ilerle(delta: float, t: float, olaylar: Array) -> void:
	_duyuru_tekli_sayac -= delta
	while _duyuru_tekli_sayac <= 0.0:
		var yol := Saldiri.hafif_acili(_rng)
		var gecikme := _uyari_dene(_rng.randi_range(0, 3), 1.0, t, olaylar, yol[0], yol[1])
		if gecikme > 0.0:
			_duyuru_tekli_sayac = gecikme
			break
		_duyuru_tekli_sayac += Zorluk.aralik(t)


func _saldiri_ilerle(delta: float, t: float, olaylar: Array) -> void:
	_sayac -= delta
	while _sayac <= 0.0 and _adim_no < _adimlar.size():
		var adim: Dictionary = _adimlar[_adim_no]
		if adim["isirik"]:
			match ayna_durumu(UYARI_SURESI + Zorluk.varis_suresi(t) * Arena.KALP_YOL_ORANI):
				Ayna.BITIR:
					_adim_no = _adimlar.size()
					break
				Ayna.BEKLE:
					_sayac = AYNA_YOKLAMA
					break
		var gecikme := _isirik_dene(adim, t, olaylar) if adim["isirik"] \
			else _uyari_dene(adim["yon"], adim["sure"], t, olaylar, adim["yol"], adim["sapma"], adim["yalanci"], adim["aldatmaca"], false, String(adim.get("pingpong_ses", "")), bool(adim.get("bumerang", false)))
		if gecikme > 0.0:
			_sayac = gecikme
			break
		var ok_varis_suresi: float = Zorluk.varis_suresi(t) * adim["sure"]
		var ilk_varis: float = _saat + UYARI_SURESI + ok_varis_suresi * Arena.KALP_YOL_ORANI
		var dogum_kaydi := { "an": _saat, "yol": ok_varis_suresi * Arena.KALP_YOL_ORANI, "varis": ilk_varis }
		if bool(adim.get("bumerang", false)):
			dogum_kaydi["ikinci_varis"] = _saat + UYARI_SURESI + Bumerang.ikinci_varis_suresi(ok_varis_suresi)
		_dogumlar[_adim_no] = dogum_kaydi
		_adim_no += 1
		if _adim_no < _adimlar.size():
			var sonraki: Dictionary = _adimlar[_adim_no]
			var bz: Dictionary = sonraki.get("bumerang_zaman", {})
			if not bz.is_empty():
				var sonraki_kalp: float = Zorluk.varis_suresi(t) * float(sonraki["sure"]) * Arena.KALP_YOL_ORANI
				match String(bz["tur"]):
					"aralik":
						_sayac = float(bz["sure"])
					"orta":
						var ref_kayit: Dictionary = _dogumlar[int(bz["ref"])]
						var orta_varis: float = (float(ref_kayit["varis"]) + float(ref_kayit["ikinci_varis"])) * 0.5
						_sayac = maxf(orta_varis - UYARI_SURESI - sonraki_kalp - _saat, 0.0)
					"sonra":
						var ref_kayit: Dictionary = _dogumlar[int(bz["ref"])]
						var hedef_varis: float = float(ref_kayit["ikinci_varis"]) + float(bz["pay"])
						_sayac = maxf(hedef_varis - UYARI_SURESI - sonraki_kalp - _saat, 0.0)
			elif sonraki["capa"] != null and _dogumlar.has(sonraki["capa"][0]):
				# Çapalı ok: j. ok yolunun "oran" kadarını aldığında çıkar.
				var capa: Dictionary = _dogumlar[sonraki["capa"][0]]
				_sayac = maxf(capa["an"] + sonraki["capa"][1] * capa["yol"] - _saat, 0.0)
			else:
				_sayac += Saldiri.bekleme(adim["carpan"], Zorluk.aralik(t), adim["yon"], sonraki["yon"])
	if _adim_no >= _adimlar.size():
		if _bumerang_bitis_an > _saat:
			return  # Bekleyen/dönen bumerang varken saldırı bitmez, serbest ok/yeni saldırı başlamaz.
		asama = Asama.SERBEST
		_serbest_kalan = serbest_sabit if serbest_sabit >= 0.0 else serbest_suresi(t)
		_tekli_sayac = Zorluk.aralik(t)
		# Kıskaç bitti: kullanılmamış ayna hakkı silinir (§43).
		if _ayna != null and aktif_ad == "KISKAC":
			_ayna.hak_sil()
