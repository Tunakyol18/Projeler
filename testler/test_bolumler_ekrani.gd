extends TestTemel

# Bölümler ekranı (PLAN.md §20): saldırı dizisinin kartları ve odak sınırları.

const YOL := "res://arayuz/bolumler_ekrani.gd"


func test_kart_adlari() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var b = load(YOL)
	var beklenen: Array = Saldirilar.SIRA.duplicate()
	beklenen.append_array(["YAKINDA", "YAKINDA", "YAKINDA"])
	dogrula(b.kart_adlari() == beklenen, "kartlar sıra + 3 'Pek yakında' olmalı, %s" % [b.kart_adlari()])


func test_odak_sinirla() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var b = load(YOL)
	dogrula(b.odak_sinirla(-1, 10) == 0, "ilk kartın solu yok")
	dogrula(b.odak_sinirla(10, 10) == 9, "son kartın sağı yok")
	dogrula(b.odak_sinirla(4, 10) == 4, "aradaki odak aynen")
