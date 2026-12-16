class_name Gorevler
extends RefCounted

# Görev ve başarım tanımları (PLAN.md §41, §44). Tek kaynak: ekran, sayaçlar ve bildirimler bu tablodan
# okur. Sıra = ekranda gösterim sırası. Ödüller mavi ok; "skin" alanı doluysa onun yerine o kalkan
# skini açılır (patron ve katana kalkanları yalnızca başarımla açılır).
#
# Görevler kısa/orta vadeli, her konu tek satır (kademe bitince aynı satırda sonraki açılır).
# Başarımlar tek seferlik kupalar, 4 grupta (ustalik, leveller, efsane, gizli).

const BASARIM_GRUPLARI: Array[String] = ["ustalik", "leveller", "efsane", "gizli"]

const LISTE: Array = [
	# --- GÖREVLER (10 satır; ekranda bu sırayla) ---
	# 1. Blok toplam (10, 20, 50, 100)
	{"id": "GOREV_ADIM_1", "tur": "gorev", "sayac": "blok_toplam", "hedef": 10, "odul": 1},
	{"id": "GOREV_ADIM_2", "tur": "gorev", "sayac": "blok_toplam", "hedef": 20, "odul": 2},
	{"id": "GOREV_ADIM_3", "tur": "gorev", "sayac": "blok_toplam", "hedef": 50, "odul": 3},
	{"id": "GOREV_ADIM_4", "tur": "gorev", "sayac": "blok_toplam", "hedef": 100, "odul": 5},
	# 2. Oyun sayısı (3, 10, 25, 50)
	{"id": "GOREV_KOSU_1", "tur": "gorev", "sayac": "kosu", "hedef": 3, "odul": 1},
	{"id": "GOREV_KOSU_2", "tur": "gorev", "sayac": "kosu", "hedef": 10, "odul": 2},
	{"id": "GOREV_KOSU_3", "tur": "gorev", "sayac": "kosu", "hedef": 25, "odul": 3},
	{"id": "GOREV_KOSU_4", "tur": "gorev", "sayac": "kosu", "hedef": 50, "odul": 5},
	# 3. Tek oyunda skor (tek grupta birleşti: 30, 75, 125, 200, 500, 1000, 2000)
	{"id": "GOREV_SKOR_1", "tur": "gorev", "sayac": "skor_tek", "hedef": 30, "odul": 1},
	{"id": "GOREV_SKOR_2", "tur": "gorev", "sayac": "skor_tek", "hedef": 75, "odul": 2},
	{"id": "GOREV_SKOR_3", "tur": "gorev", "sayac": "skor_tek", "hedef": 125, "odul": 3},
	{"id": "GOREV_SKOR_4", "tur": "gorev", "sayac": "skor_tek", "hedef": 200, "odul": 5},
	{"id": "GOREV_SKOR_5", "tur": "gorev", "sayac": "skor_tek", "hedef": 500, "odul": 8},
	{"id": "GOREV_SKOR_6", "tur": "gorev", "sayac": "skor_tek", "hedef": 1000, "odul": 12},
	{"id": "GOREV_SKOR_7", "tur": "gorev", "sayac": "skor_tek", "hedef": 2000, "odul": 18},
	# 4. Seri (20, 40, 70, 100)
	{"id": "GOREV_SERI_1", "tur": "gorev", "sayac": "seri_tek", "hedef": 20, "odul": 2},
	{"id": "GOREV_SERI_2", "tur": "gorev", "sayac": "seri_tek", "hedef": 40, "odul": 3},
	{"id": "GOREV_SERI_3", "tur": "gorev", "sayac": "seri_tek", "hedef": 70, "odul": 5},
	{"id": "GOREV_SERI_4", "tur": "gorev", "sayac": "seri_tek", "hedef": 100, "odul": 8},
	# 5. Saldırı çeşidi (1, 3, 5, 8)
	{"id": "GOREV_SALDIRI_1", "tur": "gorev", "sayac": "saldiri_cesit", "hedef": 1, "odul": 1},
	{"id": "GOREV_SALDIRI_2", "tur": "gorev", "sayac": "saldiri_cesit", "hedef": 3, "odul": 2},
	{"id": "GOREV_SALDIRI_3", "tur": "gorev", "sayac": "saldiri_cesit", "hedef": 5, "odul": 3},
	{"id": "GOREV_SALDIRI_4", "tur": "gorev", "sayac": "saldiri_cesit", "hedef": 8, "odul": 5},
	# 6. Halka kazan (1, 5, 15, 30)
	{"id": "GOREV_HALKA_1", "tur": "gorev", "sayac": "halka_kazan", "hedef": 1, "odul": 1},
	{"id": "GOREV_HALKA_2", "tur": "gorev", "sayac": "halka_kazan", "hedef": 5, "odul": 2},
	{"id": "GOREV_HALKA_3", "tur": "gorev", "sayac": "halka_kazan", "hedef": 15, "odul": 3},
	{"id": "GOREV_HALKA_4", "tur": "gorev", "sayac": "halka_kazan", "hedef": 30, "odul": 5},
	# 7. Mavi ok topla (10, 25, 50, 100)
	{"id": "GOREV_MAVI_1", "tur": "gorev", "sayac": "mavi_ok", "hedef": 10, "odul": 2},
	{"id": "GOREV_MAVI_2", "tur": "gorev", "sayac": "mavi_ok", "hedef": 25, "odul": 3},
	{"id": "GOREV_MAVI_3", "tur": "gorev", "sayac": "mavi_ok", "hedef": 50, "odul": 5},
	{"id": "GOREV_MAVI_4", "tur": "gorev", "sayac": "mavi_ok", "hedef": 100, "odul": 8},
	# 8. Ustalık seviyesi (1, 5, 15, 30)
	{"id": "GOREV_BOLUM_1", "tur": "gorev", "sayac": "bolum_seviye", "hedef": 1, "odul": 2},
	{"id": "GOREV_BOLUM_2", "tur": "gorev", "sayac": "bolum_seviye", "hedef": 5, "odul": 3},
	{"id": "GOREV_BOLUM_3", "tur": "gorev", "sayac": "bolum_seviye", "hedef": 15, "odul": 5},
	{"id": "GOREV_BOLUM_4", "tur": "gorev", "sayac": "bolum_seviye", "hedef": 30, "odul": 8},
	# 9. Level geç (1, 3, 5, 10, 20)
	{"id": "GOREV_LEVEL_1", "tur": "gorev", "sayac": "level_gec", "hedef": 1, "odul": 2},
	{"id": "GOREV_LEVEL_2", "tur": "gorev", "sayac": "level_gec", "hedef": 3, "odul": 3},
	{"id": "GOREV_LEVEL_3", "tur": "gorev", "sayac": "level_gec", "hedef": 5, "odul": 5},
	{"id": "GOREV_LEVEL_4", "tur": "gorev", "sayac": "level_gec", "hedef": 10, "odul": 8},
	{"id": "GOREV_LEVEL_5", "tur": "gorev", "sayac": "level_gec", "hedef": 20, "odul": 12},
	# 10. İlk alışveriş (tek satır)
	{"id": "GOREV_SATIN_1", "tur": "gorev", "sayac": "satin_alma", "hedef": 1, "odul": 2},

	# --- BAŞARIMLAR: Ustalık ---
	{"id": "BASARIM_YAGMUR", "tur": "basarim", "basarim_grubu": "ustalik", "sayac": "boss_YAGMUR", "hedef": 1, "odul": 15, "saldiri": "YAGMUR"},
	{"id": "BASARIM_FIRTINA", "tur": "basarim", "basarim_grubu": "ustalik", "sayac": "boss_FIRTINA", "hedef": 1, "odul": 18, "saldiri": "FIRTINA"},
	{"id": "BASARIM_PINGPONG", "tur": "basarim", "basarim_grubu": "ustalik", "sayac": "boss_PINGPONG", "hedef": 1, "odul": 20, "saldiri": "PINGPONG"},
	{"id": "BASARIM_GIRDAP", "tur": "basarim", "basarim_grubu": "ustalik", "sayac": "boss_GIRDAP", "hedef": 1, "odul": 22, "saldiri": "GIRDAP"},
	{"id": "BASARIM_ALDATMACA", "tur": "basarim", "basarim_grubu": "ustalik", "sayac": "boss_ALDATMACA", "hedef": 1, "odul": 25, "saldiri": "ALDATMACA"},
	{"id": "BASARIM_KISKAC", "tur": "basarim", "basarim_grubu": "ustalik", "sayac": "boss_KISKAC", "hedef": 1, "odul": 28, "saldiri": "KISKAC"},
	{"id": "BASARIM_KUSATMA", "tur": "basarim", "basarim_grubu": "ustalik", "sayac": "boss_KUSATMA", "hedef": 1, "odul": 30, "saldiri": "KUSATMA"},
	{"id": "BASARIM_BUMERANG", "tur": "basarim", "basarim_grubu": "ustalik", "sayac": "boss_BUMERANG", "hedef": 1, "odul": 30, "saldiri": "BUMERANG"},
	{"id": "BASARIM_PATRON", "tur": "basarim", "basarim_grubu": "ustalik", "sayac": "boss_hepsi", "hedef": 8, "odul": 0, "skin": "patron"},

	# --- BAŞARIMLAR: Leveller ---
	{"id": "BASARIM_LEVEL_5", "tur": "basarim", "basarim_grubu": "leveller", "sayac": "level_5", "hedef": 1, "odul": 10, "level_no": 5},
	{"id": "BASARIM_LEVEL_10", "tur": "basarim", "basarim_grubu": "leveller", "sayac": "level_10", "hedef": 1, "odul": 20, "level_no": 10},
	{"id": "BASARIM_LEVEL_15", "tur": "basarim", "basarim_grubu": "leveller", "sayac": "level_15", "hedef": 1, "odul": 30, "level_no": 15},
	{"id": "BASARIM_LEVEL_20", "tur": "basarim", "basarim_grubu": "leveller", "sayac": "level_20", "hedef": 1, "odul": 40, "level_no": 20},

	# --- BAŞARIMLAR: Efsane ---
	{"id": "BASARIM_SERI_200", "tur": "basarim", "basarim_grubu": "efsane", "sayac": "seri_tek", "hedef": 200, "odul": 25},
	{"id": "BASARIM_SERI_500", "tur": "basarim", "basarim_grubu": "efsane", "sayac": "seri_tek", "hedef": 500, "odul": 40},
	{"id": "BASARIM_SERI_1000", "tur": "basarim", "basarim_grubu": "efsane", "sayac": "seri_tek", "hedef": 1000, "odul": 0, "skin": "katana"},
	{"id": "BASARIM_KALKAN_500", "tur": "basarim", "basarim_grubu": "efsane", "sayac": "tam_kalkan", "hedef": 500, "odul": 60},

	# --- BAŞARIMLAR: Gizli ---
	{"id": "BASARIM_ILK_OK", "tur": "basarim", "basarim_grubu": "gizli", "sayac": "ilk_ok_olum", "hedef": 1, "odul": 5, "gizli": true},
	{"id": "BASARIM_KISKAC_50", "tur": "basarim", "basarim_grubu": "gizli", "sayac": "olum_KISKAC", "hedef": 50, "odul": 15, "gizli": true},
	{"id": "BASARIM_KUSATMA_50", "tur": "basarim", "basarim_grubu": "gizli", "sayac": "olum_KUSATMA", "hedef": 50, "odul": 15, "gizli": true},
]


