extends TestTemel

# Kalkan dönüşü: çarpışma için anında, ekranda kısa ve yumuşak (PLAN.md §15).

const BETIK := "res://scriptler/kalkan.gd"


func _yakin(a: float, b: float) -> bool:
	return absf(a - b) < 0.001


func test_donus_en_kisa_yoldan() -> void:
	var b = load(BETIK)
	if not b.has_method("hedef_aci"):
		dogrula(false, "Kalkan.hedef_aci() yok")
		return
	dogrula(_yakin(b.hedef_aci(Yon.aci(Yon.YUKARI), Yon.aci(Yon.SAG)), 0.0), "yukarı → sağ 90° saat yönünde")
	dogrula(_yakin(b.hedef_aci(Yon.aci(Yon.YUKARI), Yon.aci(Yon.SOL)), -PI), "yukarı → sol 90° saat yönünün tersine")
	dogrula(_yakin(b.hedef_aci(Yon.aci(Yon.SOL), Yon.aci(Yon.YUKARI)), 1.5 * PI), "sol → yukarı 90° saat yönünde, sıçramadan")


func test_yarim_tur_saat_yonunde() -> void:
	var b = load(BETIK)
	if not b.has_method("hedef_aci"):
		dogrula(false, "Kalkan.hedef_aci() yok")
		return
	for y in Yon.HEPSI:
		var bas := Yon.aci(y)
		var son: float = b.hedef_aci(bas, Yon.aci(Yon.ters(y)))
		dogrula(_yakin(son - bas, PI), "%d → karşısı +180° (saat yönünde) olmalı, %.3f geldi" % [y, son - bas])


func test_yarida_gelen_kaydirma_bulundugu_yerden() -> void:
	var b = load(BETIK)
	if not b.has_method("hedef_aci"):
		dogrula(false, "Kalkan.hedef_aci() yok")
		return
	# Yukarıdan sağa giderken (yarı yolda, -45°) sola kaydırıldı: kısa yol saat yönünün tersi.
	dogrula(_yakin(b.hedef_aci(-PI / 4.0, Yon.aci(Yon.SOL)), -PI), "yarı yoldan sola en kısa yoldan dönmeli")


func test_yon_aninda_gorunum_yumusak() -> void:
	var k = ornek_olustur(BETIK)
	if k == null:
		return
	if not k.has_method("gorunum_ilerle"):
		dogrula(false, "Kalkan.gorunum_ilerle() yok")
		k.free()
		return
	k.cevir(Yon.SAG)
	dogrula(k.yon == Yon.SAG, "çarpışma yönü anında değişmeli")
	dogrula(_yakin(k.gorunen_aci, Yon.aci(Yon.YUKARI)), "görüntü hemen sıçramamalı")
	k.gorunum_ilerle(k.DONUS_SURESI / 2.0)
	dogrula(k.gorunen_aci > Yon.aci(Yon.YUKARI) + 0.01 and k.gorunen_aci < -0.01, "yarı sürede yolun ortasında olmalı, %.3f" % k.gorunen_aci)
	k.gorunum_ilerle(k.DONUS_SURESI)
	dogrula(_yakin(k.gorunen_aci, 0.0), "süre dolunca hedefte durmalı, %.3f" % k.gorunen_aci)
	dogrula(k.DONUS_SURESI <= 0.1, "dönüş kısa olmalı (≤0,1 sn)")
	k.free()


func test_sifirlaninca_yukari_bakar() -> void:
	var k = ornek_olustur(BETIK)
	if k == null or not "gorunen_aci" in k:
		dogrula(false, "Kalkan.gorunen_aci yok")
		if k != null:
			k.free()
		return
	k.cevir(Yon.ASAGI)
	k.gorunum_ilerle(0.02)
	k.sifirla()
	dogrula(_yakin(k.gorunen_aci, Yon.aci(Yon.YUKARI)), "sıfırlanınca görüntü de anında yukarı dönmeli")
	k.free()


