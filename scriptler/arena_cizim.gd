extends Node2D

# Kalbi ve koruma halkasını çizer. Boyutlar Arena'dan, renkler Tema'dan gelir.

signal halka_birlesti
signal yuk_oturdu(yon: int)  # Yük parçası halkaya oturdu (oyun kıvılcım çıkarır).

const KALP_NOKTA_SAYISI := 48
const UNLEM_ARA_ORANI := 0.045       # Kıskaç ünleminin kalkan üst çeperinden uzaklığı (kısa kenar oranı).
const UNLEM_BOY_ORANI := 0.075       # Ünlemin toplam yüksekliği.
const UNLEM_KALINLIK_ORANI := 0.017  # Ünlem çizgisi kalınlığı.
const KAZANMA_BIRLESME := 0.35       # Kurtarıcı kazanımında 4 skinli kalkanın kenarlardan gelip birleşme süresi (sn).
const HALKA_BELIRME := 0.45          # İlk tam kalkan kazanımında halkanın yerinde büyüyerek belirme süresi (sn).
const KAZANMA_DALGA := 0.4           # Birleşme anında dışa yayılan ışık dalgası süresi (sn).
const GUCLENME_NABIZ := 0.3          # Güçlenme anındaki kısa şişme nabzı süresi (sn).
const YUK_GELIS := 0.35              # Bir yükün skinli kalkan parçası ekran kenarından gelip oturma süresi (sn).
const YUK_KALINLIK := 1.3            # Yük almış çeyreğin halka kalınlığına göre kalınlığı.
const YUK_OZ_ACIKLIK := 0.55         # Yük almış çeyreğin parlak özü: halka renginin bu kadar açığı.
const NEFES_NABIZ := 1.6             # Ulti sonrası nefes parıltısının sakin nabzı (Hz).
const NEFES_HIZLI_NABIZ := 5.0       # Nefesin son NEFES_HIZLANMA saniyesinde çıktığı nabız (Hz).
const NEFES_HIZLANMA := 0.5          # Nabız son bu kadar saniyede hızlanır: oyun yeniden başlıyor (spec §6.4).

var arena: Arena
var skin: String = CekirdekCizim.VARSAYILAN:
	set(deger):
		var gecerli: String = deger if CekirdekCizim.gecerli_mi(deger) else CekirdekCizim.VARSAYILAN
		if gecerli != skin:
			skin = gecerli
			queue_redraw()
var halka_stil: String = KalkanCizim.VARSAYILAN:  # Tam kalkan seçili kalkan skininin stilinde çizilir.
	set(deger):
		var gecerli: String = deger if KalkanCizim.gecerli_mi(deger) else KalkanCizim.VARSAYILAN
		if gecerli != halka_stil:
			halka_stil = gecerli
			queue_redraw()
var hiz_kademesi: int = 1:
	set(deger):
		var sinirli: int = clampi(deger, 1, 4)
		if sinirli != hiz_kademesi:
			hiz_kademesi = sinirli
var halka_var := false
var halka_guclu := false:  # Kurtarıcı (güçlenmiş) tam kalkan kalıcı parıltısı (PLAN.md §58).
	set(deger):
		if deger != halka_guclu:
			halka_guclu = deger
			queue_redraw()
var halka_gizli := false:  # Hayalet "HALKA" gösteriminde gerçek halka geçici olarak gizlenir.
	set(deger):
		if deger != halka_gizli:
			halka_gizli = deger
			queue_redraw()
var uyari := 0.0:  # Kıskaç uyarısı parlaklığı (0–1); ünlem ve kalp eşzamanlı parlar (PLAN.md §25).
	set(deger):
		var k := clampf(deger, 0.0, 1.0)
		if not is_equal_approx(k, uyari):
			uyari = k
			queue_redraw()
var kalp_gorunur := true:  # Kaybetme canlandırması kalbi devralırken gizlenir.
	set(deger):
		if deger != kalp_gorunur:
			kalp_gorunur = deger
			queue_redraw()