# Id ile tanım; yoksa boş sözlük.
static func bul(id: String) -> Dictionary:
	for tanim: Dictionary in LISTE:
		if String(tanim["id"]) == id:
			return tanim
	return {}


# Henüz oyunda tanımlı olmayan bir levele bağlı başarım "Yakında" görünür ve tamamlanamaz.
static func yakinda_mi(id: String) -> bool:
	var tanim := bul(id)
	if tanim.is_empty() or not tanim.has("level_no"):
		return false
	return int(tanim["level_no"]) > LevelTablolari.sayi()


# Görevin grup anahtarı: tanımdaki "grup" varsa o, yoksa sayaç adı.
# Başarımlar tek seferlik kupa olduğundan kendi id'siyle ayrışır.
static func grup_anahtari(tanim: Dictionary) -> String:
	if String(tanim.get("tur", "")) == "basarim":
		return String(tanim.get("id", ""))
	return String(tanim.get("grup", tanim["sayac"]))


# Sayacın hedefe kırpılmış değeri (ilerleme çubuğu ve satır metni bunu kullanır).
static func ilerleme(id: String, sayaclar: Dictionary) -> int:
	var tanim := bul(id)
	if tanim.is_empty() or yakinda_mi(id):
		return 0
	var deger = sayaclar.get(String(tanim["sayac"]), 0)
	if typeof(deger) != TYPE_INT:
		return 0
	return mini(int(deger), int(tanim["hedef"]))


