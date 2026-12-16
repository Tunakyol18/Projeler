extends Node2D

# Hayalet öğretici gösterim düğümü (PLAN.md §25): yarı saydam katmanda kendi ok üreticisi,
# ok kabı, kalkanı ve (Kıskaç'ta) ayna kalkanıyla saldırıyı kendisi oynayarak gösterir.
# Tema autoload'una bağlı olduğundan class_name verilmez; oyun.gd preload ile kurar.

const HAYALET_ALFA := 0.5
const DOKUNUS_ANLARI := [0.35, 0.6]
const AYNA_ACILIS := 0.75
const DOKUNUS_SURESI := 0.45
const DOKUNUS_HALKA_ORANI := 0.153
const DOKUNUS_KALINLIK_ORANI := 0.011
const HALKA_NOKTA := 40
const HALKA_SON_BEKLEME := 0.5  # Hayalet halka kırıldıktan sonra bekleme süresi (sn).
const MAVI_KACIS_ORANI: float = 0.55   # Mavi ok bu orana inince hayalet kalkan bilerek çekilir.
const MAVI_EFEKT_SURESI: float = 0.45  # Hayalet toplama halkasının açılma süresi (sn).
const MAVI_SON_BEKLEME: float = 0.5    # Toplama sonrası bekleme süresi (sn).
const PARMAK_KAYMA_SURESI := 1.6       # Kaydırma ipucunun bir turu (sn): belir, bastır, kay, kalk, sön.
const EL_ORANI := 0.1955               # Öğretici elinin boyu (kısa kenar oranı; eski 0,17'nin 1,15 katı).
const EL_ALT_PAYI := 0.4               # Çift dokunuş elinin ucu: çekirdek merkezinin bu × kalp yarıçapı altı.
const EL_UZAKLIK := 0.12               # El ipucunun çekirdekten ters yöne başlangıç uzaklığı (kısa kenar oranı; yol 2× bu).
const EL_YOL_PAYI := 0.025             # Kaydırma yolunun çekirdeği sıyırması için kalp yarıçapına eklenen pay.
const CIFT_IPUCU_TURU := 1.8           # Çift dokunuş ipucunun döngü süresi (sn).
const IZ_OK_UC := 0.04375              # Kaydırma izi ok başının yerden ileri ucu (kısa kenar oranı).
const IZ_OK_GERI := 0.05               # Ok başı kanatlarının uçtan geriye boyu (kısa kenar oranı).
const IZ_OK_KANAT := 0.0375            # Ok başı kanat yarı açıklığı (kısa kenar oranı).
const IZ_ALFA := 0.85                  # Kaydırma izinin opaklığı.

signal pratik_sonuc(blok: bool, ok: Ok)  # "Oku Durdur" adımında okun oyuncu kalkanına çarpıp çarpmadığı.

var uretici: Node2D
var oklar: Node2D
var kalkan: Node2D

var _katman: Node2D
var _halka: Node2D
var _dokunus: Node2D
var _arena: Arena
var _akis: RefCounted
var _ayna: CifteKalkan
var _ayna_acildi := false
var _kalkan_sabit := false
var _halka_modu := false
var _halka_belirme := 0.0
var _halka_kirildi := false
var _halka_kirilma := 1.0
var _halka_son := 0.0
var _mavi_modu: bool = false
var _mavi_kacti: bool = false
var _mavi_toplandi: bool = false
var _mavi_efekt: float = 1.0
var _mavi_son: float = 0.0
var _gecen := 0.0
var _toplam_sure := 0.0
var _dokunus_t := -1.0
var _parmak_yon := Yon.YOK
var _parmak_gecen := 0.0
var _cift_dongu := false
var _pratik := false
var _deneme := false
var pratik_kalkan_yon := Yon.YOK  # Pratik ve saldırı denemesinde çarpışma oyuncunun gerçek kalkanına göre yapılır.
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	visible = false
	var grup := CanvasGroup.new()
	grup.name = "HayaletKatman"
	grup.fit_margin = 36.0
	grup.self_modulate.a = HAYALET_ALFA
	_katman = grup
	add_child(_katman)
	_halka = Node2D.new()
	_halka.name = "Halka"
	_halka.draw.connect(_halka_ciz)
	_katman.add_child(_halka)
	uretici = preload("res://scriptler/ok_uretici.gd").new()
	_katman.add_child(uretici)
	oklar = Node2D.new()
	oklar.name = "Oklar"
	_katman.add_child(oklar)
	kalkan = preload("res://scriptler/kalkan.gd").new()
	_katman.add_child(kalkan)
	_dokunus = Node2D.new()
	_dokunus.name = "Dokunus"
	_dokunus.draw.connect(_dokunus_ciz)
	add_child(_dokunus)
	uretici.ok_dogdu.connect(_ok_dogdu)
	uretici.duyuru_yandi.connect(func(a: bool): Ses.an_cal("ping" if a else "pong"))