var zafer_parilti := 0.0:  # 0→1: boss zaferinde merkezden büyüyüp sönen ışık.
	set(deger):
		var k := clampf(deger, 0.0, 1.0)
		if not is_equal_approx(k, zafer_parilti):
			zafer_parilti = k
			queue_redraw()
var _halka_belirme := 1.0   # 0→1: halka yeni kazanılınca büyüyerek belirir
var _kirilma := 1.0         # 0→1: halka kırılınca parçalara ayrılıp kaybolur (1 = efekt yok)
var _kazanma_t := -1.0      # 0..KAZANMA_BIRLESME: Kurtarıcı kazanımında 4 skinli kalkan kenarlardan gelir (<0 yok)
var _dalga_t := -1.0        # 0..KAZANMA_DALGA: birleşme ışık dalgası (<0 yok)
var _guclenme_t := -1.0     # 0..GUCLENME_NABIZ: güçlenme şişme nabzı (<0 yok)
var yuk_sayisi := 0         # Takılı tam kalkandaki yük (0..4); oturan yükler parlak çeyrek çizilir.
var son_yuk_yonu: int = Yon.YOK  # En son eklenen yükün geldiği yön.
var canli := true           # false iken (duraklatma) yük gelişi ve güçlenme animasyonları donar.
var _yuk_t := -1.0          # 0..YUK_GELIS: son yükün parçası kenardan geliyor (<0 yok)
var _patlama_yaricap := -1.0  # >0: Kurtarıcı patlamasında 4 çeyreğin o anki yarıçapı
var _patlama_oran := 0.0    # 0..1: Kurtarıcı patlaması ilerleme oranı
var _zaman := 0.0           # Nabız ve dönen ışık için geçen süre (yalnızca halka varken/kırılırken akar)
var _halka_tween: Tween
var _nefes_sure := 0.0      # Ulti sonrası nefes parıltısının toplam süresi (sn).
var _nefes_t := -1.0        # 0.._nefes_sure: nefes parıltısı sürüyor (<0 yok)
var _nefes_faz := 0.0       # Nabzın birikmiş fazı (frekans değişirken kesintisiz kalsın diye).


func _process(delta: float) -> void:
	var ciz := false
	var anim_delta: float = delta if canli else 0.0  # Tek seferlik animasyonlar duraklatmada donar.
	if _yuk_t >= 0.0:
		_yuk_t += anim_delta
		if _yuk_t >= YUK_GELIS:
			_yuk_oturt()
		ciz = true
	if _kazanma_t >= 0.0:
		_kazanma_t += anim_delta
		if _kazanma_t >= KAZANMA_BIRLESME:
			_kazanma_t = -1.0
			_dalga_t = 0.0
			_guclenme_t = 0.0
			halka_birlesti.emit()
		ciz = true
	if _dalga_t >= 0.0:
		_dalga_t += anim_delta
		if _dalga_t >= KAZANMA_DALGA:
			_dalga_t = -1.0
		ciz = true
	if _guclenme_t >= 0.0:
		_guclenme_t += anim_delta
		if _guclenme_t >= GUCLENME_NABIZ:
			_guclenme_t = -1.0
		ciz = true
	if _nefes_t >= 0.0:
		_nefes_faz += anim_delta * TAU * nefes_frekansi(_nefes_t, _nefes_sure)
		_nefes_t += anim_delta
		if _nefes_t >= _nefes_sure:
			_nefes_t = -1.0
		ciz = true
	if kalp_gorunur or halka_var or _kirilma < 1.0 or zafer_parilti > 0.0 or _patlama_yaricap > 0.0:
		_zaman += delta
		ciz = true
	if ciz:
		queue_redraw()


func ayarla(arena_: Arena) -> void:
	arena = arena_
	queue_redraw()


# Ulti sonrası nefes payı (spec §6.4): kalkan ve çekirdek sure boyunca yumuşakça parlar, son
# NEFES_HIZLANMA saniyede nabız hızlanır. sure <= 0 parıltıyı hemen kapatır. Duraklatmada donar (canli).
func nefes_baslat(sure: float) -> void:
	_nefes_sure = sure
	_nefes_t = 0.0 if sure > 0.0 else -1.0
	_nefes_faz = 0.0
	queue_redraw()


