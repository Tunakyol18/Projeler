extends TestTemel

const BETIK := "res://autoload/ses.gd"


func _ses_betigi() -> Script:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	return load(BETIK)


func test_tum_sesler_var() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	for ad in ["blok", "olum", "halka", "tik"]:
		dogrula(s.SESLER.has(ad), "'%s' sesi tanımlı olmalı" % ad)
	for ad in s.SESLER:
		var yol: String = s.SESLER[ad].get("dosya", "")
		dogrula(ResourceLoader.exists(yol), "'%s' için dosya yok: %s" % [ad, yol])


func test_bos_oynatici_secilir() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	dogrula(s.oynatici_sec([true, false, true, false], 0) == 1, "ilk boştaki (1) seçilmeli")
	dogrula(s.oynatici_sec([false, false, false, false], 2) == 0, "hepsi boşsa 0 seçilmeli")


func test_hepsi_doluysa_en_eskisi() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	dogrula(s.oynatici_sec([true, true, true, true], 2) == 2, "hepsi doluysa en eski (2) kesilmeli")


# Ok sesi ayarlardan seçilir (rüzgar / savurma); Girdap'ın sesi sabit.
func test_ok_sesleri_tanimli() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	dogrula("OK_SESLERI" in s and s.OK_SESLERI == ["ruzgar", "savurma"], "ok sesleri rüzgar ve savurma olmalı")
	for ad in ["fiyuv_ruzgar", "fiyuv_savurma", "fiyuv_girdap"]:
		dogrula(s.SESLER.has(ad), "'%s' sesi tanımlı olmalı" % ad)
		if s.SESLER.has(ad):
			dogrula(s.SESLER[ad].get("hacim_db", 0.0) < 0.0, "'%s' blok sesinden kısık olmalı" % ad)
			dogrula(s.SESLER[ad].get("oynama", 0.0) > 0.0, "'%s' perdesi her okta biraz değişmeli" % ad)


func test_ok_sesi_secimi() -> void:
	var ses = ornek_olustur(BETIK)
	if ses == null:
		return
	if not ses.has_method("ok_sesi_adi"):
		dogrula(false, "Ses.ok_sesi_adi() yok")
		ses.free()
		return
	ses.ok_sesi = "savurma"
	dogrula(ses.ok_sesi_adi() == "fiyuv_savurma", "savurma seçiliyken fiyuv_savurma çalmalı")
	ses.ok_sesi = "ruzgar"
	dogrula(ses.ok_sesi_adi() == "fiyuv_ruzgar", "rüzgar seçiliyken fiyuv_ruzgar çalmalı")
	ses.free()


func test_ses_duzeyi_hesabi() -> void:
	var s = _ses_betigi()
	if s == null or not s.has_method("hacim_hesapla"):
		dogrula(false, "Ses.hacim_hesapla() yok")
		return
	dogrula(is_equal_approx(s.hacim_hesapla(-8.0, 1.0), -8.0), "tam düzeyde sesin kendi hacmi")
	dogrula(absf(s.hacim_hesapla(0.0, 0.5) - linear_to_db(0.25)) < 0.01, "yarım düzey ≈ −12 dB (karesi)")
	dogrula(s.hacim_hesapla(0.0, 0.0) <= -60.0, "sıfır düzeyde duyulmamalı")


func test_perde_oynamasi() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	if not s.has_method("perde_sec"):
		dogrula(false, "Ses.perde_sec() yok")
		return
	dogrula(is_equal_approx(s.perde_sec(1.0, 0.1, 0.0), 0.9), "en düşük perde 0,9 olmalı")
	dogrula(is_equal_approx(s.perde_sec(1.0, 0.1, 1.0), 1.1), "en yüksek perde 1,1 olmalı")
	dogrula(is_equal_approx(s.perde_sec(1.5, 0.0, 0.7), 1.5), "oynama yoksa perde sabit kalmalı")


func test_havuz_fiyuvlara_yeter() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	dogrula(s.HAVUZ_BOYUTU >= 8, "art arda fiyuvlar blok sesini kesmesin diye havuz en az 8 olmalı")
