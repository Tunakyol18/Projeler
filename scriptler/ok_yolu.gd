class_name OkYolu

# Okun ekranda izlediği yol (PLAN.md §13.6). Çarpışma ve adillik yalnızca okun vuruş yönüne
# bakar; yol sadece çizim açısını değiştirir: açı = vuruş açısı + kayma(oran). Ok hep merkeze
# bakar ve varış süresi oran üzerinden tanımlı olduğu için her yolda aynıdır.
#   DUZ: vuruş yönünden düz gelir.
#   ACILI: vuruş yönünden en fazla ACILI_AZAMI sapmış bir noktadan düz bir çizgiyle iner (Yağmur);
#          serbest oklar ve yolu yazılmamış saldırıların okları her seferinde 0 ile ±ACILI_HAFIF
#          arası rastgele açıyla gelir.
#   SARMAL: vuruş yönünün karşısında doğar, uzaktayken yarım tur döner; dönüş yolun
#           SARMAL_BITIS_ORANI'nda biter, kalanını düz gelir. Böylece ok nereden vuracağını
#           kalbe yaklaşmadan belli eder (Girdap).

enum { DUZ, ACILI, SARMAL }

const ACILI_AZAMI := deg_to_rad(30.0)
const ACILI_HAFIF := deg_to_rad(10.0)
const SARMAL_BITIS_ORANI := 0.5


static func kayma(yol: int, sapma: float, oran: float) -> float:
	match yol:
		ACILI:
			return sapma
		SARMAL:
			var k := SARMAL_BITIS_ORANI
			return sapma * clampf((oran - k) / (1.0 - k), 0.0, 1.0)
	return 0.0
