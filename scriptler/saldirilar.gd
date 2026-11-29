class_name Saldirilar

# Saldırı tanımları (PLAN.md §11.6–11.7). Yeni saldırı eklemek için bu listeye bir satır
# ve ceviri/metinler.csv'ye SALDIRI_<AD> çevirisi eklemek yeter.
#
# Her adım: [göreli yön, bir sonraki oka kadar bekleme çarpanı]
#   Göreli yön: 0 = A tarafı, 1 = A'dan bir sonraki taraf, 2 = karşısı, 3 = bir önceki,
#               RASTGELE = her ok için rastgele taraf.
#   Bekleme = çarpan × o anki normal ok aralığı (Zorluk.aralik). Son adımın çarpanı kullanılmaz.
#   "giris": saldırının havuza katıldığı oyun saniyesi.

const RASTGELE := -1
const R := RASTGELE

const LISTE := [
	{
		"ad": "KISKAC", "giris": 0.0,
		"adimlar": [[0, 0.6], [0, 0.6], [0, 0.7], [1, 0.7], [3, 0.7], [1, 0.7], [3, 0.7], [1, 0.7], [3, 0.7]],
	},
	{
		"ad": "YAGMUR", "giris": 0.0,
		"adimlar": [[0, 0.4], [0, 0.4], [0, 0.4], [0, 0.4], [0, 0.4], [0, 0.4]],
	},
	{
		"ad": "GIRDAP", "giris": 45.0,
		"adimlar": [[0, 0.7], [1, 0.7], [2, 0.7], [3, 0.7], [0, 0.7], [1, 0.7], [0, 0.7], [3, 0.7], [2, 0.7], [1, 0.7]],
	},
	{
		"ad": "PINGPONG", "giris": 45.0,
		"adimlar": [[0, 1.0], [2, 0.93], [0, 0.86], [2, 0.79], [0, 0.71], [2, 0.64], [0, 0.57], [2, 0.5]],
	},
	{
		"ad": "ALDATMACA", "giris": 90.0,
		"adimlar": [[0, 0.8], [1, 0.8], [2, 0.8], [0, 0.8], [1, 0.8], [2, 0.8], [3, 0.8]],
	},
	{
		"ad": "FIRTINA", "giris": 90.0,
		"adimlar": [[R, 0.5], [R, 0.5], [R, 0.5], [R, 0.5], [R, 0.5], [R, 0.5]],
	},
	{
		"ad": "CIFTE_GIRDAP", "giris": 150.0,
		"adimlar": [
			[0, 0.8], [1, 0.8], [2, 0.8], [3, 0.8],
			[2, 0.65], [1, 0.65], [0, 0.65], [3, 0.65],
			[0, 0.5], [1, 0.5], [2, 0.5], [3, 0.5],
		],
	},
]
