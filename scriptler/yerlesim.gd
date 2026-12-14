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
const TELEFON_ALT := 0.06    # Telefonda alt hizalı düğmeler ("Geç", Bölümler) bu kadar yukarıda.
const KUTU_EN := 0.42
const KUTU_ORAN := 0.30      # Kutu boyu / eni (hız oku gizli; sayılar tam yüksekliği kullanır).
const AD_ARALIGI := 0.065    # Saldırı adının satırı: kutunun altından (yatayda).
const AD_UST_ASGARI := 0.12  # Dikeyde üst boşluk bu orandan darsa sol moda düşer.
const DURAKLAT_BOY := 0.122
const SERI_EN := 0.28          # Seri sayacı kutusu (PLAN.md §47, yenileme 2026-12-14).
const SERI_BOY := 0.16
const SERI_DIKEY_X := 0.72     # Dikeyde sayacın yatay merkezi (ekran eni oranı; biraz sola çekilmiş).
const SERI_DIKEY_UST := 0.065  # Dikeyde doğma çemberinin bu × s üstünde (biraz aşağı çekilmiş).
const SERI_YATAY_Y := 0.53     # Yatayda sayacın dikey merkezi (ekran boyu oranı; orta hiza).
const SERI_YATAY_X := 0.45     # Yatayda çember ile sağ kenar arasındaki boşlukta yatay pay.
const KIL_DIKEY_X := 0.26      # Dikeyde Kıl Payı'nın yatay merkezi (sol üstte eski yeri).
const SERI_ARA := 0.02
# Bölüm seviye çizgisi: üstte soldan duraklat düğmesine kadar uzanan ince şerit (kısa kenarın oranı).
const SEVIYE_CIZGI_KALINLIK := 0.011

# Panelsiz bitiş ekranı (PLAN.md §22): kırık kalbin üstünde başlık/skor, altında butonlar.
const BITIS_UST_YATAY := 0.12  # 2026-12-13: söz şeridine yer (kırık çekirdek parçaları bu payın altında kalır).
const BITIS_UST_DIKEY := 0.13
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

# Uzun ekran (telefon) ölçeklemesi (PLAN.md §35): yalnız kısa kenar yetmiyor; en-boy oranı büyüdükçe
# arayüz ölçü tabanı artar. 1.6 ve altı (tablet, yatay) değişmez; 2.1 ve üstünde en büyük değerde kalır.
const TELEFON_ORAN_BASLANGIC := 1.6
const TELEFON_ORAN_BITIS := 2.1
const TELEFON_OLCEK_EN_COK := 1.3
const MENU_UST_BLOK := 0.36   # Uzun telefonda menünün üst bloğu (Rekor + rozet) / ölçü tabanı.
const MENU_ALT_BLOK := 0.30   # Alt blok (Oyna + Bölümler/Mağaza) / ölçü tabanı.
const MENU_ALT_PAY := 0.06    # Alt blok ile ekranın altı arası / ekran yüksekliği.
const TELEFON_PENCERE_BOY := 0.62  # Uzun telefonda pencere en az ekran yüksekliğinin bu kadarını kullanır.
const EN_SINIRI := 0.92       # Buton/sütun eni ekran eninin bu oranını aşmaz.


# En-boy oranına göre ölçü çarpanı: 1.0 (≤1.6) → TELEFON_OLCEK_EN_COK (≥2.1), arada yumuşak (smoothstep).
static func ui_olcek(ekran: Vector2) -> float:
	var kisa := maxf(minf(ekran.x, ekran.y), 1.0)
	var oran := maxf(ekran.x, ekran.y) / kisa
	var payda := maxf(TELEFON_ORAN_BITIS - TELEFON_ORAN_BASLANGIC, 0.001)
	var t := clampf((oran - TELEFON_ORAN_BASLANGIC) / payda, 0.0, 1.0)
	return lerpf(1.0, TELEFON_OLCEK_EN_COK, t * t * (3.0 - 2.0 * t))


# Arayüz ölçü tabanı: kısa kenar × olcek. Buton, yazı ve ikon boyları bunun oranıdır.
static func ui_taban(ekran: Vector2) -> float:
	return minf(ekran.x, ekran.y) * ui_olcek(ekran)