func baslat(ad: String, t: float, arena_: Arena) -> void:
	durdur()
	_arena = arena_
	ayarla(arena_)
	_parmak_yon = Yon.YOK
	if ad == "HALKA":
		_akis = HalkaAkis.new(Yon.SOL)
		_kalkan_sabit = true
		_halka_modu = true
		_halka_belirme = 0.0
		_halka_kirildi = false
		_halka_kirilma = 0.0
		_halka_son = 0.0
		_toplam_sure = HalkaAkis.OK_ANI + SaldiriAkisi.UYARI_SURESI + Zorluk.varis_suresi(t) + HalkaCizim.KIRILMA_SURESI + HALKA_SON_BEKLEME
	elif ad == "MAVI_OK":
		_akis = MaviOkAkis.new(Yon.SAG)
		_kalkan_sabit = true
		_mavi_modu = true
		_mavi_kacti = false
		_mavi_toplandi = false
		_mavi_efekt = 0.0
		_mavi_son = 0.0
		_toplam_sure = MaviOkAkis.OK_ANI + SaldiriAkisi.UYARI_SURESI + Zorluk.varis_suresi(t) * SaldiriAkisi.MAVI_SURE_CARPANI + MAVI_EFEKT_SURESI + MAVI_SON_BEKLEME
	elif ad == "TEMEL":
		_akis = TemelAkis.new()
		_kalkan_sabit = false
		_toplam_sure = TemelAkis.ILK_OK + TemelAkis.ARALIK * float(TemelAkis.OK_SAYISI - 1) + SaldiriAkisi.UYARI_SURESI + TemelAkis.VARIS_SURESI
	else:
		var tanim := Saldirilar.bul(ad)
		if ad == "KISKAC":
			_ayna = CifteKalkan.new()
			_ayna.hak_ver()
		_rng.randomize()
		_akis = HayaletAkis.new(_rng, tanim, t, _ayna)
		_toplam_sure = Ogretici.AZAMI_GOSTERIM
	uretici.baslat(_akis)
	kalkan.sifirla()
	if _mavi_modu:
		kalkan.cevir(Yon.SAG)
	kalkan.visible = true
	if _katman != null:
		_katman.visible = true
	_gecen = 0.0
	_dokunus_t = 0.0 if ad == "KISKAC" else -1.0
	visible = true
	_halka_yenile()
	_dokunus_yenile()


# "Oku Durdur" adımı: verilen yönden tek yavaş ok gelir; hayalet kalkan yoktur, ok tam opak çizilir,
# çarpışma oyuncunun kalkanına (pratik_kalkan_yon) göre yapılır ve sonuç pratik_sonuc ile bildirilir.
func pratik_baslat(arena_: Arena, yon: int) -> void:
	durdur()
	_arena = arena_
	ayarla(arena_)
	_akis = TemelAkis.new([yon])
	_kalkan_sabit = true
	_pratik = true
	uretici.baslat(_akis)
	kalkan.visible = false
	if _katman != null:
		_katman.visible = true
		_katman.self_modulate.a = 1.0
	_gecen = 0.0
	visible = true


func pratik_aktif() -> bool:
	return _pratik


# Saldırı öğreticisinin DENEME adımı (PLAN.md §57 C): saldırı deseni hologram akışıyla kurulur ama
# hayalet kalkan yerine oyuncunun gerçek kalkanıyla (pratik_kalkan_yon) ve KISKAC'ta oyuncunun
# açtığı ayna ile çarpışma yapılır; oklar tam opak çizilir.
func deneme_baslat(ad: String, t: float, arena_: Arena) -> void:
	durdur()
	_arena = arena_
	ayarla(arena_)
	_parmak_yon = Yon.YOK
	_kalkan_sabit = true
	_deneme = true
	if ad == "MAVI_OK":
		_akis = MaviOkAkis.new(Yon.SAG)
		_mavi_modu = true
		_mavi_kacti = true  # Oyuncu kendisi çekilir; bot kaçışı yok.
		_mavi_toplandi = false
		_mavi_efekt = 0.0
		_mavi_son = 0.0
		_toplam_sure = MaviOkAkis.OK_ANI + SaldiriAkisi.UYARI_SURESI + Zorluk.varis_suresi(t) * SaldiriAkisi.MAVI_SURE_CARPANI + MAVI_EFEKT_SURESI + MAVI_SON_BEKLEME
	else:
		var tanim := Saldirilar.bul(ad)
		if ad == "KISKAC":
			_ayna = CifteKalkan.new()
			_ayna.hak_ver()
		_rng.randomize()
		_akis = HayaletAkis.new(_rng, tanim, t, _ayna)
		_toplam_sure = Ogretici.AZAMI_GOSTERIM
	uretici.baslat(_akis)
	kalkan.visible = false
	if _katman != null:
		_katman.visible = true
		_katman.self_modulate.a = 1.0
	_gecen = 0.0
	visible = true
	_halka_yenile()
	_dokunus_yenile()


