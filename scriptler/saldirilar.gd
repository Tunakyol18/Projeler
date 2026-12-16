class_name Saldirilar

# Saldırı tanımları (PLAN.md §11.6–11.7). Yeni saldırı eklemek için bu listeye bir satır
# ve ceviri/metinler.csv'ye SALDIRI_<AD> çevirisi eklemek yeter.
#
# Her adım: [göreli yön, bir sonraki oka kadar bekleme çarpanı, (isteğe bağlı) süre çarpanı,
#            (isteğe bağlı) çapa [j, oran]]
#   Göreli yön: 0 = A tarafı, 1 = A'dan bir sonraki taraf, 2 = karşısı, 3 = bir önceki,
#               RASTGELE = her ok için rastgele taraf, EKSEN = A tarafı ya da karşısı (rastgele).
#   Bekleme = çarpan × o anki normal ok aralığı (Zorluk.aralik). Son adımın çarpanı kullanılmaz.
#   Süre çarpanı: okun kalbe varış süresinin katı (2.0 = iki kat yavaş); yazılmazsa 1.0.
#   Çapa [j, oran]: bu ok, j. adımın oku kalbe giden yolunun "oran" kadarını aldığında çıkar
#               (önceki adımın beklemesi yerine). Ör. [0, 0.25] = ilk ok yolun 1/4'ündeyken.
#   "giris": saldırının havuza katıldığı oyun saniyesi.
#   "duyuru": true → isim kartından sonra ışıklar sesle sırayı duyurur, oklar sonra gelir (Ping-Pong).
#   "adet": [en_az, en_cok] → adımların yalnızca ilk (rastgele) N tanesi kullanılır.
#   "cifte_kalkan": true → ayna kalkanının (kodda CifteKalkan) "yeri" olan saldırı; bölümde her
#                   kademe başında hak verilir.
#   "isirik": true → Kıskaç ısırıkları: her adım bir ısırık; iki ok karşılıklı taraflardan tam 180°
#             simetrik, aynı anda doğup aynı anda varır. Ayna açılmazsa ısırıklar sürer (oyuncu
#             ölür); açılan ayna bitince saldırı biter (SaldiriAkisi.ayna_durumu).
#   "saganak": { "sayi", "boyut": [en_az, en_cok], "ici", "arasi" } → "adimlar" yerine: "sayi" sağanak,
#             her biri boyut kadar ok aynı (bir öncekinden farklı, rastgele) taraftan; sağanak içi
#             bekleme çarpanı "ici", sağanaklar arası "arasi" (Fırtına).
#   "haller": [{ "den": sn, ...alanlar }] → oyun saniyesi (bölümde kademe saniyesi) "den"e ulaşınca
#             saldırının o alanları (ör. "adimlar") bununla değişir; en son ulaşılan hal geçerli.
#   "kart_sonrasi": isim kartı bittikten sonra ilk oka kadar ek pay (sn); yazılmazsa 0 (Kıskaç'ta
#                   oyuncu aynayı açabilsin diye).
#   "ayna_sart": true → saldırı yalnızca ayna kalkanı hakkı varken havuza girer; bölümde her
#                tekrarın başında hak verilir (Kıskaç).
#   "yol": okların yolu (OkYolu.ACILI / SARMAL); yazılmazsa her ok aynı kenardan 0 ile
#          ±OkYolu.ACILI_HAFIF arası rastgele açıyla gelir. Serbest oklar da öyle.
#   "yalanci_sari": true → sarı yalan söyler: yavaş (süre > 1) ok yoldayken sarı hep ondadır,
#                   önce varacak hızlı oklar beyaz kalır (Aldatmaca). Yalan yalnızca saldırının
#                   kendi oklarını kapsar; başka bir ok önce varacaksa sarı onda olur.
#   "agirlik": seçilme sıklığı (1.0 = normal, 0.5 = yarı yarıya seyrek). Sıklık ayarı buradan.

const RASTGELE := -1
const R := RASTGELE
const EKSEN := -2  # Saldırının A tarafı ya da karşısı, her adımda rastgele.

# 500. saniyeden sonra sonsuz modda çeşitlenen saldırıların ayarları (bölüm orta kademeleri civarı).
const CESITLI_BASLANGIC: float = 500.0
const PINGPONG_500 := { "kenar": "dort", "adet": [4, 6], "duyuru": 0.34 }
const GIRDAP_500 := { "adet": [7, 11], "ara": [0.48, 0.62], "sure": [1.3, 1.45] }
const ALDATMACA_500 := { "tur": [2, 3], "hizli": [3, 4], "ara": [0.28, 0.34], "yavas": [2.8, 3.4] }
const BUMERANG_500 := { "figur": [3, 4] }

