class_name Saldirilar

# Saldırı tanımları (PLAN.md §11.6–11.7). Yeni saldırı eklemek için bu listeye bir satır
# ve ceviri/metinler.csv'ye SALDIRI_<AD> çevirisi eklemek yeter.
#
# Her adım: [göreli yön, bir sonraki oka kadar bekleme çarpanı, (isteğe bağlı) süre çarpanı]
#   Göreli yön: 0 = A tarafı, 1 = A'dan bir sonraki taraf, 2 = karşısı, 3 = bir önceki,
#               RASTGELE = her ok için rastgele taraf, EKSEN = A tarafı ya da karşısı (rastgele).
#   Bekleme = çarpan × o anki normal ok aralığı (Zorluk.aralik). Son adımın çarpanı kullanılmaz.
#   Süre çarpanı: okun kalbe varış süresinin katı (2.0 = iki kat yavaş); yazılmazsa 1.0.
#   "giris": saldırının havuza katıldığı oyun saniyesi.
#   "duyuru": true → isim kartından sonra ışıklar sesle sırayı duyurur, oklar sonra gelir (Ping-Pong).
#   "adet": [en_az, en_cok] → adımların yalnızca ilk (rastgele) N tanesi kullanılır.
#   "cifte_kalkan": true → çifte kalkanın "yeri" olan saldırı; bölümde her kademe başında hak verilir.
#   "yol": okların yolu (OkYolu.ACILI / SARMAL); yazılmazsa düz.
#   "agirlik": seçilme sıklığı (1.0 = normal, 0.5 = yarı yarıya seyrek). Sıklık ayarı buradan.

const RASTGELE := -1
const R := RASTGELE
const EKSEN := -2  # Saldırının A tarafı ya da karşısı, her adımda rastgele.

const LISTE := [
	{
		"ad": "KISKAC", "giris": 0.0, "agirlik": 1.0,
		"adimlar": [[0, 0.6], [0, 0.6], [0, 0.7], [1, 0.7], [3, 0.7], [1, 0.7], [3, 0.7], [1, 0.7], [3, 0.7]],
	},
	{
		"ad": "YAGMUR", "giris": 0.0, "agirlik": 1.0, "yol": OkYolu.ACILI,
		"adimlar": [[0, 0.35], [0, 0.35], [0, 0.35], [0, 0.35], [0, 0.35], [0, 0.35], [0, 0.35], [0, 0.35], [0, 0.35]],
	},
	{
		"ad": "GIRDAP", "giris": 45.0, "agirlik": 1.0, "yol": OkYolu.SARMAL,
		"adimlar": [[0, 0.7, 1.5], [1, 0.7, 1.5], [2, 0.7, 1.5], [3, 0.7, 1.5], [0, 0.7, 1.5], [1, 0.7, 1.5]],
	},
	{
		"ad": "PINGPONG", "giris": 45.0, "agirlik": 1.0, "duyuru": true, "adet": [3, 5],
		"adimlar": [
			[EKSEN, 0.45, 0.65], [EKSEN, 0.4, 0.65], [EKSEN, 0.35, 0.65],
			[EKSEN, 0.3, 0.65], [EKSEN, 0.25, 0.65],
		],
	},
	{
		"ad": "KUSATMA", "giris": 60.0, "agirlik": 0.5, "cifte_kalkan": true,
		"adimlar": [
			[0, 0.35, 2.0], [2, 0.35, 2.0], [1, 0.35, 2.0], [3, 0.35, 2.0],
			[0, 0.35, 2.0], [1, 0.35, 2.0], [2, 0.35, 2.0], [3, 0.35, 2.0],
		],
	},
	{
		"ad": "FIRTINA", "giris": 90.0, "agirlik": 1.0,
		"adimlar": [[R, 0.5], [R, 0.5], [R, 0.5], [R, 0.5], [R, 0.5], [R, 0.5]],
	},
]


static func bul(ad: String) -> Dictionary:
	for tanim in LISTE:
		if tanim["ad"] == ad:
			return tanim
	return {}