static func menu(ekran: Vector2) -> Dictionary:
	var yatay := ekran.x >= ekran.y
	var kisa := minf(ekran.x, ekran.y)
	if not yatay:
		var f := ui_olcek(ekran)
		if f > 1.0:
			# Uzun telefon: arena, üst blok (Rekor + rozet) ile alt blok (Oyna + ikincil butonlar)
			# arasında kalan alanda ortalanır; ölçek ölçü tabanıyla birlikte büyür, alana sığar.
			var b := kisa * f
			var ust_blok := b * MENU_UST_BLOK
			var alt_blok := b * MENU_ALT_BLOK + ekran.y * MENU_ALT_PAY
			var orta := maxf(ekran.y - ust_blok - alt_blok, kisa * 0.3)
			# Ölçek: telefonda büyür; doğma çemberi kalan dikey alana sığar.
			var sigan_boy := orta / maxf(2.0 * Arena.DOGMA_ORANI * kisa, 1.0)
			return {
				"sutun": Rect2(),
				"arena_merkez": Vector2(ekran.x * 0.5, ust_blok + orta * 0.5),
				"arena_olcek": minf(f, sigan_boy),
				"yatay": false,
			}
		var merkez := ekran / 2.0 - Vector2(0.0, MENU_YUKARI * kisa)
		# Kareye yakın dikey ekranda yukarı kayan arena ekran dışına taşmasın diye küçülür.
		var ustten_sigan := 2.0 * merkez.y / maxf(kisa, 1.0)
		return {
			"sutun": Rect2(),
			"arena_merkez": merkez,
			"arena_olcek": minf(MENU_OLCEGI, ustten_sigan),
			"yatay": false,
		}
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
# kutusu, sağ üstte duraklat (kutuyla aynı hizada), kutunun altında saldırı adı. Sol alttaki yetenek
# ikonları kaldırıldı (§43): halka ve ayna zaten arenada çiziliyor.
static func hud(ekran: Vector2) -> Dictionary:
	var s := minf(ekran.x, ekran.y)
	var telefon := maxf(ekran.x, ekran.y) / maxf(s, 1.0) > TELEFON_ORANI
	var kenar := HUD_KENAR * s
	var ust := kenar + (TELEFON_UST * s if telefon else 0.0)
	var kutu := Rect2(kenar, ust, KUTU_EN * s, KUTU_EN * s * KUTU_ORAN)
	var d := DURAKLAT_BOY * s
	var ust_sinir: float = maxf(kutu.end.y, ust + d)
	var arena_ust: float = ekran.y * 0.5 - Arena.DOGMA_ORANI * s
	var ad_ustte: bool = ekran.y > ekran.x and (arena_ust - ust_sinir) >= AD_UST_ASGARI * s
	var ad_alani: Rect2 = Rect2(kenar, ust_sinir, ekran.x - 2.0 * kenar, arena_ust - ust_sinir) if ad_ustte else Rect2()
	# Seri sayacı (yenileme 2026-12-14): dikeyde çemberin üst-sağında biraz aşağı ve sola çekilmiş,
	# yatayda çemberin sağ orta hizasında; Kıl Payı eski sol-üst yerinde (skor kutusu altında).
	var seri_en: float = SERI_EN * s
	var seri_boy: float = SERI_BOY * s
	var ust_alt: float = ust + d + SERI_ARA * s
	var seri_cx: float
	var seri_cy: float
	var kil_cx: float
	if ekran.x >= ekran.y:
		var sag_sol: float = ekran.x * 0.5 + Arena.DOGMA_ORANI * s
		seri_cx = clampf(sag_sol + (ekran.x - kenar - sag_sol) * SERI_YATAY_X,
			sag_sol + SERI_ARA * s + seri_en * 0.5, ekran.x - kenar - seri_en * 0.5)
		seri_cy = clampf(ekran.y * SERI_YATAY_Y, ust_alt + seri_boy * 0.5, ekran.y - kenar - seri_boy * 0.5)
		var sol_sag: float = ekran.x * 0.5 - Arena.DOGMA_ORANI * s
		kil_cx = clampf(kenar + (sol_sag - kenar) * 0.5,
			kenar + seri_en * 0.5, sol_sag - SERI_ARA * s - seri_en * 0.5)
	else:
		var yol: float = 0.1 * s
		seri_cx = clampf(ekran.x * SERI_DIKEY_X,
			ekran.x * 0.5 + yol + seri_en * 0.5 + 0.01 * s, ekran.x - kenar - seri_en * 0.5)
		seri_cy = maxf(arena_ust - SERI_DIKEY_UST * s, ust_alt + seri_boy * 0.5)
		kil_cx = clampf(ekran.x * KIL_DIKEY_X,
			kenar + seri_en * 0.5, ekran.x * 0.5 - yol - seri_en * 0.5)
	var seri := Rect2(seri_cx - seri_en * 0.5, seri_cy - seri_boy * 0.5, seri_en, seri_boy)
	var kil_payi := Rect2(kil_cx - seri_en * 0.5, ust_alt, seri_en, seri_boy)
	return {
		"kutu": kutu,
		"seri": seri,
		"kil_payi": kil_payi,
		"duraklat": Rect2(ekran.x - kenar - d, ust, d, d),
		"seviye_cizgisi": Rect2(kenar, ust + d * 0.5 - SEVIYE_CIZGI_KALINLIK * s * 0.5,
			maxf(ekran.x - 3.0 * kenar - d, 0.0), SEVIYE_CIZGI_KALINLIK * s),
		"ad_y": kutu.end.y + AD_ARALIGI * s,
		"ad_ustte": ad_ustte,
		"ad_alani": ad_alani,
		"telefon": telefon,
	}


