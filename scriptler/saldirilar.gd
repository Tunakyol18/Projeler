class_name Saldirilar

# Saldırı tanımları (PLAN.md §11.6–11.7). Yeni saldırı eklemek için bu listeye bir satır
# ve ceviri/metinler.csv'ye SALDIRI_<AD> çevirisi eklemek yeter.
#
# Her adım: [göreli yön, bir sonraki oka kadar bekleme çarpanı, (isteğe bağlı) süre çarpanı]
#   Göreli yön: 0 = A tarafı, 1 = A'dan bir sonraki taraf, 2 = karşısı, 3 = bir önceki,
#               RASTGELE = her ok için rastgele taraf.
#   Bekleme = çarpan × o anki normal ok aralığı (Zorluk.aralik). Son adımın çarpanı kullanılmaz.
#   Süre çarpanı: okun kalbe varış süresinin katı (2.0 = iki kat yavaş); yazılmazsa 1.0.
#   "giris": saldırının havuza katıldığı oyun saniyesi.
#   "yol": okların yolu (OkYolu.ACILI / SARMAL); yazılmazsa düz.
#   "agirlik": seçilme sıklığı (1.0 = normal, 0.5 = yarı yarıya seyrek). Sıklık ayarı buradan.

const RASTGELE := -1
const R := RASTGELE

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
		"ad": "PINGPONG", "giris": 45.0, "agirlik": 1.0,
		"adimlar": [[0, 1.0], [2, 0.93], [0, 0.86], [2, 0.79], [0, 0.71], [2, 0.64], [0, 0.57], [2, 0.5]],
	},
	{
		"ad": "KUSATMA", "giris": 60.0, "agirlik": 0.5,
		"adimlar": [
			[0, 0.35, 2.0], [2, 0.35, 2.0], [1, 0.35, 2.0], [3, 0.35, 2.0],
			[0, 0.35, 2.0], [1, 0.35, 2.0], [2, 0.35, 2.0], [3, 0.35, 2.0],
		],
	},
	{
		"ad": "ALDATMACA", "giris": 90.0, "agirlik": 1.0,
		"adimlar": [[0, 0.8], [1, 0.8], [2, 0.8], [0, 0.8], [1, 0.8], [2, 0.8], [3, 0.8]],
	},
	{
		"ad": "FIRTINA", "giris": 90.0, "agirlik": 1.0,
		"adimlar": [[R, 0.5], [R, 0.5], [R, 0.5], [R, 0.5], [R, 0.5], [R, 0.5]],
	},
	{
		"ad": "CIFTE_GIRDAP", "giris": 150.0, "agirlik": 0.7, "yol": OkYolu.SARMAL,
		"adimlar": [
			[0, 0.9, 1.5], [2, 0.85, 1.5], [0, 0.75, 1.5], [2, 0.7, 1.5],
			[0, 0.6, 1.5], [2, 0.55, 1.5], [0, 0.5, 1.5], [2, 0.5, 1.5],
		],
	},
]