func nefes_aktif() -> bool:
	return _nefes_t >= 0.0


# Nefes nabzının frekansı (Hz): sakin başlar, son NEFES_HIZLANMA saniyede hızlanır.
static func nefes_frekansi(t: float, sure: float) -> float:
	var p: float = clampf(1.0 - (sure - t) / NEFES_HIZLANMA, 0.0, 1.0)
	return lerpf(NEFES_NABIZ, NEFES_HIZLI_NABIZ, p * p)


# 0..1: yumuşak giriş/çıkış zarfı × nabız.
func nefes_parlakligi() -> float:
	if _nefes_t < 0.0:
		return 0.0
	var zarf: float = smoothstep(0.0, 0.15, _nefes_t) * (1.0 - smoothstep(_nefes_sure - 0.12, _nefes_sure, _nefes_t))
	return zarf * (0.6 + 0.4 * sin(_nefes_faz))


func halka_kazanildi() -> void:
	if _halka_tween:
		_halka_tween.kill()
	halka_var = true
	halka_guclu = false
	_halka_belirme = 0.0
	_kirilma = 1.0
	_kazanma_t = -1.0
	_dalga_t = 0.0
	_guclenme_t = -1.0
	_patlama_yaricap = -1.0
	_patlama_oran = 0.0
	# İlk kazanım: halka yerinde büyüyerek belirir; 4 yönden gelme Kurtarıcı'ya ayrıldı (2026-12-17).
	_halka_tween = create_tween()
	_halka_tween.tween_method(_belirme_ayarla, 0.0, 1.0, HALKA_BELIRME)
	queue_redraw()


# Kurtarıcı kazanımı: 4 skinli kalkan kenarlardan gelip halkada birleşir; nabız ve parıltı birleşince başlar.
func halka_guclendi() -> void:
	halka_guclu = true
	_kazanma_t = 0.0
	_guclenme_t = -1.0
	queue_redraw()


# Takılı kalkana yük eklendi (yuk: 1..4). Parça sırayla üst, sağ, alt, sol kenardan ease-in-out
# YUK_GELIS'te gelip oturur; oturunca o çeyrek parlak kalır, 4.'sü Kurtarıcı güçlenmesini başlatır.
# Halka henüz görünmüyorsa (düğme ışık izi sürüyor) yalnız sayı tutulur; çeyrek halka belirince çizilir.
func yuk_eklendi(yuk: int) -> void:
	if _yuk_t >= 0.0:
		_yuk_oturt()  # Önceki parça yoldaysa hemen oturur.
	yuk_sayisi = clampi(yuk, 0, Yetenekler.AZAMI_YUK)
	if yuk_sayisi <= 0:
		return
	son_yuk_yonu = Yon.HEPSI[yuk_sayisi - 1]
	if halka_var:
		_yuk_t = 0.0
	queue_redraw()


# Son yükün parçası kenardan gelip halkaya oturdu mu (gelirken güçlü görünüm henüz gösterilmez).
func yuk_geliyor() -> bool:
	return _yuk_t >= 0.0


func _yuk_oturt() -> void:
	_yuk_t = -1.0
	if not halka_var:
		return
	yuk_oturdu.emit(son_yuk_yonu)
	if yuk_sayisi >= Yetenekler.AZAMI_YUK:
		# 4. parça: bugünkü Kurtarıcı güçlenme parıltısı, nabzı ve dalgası (4'lü birleşme olmadan).
		halka_guclu = true
		_kazanma_t = -1.0
		_dalga_t = 0.0
		_guclenme_t = 0.0
		halka_birlesti.emit()
	queue_redraw()


func _yuklari_sil() -> void:
	yuk_sayisi = 0
	son_yuk_yonu = Yon.YOK
	_yuk_t = -1.0