# Ekranın ortasında, ölçü tabanına göre boyutlanan pencere. telefon_taban > 0 ise uzun ekranda
# pencere en az ekran yüksekliğinin o kadarını kullanır (boş bantlar azalır, daha çok satır görünür).
static func pencere(ekran: Vector2, en_orani := PENCERE_EN, boy_orani := PENCERE_BOY,
		telefon_taban := 0.0) -> Rect2:
	var b := ui_taban(ekran)
	var en := minf(b * en_orani, ekran.x * PENCERE_SINIR)
	var boy := minf(b * boy_orani, ekran.y * PENCERE_SINIR)
	if telefon_taban > 0.0 and ui_olcek(ekran) > 1.0:
		boy = maxf(boy, minf(ekran.y * telefon_taban, ekran.y * PENCERE_SINIR))
	var boyut := Vector2(en, boy)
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
	var b := ui_taban(ekran)
	var telefonda: bool = not (ekran.x >= ekran.y) and ui_olcek(ekran) > 1.0
	var yatay := ekran.x >= ekran.y
	var kenar := BITIS_KENAR * s
	var ust_alt := arena.merkez.y - (BITIS_UST_YATAY if yatay else BITIS_UST_DIKEY) * b
	var ust_en := minf(ekran.x * EN_SINIRI - kenar * 2.0, b * 1.25)
	var ust := Rect2((ekran.x - ust_en) * 0.5, kenar, ust_en, maxf(ust_alt - kenar, 0.0))

	var dugme := (BITIS_DUGME_YATAY if yatay else BITIS_DUGME_DIKEY) * b
	dugme.x = minf(dugme.x, ekran.x * EN_SINIRI)
	var aralik := (BITIS_ARALIK_YATAY if yatay else BITIS_ARALIK_DIKEY) * b
	var b_en := dugme.x * 2.0 + aralik if yatay else dugme.x
	var b_boy := dugme.y if yatay else dugme.y * 2.0 + aralik
	var alt_ust := arena.merkez.y + (BITIS_ALT_YATAY if yatay else BITIS_ALT_DIKEY) * b
	if telefonda:
		# Uzun telefonda butonlar, menüyle aynı alt payla ekranın altına yerleşir.
		alt_ust = maxf(ekran.y - kenar - ekran.y * MENU_ALT_PAY - b_boy, arena.merkez.y + arena.kalp_yaricapi)
	var butonlar := Rect2((ekran.x - b_en) * 0.5, alt_ust, b_en,
		minf(b_boy, maxf(ekran.y - alt_ust - kenar, 0.0)))
	return {
		"ust": ust,
		"butonlar": butonlar,
		"yatay": yatay,
		"dugme": dugme,
		"aralik": aralik,
		"yazi": {
			"baslik": maxi(int(BITIS_YAZI_BASLIK * b), 20),
			"skor": maxi(int(BITIS_YAZI_SKOR * b), 32),
			"kucuk": maxi(int(BITIS_YAZI_KUCUK * b), 14),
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
