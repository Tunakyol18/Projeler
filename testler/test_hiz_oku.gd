extends TestTemel

# HizOku (PLAN.md §19.5): hız kademesi ana oyunda bölüm kademeleriyle aynı sınırlardan.

const YOL := "res://arayuz/hiz_oku.gd"


func test_kademe_bul() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var h = load(YOL)
	for ornek in [[0.0, 1], [59.9, 1], [60.0, 2], [119.9, 2], [120.0, 3], [180.0, 4], [500.0, 4]]:
		dogrula(h.kademe_bul(ornek[0]) == ornek[1], "%s sn → %d. kademe olmalı, %d geldi" % [ornek[0], ornek[1], h.kademe_bul(ornek[0])])


func test_kademe_ayarla_sinirlar() -> void:
	var h = ornek_olustur(YOL)
	if h == null:
		return
	h.kademe_ayarla(0, false)
	dogrula(h.kademe == 1, "kademe 1'in altına inmemeli, %d" % h.kademe)
	h.kademe_ayarla(9, false)
	dogrula(h.kademe == 4, "kademe 4'ü aşmamalı, %d" % h.kademe)
	h.free()


# Kullanıcı (2026-12-07): 1. kademede ok çerçevenin ortasında (fazla sağda kalmasın).
func test_birinci_kademede_ok_ortada() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var h = load(YOL)
	var orta: float = h.CERCEVE.position.x + h.CERCEVE.size.x / 2.0
	var sol: float = h.UC.x - h.GOVDE + h.yatay_kayma(1)
	var sag: float = h.UC.x + h.yatay_kayma(1)
	dogrula(absf((sol + sag) / 2.0 - orta) < 0.5, "1. kademede okun ortası çerçeve ortasında olmalı, %s / %s" % [(sol + sag) / 2.0, orta])
	for kademe in [2, 3, 4]:  # Kuyrukla birlikte de ortada; sol uç çerçeveden taşmaz.
		var kuyruk_sol: float = h.UC.x - h.GOVDE - h.KUYRUK[kademe] * h.KUYRUK_PARCA + h.yatay_kayma(kademe)
		dogrula(kuyruk_sol >= h.CERCEVE.position.x, "%d. kademede kuyruk çerçeveden taşmamalı" % kademe)


# 2. kademeden itibaren kuyruk uzayıp kısalır; 1. kademede kuyruk yok.
func test_kuyruk_uzayip_kisalir() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var h = load(YOL)
	var en_az := 9.0
	var en_cok := 0.0
	for i in 40:
		var o: float = h.kuyruk_orani(2, i * 0.05)
		en_az = minf(en_az, o)
		en_cok = maxf(en_cok, o)
	dogrula(en_cok <= 1.0 and en_az >= 0.4, "kuyruk oranı 0,4–1 arasında kalmalı, %s–%s" % [en_az, en_cok])
	dogrula(en_cok - en_az > 0.25, "kuyruk belirgin uzayıp kısalmalı, %s–%s" % [en_az, en_cok])


# 3. kademede rüzgâr çizgileri sola akar ve başa sarar.
func test_ruzgar_sola_akar() -> void:
	if not ResourceLoader.exists(YOL):
		dogrula(false, "Script bulunamadı: " + YOL)
		return
	var h = load(YOL)
	var a: float = h.ruzgar_kaymasi(3, 0, 0.10)
	var b: float = h.ruzgar_kaymasi(3, 0, 0.15)
	dogrula(b > a, "zaman ilerledikçe çizgi sola (kayma büyür) gitmeli, %s → %s" % [a, b])
	for i in 50:
		var k: float = h.ruzgar_kaymasi(3, 1, i * 0.1)
		dogrula(k >= 0.0 and k < h.AKIS_ARALIGI, "kayma 0–AKIS_ARALIGI içinde sarmalı, %s" % k)