static func tamam_mi(id: String, sayaclar: Dictionary) -> bool:
	var tanim := bul(id)
	if tanim.is_empty() or yakinda_mi(id):
		return false
	return int(sayaclar.get(String(tanim["sayac"]), 0)) >= int(tanim["hedef"])


static func tamamlananlar(sayaclar: Dictionary) -> Array[String]:
	var sonuc: Array[String] = []
	for tanim: Dictionary in LISTE:
		var id := String(tanim["id"])
		if tamam_mi(id, sayaclar):
			sonuc.append(id)
	return sonuc


# Bitmeye en yakın görevler: gizli olmayan görevler arasından, her grupta yalnızca en küçük hedefli
# bitmemiş görev aday olur. İlerleme oranına göre azalan; eşitlikte LISTE sırası.
static func en_yakin(sayaclar: Dictionary, adet: int) -> Array[String]:
	var grup: Dictionary = {}  # grup anahtarı → gruptaki aday görev id'si
	for tanim: Dictionary in LISTE:
		if String(tanim["tur"]) != "gorev" or bool(tanim.get("gizli", false)):
			continue
		var id := String(tanim["id"])
		if tamam_mi(id, sayaclar):
			continue
		var anahtar := grup_anahtari(tanim)
		if not grup.has(anahtar) or int(tanim["hedef"]) < int(bul(String(grup[anahtar]))["hedef"]):
			grup[anahtar] = id
	var adaylar: Array[String] = []
	for tanim: Dictionary in LISTE:
		if String(tanim["tur"]) == "gorev" and String(grup.get(grup_anahtari(tanim), "")) == String(tanim["id"]):
			adaylar.append(String(tanim["id"]))
	var sira: Dictionary = {}
	for i in LISTE.size():
		sira[String(LISTE[i]["id"])] = i
	adaylar.sort_custom(func(a: String, b: String) -> bool:
		var sol: int = ilerleme(a, sayaclar) * int(bul(b)["hedef"])
		var sag: int = ilerleme(b, sayaclar) * int(bul(a)["hedef"])
		if sol != sag:
			return sol > sag
		return int(sira[a]) < int(sira[b]))
	var sonuc: Array[String] = []
	for i in mini(adet, adaylar.size()):
		sonuc.append(adaylar[i])
	return sonuc