func deneme_aktif() -> bool:
	return _deneme


# KISKAC DENEME'de oyuncu çift dokununca deneme aynasını açar.
func deneme_ayna_ac() -> bool:
	if not _deneme or _ayna == null:
		return false
	return _ayna.ac()


func deneme_ayna_orani() -> float:
	if not _deneme or _ayna == null or not _ayna.acik:
		return 0.0
	return _ayna.kalan_sure / CifteKalkan.SURE


func ilerle(delta: float, t: float) -> void:
	if _akis == null or _arena == null:
		return
	_gecen += delta
	if _halka_modu:
		if not _halka_kirildi:
			_halka_belirme = minf(_halka_belirme + delta / HalkaCizim.BELIRME_SURESI, 1.0)
		elif _halka_kirilma < 1.0:
			_halka_kirilma = minf(_halka_kirilma + delta / HalkaCizim.KIRILMA_SURESI, 1.0)
		else:
			_halka_son += delta
		_halka_yenile()
	if _mavi_modu and _mavi_toplandi:
		if _mavi_efekt < 1.0:
			_mavi_efekt = minf(_mavi_efekt + delta / MAVI_EFEKT_SURESI, 1.0)
		else:
			_mavi_son += delta
		_halka_yenile()
	if not _deneme and _ayna != null and not _ayna_acildi and _gecen >= AYNA_ACILIS:
		_ayna_acildi = true
		_ayna.ac()
	if _ayna != null:
		_ayna.ilerle(delta)
		if not _deneme:
			kalkan.karsi_goster(_ayna.kalan_sure / CifteKalkan.SURE if _ayna.acik else 0.0)
	var yoldakiler: Array = []
	for ok in oklar.get_children():
		if not ok.is_queued_for_deletion():
			yoldakiler.append(ok)
	if _mavi_modu and not _mavi_kacti:
		for ok: Ok in yoldakiler:
			if ok.mavi and ok.oran <= MAVI_KACIS_ORANI:
				_mavi_kacti = true
				kalkan.cevir(Yon.YUKARI)
				break
	if not _kalkan_sabit:
		var hedef := Demo.kalkan_yonu(yoldakiler)
		if hedef != Yon.YOK:
			kalkan.cevir(hedef)
	var oyuncu_modu := _pratik or _deneme
	var ayna_acik := _ayna != null and _ayna.acik
	var kalkan_yon: int = pratik_kalkan_yon if oyuncu_modu else kalkan.yon
	for ok: Ok in yoldakiler:
		ok.ilerle(delta)
		var sonuc: int = Carpisma.ok_kontrol(ok, ok.mesafe(_arena), kalkan_yon, _arena, ayna_acik)
		if _pratik and (sonuc == Carpisma.Sonuc.BLOK or sonuc == Carpisma.Sonuc.VURUS):
			# Bloklanan ok hemen silinir; kaçan ok geri sarılabilmesi için sahnede kalır (§57 B).
			if sonuc == Carpisma.Sonuc.BLOK:
				ok.queue_free()
			else:
				ok.guncelle(_arena)
			pratik_sonuc.emit(sonuc == Carpisma.Sonuc.BLOK, ok)
			continue
		if _deneme:
			match sonuc:
				Carpisma.Sonuc.BLOK:
					if _mavi_modu:
						# Mavi ok bloklanmamalı: sahnede kalır, geri sarılır.
						ok.guncelle(_arena)
						pratik_sonuc.emit(false, ok)
						break
					if ok.bumerang_ruzgarli_mi():
						ok.sek()
						ok.guncelle(_arena)
					else:
						ok.queue_free()
					if ok.isirik:
						_esini_isaretle(ok)
					pratik_sonuc.emit(true, ok)
				Carpisma.Sonuc.KARSI_BLOK:
					if ok.bumerang_ruzgarli_mi():
						ok.sek()
						ok.guncelle(_arena)
					else:
						ok.queue_free()
					if _ayna != null:
						_ayna.karsi_blok()
					pratik_sonuc.emit(true, ok)
				Carpisma.Sonuc.VURUS:
					if _mavi_modu:
						ok.queue_free()
						if not _mavi_toplandi:
							_mavi_toplandi = true
							_mavi_efekt = 0.0
							_mavi_son = 0.0
							Ses.an_cal("hak")
							_halka_yenile()
					else:
						# Kaçan ok geri sarılabilmesi için sahnede kalır (§57 C).
						ok.guncelle(_arena)
						pratik_sonuc.emit(false, ok)
						break
				_:
					ok.guncelle(_arena)
			continue
		match sonuc:
			Carpisma.Sonuc.BLOK:
				ok.queue_free()
				kalkan.parla()
				if ok.pingpong_ses != "":
					Ses.an_cal(ok.pingpong_ses)
				if ok.isirik:
					_esini_isaretle(ok)
			Carpisma.Sonuc.KARSI_BLOK:
				ok.queue_free()
				kalkan.parla()
				if _ayna != null:
					_ayna.karsi_blok()
			Carpisma.Sonuc.VURUS:
				ok.queue_free()
				if _halka_modu and not _halka_kirildi:
					_halka_kirildi = true
					_halka_kirilma = 0.0
					Ses.an_cal("ayna_kir")
					_halka_yenile()
				elif _mavi_modu and not _mavi_toplandi:
					_mavi_toplandi = true
					_mavi_efekt = 0.0
					_mavi_son = 0.0
					Ses.an_cal("hak")
					_halka_yenile()
			_:
				ok.guncelle(_arena)
	_siradaki_oku_isaretle(HizOku.kademe_bul(t))
	uretici.varis_suresi = Zorluk.varis_suresi(t)
	uretici.ilerle(delta, t)
	_dokunus_yenile()


