extends TestTemel

# SaldiriGorseli (PLAN.md §19.5): Bölümler ekranında her saldırının durağan resmi.

const YOL := "res://arayuz/saldiri_gorseli.gd"


func test_her_saldirinin_gorseli_var() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var g = load(YOL)
	for tanim in Saldirilar.LISTE:
		dogrula(g.cizer_var(tanim["ad"]), "%s saldırısının görseli olmalı" % tanim["ad"])


func test_bilinmeyen_ad() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	dogrula(not load(YOL).cizer_var("YOK"), "bilinmeyen adın görseli olmamalı")
