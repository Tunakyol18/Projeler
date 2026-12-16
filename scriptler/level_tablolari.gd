class_name LevelTablolari

# Ezber tabanlı levellerin tüm verisi burada tutulur.
# Her level kendi tohumuna sahiptir; aynı level her denemede birebir aynı ok/saldırı dizisini üretir.
# Yeni level eklemek için LEVELLER dizisine yeni bir sözlük eklemek yeterlidir.

const LEVELLER := [
	{
		"tohum": 1001, "hiz": 30.0, "asiri": 0.0, "hedef": 18, "odul": 2,
		"akis": [
			{ "serbest": 6.5 },
			{ "saldiri": "YAGMUR", "t": 0.0 },
			{ "serbest": 6.5 },
		],
	},
	{
		"tohum": 1002, "hiz": 60.0, "asiri": 0.0, "hedef": 22, "odul": 2,
		"akis": [
			{ "serbest": 6.0 },
			{ "saldiri": "FIRTINA", "t": 30.0 },
			{ "serbest": 5.0 },
		],
	},
	{
		"tohum": 1003, "hiz": 85.0, "asiri": 0.0, "hedef": 25, "odul": 3,
		"akis": [
			{ "serbest": 5.5 },
			{ "saldiri": "PINGPONG", "t": 60.0 },
			{ "serbest": 5.0 },
			{ "saldiri": "YAGMUR", "t": 60.0 },
			{ "serbest": 4.0 },
		],
	},
]


static func sayi() -> int:
	return LEVELLER.size()


static func level(i: int) -> Dictionary:
	return LEVELLER[clampi(i, 0, LEVELLER.size() - 1)]


static func odul(i: int) -> int:
	return int(level(i)["odul"])