func halka_kirildi() -> void:
	if _halka_tween:
		_halka_tween.kill()
	halka_var = false
	halka_guclu = false
	_yuklari_sil()
	_kazanma_t = -1.0
	_dalga_t = -1.0
	_guclenme_t = -1.0
	_patlama_yaricap = -1.0
	_patlama_oran = 0.0
	_kirilma = 0.0
	_halka_tween = create_tween()
	_halka_tween.tween_method(_kirilma_ayarla, 0.0, 1.0, HalkaCizim.KIRILMA_SURESI)


func halka_patlat() -> void:
	if _halka_tween:
		_halka_tween.kill()
	halka_var = false
	halka_guclu = false
	_yuklari_sil()
	_kazanma_t = -1.0
	_dalga_t = -1.0
	_guclenme_t = -1.0
	_kirilma = 1.0
	_patlama_yaricap = arena.halka_yaricapi if arena != null else 1.0
	_patlama_oran = 0.0
	queue_redraw()


func halka_patlama_guncelle(yaricap_: float, oran_: float, aktif: bool) -> void:
	if not aktif:
		_patlama_yaricap = -1.0
		_patlama_oran = 0.0
	else:
		_patlama_yaricap = yaricap_
		_patlama_oran = clampf(oran_, 0.0, 1.0)
	queue_redraw()


func halka_sifirla() -> void:
	if _halka_tween:
		_halka_tween.kill()
	halka_var = false
	halka_guclu = false
	_yuklari_sil()
	_halka_belirme = 1.0
	_kirilma = 1.0
	_kazanma_t = -1.0
	_dalga_t = -1.0
	_guclenme_t = -1.0
	_patlama_yaricap = -1.0
	_patlama_oran = 0.0
	zafer_parilti = 0.0
	_nefes_t = -1.0
	queue_redraw()


# Boss zaferinde merkezden büyüyüp sönen ışık; ağır çekimde de gerçek hızda akar.
func zafer_patlamasi() -> void:
	if _halka_tween:
		_halka_tween.kill()
	zafer_parilti = 0.0
	_halka_tween = create_tween()
	_halka_tween.set_ignore_time_scale(true)
	_halka_tween.tween_method(_zafer_parilti_ayarla, 0.0, 1.0, 0.6)


func _zafer_parilti_ayarla(deger: float) -> void:
	zafer_parilti = deger


func _belirme_ayarla(deger: float) -> void:
	_halka_belirme = deger
	queue_redraw()


func _kirilma_ayarla(deger: float) -> void:
	_kirilma = deger
	queue_redraw()


func _draw() -> void:
	if arena == null:
		return
	var isima := Tema.efekt("isima")
	if kalp_gorunur:
		CekirdekCizim.ciz(self, skin, arena.merkez, arena.kalp_yaricapi, _zaman, hiz_kademesi, uyari)
	if uyari > 0.0:
		_unlem_ciz(isima)
	if _nefes_t >= 0.0:
		_nefes_ciz(isima)
	if not halka_gizli:
		if halka_var:
			var nabiz_ek: float = sin(clampf(_guclenme_t / GUCLENME_NABIZ, 0.0, 1.0) * PI) * 0.16 if _guclenme_t >= 0.0 else 0.0
			var ciz_r: float = arena.halka_yaricapi * (1.0 + nabiz_ek)
			HalkaCizim.ciz(self, arena.merkez, ciz_r, _zaman, _halka_belirme, 0.0, halka_stil)
			_yuklu_ceyrekleri_ciz(ciz_r, isima)
			if _kazanma_t >= 0.0:
				_kazanma_birlesmesi_ciz()
			elif halka_guclu and not yuk_geliyor():
				_guclu_parilti_ciz(ciz_r, isima)
			if yuk_geliyor():
				_yuk_gelisi_ciz()
		elif _kirilma < 1.0:
			HalkaCizim.ciz(self, arena.merkez, arena.halka_yaricapi, _zaman, 1.0, _kirilma, halka_stil)
		if _dalga_t >= 0.0:
			_kazanma_dalgasi_ciz(isima)
		if _patlama_yaricap > 0.0:
			_kurtarici_patlama_ciz(isima)
	if zafer_parilti > 0.0:
		var yaricap := arena.kisa_kenar * lerpf(0.15, 0.9, zafer_parilti)
		var renk := Tema.renk("vurgu")
		renk.a = 1.0 - zafer_parilti
		Isima.parilti(self, arena.merkez, yaricap, renk)