# Bölümler dizisindeki zorluk sırası (kullanıcı, PLAN.md §20).
const SIRA := ["YAGMUR", "FIRTINA", "PINGPONG", "GIRDAP", "ALDATMACA", "KISKAC", "KUSATMA", "BUMERANG"]

# Normal (sonsuz) oyunda zaman kademelerine göre saldırı seçim ağırlıkları (yüzde, her satır toplamı 100).
# Basamaklı: t >= den olan son satır geçerlidir; ağırlığı olmayan/0 olan saldırı havuzda yer almaz.
# Bölümler/Ustalıklar ve Leveller Saldiri.sec kullanmadığından bu tablodan etkilenmez.
const AGIRLIK_KADEMELERI := [
	{ "den": 0.0, "agirlik": { "YAGMUR": 60, "FIRTINA": 40 } },
	{ "den": 25.0, "agirlik": { "YAGMUR": 40, "FIRTINA": 35, "PINGPONG": 25 } },
	{ "den": 50.0, "agirlik": { "YAGMUR": 15, "FIRTINA": 30, "PINGPONG": 30, "ALDATMACA": 25 } },
	{ "den": 75.0, "agirlik": { "YAGMUR": 10, "FIRTINA": 28, "PINGPONG": 20, "ALDATMACA": 25, "KISKAC": 17 } },
	{ "den": 125.0, "agirlik": { "YAGMUR": 4, "FIRTINA": 16, "PINGPONG": 12, "ALDATMACA": 20, "KISKAC": 16, "GIRDAP": 18, "KUSATMA": 14 } },
	{ "den": 200.0, "agirlik": { "YAGMUR": 1, "FIRTINA": 13, "PINGPONG": 11, "ALDATMACA": 17, "KISKAC": 14, "GIRDAP": 17, "KUSATMA": 13, "BUMERANG": 14 } },
	{ "den": 300.0, "agirlik": { "YAGMUR": 1, "FIRTINA": 12, "PINGPONG": 10, "ALDATMACA": 18, "KISKAC": 5, "GIRDAP": 18, "KUSATMA": 15, "BUMERANG": 21 } },
	{ "den": 500.0, "agirlik": { "YAGMUR": 1, "FIRTINA": 7, "PINGPONG": 7, "ALDATMACA": 21, "KISKAC": 4, "GIRDAP": 21, "KUSATMA": 17, "BUMERANG": 22 } },
]

