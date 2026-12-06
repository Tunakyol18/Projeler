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

const LISTE := [
	{
		# Ayna kalkanı en çok AZAMI_BLOK (6) ısırık karşılar; adım sayısı bundan fazla ki saldırıyı
		# ayna bitirsin.
		"ad": "KISKAC", "giris": 0.0, "agirlik": 1.0, "isirik": true, "ayna_sart": true, "kart_sonrasi": 0.5,
		"adimlar": [[R, 0.8], [R, 0.8], [R, 0.8], [R, 0.8], [R, 0.8], [R, 0.8], [R, 0.8], [R, 0.8], [R, 0.8], [R, 0.8]],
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
		# İki tur (kullanıcı, 2026-12-06). Her turda ~3 kat (3,2) yavaş bir ok (sarı onda kalır); o yolun
		# 1/4'ündeyken onu sollayan normal hızda 3 ok (ilki aynı taraftan). 2. yavaş ok, 1. yavaş
		# ok kalbe vardığında yolun 1/4'ünde olacak anda (1. ok yolun 3/4'ündeyken) karşıdan çıkar;
		# böylece 1. yavaş ok çarparken 2. turun hızlıları yola çıkar.
		"ad": "ALDATMACA", "giris": 60.0, "agirlik": 1.0, "yalanci_sari": true,
		"adimlar": [
			[0, 0.0, 3.2], [0, 0.35, 1.0, [0, 0.25]], [2, 0.35, 1.0], [1, 0.0, 1.0],
			[2, 0.0, 3.2, [0, 0.75]], [2, 0.35, 1.0, [4, 0.25]], [0, 0.35, 1.0], [3, 0.0, 1.0],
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