func test_parlama_soner() -> void:
	var k = ornek_olustur(BETIK)
	if k == null or not k.has_method("parla"):
		dogrula(false, "Kalkan.parla() yok")
		if k != null:
			k.free()
		return
	dogrula(k.parlama == 0.0, "başta parlama olmamalı")
	k.parla()
	dogrula(k.parlama == 1.0, "blokta tam parlamalı")
	k.gorunum_ilerle(k.PARLAMA_SURESI + 0.01)
	dogrula(k.parlama == 0.0, "parlama kısa sürede sönmeli")
	k.free()


func test_kil_parlama_soner() -> void:
	var k = ornek_olustur(BETIK)
	if k == null or not k.has_method("kil_parla"):
		dogrula(false, "Kalkan.kil_parla() yok")
		if k != null:
			k.free()
		return
	dogrula(k.kil_parlama == 0.0, "başta kıl payı parlaması 0 olmalı")
	k.kil_parla()
	dogrula(is_equal_approx(k.kil_parlama, 1.0), "kil_parla() sonrası kil_parlama 1.0 olmalı")
	k.gorunum_ilerle(k.KIL_PARLAMA_SURESI + 0.01)
	dogrula(k.kil_parlama == 0.0, "0.3 sn sonra kil_parlama sönmeli")
	k.kil_parla(Color.RED)
	k.sifirla()
	dogrula(k.kil_parlama == 0.0, "sifirla() kil_parlama'yı sıfırlamalı")
	k.free()


func test_karsi_goster_cok_kucuk_orandan_sifira_iner() -> void:
	var k = ornek_olustur(BETIK)
	if k == null or not k.has_method("karsi_goster"):
		dogrula(false, "Kalkan.karsi_goster() yok")
		if k != null:
			k.free()
		return
	# 120 Hz'de 8 sn dolarken kalan_sure / SURE CMP_EPSILON altına düşebilir; ardından 0.0 gelince tam sıfırlanmalı.
	k.karsi_goster(0.5)
	k.karsi_goster(0.000004)
	k.karsi_goster(0.0)
	dogrula(k.karsi_oran == 0.0, "karsi_goster(0.0) çok küçük pozitif orandan sonra karsi_oran'ı tam 0.0 yapmalı, %.9f kaldı" % k.karsi_oran)
	k.karsi_goster(0.000004)
	k.karsi_goster(-0.1)
	dogrula(k.karsi_oran == 0.0, "negatif oran da karsi_oran'ı tam 0.0 yapmalı, %.9f kaldı" % k.karsi_oran)
	k.free()


func test_geri_tepme_soner_ve_birikmez() -> void:
	var k = ornek_olustur(BETIK)
	if k == null or not k.has_method("geri_tep"):
		dogrula(false, "Kalkan.geri_tep() yok")
		if k != null:
			k.free()
		return
	k.cevir(Yon.SAG)
	k.geri_tep(Yon.SAG)
	dogrula(is_equal_approx(k._tepme, 1.0), "geri_tep sonrası _tepme 1.0 olmalı")
	dogrula(k.yon == Yon.SAG, "geri_tep çarpışma yönünü değiştirmemeli")
	k.gorunum_ilerle(k.GERI_TEPME_SURESI * 0.5)
	dogrula(k._tepme > 0.0 and k._tepme < 1.0, "yarı sürede _tepme azalmalı")
	k.geri_tep(Yon.SAG)
	dogrula(k._tepme <= 1.0 and is_equal_approx(k._tepme, 1.0), "art arda çağrı 1'i aşmamalı, yeniden başlamalı")
	k.gorunum_ilerle(k.GERI_TEPME_SURESI + 0.01)
	dogrula(k._tepme == 0.0, "GERI_TEPME_SURESI sonunda _tepme 0'a dönmeli")
	k.geri_tep(Yon.SOL)
	k.sifirla()
	dogrula(k._tepme == 0.0, "sifirla() _tepme'yi sıfırlamalı")
	k.free()