# Kademeli görevler: aynı grup anahtarını paylaşan görevler bir grup, hedefe göre sıralı kademelerdir.
static func gruplar(tur: String) -> Array[String]:
	var sonuc: Array[String] = []
	for tanim: Dictionary in LISTE:
		var anahtar := grup_anahtari(tanim)
		if String(tanim["tur"]) == tur and not sonuc.has(anahtar):
			sonuc.append(anahtar)
	return sonuc


static func grup_kademeleri(anahtar: String, tur: String = "gorev") -> Array[String]:
	var sonuc: Array[String] = []
	for tanim: Dictionary in LISTE:
		if grup_anahtari(tanim) == anahtar and String(tanim["tur"]) == tur:
			sonuc.append(String(tanim["id"]))
	sonuc.sort_custom(func(a: String, b: String) -> bool: return int(bul(a)["hedef"]) < int(bul(b)["hedef"]))
	return sonuc


# Grubun şu anki kademesi: bitmemiş ilk kademe; hepsi bittiyse sonuncusu.
static func grup_simdiki(anahtar: String, sayaclar: Dictionary, tur: String = "gorev") -> String:
	var kademeler := grup_kademeleri(anahtar, tur)
	for id: String in kademeler:
		if not tamam_mi(id, sayaclar):
			return id
	return kademeler[kademeler.size() - 1] if not kademeler.is_empty() else ""


# Başarım grubundaki başarımların id listesi (LISTE sırasıyla).
static func basarim_grup_idleri(grup_adi: String) -> Array[String]:
	var sonuc: Array[String] = []
	for tanim: Dictionary in LISTE:
		if String(tanim.get("tur", "")) == "basarim" and String(tanim.get("basarim_grubu", "")) == grup_adi:
			sonuc.append(String(tanim["id"]))
	return sonuc


static func basarim_grup_basligi(grup_adi: String) -> String:
	return "GRUP_" + grup_adi.to_upper()


# Çeviri anahtarları: ad = id, açıklama = id + "_ACIKLAMA".
static func ceviri_ad(id: String) -> String:
	return id


static func ceviri_aciklama(id: String) -> String:
	return id + "_ACIKLAMA"