# Kurtarıcı kazanımı: oyuncunun kalkan skininden 4 kopya ekranın 4 kenarından gelip halka_yaricapi'nda
# birleşir (PLAN.md §58, skinli hâli 2026-12-17).
func _kazanma_birlesmesi_ciz() -> void:
	var t: float = clampf(_kazanma_t / KAZANMA_BIRLESME, 0.0, 1.0)
	var e: float = 1.0 - pow(1.0 - t, 3.0)  # Ease-out: hızlı gelir, yumuşak oturur.
	var ekran: Vector2 = get_viewport_rect().size
	var r: float = arena.halka_yaricapi
	var kalinlik: float = HalkaCizim.KALINLIK * r
	for y: int in Yon.HEPSI:
		var ofset: Vector2 = Yon.vektor(y) * (_kenar_uzakligi(y, ekran) * (1.0 - e))
		KalkanCizim.ciz(self, halka_stil, arena.merkez + ofset, r, Yon.aci(y), kalinlik, 1.0 - e, _zaman,
			0.35 + 0.65 * e)


func _kenar_uzakligi(y: int, ekran: Vector2) -> float:
	match y:
		Yon.YUKARI:
			return maxf(arena.merkez.y, arena.kisa_kenar * 0.5)
		Yon.ASAGI:
			return maxf(ekran.y - arena.merkez.y, arena.kisa_kenar * 0.5)
		Yon.SOL:
			return maxf(arena.merkez.x, arena.kisa_kenar * 0.5)
		Yon.SAG:
			return maxf(ekran.x - arena.merkez.x, arena.kisa_kenar * 0.5)
	return arena.kisa_kenar * 0.5


# Oturan yükler: halkanın o çeyreği üstüne daha kalın ve parlak skinli kalkan yayı + tema vurgusu
# (yolda olan son parça henüz sayılmaz). Halkanın nefes / belirme yarıçapıyla birlikte atar.
func _yuklu_ceyrekleri_ciz(ciz_r: float, isima: float) -> void:
	var oturan: int = yuk_sayisi - (1 if yuk_geliyor() else 0)
	if oturan <= 0:
		return
	var b: float = clampf(_halka_belirme, 0.0, 1.0)
	var e: float = 1.0 - pow(1.0 - b, 3.0)
	if e <= 0.0:
		return
	var r: float = HalkaCizim.belirme_yaricapi(ciz_r, b) * HalkaCizim.nefes(_zaman)
	var kalinlik: float = HalkaCizim.KALINLIK * ciz_r * YUK_KALINLIK
	var yarim: float = KalkanCizim.YAY_GENISLIGI * 0.5
	var vurgu: Color = Tema.renk("vurgu")
	# Parlak öz: skinin kendi halka renginin açığı (skin kimliği korunur, sabit renk yok).
	var oz: Color = HalkaCizim.ana_renk(halka_stil).lightened(YUK_OZ_ACIKLIK)
	oz.a = 0.9 * e
	for i in oturan:
		var y: int = Yon.HEPSI[i]
		var aci: float = Yon.aci(y)
		KalkanCizim.ciz(self, halka_stil, arena.merkez, r, aci, kalinlik, 1.0, _zaman, e)
		draw_arc(arena.merkez, r, aci - yarim * 0.7, aci + yarim * 0.7, 24, oz, maxf(kalinlik * 0.28, 1.5), true)
		var cizgi := vurgu
		cizgi.a = 0.75 * e
		if isima > 0.0:
			var hale := vurgu
			hale.a = 0.4 * isima * e
			Isima.yay(self, arena.merkez, r + kalinlik * 0.5, aci - yarim, aci + yarim, 24, hale, kalinlik * 0.9)
		draw_arc(arena.merkez, r + kalinlik * 0.5, aci - yarim * 0.8, aci + yarim * 0.8, 24, cizgi,
			maxf(kalinlik * 0.12, 1.2), true)