# Yalnızca çift dokunuş zamanlayıcısını ve parmak ipucunu yürütür (Kıskaç hayaleti, temel deneme).
func dokunus_ilerle(delta: float) -> void:
	if _parmak_yon != Yon.YOK:
		_parmak_gecen += delta
		_dokunus_yenile()
	if _dokunus_t < 0.0:
		return
	_dokunus_t += delta
	if _cift_dongu:
		if _dokunus_t >= CIFT_IPUCU_TURU:
			_dokunus_t = 0.0
	elif _dokunus_t >= _dokunus_bitis():
		_dokunus_t = -1.0
		if _akis == null and _parmak_yon == Yon.YOK:
			visible = false
	_dokunus_yenile()


# Çift dokunuş ipucunu oynatır: dongu true ise durdurulana kadar tekrar eder (Çift Dokun adımı),
# false ise bir kez (oyun içi hatırlatma).
func cift_ipucu_oynat(dongu: bool) -> void:
	_cift_dongu = dongu
	_dokunus_t = 0.0
	visible = true
	if _akis == null and _katman != null:
		_katman.visible = false
	_dokunus_yenile()


func cift_ipucu_durdur() -> void:
	_cift_dongu = false
	_dokunus_t = -1.0
	if _akis == null and _parmak_yon == Yon.YOK:
		visible = false
	_dokunus_yenile()


func cift_ipucu_aktif() -> bool:
	return _dokunus_t >= 0.0


# Temel öğreticinin "Kalkanı Çevir" adımında, kalpten verilen yöne kayan yarı saydam parmak ipucu.
func parmak_ipucu_baslat(yon: int) -> void:
	if yon == _parmak_yon:
		return
	_parmak_yon = yon
	_parmak_gecen = 0.0
	visible = true
	if _katman != null:
		_katman.visible = false
	_dokunus_yenile()


func parmak_ipucu_durdur() -> void:
	if _parmak_yon == Yon.YOK:
		return
	_parmak_yon = Yon.YOK
	if _akis == null:
		visible = false
	_dokunus_yenile()


func parmak_ipucu_aktif() -> bool:
	return _parmak_yon != Yon.YOK


func ilerleme() -> float:
	if _akis == null:
		return 0.0
	if bitti():
		return 1.0
	var toplam: float = _toplam_sure if _toplam_sure > 0.0 else Ogretici.AZAMI_GOSTERIM
	return clampf(_gecen / toplam, 0.0, 1.0)


