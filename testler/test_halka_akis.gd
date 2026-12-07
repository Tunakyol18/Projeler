extends TestTemel

# HalkaAkis birim testleri (PLAN.md §26 — tam kalkan hayalet gösterimi için tek ok akışı).

const YOL := "res://scriptler/halka_akis.gd"


func _yeni(yon: int = Yon.SOL) -> Object:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return null
	return load(YOL).new(yon)


func test_tek_uyari_verir() -> void:
	var akis = _yeni(Yon.SOL)
	if akis == null:
		return
	var olaylar := []
	for i in 40:
		olaylar.append_array(akis.ilerle(0.1, 0.0))
	dogrula(olaylar.size() == 1, "HalkaAkis toplam tek olay vermeli, %d verdi" % olaylar.size())
	if olaylar.size() == 1:
		var o: Dictionary = olaylar[0]
		dogrula(o.get("tur") == "uyari", "olay türü 'uyari' olmalı, %s" % o.get("tur"))
		dogrula(o.get("yon") == Yon.SOL, "olay yönü SOL olmalı, %s" % o.get("yon"))
		dogrula(o.get("yol") == OkYolu.DUZ and is_equal_approx(o.get("sure", 0.0), 1.0),
			"düz ve normal süreli ok olmalı")


func test_ok_anindan_once_olay_yok() -> void:
	var akis = _yeni(Yon.SOL)
	if akis == null:
		return
	dogrula(akis.ilerle(0.55, 0.0).is_empty(), "OK_ANI (0,6 sn) öncesinde olay dönmemeli")
	dogrula(not akis.bitti(), "olay verilmeden bitti false olmalı")


func test_olaydan_sonra_bitti() -> void:
	var akis = _yeni(Yon.SOL)
	if akis == null:
		return
	var olaylar: Array = akis.ilerle(0.6, 0.0)
	dogrula(olaylar.size() == 1, "0,6 sn'de uyarı gelmeli")
	dogrula(akis.bitti(), "uyarı verildikten sonra bitti true olmalı")
	dogrula(akis.ilerle(1.0, 0.0).is_empty(), "sonraki çağrılarda başka olay dönmemeli")
