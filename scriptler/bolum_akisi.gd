class_name BolumAkisi
extends RefCounted

# Bölüm (PLAN.md §14): tek bir saldırıyı 4 hız kademesinde, her kademede TEKRAR kez oynatır.
# İçeride ana oyunun SaldiriAkisi'nı kullanır (adillik, ışıklar, duyuru aynen); serbest bölümü
# hiç çalıştırmaz. Ok üreticiye SaldiriAkisi ile aynı arayüzü sunar: ilerle(delta, t) -> olaylar
# (t yok sayılır, hız kademeden gelir). Ek olaylar:
#   { "tur": "kademe", "kademe": int, "hak": bool }  — kademe başladı (hak: çifte kalkan verilsin)
#   { "tur": "hak" }                                 — ayna şartlı saldırının (Kıskaç) her tekrarı
#                                                      öncesi: ayna kalkanı hakkı verilsin
#   { "tur": "tamamlandi" }                          — son kademe geçildi
# son_kademe: açık olan son kademe (kullanıcı, 2026-12-07): kilitli kademeye bölümde geçilmez.
# Kademe, son tekrarın son oku kalbe vardıktan TEKRAR_ARASI sonra geçilmiş sayılır.

enum Asama { NEFES, SALDIRI, BEKLEME, BITTI }

const KADEMELER := [0.0, 60.0, 120.0, 180.0]  # Kademe hızları: ana oyunun bu saniyelerindeki hız.
const TEKRAR := 2              # Her kademede saldırı kaç kez oynar.
const KADEME_NEFESI := 1.5     # Kademe başından ilk saldırının adına kadar.
const TEKRAR_ARASI := 0.8      # Son ok kalbe vardıktan sonra sonraki tekrara / kademeye kadar.

var tanim: Dictionary
var kademe: int
var son_kademe: int
var tamamlandi := false

var _akis: SaldiriAkisi
var _asama: int = Asama.NEFES
var _sayac := 0.0
var _tekrar_no := 0
var _basladi := false


func _init(rng: RandomNumberGenerator, tanim_: Dictionary, baslangic_kademe: int,
		son_kademe_ := KADEMELER.size() - 1) -> void:
	tanim = tanim_
	kademe = clampi(baslangic_kademe, 0, KADEMELER.size() - 1)
	son_kademe = clampi(son_kademe_, kademe, KADEMELER.size() - 1)
	_akis = SaldiriAkisi.new(rng)


func ayna_bagla(ayna: CifteKalkan) -> void:
	_akis.ayna_bagla(ayna)


# Bölüm 4. kademeye kadar sürer mi (yoksa kilitli kademe kalıyor mu).
func tum_kademeler() -> bool:
	return son_kademe == KADEMELER.size() - 1


func hiz_saniyesi() -> float:
	return KADEMELER[kademe]


func ilerle(delta: float, _t: float) -> Array:
	var olaylar := []
	if not _basladi:
		_basladi = true
		_kademe_baslat(olaylar)
	match _asama:
		Asama.NEFES:
			_akis.bekle(delta)
			_sayac -= delta
			if _sayac <= 0.0:
				_saldiriyi_kur(olaylar)
		Asama.SALDIRI:
			olaylar.append_array(_akis.ilerle(delta, hiz_saniyesi()))
			# İç akış saldırıyı bitirince serbest bölüme döner; serbesti hiç çalıştırmayız.
			if _akis.asama == SaldiriAkisi.Asama.SERBEST:
				_asama = Asama.BEKLEME
				_sayac = _akis.kalan_varis() + TEKRAR_ARASI
		Asama.BEKLEME:
			_akis.bekle(delta)
			_sayac -= delta
			if _sayac <= 0.0:
				_tekrar_no += 1
				if _tekrar_no < TEKRAR:
					_saldiriyi_kur(olaylar)
				elif kademe < son_kademe:
					kademe += 1
					_kademe_baslat(olaylar)
				else:
					tamamlandi = true
					_asama = Asama.BITTI
					olaylar.append({ "tur": "tamamlandi" })
	return olaylar


func _kademe_baslat(olaylar: Array) -> void:
	_tekrar_no = 0
	_asama = Asama.NEFES
	_sayac = KADEME_NEFESI
	olaylar.append({ "tur": "kademe", "kademe": kademe, "hak": tanim.get("cifte_kalkan", false) })


func _saldiriyi_kur(olaylar: Array) -> void:
	_asama = Asama.SALDIRI
	if tanim.get("ayna_sart", false):
		olaylar.append({ "tur": "hak" })
	olaylar.append_array(_akis.saldiri_kur(tanim, hiz_saniyesi()))