func bitti() -> bool:
	if _akis == null:
		return true
	if not _akis.bitti():
		return false
	for ok in oklar.get_children():
		if not ok.is_queued_for_deletion():
			return false
	if _halka_modu:
		return _halka_kirildi and _halka_kirilma >= 1.0 and _halka_son >= HALKA_SON_BEKLEME
	if _mavi_modu:
		return _mavi_toplandi and _mavi_efekt >= 1.0 and _mavi_son >= MAVI_SON_BEKLEME
	return true


func durdur() -> void:
	if oklar != null:
		for ok in oklar.get_children():
			ok.queue_free()
	if uretici != null:
		uretici.durdur()
	if kalkan != null:
		kalkan.sifirla()
	visible = false
	_akis = null
	_ayna = null
	_ayna_acildi = false
	_kalkan_sabit = false
	_halka_modu = false
	_halka_belirme = 0.0
	_halka_kirildi = false
	_halka_kirilma = 1.0
	_halka_son = 0.0
	_mavi_modu = false
	_mavi_kacti = false
	_mavi_toplandi = false
	_mavi_efekt = 1.0
	_mavi_son = 0.0
	_gecen = 0.0
	_toplam_sure = 0.0
	_dokunus_t = -1.0
	_cift_dongu = false
	_parmak_yon = Yon.YOK
	_parmak_gecen = 0.0
	_pratik = false
	_deneme = false
	pratik_kalkan_yon = Yon.YOK
	if _katman != null:
		_katman.self_modulate.a = HAYALET_ALFA
	_halka_yenile()
	_dokunus_yenile()


func ayarla(arena_: Arena) -> void:
	_arena = arena_
	if kalkan != null:
		kalkan.ayarla(arena_)
	if uretici != null:
		uretici.arena = arena_
	if oklar != null:
		for ok in oklar.get_children():
			if not ok.is_queued_for_deletion():
				ok.guncelle(arena_)
	_halka_yenile()
	_dokunus_yenile()


func tema_degisti() -> void:
	_halka_yenile()
	_dokunus_yenile()
	if uretici != null:
		uretici.queue_redraw()
	if kalkan != null:
		kalkan.queue_redraw()
	if oklar != null:
		for ok in oklar.get_children():
			ok.queue_redraw()


func _halka_yenile() -> void:
	if _halka != null:
		_halka.queue_redraw()


func _halka_ciz() -> void:
	if _arena == null:
		return
	if _halka_modu:
		HalkaCizim.ciz(_halka, _arena.merkez, _arena.halka_yaricapi, _gecen, _halka_belirme,
			_halka_kirilma if _halka_kirildi else 0.0)
	elif _mavi_modu and _mavi_toplandi and _mavi_efekt < 1.0:
		var p: float = clampf(_mavi_efekt, 0.0, 1.0)
		var e: float = 1.0 - (1.0 - p) * (1.0 - p)
		var kalan: float = 1.0 - p
		var r: float = lerpf(_arena.kalp_yaricapi, _arena.kisa_kenar * 0.24, e)
		var kalinlik: float = maxf(_arena.kisa_kenar * 0.012 * kalan, 1.5)
		var isima: float = Tema.efekt("isima")
		if isima > 0.0:
			var hale: Color = Tema.renk("mavi_ok_parilti")
			hale.a = 0.55 * isima * kalan
			Isima.yay(_halka, _arena.merkez, r, 0.0, TAU, HALKA_NOKTA, hale, kalinlik * 4.5)
		var c: Color = Tema.renk("mavi_ok")
		c.a = kalan
		_halka.draw_arc(_arena.merkez, r, 0.0, TAU, HALKA_NOKTA, c, kalinlik, true)


func _dokunus_yenile() -> void:
	if _dokunus != null:
		_dokunus.queue_redraw()


