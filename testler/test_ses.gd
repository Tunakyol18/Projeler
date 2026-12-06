extends TestTemel

const BETIK := "res://autoload/ses.gd"


func _ses_betigi() -> Script:
	if not ResourceLoader.exists(BETIK):
		dogrula(false, "Script bulunamadı: " + BETIK)
		return null
	return load(BETIK)


# Kullanıcı kararı (2026-12-06): ses efektlerinin hepsi kaldırıldı, daha profesyonel bir çözüm
# gelecek. Ayarlar ve oyundaki Ses.cal çağrıları yer tutucu olarak kalır; çalacak ses yok.
func test_ses_efekti_yok() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	dogrula(s.SESLER.is_empty(), "tanımlı ses kalmamalı, %d var" % s.SESLER.size())
	dogrula(not DirAccess.dir_exists_absolute("res://sesler"), "sesler/ klasörü kaldırılmalı")


func test_sessiz_cal_hata_vermez() -> void:
	var ses = ornek_olustur(BETIK)
	if ses == null:
		return
	ses.cal("blok")
	ses.cal(ses.ok_sesi_adi())
	dogrula(true, "")
	ses.free()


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


# Ok sesi ayarı (rüzgar / savurma) yeni sesler gelene kadar yalnızca kaydedilir.
func test_ok_sesleri_tanimli() -> void:
	var s = _ses_betigi()
	if s == null:
		return
	dogrula("OK_SESLERI" in s and s.OK_SESLERI == ["ruzgar", "savurma"], "ok sesleri rüzgar ve savurma olmalı")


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
