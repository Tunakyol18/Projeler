class_name BolumAkisi
extends RefCounted

# Bölüm 2.0 (PLAN.md §40, tasarım 2026-12-11): sıralı seviyeler + boss. Saldırıya özgü her şey
# BolumTablolari'nda; bu motor ortaktır ve içeride ana oyunun SaldiriAkisi'nı kullanır (adillik,
# ışıklar, duyuru aynen). Ok üreticiye SaldiriAkisi ile aynı arayüzü sunar:
#   ilerle(delta, _t) -> olaylar
# İç akışın olayları (uyari, kart, duyuru) geçirilir; ek olaylar:
#   { "tur": "seviye", "seviye": int, "boss": bool, "hak": bool } — seviye/boss başladı
#   { "tur": "hak" }                                  — ayna şartlı saldırıda her karttan önce
#   { "tur": "boss_asama", "asama": int }             — 0, 1, 2
#   { "tur": "boss_darbe", "dalga": int, "toplam": int } — dalga atlatıldı (1 tabanlı)
#   { "tur": "zafer" }                                — bölüm tamamlandı; tamamlandi = true
# Normal seviye: seviye olayı → SEVIYE_NEFESI → serbest bölüm + saldiri_sayisi saldırı →
# son ok kalbe varınca SEVIYE_ARASI bekle → sonraki seviye / boss / zafer.
# Boss: seviye (boss) + boss_asama 0 → nefes → dalgalar; her dalga bitince boss_darbe, aşama
# değişirse boss_asama; son dalgada zafer.

enum Asama { NEFES, SALDIRI, BEKLEME, BITTI }

const SEVIYE_NEFESI := 1.5
const SEVIYE_ARASI := 0.8

var ad: String
var seviye: int          # 0 tabanlı; == seviye_sayisi() ise boss
var tamamlandi := false

var _akis: SaldiriAkisi
var _tablo: Dictionary
var _asama: int = Asama.NEFES
var _sayac := 0.0
var _kart_sayisi := 0
var _basladi := false
var _dalga := 0          # Boss'taki dalga indeksi (0 tabanlı).
var _dalgalar: Array = []  # Boss dalgaları: [{ "tanim": Dictionary, "asama": int }, ...]
var _boss_asama := -1


func _init(rng: RandomNumberGenerator, ad_: String, baslangic_seviye: int = 0) -> void:
	ad = ad_
	_tablo = BolumTablolari.tablo(ad)
	# Boss'u olmayan tabloda son seviye seviye_sayisi()-1'dir; taşan başlangıcı kırp.
	var en_yuksek := seviye_sayisi() if boss_var() else maxi(seviye_sayisi() - 1, 0)
	seviye = clampi(baslangic_seviye, 0, en_yuksek)
	_akis = SaldiriAkisi.new(rng)
	_dalgalar = _boss_dalgalari()


func seviye_sayisi() -> int:
	return _tablo["seviyeler"].size()


func boss_var() -> bool:
	return not _tablo["boss"].is_empty()


func boss_mu() -> bool:
	return boss_var() and seviye >= seviye_sayisi()


func boss_dalga_sayisi() -> int:
	return _dalgalar.size()


func hiz_saniyesi() -> float:
	if boss_mu():
		return float(_tablo["boss"]["hiz"])
	var satir: Dictionary = _tablo["seviyeler"][clampi(seviye, 0, seviye_sayisi() - 1)]
	return float(satir["hiz"])


# 0–1: ana oyunun tavanının ötesi (Zorluk.asiri). Boss'ta aşamaya göre artar.
func asiri() -> float:
	if boss_mu():
		var asamalar: Array = _tablo["boss"].get("asamalar", [])
		if asamalar.is_empty():
			return 0.0
		return float(asamalar[clampi(_boss_asama, 0, asamalar.size() - 1)].get("asiri", 0.0))
	var satir: Dictionary = _tablo["seviyeler"][clampi(seviye, 0, seviye_sayisi() - 1)]
	return float(satir.get("asiri", 0.0))


# 0–1: şu anki seviyenin ne kadarı geçti (HUD çizgisi doldurur). Her saldırı kartı bir pay;
# son pay seviye bitince dolar.
func seviye_ilerleme() -> float:
	if boss_mu() or tamamlandi:
		return 0.0
	return clampf(float(_kart_sayisi) / float(_saldiri_sayisi() + 1), 0.0, 1.0)


func ayna_bagla(ayna: CifteKalkan) -> void:
	_akis.ayna_bagla(ayna)


func _boss_dalgalari() -> Array:
	var sonuc := []
	var boss: Dictionary = _tablo.get("boss", {})
	if boss.is_empty():
		return sonuc
	var asamalar: Array = boss.get("asamalar", [])
	for i in asamalar.size():
		for dalga in asamalar[i].get("dalgalar", []):
			sonuc.append({"tanim": dalga, "asama": i})
	return sonuc


