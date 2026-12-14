class_name KalkanSavurmasi
extends RefCounted

# Kalkan savurması (PLAN.md §43): çift dokunuşla, kalkanın baktığı yön DIŞINDAKİ üç yöne doğru
# kalkan yayları arena kenarına ilerler ve yollarındaki okları siler. Oyun başına bir kez kullanılır.
# `oran` 0 = kalkan yarıçapı, 1 = doğma çemberi (arena kenarı); süre Esyalar.SAVURMA_SURESI.

var aktif := false
var yonler: Array[int] = []
var oran := 0.0


func baslat(kalkan_yon: int) -> void:
	yonler.clear()
	for yon: int in Yon.HEPSI:
		if yon != kalkan_yon:
			yonler.append(yon)
	oran = 0.0
	aktif = true


func ilerle(delta: float) -> void:
	if not aktif:
		return
	oran += delta / Esyalar.SAVURMA_SURESI
	if oran >= 1.0:
		oran = 1.0
		aktif = false


# ok_oran: okun çekirdeğe uzaklığının (kalkan yarıçapı → arena kenarı) aralığındaki oranı.
# Savurma yalnızca kendi yönlerindeki ve yayın geçtiği mesafedeki okları siler.
func vurur_mu(ok_yon: int, ok_oran: float) -> bool:
	return aktif and yonler.has(ok_yon) and ok_oran <= oran


func sifirla() -> void:
	aktif = false
	yonler.clear()
	oran = 0.0