func _dokunus_ciz() -> void:
	if _arena == null:
		return
	if _parmak_yon != Yon.YOK:
		_parmak_ciz()
	if _dokunus_t < 0.0:
		return
	# Çift dokunuş: el çekirdeğin hemen altında iki kez bastırır, her basışta halka yayılır.
	var s := _arena.kisa_kenar
	var renk := Tema.renk("vurgu")
	var kalinlik := maxf(s * DOKUNUS_KALINLIK_ORANI, 2.0)
	var uc := _arena.merkez + Vector2(0.0, _arena.kalp_yaricapi * EL_ALT_PAYI)
	var basinc := 0.0
	for bas: float in DOKUNUS_ANLARI:
		var yerel: float = _dokunus_t - bas
		if yerel < 0.0 or yerel > DOKUNUS_SURESI:
			continue
		var p: float = yerel / DOKUNUS_SURESI
		basinc = maxf(basinc, 1.0 - smoothstep(0.0, 0.35, p))
		var c := renk
		c.a = 1.0 - p
		var r_halka := s * DOKUNUS_HALKA_ORANI * p
		if r_halka > 1.0:
			_dokunus.draw_arc(uc, r_halka, 0.0, TAU, HALKA_NOKTA, c, kalinlik, true)
	var alfa: float = clampf(_dokunus_t / 0.15, 0.0, 1.0) * clampf((_dokunus_bitis() - _dokunus_t) / 0.2, 0.0, 1.0)
	ParmakCizim.ciz(_dokunus, uc, s * EL_ORANI, basinc, alfa, Tema.renk("yazi"), Tema.renk("arka_plan"))


func _dokunus_bitis() -> float:
	return float(DOKUNUS_ANLARI[-1]) + DOKUNUS_SURESI + 0.25


# Kaydırma ipucu: el belirir, bastırır (halka), verilen yöne kayıp ok başlı iz bırakır, kalkar, söner.
# Yol çekirdeğin üstünden geçmez: yatay kaydırmada çekirdeğin altından, dikeyde sağından akar.
func _parmak_ciz() -> void:
	var s := _arena.kisa_kenar
	var yon := Yon.vektor(_parmak_yon)
	if yon == Vector2.ZERO:
		return
	var aralik := _arena.kalp_yaricapi + s * EL_YOL_PAYI
	var yol_kaymasi := Vector2(0.0, aralik) if absf(yon.x) > absf(yon.y) else Vector2(aralik, 0.0)
	var orta := _arena.merkez + yol_kaymasi
	var bas := orta - yon * s * EL_UZAKLIK
	var son := orta + yon * s * EL_UZAKLIK
	var t: float = fmod(_parmak_gecen, PARMAK_KAYMA_SURESI)
	var alfa: float = smoothstep(0.0, 0.2, t) * (1.0 - smoothstep(1.3, 1.6, t))
	var basinc: float = smoothstep(0.2, 0.35, t) * (1.0 - smoothstep(1.0, 1.15, t))
	var kayma: float = smoothstep(0.4, 1.0, t)
	var yer: Vector2 = bas.lerp(son, kayma)
	var renk := Tema.renk("vurgu")
	var kalinlik := maxf(s * DOKUNUS_KALINLIK_ORANI * 1.6, 3.0)
	if t >= 0.25 and t < 0.6:  # Bastırma halkası.
		var p: float = (t - 0.25) / 0.35
		var hc := renk
		hc.a = (1.0 - p) * alfa
		_dokunus.draw_arc(bas, s * DOKUNUS_HALKA_ORANI * 0.5 * p, 0.0, TAU, HALKA_NOKTA, hc, kalinlik * 0.6, true)
	if kayma > 0.02:  # Kaydırma izi ve ucunda ok başı.
		var iz := renk
		iz.a = IZ_ALFA * alfa
		_dokunus.draw_line(bas, yer, iz, kalinlik, true)
		var kanat := yon.rotated(PI * 0.5) * s * IZ_OK_KANAT
		var tip := yer + yon * s * IZ_OK_UC
		_dokunus.draw_line(tip, tip - yon * s * IZ_OK_GERI + kanat, iz, kalinlik, true)
		_dokunus.draw_line(tip, tip - yon * s * IZ_OK_GERI - kanat, iz, kalinlik, true)
	ParmakCizim.ciz(_dokunus, yer, s * EL_ORANI, basinc, alfa, Tema.renk("yazi"), Tema.renk("arka_plan"))


func _ok_dogdu(ok: Ok) -> void:
	oklar.add_child(ok)
	if _arena != null:
		ok.guncelle(_arena)


func _esini_isaretle(ok: Ok) -> void:
	for diger: Ok in oklar.get_children():
		if diger != ok and diger.isirik and diger.cift == ok.cift:
			diger.esi_bloklandi = true


func _siradaki_oku_isaretle(kademe: int) -> void:
	var yoldakiler: Array = []
	for ok: Ok in oklar.get_children():
		if not ok.is_queued_for_deletion():
			yoldakiler.append(ok)
	Ok.siradaki_isaretle(yoldakiler, kademe)