# Son yükün tek skinli kalkan parçası: kendi yönündeki ekran kenarından ease-in-out ile gelip oturur
# (_kazanma_birlesmesi_ciz'in tek parçalık hâli).
func _yuk_gelisi_ciz() -> void:
	var t: float = clampf(_yuk_t / YUK_GELIS, 0.0, 1.0)
	var e: float = 2.0 * t * t if t < 0.5 else 1.0 - pow(-2.0 * t + 2.0, 2.0) * 0.5
	var ekran: Vector2 = get_viewport_rect().size
	var r: float = arena.halka_yaricapi
	var kalinlik: float = HalkaCizim.KALINLIK * r * YUK_KALINLIK
	var ofset: Vector2 = Yon.vektor(son_yuk_yonu) * (_kenar_uzakligi(son_yuk_yonu, ekran) * (1.0 - e))
	KalkanCizim.ciz(self, halka_stil, arena.merkez + ofset, r, Yon.aci(son_yuk_yonu), kalinlik, 1.0 - e,
		_zaman, 0.35 + 0.65 * e)


# Birleşme anında halkadan dışa genişleyip sönen ince ışık dalgası.
func _kazanma_dalgasi_ciz(isima: float) -> void:
	var t: float = clampf(_dalga_t / KAZANMA_DALGA, 0.0, 1.0)
	var e: float = 1.0 - (1.0 - t) * (1.0 - t)
	var r: float = lerpf(arena.halka_yaricapi, arena.halka_yaricapi + arena.kisa_kenar * 0.22, e)
	var renk: Color = Tema.renk("vurgu")
	renk.a = (1.0 - t) * 0.85
	var kal: float = maxf(arena.kisa_kenar * 0.008 * (1.0 - t * 0.5), 1.2)
	if isima > 0.0:
		var hale := renk
		hale.a = renk.a * 0.5 * isima
		Isima.yay(self, arena.merkez, r, 0.0, TAU, HalkaCizim.HALKA_NOKTA, hale, kal * 2.8)
	draw_arc(arena.merkez, r, 0.0, TAU, HalkaCizim.HALKA_NOKTA, renk, kal, true)


# Güçlenmiş (Kurtarıcı) tam kalkan üstüne binen nefes alan vurgu halesi + dönen 4 parlak nokta.
func _guclu_parilti_ciz(ciz_r: float, isima: float) -> void:
	var nefes_r: float = ciz_r * HalkaCizim.nefes(_zaman)
	var kalinlik: float = HalkaCizim.KALINLIK * ciz_r
	var vurgu: Color = Tema.renk("vurgu")
	var nefes_a: float = 0.35 + 0.20 * sin(_zaman * 3.2)
	if isima > 0.0:
		var hale := vurgu
		hale.a = nefes_a * isima
		Isima.yay(self, arena.merkez, nefes_r, 0.0, TAU, HalkaCizim.HALKA_NOKTA, hale, kalinlik * 2.2)
	else:
		var ince := vurgu
		ince.a = nefes_a * 0.65
		draw_arc(arena.merkez, nefes_r, 0.0, TAU, HalkaCizim.HALKA_NOKTA, ince, maxf(kalinlik * 0.55, 1.2), true)
	var nokta_r: float = maxf(kalinlik * 0.36, 2.0)
	for i in 4:
		var a: float = _zaman * 0.85 + float(i) * (PI * 0.5)
		var p: Vector2 = arena.merkez + Vector2.from_angle(a) * nefes_r
		if isima > 0.0:
			var nh := vurgu
			nh.a = 0.6 * isima
			Isima.parilti(self, p, nokta_r * 2.6, nh)
		draw_circle(p, nokta_r, vurgu, true, -1.0, true)


