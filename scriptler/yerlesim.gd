class_name Yerlesim
extends RefCounted

# Menü düzeni (PLAN.md §17.4, §17.9): yatay ekranda sağ sütun, arena kalan alanın merkezinde
# küçültülür; dikey ekranda panel yok — arena biraz yukarıda (MENU_YUKARI), altında Oyna ve
# Bölümler/Mağaza, sağ üstte Ayarlar ikon tuşu.
# Ayarlar ve dikeyde duraklat/bitiş ekranın ortasında açılan bir pencerededir. Oyna/kaydırma
# geçişinde kübik yavaşlayan eğriyle arena büyüyüp merkeze kayar, sütun dışarı kayıp solar.

const SUTUN_ORANI := 0.38
const MENU_OLCEGI := 1.0
const MENU_YUKARI := 0.08  # Dikey menüde arena ekran merkezinden bu kadar (kısa kenar oranı) yukarıda durur.
const GECIS_SURESI := 0.6
const ARENA_PAYI := 0.9  # Kalan alanın kenarlarına taşmaması için güvenlik payı.
const PENCERE_EN := 1.1   # Pencere eni / kısa kenar.
const PENCERE_BOY := 0.9  # Pencere boyu / kısa kenar.
const PENCERE_SINIR := 0.92  # Pencere ekranın bu oranından büyük olmaz.
const KUCUK_PENCERE_EN := 0.8   # Dikeyde duraklat/bitiş penceresi.
const KUCUK_PENCERE_BOY := 0.95

# Oyun ekranı göstergeleri (PLAN.md §19.5); hepsi kısa kenar oranı.
const HUD_KENAR := 0.045
const TELEFON_ORANI := 1.8   # Uzun kenar / kısa kenar bundan büyükse telefon.
const TABLET_KISA_INC := 4.5 # Fiziksel kısa kenar bu inç ve üstüyse tablet.
const TABLET_DIYAGONAL_INC := 7.0  # Fiziksel köşegen bu inç ve üstüyse tablet.
const TELEFON_UST := 0.05    # Telefonda kutu ve duraklat bu kadar aşağıda (çentik, yuvarlak köşe).
const TELEFON_ALT := 0.06    # Telefonda yetenekler bu kadar yukarıda.
const KUTU_EN := 0.42
const KUTU_ORAN := 0.30      # Kutu boyu / eni (hız oku gizli; sayılar tam yüksekliği kullanır).
const YETENEK_EN := 0.28
const YETENEK_ORAN := 26.0 / 60.0
const AD_ARALIGI := 0.065    # Saldırı adının satırı: kutunun altından (yatayda).
const AD_UST_ASGARI := 0.12  # Dikeyde üst boşluk bu orandan darsa sol moda düşer.
const DURAKLAT_BOY := 0.122

# Panelsiz bitiş ekranı (PLAN.md §22): kırık kalbin üstünde başlık/skor, altında butonlar.
const BITIS_UST_YATAY := 0.16
const BITIS_UST_DIKEY := 0.20
const BITIS_ALT_YATAY := 0.18
const BITIS_ALT_DIKEY := 0.24
const BITIS_DUGME_YATAY := Vector2(0.30, 0.10)
const BITIS_DUGME_DIKEY := Vector2(0.60, 0.13)
const BITIS_ARALIK_YATAY := 0.04
const BITIS_ARALIK_DIKEY := 0.03
const BITIS_KENAR := 0.04
const BITIS_YAZI_BASLIK := 0.075
const BITIS_YAZI_SKOR := 0.15
const BITIS_YAZI_KUCUK := 0.04


static func menu(ekran: Vector2) -> Dictionary:
	var yatay := ekran.x >= ekran.y
	if not yatay:
		var merkez := ekran / 2.0 - Vector2(0.0, MENU_YUKARI * minf(ekran.x, ekran.y))
		# Kareye yakın dikey ekranda yukarı kayan arena ekran dışına taşmasın diye küçülür.
		var ustten_sigan := 2.0 * merkez.y / maxf(minf(ekran.x, ekran.y), 1.0)
		return {
			"sutun": Rect2(),
			"arena_merkez": merkez,
			"arena_olcek": minf(MENU_OLCEGI, ustten_sigan),
			"yatay": false,
		}
	var kisa := minf(ekran.x, ekran.y)
	var en := ekran.x * SUTUN_ORANI
	var sutun := Rect2(ekran.x - en, 0.0, en, ekran.y)
	var kalan := Rect2(0.0, 0.0, ekran.x - en, ekran.y)
	var sigan := (minf(kalan.size.x, kalan.size.y) / maxf(kisa, 1.0)) * ARENA_PAYI
	return {
		"sutun": sutun,
		"arena_merkez": kalan.get_center(),
		"arena_olcek": minf(MENU_OLCEGI, sigan),
		"yatay": true,
	}