func ilerle(delta: float, _t: float) -> Array:
	var olaylar := []
	if tamamlandi:
		return olaylar
	if not _basladi:
		_basladi = true
		if boss_mu():
			_boss_baslat(olaylar)
		else:
			_seviye_baslat(olaylar)
	match _asama:
		Asama.NEFES:
			_akis.bekle(delta)
			_sayac -= delta
			if _sayac <= 0.0:
				if boss_mu():
					_dalga_kur(olaylar)
				else:
					_saldiri_baslat(olaylar)
		Asama.SALDIRI:
			_ic_ekle(_akis.ilerle(delta, hiz_saniyesi()), olaylar)
			if _akis.asama == SaldiriAkisi.Asama.SERBEST:
				if boss_mu():
					_asama = Asama.BEKLEME
					_sayac = _akis.kalan_varis()
				elif _kart_sayisi >= _saldiri_sayisi():
					_asama = Asama.BEKLEME
					_sayac = _akis.kalan_varis() + SEVIYE_ARASI
		Asama.BEKLEME:
			_akis.bekle(delta)
			_sayac -= delta
			if _sayac <= 0.0:
				if boss_mu():
					# Kareye yuvarlama son oku varışından bir an önce saymasın.
					var kalan := _akis.kalan_varis()
					if kalan > 0.0:
						_sayac = kalan
					else:
						_boss_darbe_ver(olaylar)
				else:
					_sonraki_seviye(olaylar)
	return olaylar


func _saldiri_sayisi() -> int:
	var satir: Dictionary = _tablo["seviyeler"][seviye]
	return int(satir["saldiri_sayisi"])


# İç akışın olaylarını geçirir; kart sayar ve ayna şartlı saldırıda karttan önce "hak" ekler.
func _ic_ekle(kaynak: Array, hedef: Array) -> void:
	for olay in kaynak:
		if olay["tur"] == "kart":
			_kart_sayisi += 1
			var tanim := Saldirilar.bul(_akis.aktif_ad)
			# Ayna şartlı saldırı her kartta; ayna "yeri" olan saldırı (Kuşatma) boss'ta her dalgada.
			if bool(tanim.get("ayna_sart", false)) or (boss_mu() and bool(tanim.get("cifte_kalkan", false))):
				hedef.append({"tur": "hak"})
		hedef.append(olay)


func _seviye_baslat(olaylar: Array) -> void:
	_kart_sayisi = 0
	_asama = Asama.NEFES
	_sayac = SEVIYE_NEFESI
	var satir: Dictionary = _tablo["seviyeler"][seviye]
	olaylar.append({
		"tur": "seviye", "seviye": seviye, "boss": false,
		"hak": bool(satir.get("hak", false)),
	})


func _boss_baslat(olaylar: Array) -> void:
	_asama = Asama.NEFES
	_sayac = SEVIYE_NEFESI
	_dalga = 0
	_boss_asama = 0
	olaylar.append({"tur": "seviye", "seviye": seviye, "boss": true, "hak": false})
	olaylar.append({"tur": "boss_asama", "asama": 0})


func _saldiri_baslat(olaylar: Array) -> void:
	var satir: Dictionary = _tablo["seviyeler"][seviye]
	_asama = Asama.SALDIRI
	_akis.zorunlu_tanim = BolumTablolari.saldiri_tanimi(ad, satir["saldiri"])
	_akis.serbest_sabit = float(satir["serbest"])
	_akis.serbest_baslat(float(satir["serbest"]))
	_ic_ekle(_akis.ilerle(0.0, hiz_saniyesi()), olaylar)


func _dalga_kur(olaylar: Array) -> void:
	_asama = Asama.SALDIRI
	var dalga: Dictionary = _dalgalar[_dalga]
	var tanim := BolumTablolari.saldiri_tanimi(ad, dalga["tanim"])
	_ic_ekle(_akis.saldiri_kur(tanim, hiz_saniyesi()), olaylar)


func _boss_darbe_ver(olaylar: Array) -> void:
	olaylar.append({"tur": "boss_darbe", "dalga": _dalga + 1, "toplam": _dalgalar.size()})
	if _dalga + 1 >= _dalgalar.size():
		tamamlandi = true
		_asama = Asama.BITTI
		olaylar.append({"tur": "zafer"})
		return
	_dalga += 1
	var yeni_asama: int = _dalgalar[_dalga]["asama"]
	if yeni_asama != _boss_asama:
		_boss_asama = yeni_asama
		olaylar.append({"tur": "boss_asama", "asama": _boss_asama})
	_asama = Asama.NEFES
	_sayac = float(_tablo["boss"]["nefes"])


func _sonraki_seviye(olaylar: Array) -> void:
	seviye += 1
	if seviye < seviye_sayisi():
		_seviye_baslat(olaylar)
	elif boss_var():
		_boss_baslat(olaylar)
	else:
		tamamlandi = true
		_asama = Asama.BITTI
		olaylar.append({"tur": "zafer"})