const LISTE := [
	{
		# Ayna kalkanı en çok AZAMI_BLOK (6) ısırık karşılar; adım sayısı bundan fazla ki saldırıyı
		# ayna bitirsin. 30. sn'den önce gelmez (2026-12-13: havuz küçükken hep 1. ya da 2. saldırıydı).
		"ad": "KISKAC", "giris": 75.0, "agirlik": 1.0, "isirik": true, "ayna_sart": true, "kart_sonrasi": 0.5,
		"adimlar": [[R, 0.8], [R, 0.8], [R, 0.8], [R, 0.8], [R, 0.8], [R, 0.8], [R, 0.8], [R, 0.8], [R, 0.8], [R, 0.8]],
	},
	{
		"ad": "YAGMUR", "giris": 0.0, "agirlik": 1.0, "yol": OkYolu.ACILI,
		"adimlar": [[0, 0.35], [0, 0.35], [0, 0.35], [0, 0.35], [0, 0.35], [0, 0.35], [0, 0.35], [0, 0.35], [0, 0.35]],
	},
	{
		"ad": "GIRDAP", "giris": 125.0, "agirlik": 1.0, "yol": OkYolu.SARMAL, "cesitli_den": CESITLI_BASLANGIC,
		"adimlar": [[0, 0.7, 1.5], [1, 0.7, 1.5], [2, 0.7, 1.5], [3, 0.7, 1.5], [0, 0.7, 1.5], [1, 0.7, 1.5]],
	},
	{
		"ad": "PINGPONG", "giris": 25.0, "agirlik": 1.0, "duyuru": true, "adet": [3, 5], "cesitli_den": CESITLI_BASLANGIC,
		"adimlar": [
			[EKSEN, 0.45, 0.65], [EKSEN, 0.4, 0.65], [EKSEN, 0.35, 0.65],
			[EKSEN, 0.3, 0.65], [EKSEN, 0.25, 0.65],
		],
	},
	{
		# Kullanıcı (2026-12-06): üç halde zorlaşır, her halde daha yavaş, daha çok ve daha sık ok
		# (aynı anda yoldaki ok ~3 → ~5 → ~7-8). Sıklık adillik sınırına (0,25 sn) kadar iner.
		"ad": "KUSATMA", "giris": 125.0, "agirlik": 0.5, "cifte_kalkan": true,
		"adimlar": [  # 40. sn: 1,5 kat yavaş, 7 ok, geniş aralık
			[0, 0.65, 1.5], [2, 0.65, 1.5], [1, 0.65, 1.5], [3, 0.65, 1.5],
			[0, 0.65, 1.5], [2, 0.65, 1.5], [1, 0.65, 1.5],
		],
		"haller": [
			{
				"den": 100.0,  # 2 kat yavaş, 10 ok
				"adimlar": [
					[0, 0.6, 2.0], [2, 0.6, 2.0], [1, 0.6, 2.0], [3, 0.6, 2.0],
					[0, 0.6, 2.0], [1, 0.6, 2.0], [2, 0.6, 2.0], [3, 0.6, 2.0],
					[0, 0.6, 2.0], [2, 0.6, 2.0],
				],
			},
			{
				"den": 160.0,  # 3 kat yavaş ama en sık (0,25 sn) ve en çok ok
				"adimlar": [
					[0, 0.6, 3.0], [2, 0.6, 3.0], [1, 0.6, 3.0], [3, 0.6, 3.0],
					[0, 0.6, 3.0], [1, 0.6, 3.0], [2, 0.6, 3.0], [3, 0.6, 3.0],
					[0, 0.6, 3.0], [2, 0.6, 3.0], [3, 0.6, 3.0], [1, 0.6, 3.0],
				],
			},
		],
	},
	{
		# İki tur (kullanıcı, 2026-12-06). Her turda ~3 kat (3,2) yavaş bir ok (sarı onda kalır); o yolun
		# 1/4'ündeyken onu sollayan normal hızda 3 ok (ilki aynı taraftan). 2. yavaş ok, 1. yavaş
		# ok kalbe vardığında yolun 1/4'ünde olacak anda (1. ok yolun 3/4'ündeyken) karşıdan çıkar;
		# böylece 1. yavaş ok çarparken 2. turun hızlıları yola çıkar.
		"ad": "ALDATMACA", "giris": 50.0, "agirlik": 1.0, "yalanci_sari": true, "cesitli_den": CESITLI_BASLANGIC,
		"adimlar": [
			[0, 0.0, 3.2], [0, 0.35, 1.0, [0, 0.25]], [2, 0.35, 1.0], [1, 0.0, 1.0],
			[2, 0.0, 3.2, [0, 0.75]], [2, 0.35, 1.0, [4, 0.25]], [0, 0.35, 1.0], [3, 0.0, 1.0],
		],
	},
	{
		# Kullanıcı (2026-12-06): karışık taraflardan Yağmur'umsu sağanaklar; 2, 3 ya da 4 ok aynı
		# taraftan hızlı hızlı; biraz uzun (12–24 ok).
		"ad": "FIRTINA", "giris": 0.0, "agirlik": 1.0, "yol": OkYolu.ACILI,
		"saganak": { "sayi": 6, "boyut": [2, 4], "ici": 0.35, "arasi": 0.9 },
	},
	{
		# 200. sn'den sonra: kesintisiz bumerang figürleri (A Çağrı/cevap, B Örgü, C Yankı).
		# 200–500 2–3 figür; 500+ 3–4 figür zincir (sıra, başlangıç kenarı ve yön rastgele). Sarı dürüst.
		"ad": "BUMERANG", "giris": 200.0, "agirlik": 1.0,
		"cesitli_den": CESITLI_BASLANGIC,
		"bumerang_figur_sayisi": [2, 3],
	},
]


static func bul(ad: String) -> Dictionary:
	for tanim in LISTE:
		if tanim["ad"] == ad:
			return tanim
	return {}


# t saniyesinde geçerli kademenin ağırlık sözlüğü (t >= den olan son satır, basamaklı).
static func kademe_agirliklari(t: float) -> Dictionary:
	var secili: Dictionary = AGIRLIK_KADEMELERI[0]["agirlik"]
	for satir: Dictionary in AGIRLIK_KADEMELERI:
		if t >= float(satir["den"]):
			secili = satir["agirlik"]
	return secili


static func agirlik(ad: String, t: float) -> float:
	return float(kademe_agirliklari(t).get(ad, 0.0))
