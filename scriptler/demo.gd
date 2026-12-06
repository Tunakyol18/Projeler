class_name Demo
extends RefCounted

# Ana menüde arkada kendi kendine oynayan demo (PLAN.md §17.4).
# İlk saniyelerin yavaş hızında oklar gelir; kalkan kalbe en önce varacak oka döner.

const HIZ_SANIYESI := 0.0


# Kalbe en önce varacak okun yönü; yolda ok yoksa Yon.YOK.
# Gerçek kalan_sure()'ye bakar (Aldatmaca'nın yalancı sarısına aldanmaz).
static func kalkan_yonu(oklar: Array) -> int:
	var en_yakin = null
	for ok in oklar:
		if en_yakin == null or ok.kalan_sure() < en_yakin.kalan_sure():
			en_yakin = ok
	return en_yakin.yon if en_yakin != null else Yon.YOK
