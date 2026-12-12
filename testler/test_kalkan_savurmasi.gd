extends TestTemel

# Kalkan savurması (PLAN.md §43): kalkanın yönü dışındaki üç yöne yayılan, yolundaki okları silen
# tek oyunluk eşya.

const YOL := "res://scriptler/kalkan_savurmasi.gd"


func _savurma() -> Object:
	return ornek_olustur(YOL)


func test_baslat_ve_vurma() -> void:
	var s = _savurma()
	if s == null:
		return
	s.baslat(Yon.YUKARI)
	dogrula(s.aktif, "baslat sonrası aktif olmalı")
	dogrula(s.yonler.size() == 3, "3 yön olmalı, %d" % s.yonler.size())
	dogrula(not s.yonler.has(Yon.YUKARI), "kalkanın kendi yönü yönler'de olmamalı: %s" % [s.yonler])
	for y: int in [Yon.SAG, Yon.ASAGI, Yon.SOL]:
		dogrula(s.yonler.has(y), "yön %d yönler'de olmalı: %s" % [y, s.yonler])
	s.ilerle(Esyalar.SAVURMA_SURESI * 0.5)
	dogrula(is_equal_approx(s.oran, 0.5), "yarı sürede oran 0,5 olmalı, %s" % s.oran)
	dogrula(s.vurur_mu(Yon.SAG, 0.4), "oran 0,5 iken 0,4'teki ok vurulmalı")
	dogrula(not s.vurur_mu(Yon.SAG, 0.6), "oran 0,5 iken 0,6'daki ok vurulmamalı")
	dogrula(not s.vurur_mu(Yon.YUKARI, 0.1), "kalkanın kendi yönündeki ok vurulmamalı")
	s.ilerle(Esyalar.SAVURMA_SURESI)
	dogrula(not s.aktif, "süre dolunca aktif false olmalı")
	dogrula(is_equal_approx(s.oran, 1.0), "oran 1'de kalmalı, %s" % s.oran)
	dogrula(not s.vurur_mu(Yon.SAG, 0.1), "bitince hiçbir ok vurulmamalı")


func test_her_kalkan_yonu_icin_uc_yon() -> void:
	var s = _savurma()
	if s == null:
		return
	for kalkan_yon: int in Yon.HEPSI:
		s.baslat(kalkan_yon)
		dogrula(s.yonler.size() == 3, "kalkan yönü %d için 3 yön olmalı" % kalkan_yon)
		dogrula(not s.yonler.has(kalkan_yon), "kalkan yönü %d yönler'de olmamalı" % kalkan_yon)
		dogrula(s.vurur_mu((kalkan_yon + 1) % 4, 0.0), "kalkan yönü dışındaki yön vurulmalı")


func test_ilerleme_sonrasi_vurma_artar() -> void:
	var s = _savurma()
	if s == null:
		return
	s.baslat(Yon.SOL)
	s.ilerle(Esyalar.SAVURMA_SURESI * 0.25)
	dogrula(not s.vurur_mu(Yon.SAG, 0.5), "çeyrek yolda 0,5'teki ok vurulmamalı")
	s.ilerle(Esyalar.SAVURMA_SURESI * 0.5)
	dogrula(s.vurur_mu(Yon.SAG, 0.5), "yolun 3/4'ünde 0,5'teki ok vurulmalı")