# Kurtarıcı patlaması: halka 4 skinli kalkana ayrılır, her biri kendi yönünde ekran kenarına uçar
# (yarıçap sabit, merkez kayar; okları temizleyen mesafe _patlama_yaricap ile aynı).
func _kurtarici_patlama_ciz(_isima: float) -> void:
	var r: float = arena.halka_yaricapi
	var kayma: float = maxf(_patlama_yaricap - r, 0.0)
	var kalinlik: float = maxf(HalkaCizim.KALINLIK * r * (1.15 - 0.35 * _patlama_oran), 1.5)
	var guc: float = clampf(1.0 - _patlama_oran * 0.55, 0.0, 1.0)
	for y: int in Yon.HEPSI:
		KalkanCizim.ciz(self, halka_stil, arena.merkez + Yon.vektor(y) * kayma, r, Yon.aci(y), kalinlik,
			1.0 - _patlama_oran, _zaman, guc)


# Ulti sonrası nefes: çekirdeğin çevresinde yumuşak ışık ve kalkan yarıçapında nabız gibi atan hale.
func _nefes_ciz(isima: float) -> void:
	var p: float = nefes_parlakligi()
	if p <= 0.0:
		return
	var renk: Color = Tema.renk("vurgu")
	var r: float = arena.kalkan_yaricapi
	var kalinlik: float = HalkaCizim.KALINLIK * r * 0.5
	if isima > 0.0:
		var hale := renk
		hale.a = 0.45 * p * isima
		Isima.parilti(self, arena.merkez, arena.kalp_yaricapi * 2.4, hale)
		var yay := renk
		yay.a = 0.5 * p * isima
		Isima.yay(self, arena.merkez, r, 0.0, TAU, HalkaCizim.HALKA_NOKTA, yay, kalinlik * 2.0)
	else:
		var ince := renk
		ince.a = 0.5 * p
		draw_arc(arena.merkez, r, 0.0, TAU, HalkaCizim.HALKA_NOKTA, ince, maxf(kalinlik * 0.6, 1.2), true)


# Kıskaç uyarısı ünlemi: kalkanın hemen üstünde, yuvarlak uçlu gövde + altta nokta.
func _unlem_ciz(isima: float) -> void:
	var s := arena.kisa_kenar
	var boy := s * UNLEM_BOY_ORANI
	var kalinlik := s * UNLEM_KALINLIK_ORANI
	var r := kalinlik * 0.5
	var merkez_y := arena.merkez.y - (arena.kalkan_yaricapi + s * UNLEM_ARA_ORANI + boy * 0.5)
	var merkez := Vector2(arena.merkez.x, merkez_y)
	var renk := Tema.renk("vurgu")
	if isima > 0.0:
		var hale := renk
		hale.a = 0.6 * uyari * isima
		Isima.parilti(self, merkez, boy * 1.15, hale)
	renk.a = uyari
	var ust_y := merkez_y - boy * 0.5
	var govde_boy := boy * 0.65
	var cizgi_ust := ust_y + r
	var cizgi_alt := maxf(ust_y + govde_boy - r, cizgi_ust)
	# Saydamlıkta üst üste binmeyen tek parça yuvarlak uçlu kapsül çokgeni.
	var kapsul := PackedVector2Array()
	for i in range(0, 9):
		var a := PI + PI * float(i) / 8.0
		kapsul.append(Vector2(merkez.x + cos(a) * r, cizgi_ust + sin(a) * r))
	for i in range(0, 9):
		var a := PI * float(i) / 8.0
		kapsul.append(Vector2(merkez.x + cos(a) * r, cizgi_alt + sin(a) * r))
	draw_colored_polygon(kapsul, renk)
	var nokta_r := kalinlik * 0.65  # Çap = kalınlık × 1,3.
	var nokta_y := merkez_y + boy * 0.5 - nokta_r
	draw_circle(Vector2(merkez.x, nokta_y), nokta_r, renk, true, -1.0, true)


# Yumuşak uçlu, simetrik cam kalp silüeti (CekirdekCizim üzerinden).
static func kalp_noktalari(merkez: Vector2, yaricap: float) -> PackedVector2Array:
	return CekirdekCizim.kalp_noktalari(merkez, yaricap)