# Oyun ekranında göstergelerin yerleri (ekran = HUD'un güvenli alan içindeki boyutu): sol üstte skor
# kutusu, sağ üstte duraklat (kutuyla aynı hizada), sol altta yetenekler, kutunun altında saldırı adı.
static func hud(ekran: Vector2) -> Dictionary:
	var s := minf(ekran.x, ekran.y)
	var telefon := maxf(ekran.x, ekran.y) / maxf(s, 1.0) > TELEFON_ORANI
	var kenar := HUD_KENAR * s
	var ust := kenar + (TELEFON_UST * s if telefon else 0.0)
	var alt := kenar + (TELEFON_ALT * s if telefon else 0.0)
	var kutu := Rect2(kenar, ust, KUTU_EN * s, KUTU_EN * s * KUTU_ORAN)
	var d := DURAKLAT_BOY * s
	var yetenek_boyu := Vector2(YETENEK_EN * s, YETENEK_EN * s * YETENEK_ORAN)
	var ust_sinir: float = maxf(kutu.end.y, ust + d)
	var arena_ust: float = ekran.y * 0.5 - Arena.DOGMA_ORANI * s
	var ad_ustte: bool = ekran.y > ekran.x and (arena_ust - ust_sinir) >= AD_UST_ASGARI * s
	var ad_alani: Rect2 = Rect2(kenar, ust_sinir, ekran.x - 2.0 * kenar, arena_ust - ust_sinir) if ad_ustte else Rect2()
	return {
		"kutu": kutu,
		"duraklat": Rect2(ekran.x - kenar - d, ust, d, d),
		"yetenek": Rect2(Vector2(kenar, ekran.y - alt - yetenek_boyu.y), yetenek_boyu),
		"ad_y": kutu.end.y + AD_ARALIGI * s,
		"ad_ustte": ad_ustte,
		"ad_alani": ad_alani,
		"telefon": telefon,
	}


# Ekranın ortasında, kısa kenara göre boyutlanan pencere (oranlar kısa kenarın katı).
static func pencere(ekran: Vector2, en_orani := PENCERE_EN, boy_orani := PENCERE_BOY) -> Rect2:
	var kisa := minf(ekran.x, ekran.y)
	var boyut := Vector2(minf(kisa * en_orani, ekran.x * PENCERE_SINIR), minf(kisa * boy_orani, ekran.y * PENCERE_SINIR))
	return Rect2((ekran - boyut) / 2.0, boyut)


# p: 0 (menü) → 1 (tam ekran oyun). Kübik yavaşlayan eğri (ease-out cubic).
static func gecis(p: float, ekran: Vector2) -> Dictionary:
	var x := clampf(p, 0.0, 1.0)
	var e := 1.0 - pow(1.0 - x, 3.0)
	var m := menu(ekran)
	var sutun: Rect2 = m["sutun"]
	var kayma := Vector2(sutun.size.x * e, 0.0) if m["yatay"] else Vector2(0.0, sutun.size.y * e)
	return {
		"olcek": lerpf(m["arena_olcek"], 1.0, e),
		"merkez": m["arena_merkez"].lerp(ekran / 2.0, e),
		"sutun_alfa": 1.0 - e,
		"sutun_kayma": kayma,
	}


# Ekran ortasında çizilen dünyayı verilen ölçekle hedef merkeze taşır ($Arayuz etkilenmez).
static func dunya_donusumu(ekran: Vector2, merkez: Vector2, olcek: float) -> Transform2D:
	var yarim := ekran / 2.0
	return Transform2D(Vector2(olcek, 0.0), Vector2(0.0, olcek), merkez - yarim * olcek)


# Panelsiz bitiş yerleşimi (PLAN.md §22): kırık kalp arena.merkez'de kalır; üstte başlık/skor,
# altta butonlar (yatayda yan yana, dikeyde alt alta).
static func bitis(ekran: Vector2) -> Dictionary:
	var arena := Arena.new(ekran)
	var s := arena.kisa_kenar
	var yatay := ekran.x >= ekran.y
	var kenar := BITIS_KENAR * s
	var ust_alt := arena.merkez.y - (BITIS_UST_YATAY if yatay else BITIS_UST_DIKEY) * s
	var ust_en := minf(ekran.x - kenar * 2.0, s * 1.25)
	var ust := Rect2((ekran.x - ust_en) * 0.5, kenar, ust_en, maxf(ust_alt - kenar, 0.0))

	var dugme := (BITIS_DUGME_YATAY if yatay else BITIS_DUGME_DIKEY) * s
	var aralik := (BITIS_ARALIK_YATAY if yatay else BITIS_ARALIK_DIKEY) * s
	var b_en := dugme.x * 2.0 + aralik if yatay else dugme.x
	var b_boy := dugme.y if yatay else dugme.y * 2.0 + aralik
	var alt_ust := arena.merkez.y + (BITIS_ALT_YATAY if yatay else BITIS_ALT_DIKEY) * s
	var butonlar := Rect2((ekran.x - b_en) * 0.5, alt_ust, b_en, minf(b_boy, maxf(ekran.y - alt_ust - kenar, 0.0)))
	return {
		"ust": ust,
		"butonlar": butonlar,
		"yatay": yatay,
		"dugme": dugme,
		"aralik": aralik,
		"yazi": {
			"baslik": maxi(int(BITIS_YAZI_BASLIK * s), 20),
			"skor": maxi(int(BITIS_YAZI_SKOR * s), 32),
			"kucuk": maxi(int(BITIS_YAZI_KUCUK * s), 14),
		},
	}


# Fiziksel ekran ölçüsüne göre tablet/telefon ayrımı; DPI yoksa en-boy oranına düşer.
static func tablet_mi(ekran_piksel: Vector2, dpi: int) -> bool:
	var kisa: float = minf(ekran_piksel.x, ekran_piksel.y)
	var uzun: float = maxf(ekran_piksel.x, ekran_piksel.y)
	if dpi > 0:
		var kisa_inc: float = kisa / float(dpi)
		var diyagonal_inc: float = ekran_piksel.length() / float(dpi)
		return kisa_inc >= TABLET_KISA_INC or diyagonal_inc >= TABLET_DIYAGONAL_INC
	return uzun / maxf(kisa, 1.0) <= TELEFON_ORANI
