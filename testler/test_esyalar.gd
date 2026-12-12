extends TestTemel

# Mağaza eşyaları (PLAN.md §43): tek oyunluk eşyaların fiyatları, sırası, sabitleri ve çevirileri.

const YOL := "res://scriptler/esyalar.gd"


func _betik() -> Script:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return null
	return load(YOL)


func test_fiyatlar() -> void:
	var e = _betik()
	if e == null:
		return
	dogrula(int(e.bul("SAVURMA")["fiyat"]) == 6, "Kalkan savurması 6 mavi ok olmalı")
	dogrula(int(e.bul("HIZLI")["fiyat"]) == 3, "Hızlı başlangıç 3 mavi ok olmalı")
	dogrula(int(e.bul("MAVI_SANS")["fiyat"]) == 5, "Mavi ok şansı ×2 5 mavi ok olmalı")
	dogrula(e.bul("OLMAYAN").is_empty(), "bilinmeyen eşya boş sözlük dönmeli")


func test_baslangic_idleri() -> void:
	var e = _betik()
	if e == null:
		return
	var beklenen: Array[String] = ["HIZLI", "MAVI_SANS"]
	dogrula(e.baslangic_idleri() == beklenen, "başlangıç eşyaları %s olmalı, %s geldi" % [beklenen, e.baslangic_idleri()])


# Sıra hem Mağaza kartlarının hem oyun içi düğmelerin sırasıdır.
func test_liste_sirasi_ve_ikonlari() -> void:
	var e = _betik()
	if e == null:
		return
	dogrula(e.LISTE.size() == 3, "3 eşya olmalı, %d geldi" % e.LISTE.size())
	var idler := []
	for tanim: Dictionary in e.LISTE:
		idler.append(String(tanim["id"]))
		dogrula(String(tanim.get("ikon", "")) != "", "%s için ikon anahtarı olmalı" % tanim["id"])
	dogrula(idler == ["HIZLI", "MAVI_SANS", "SAVURMA"], "sıra HIZLI, MAVI_SANS, SAVURMA olmalı: %s" % [idler])


func test_sabitler() -> void:
	var e = _betik()
	if e == null:
		return
	dogrula(e.AZAMI_STOK == 9, "AZAMI_STOK 9 olmalı")
	dogrula(e.OYUN_BASI_AZAMI == 2, "OYUN_BASI_AZAMI 2 olmalı")
	dogrula(is_equal_approx(e.BASLANGIC_PENCERESI, 4.0), "BASLANGIC_PENCERESI 4 sn olmalı")
	dogrula(is_equal_approx(e.HIZLI_BASLANGIC_SURESI, 40.0), "HIZLI_BASLANGIC_SURESI 40 sn olmalı")
	dogrula(is_equal_approx(e.MAVI_SANS_CARPANI, 2.0), "MAVI_SANS_CARPANI 2 olmalı")
	dogrula(is_equal_approx(e.SAVURMA_SURESI, 1.2), "SAVURMA_SURESI 1,2 sn olmalı")


func test_cevirileri_var() -> void:
	var e = _betik()
	if e == null:
		return
	for tanim: Dictionary in e.LISTE:
		var id := String(tanim["id"])
		var ad: String = e.ceviri_ad(id)
		dogrula(ad == "ESYA_" + id, "ad anahtarı ESYA_%s olmalı, '%s' geldi" % [id, ad])
		dogrula(tr(ad) != ad, "%s çevirisi tabloda yok" % ad)
		var aciklama: String = e.ceviri_aciklama(id)
		dogrula(aciklama == "ESYA_" + id + "_ACIKLAMA", "açıklama anahtarı ESYA_%s_ACIKLAMA olmalı, '%s' geldi" % [id, aciklama])
		dogrula(tr(aciklama) != aciklama, "%s çevirisi tabloda yok" % aciklama)
		var kisa: String = e.ceviri_kisa(id)
		dogrula(kisa == "ESYA_" + id + "_KISA", "kısa ad anahtarı ESYA_%s_KISA olmalı, '%s' geldi" % [id, kisa])
		dogrula(tr(kisa) != kisa, "%s çevirisi tabloda yok" % kisa)
	dogrula(tr("ESYALAR_SEKME") != "ESYALAR_SEKME", "ESYALAR_SEKME çevirisi tabloda yok")
	dogrula(tr("ESYA_STOK") != "ESYA_STOK", "ESYA_STOK çevirisi tabloda yok")
