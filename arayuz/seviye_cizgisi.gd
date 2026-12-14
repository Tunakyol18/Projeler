class_name SeviyeCizgisi
extends Control

# Bölüm HUD'undaki seviye çizgisi: üstte soldan sağa uzanan ince, uzun parçalar (kullanıcı,
# 2026-12-11). Seviye sayısı kadar parça + boss için bir uzun parça. Geçilen parçalar dolu, şu
# anki soldan sağa dolar (ilerleme) ve ucu yanıp söner, sonrakiler sönük. Boss parçası hasar
# aldıkça çatlar; boss yenilince kırılıp dağılır. Renkler yalnızca temadan.

const PARCA_BOSLUK := 0.12   # Parçalar arası boşluk, kısa parçanın oranı.
const BOSS_KAT := 2.0        # Boss parçası kısa parçanın kaç katı.
const BOS_ALFA := 0.35       # Henüz gelinmemiş parçaların sönüklüğü.
const YANIP_SONME_HIZ := TAU / 1.2
const KIRILMA_PARCA := 6

var seviye_sayisi := 8
var boss := true
var seviye := 0            # Dolu parça sayısı; dolmakta olan parça bu indekste.
var ilerleme := 0.0        # 0–1, dolmakta olan parçanın geçilen payı.
var boss_hasar := 0.0      # 0–1, boss parçasındaki çatlak oranı.
var kirilma := 0.0         # 0 = sağlam, 0–1 = parçalanıyor, 1 = boss parçası yok.
var yanip_sonme := true    # Menüdeki küçük çizgide false.

var _zaman := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


# Seviye çizgisinin parçaları: seviye_sayisi kısa + (boss ise) 1 uzun parça. Hepsi alan içinde
# yatay ortalı; yükseklik alanın yüksekliği.
static func parcalar(alan: Rect2, seviye_sayisi_: int, boss_: bool) -> Array[Rect2]:
	var sonuc: Array[Rect2] = []
	var adet := seviye_sayisi_ + (1 if boss_ else 0)
	if adet <= 0 or alan.size.x <= 0.0:
		return sonuc
	var toplam_birim := float(seviye_sayisi_) + (BOSS_KAT if boss_ else 0.0) \
		+ PARCA_BOSLUK * float(adet - 1)
	var kisa := alan.size.x / toplam_birim
	var genislikler: Array[float] = []
	for i in seviye_sayisi_:
		genislikler.append(kisa)
	if boss_:
		genislikler.append(kisa * BOSS_KAT)
	var toplam := PARCA_BOSLUK * kisa * float(adet - 1)
	for g in genislikler:
		toplam += g
	var x := alan.position.x + (alan.size.x - toplam) * 0.5
	for g in genislikler:
		sonuc.append(Rect2(x, alan.position.y, g, alan.size.y))
		x += g + PARCA_BOSLUK * kisa
	return sonuc


func _process(delta: float) -> void:
	_zaman += delta
	if is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var parca_listesi := parcalar(Rect2(Vector2.ZERO, size), seviye_sayisi, boss)
	if parca_listesi.is_empty():
		return
	var dolu := Tema.renk("dugme")
	var bos := Tema.renk("kilavuz")
	bos.a *= BOS_ALFA
	var uyari := Tema.renk("uyari")
	var isima := Tema.efekt("isima")
	var nabiz := lerpf(0.45, 1.0, 0.5 + 0.5 * sin(_zaman * YANIP_SONME_HIZ)) if yanip_sonme else 1.0
	for i in parca_listesi.size():
		var r: Rect2 = parca_listesi[i]
		var boss_parca: bool = boss and i == parca_listesi.size() - 1
		if boss_parca and kirilma > 0.0:
			_boss_kir_ciz(r, uyari)
			continue
		if boss_parca:
			var renk := uyari
			if i != seviye:
				renk.a *= 0.6
			else:
				renk.a *= nabiz
			_serit_ciz(r, renk, isima if i == seviye else 0.0)
			if boss_hasar > 0.0:
				_catlak_ciz(r)
		elif i < seviye:
			_serit_ciz(r, dolu, isima)
		elif i == seviye:
			_serit_ciz(r, bos, 0.0)
			var dolan := Rect2(r.position, Vector2(r.size.x * clampf(ilerleme, 0.0, 1.0), r.size.y))
			if dolan.size.x > 0.0:
				_serit_ciz(dolan, dolu, isima)
			# Dolan ucun önünde yanıp sönen kısa bir iz: "buradasın".
			var uc := Rect2(Vector2(dolan.end.x, r.position.y), Vector2(minf(r.size.y * 3.0, r.end.x - dolan.end.x), r.size.y))
			var iz := dolu
			iz.a *= nabiz
			if uc.size.x > 0.0:
				draw_rect(uc, iz, true)
		else:
			_serit_ciz(r, bos, 0.0)


# İnce şerit + ışıma açıksa üstüne/altına taşan soluk hale (yuvarlak parıltı uzun şeritte leke olur).
func _serit_ciz(r: Rect2, renk: Color, isima: float) -> void:
	if isima > 0.0:
		var hale := renk
		hale.a *= 0.16 * isima
		draw_rect(r.grow_individual(0.0, r.size.y * 0.5, 0.0, r.size.y * 0.5), hale, true)
	draw_rect(r, renk, true)


# Boss parçasına hasar oranında kırık çizgiler.
func _catlak_ciz(r: Rect2) -> void:
	var k := clampf(boss_hasar, 0.0, 1.0)
	var renk := Tema.renk("arka_plan")
	renk.a = 0.8
	var kalinlik := maxf(1.0, r.size.y * 0.07)
	var dilim := r.size.x / 6.0
	var cizilecek := int(round(k * 6.0))
	for j in cizilecek:
		var x := r.position.x + dilim * (float(j) + 0.5)
		var orta := Vector2(x + (0.18 if j % 2 == 0 else -0.18) * dilim, r.get_center().y)
		draw_line(Vector2(x, r.position.y), orta, renk, kalinlik, true)
		draw_line(orta, Vector2(x + (0.12 if j % 2 == 0 else -0.12) * dilim, r.end.y), renk, kalinlik, true)


# Boss parçası 6 dilime ayrılıp dışa kayarak söner (HalkaCizim'in kırılmasına benzer).
func _boss_kir_ciz(r: Rect2, renk_: Color) -> void:
	if kirilma >= 1.0:
		return
	var k := clampf(kirilma, 0.0, 1.0)
	var renk := renk_
	renk.a *= 1.0 - k
	var dilim := r.size.x / float(KIRILMA_PARCA)
	for j in KIRILMA_PARCA:
		var yon := (float(j) - float(KIRILMA_PARCA - 1) * 0.5) / maxf(float(KIRILMA_PARCA - 1) * 0.5, 1.0)
		var p := r.position + Vector2(
			float(j) * dilim + yon * k * r.size.x * 0.10,
			k * r.size.y * (0.20 + 0.07 * float(j)))
		var boy := Vector2(dilim, maxf(r.size.y * (1.0 - k * 0.25), 1.0))
		draw_rect(Rect2(p, boy), renk, true)
