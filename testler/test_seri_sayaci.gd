extends TestTemel

# Seri sayacı (PLAN.md §47): basamaklar, kademe eşiği, kıl payı +2 ve sıfırlama.

const BETIK := "res://scriptler/seri_sayaci.gd"


func _sayac() -> Object:
	return ornek_olustur(BETIK)


func test_birinci_kademede_saymaz() -> void:
	var s = _sayac()
	if s == null:
		return
	for i in 30:
		s.blok(1)
	dogrula(s.sayi == 0, "1. kademede sayılmamalı, %d" % s.sayi)


func test_her_onda_basamak() -> void:
	var s = _sayac()
	if s == null:
		return
	for i in 9:
		dogrula(s.blok(2) == 0, "%d. blokta basamak olmamalı" % (i + 1))
	dogrula(s.basamak() == 0, "9 blokta görünen değer 0 olmalı")
	dogrula(s.blok(2) == 10, "10. blok 10 basamağı vermeli")
	for i in 9:
		s.blok(3)
	dogrula(s.blok(4) == 20, "20. blok 20 basamağı vermeli")
	dogrula(s.basamak() == 20, "görünen değer 20 olmalı, %d" % s.basamak())


func test_kil_payi_iki_sayar_ve_basamagi_atlamaz() -> void:
	var s = _sayac()
	if s == null:
		return
	for i in 9:
		s.blok(2)
	dogrula(s.blok(2, s.KIL_PAYI_PUANI) == 10, "9'dan 11'e sıçrayınca 10 basamağı dönmeli")
	dogrula(s.sayi == 11, "kıl payı 2 saymalı, %d" % s.sayi)


func test_sifirla() -> void:
	var s = _sayac()
	if s == null:
		return
	for i in 5:
		s.blok(2)
	dogrula(s.sifirla() == false, "görünen basamak yokken sıfırlama animasyonsuz olmalı")
	dogrula(s.sayi == 0, "sıfırlanınca sayı 0 olmalı")
	for i in 12:
		s.blok(2)
	dogrula(s.sifirla() == true, "görünen basamak varken sıfırlama true dönmeli")
	dogrula(s.basamak() == 0, "sıfırlanınca görünen değer 0 olmalı")
