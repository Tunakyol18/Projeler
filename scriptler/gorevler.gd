class_name Gorevler
extends RefCounted

# Görev ve başarım tanımları (PLAN.md §41, §44). Tek kaynak: ekran, sayaçlar ve bildirimler bu tablodan
# okur. Sıra = ekranda gösterim sırası. Ödüller mavi ok; "skin" alanı doluysa onun yerine o kalkan
# skini açılır (patron kalkanı yalnızca başarımla açılır).
#
# Kademeli görevler aynı "grup" anahtarını paylaşır (yoksa anahtar sayaç adıdır). Aynı sayacı iki grup
# paylaşabilir: kolay skor grubu (skor_kolay) ile eski skor grubu (skor_tek) ayrı satır kalır.

const LISTE: Array = [
	# --- Kademeli görevler: ilk 10-15 dakikada biten kısa görevler (PLAN.md §44) ---
	{"id": "GOREV_ADIM_1", "tur": "gorev", "sayac": "blok_toplam", "hedef": 10, "odul": 1},
	{"id": "GOREV_ADIM_2", "tur": "gorev", "sayac": "blok_toplam", "hedef": 20, "odul": 1},
	{"id": "GOREV_ADIM_3", "tur": "gorev", "sayac": "blok_toplam", "hedef": 50, "odul": 2},
	{"id": "GOREV_ADIM_4", "tur": "gorev", "sayac": "blok_toplam", "hedef": 100, "odul": 3},
	{"id": "GOREV_YON", "tur": "gorev", "sayac": "dort_yon", "hedef": 4, "odul": 1},
	{"id": "GOREV_KOSU_1", "tur": "gorev", "sayac": "kosu", "hedef": 3, "odul": 2},
	{"id": "GOREV_KOSU_2", "tur": "gorev", "sayac": "kosu", "hedef": 10, "odul": 2},
	{"id": "GOREV_KOSU_3", "tur": "gorev", "sayac": "kosu", "hedef": 25, "odul": 3},
	{"id": "GOREV_KOSU_4", "tur": "gorev", "sayac": "kosu", "hedef": 50, "odul": 5},
	# "Ayak Uydur" skoru kendi kademelerini taşır; eski skor grubuyla aynı sayacı paylaşır ama ayrı satırdır.
	{"id": "GOREV_SKORK_1", "tur": "gorev", "sayac": "skor_tek", "grup": "skor_kolay", "hedef": 30, "odul": 2},
	{"id": "GOREV_SKORK_2", "tur": "gorev", "sayac": "skor_tek", "grup": "skor_kolay", "hedef": 75, "odul": 3},
	{"id": "GOREV_SKORK_3", "tur": "gorev", "sayac": "skor_tek", "grup": "skor_kolay", "hedef": 125, "odul": 3},
	{"id": "GOREV_SKORK_4", "tur": "gorev", "sayac": "skor_tek", "grup": "skor_kolay", "hedef": 200, "odul": 4},
	{"id": "GOREV_SALDIRI_1", "tur": "gorev", "sayac": "saldiri_cesit", "hedef": 1, "odul": 2},
	{"id": "GOREV_SALDIRI_2", "tur": "gorev", "sayac": "saldiri_cesit", "hedef": 3, "odul": 2},
	{"id": "GOREV_SALDIRI_3", "tur": "gorev", "sayac": "saldiri_cesit", "hedef": 5, "odul": 3},
	{"id": "GOREV_SALDIRI_4", "tur": "gorev", "sayac": "saldiri_cesit", "hedef": 7, "odul": 4},
	{"id": "GOREV_SATIN_1", "tur": "gorev", "sayac": "satin_alma", "hedef": 1, "odul": 2},
	{"id": "GOREV_SATIN_2", "tur": "gorev", "sayac": "satin_alma", "hedef": 3, "odul": 2},
	{"id": "GOREV_SATIN_3", "tur": "gorev", "sayac": "satin_alma", "hedef": 6, "odul": 3},
	{"id": "GOREV_SATIN_4", "tur": "gorev", "sayac": "satin_alma", "hedef": 10, "odul": 5},
	{"id": "GOREV_KADEME_1", "tur": "gorev", "sayac": "kademe_en", "hedef": 2, "odul": 3},
	{"id": "GOREV_KADEME_2", "tur": "gorev", "sayac": "kademe_en", "hedef": 3, "odul": 4},
	{"id": "GOREV_KADEME_3", "tur": "gorev", "sayac": "kademe_en", "hedef": 4, "odul": 6},
	# Tek oyunda en uzun seri (PLAN.md §48 B): seri sayacının gösterdiği basamak (2. kademeden sayar).
	{"id": "GOREV_SERI_1", "tur": "gorev", "sayac": "seri_tek", "hedef": 20, "odul": 2},
	{"id": "GOREV_SERI_2", "tur": "gorev", "sayac": "seri_tek", "hedef": 40, "odul": 3},
	{"id": "GOREV_SERI_3", "tur": "gorev", "sayac": "seri_tek", "hedef": 70, "odul": 5},
	{"id": "GOREV_SERI_4", "tur": "gorev", "sayac": "seri_tek", "hedef": 100, "odul": 8},
	# İmkânsız seri kademeleri: kolay dördü bitince aynı satırda sırayla gelir; sonuncusu Katana kalkanını açar.
	{"id": "GOREV_SERI_5", "tur": "gorev", "sayac": "seri_tek", "hedef": 200, "odul": 12},
	{"id": "GOREV_SERI_6", "tur": "gorev", "sayac": "seri_tek", "hedef": 500, "odul": 25},
	{"id": "GOREV_SERI_7", "tur": "gorev", "sayac": "seri_tek", "hedef": 1000, "odul": 0, "skin": "katana"},
	{"id": "GOREV_HALKA_1", "tur": "gorev", "sayac": "halka_kazan", "hedef": 1, "odul": 2},
	{"id": "GOREV_HALKA_2", "tur": "gorev", "sayac": "halka_kazan", "hedef": 5, "odul": 2},
	{"id": "GOREV_HALKA_3", "tur": "gorev", "sayac": "halka_kazan", "hedef": 15, "odul": 3},
	{"id": "GOREV_HALKA_4", "tur": "gorev", "sayac": "halka_kazan", "hedef": 30, "odul": 5},
	{"id": "GOREV_BOLUM_1", "tur": "gorev", "sayac": "bolum_seviye", "hedef": 1, "odul": 3},
	{"id": "GOREV_BOLUM_2", "tur": "gorev", "sayac": "bolum_seviye", "hedef": 5, "odul": 3},
	{"id": "GOREV_BOLUM_3", "tur": "gorev", "sayac": "bolum_seviye", "hedef": 15, "odul": 4},
	{"id": "GOREV_BOLUM_4", "tur": "gorev", "sayac": "bolum_seviye", "hedef": 30, "odul": 6},
	# --- Başarımlar: her saldırının boss'unu ilk kez yen ---
	{"id": "BASARIM_YAGMUR", "tur": "basarim", "sayac": "boss_YAGMUR", "hedef": 1, "odul": 15, "saldiri": "YAGMUR"},
	{"id": "BASARIM_FIRTINA", "tur": "basarim", "sayac": "boss_FIRTINA", "hedef": 1, "odul": 18, "saldiri": "FIRTINA"},
	{"id": "BASARIM_PINGPONG", "tur": "basarim", "sayac": "boss_PINGPONG", "hedef": 1, "odul": 20, "saldiri": "PINGPONG"},
	{"id": "BASARIM_GIRDAP", "tur": "basarim", "sayac": "boss_GIRDAP", "hedef": 1, "odul": 22, "saldiri": "GIRDAP"},
	{"id": "BASARIM_ALDATMACA", "tur": "basarim", "sayac": "boss_ALDATMACA", "hedef": 1, "odul": 25, "saldiri": "ALDATMACA"},
	{"id": "BASARIM_KISKAC", "tur": "basarim", "sayac": "boss_KISKAC", "hedef": 1, "odul": 28, "saldiri": "KISKAC"},
	{"id": "BASARIM_KUSATMA", "tur": "basarim", "sayac": "boss_KUSATMA", "hedef": 1, "odul": 30, "saldiri": "KUSATMA"},
	{"id": "BASARIM_PATRON", "tur": "basarim", "sayac": "boss_hepsi", "hedef": 7, "odul": 0, "skin": "patron"},
	# --- Görevler: tek oyunda skor ---
	{"id": "GOREV_SKOR_1", "tur": "gorev", "sayac": "skor_tek", "hedef": 250, "odul": 2},
	{"id": "GOREV_SKOR_2", "tur": "gorev", "sayac": "skor_tek", "hedef": 500, "odul": 4},
	{"id": "GOREV_SKOR_3", "tur": "gorev", "sayac": "skor_tek", "hedef": 1000, "odul": 8},
	{"id": "GOREV_SKOR_4", "tur": "gorev", "sayac": "skor_tek", "hedef": 2000, "odul": 15},
	# --- Tam kalkan kırma (toplam) ---
	{"id": "GOREV_KALKAN_1", "tur": "gorev", "sayac": "tam_kalkan", "hedef": 20, "odul": 3},
	{"id": "GOREV_KALKAN_2", "tur": "gorev", "sayac": "tam_kalkan", "hedef": 100, "odul": 6},
	{"id": "GOREV_KALKAN_3", "tur": "gorev", "sayac": "tam_kalkan", "hedef": 200, "odul": 12},
	{"id": "GOREV_KALKAN_4", "tur": "gorev", "sayac": "tam_kalkan", "hedef": 500, "odul": 25},
	# --- Mavi ok toplama (toplam) ---
	{"id": "GOREV_MAVI_1", "tur": "gorev", "sayac": "mavi_ok", "hedef": 10, "odul": 2},
	{"id": "GOREV_MAVI_2", "tur": "gorev", "sayac": "mavi_ok", "hedef": 25, "odul": 5},
	{"id": "GOREV_MAVI_3", "tur": "gorev", "sayac": "mavi_ok", "hedef": 50, "odul": 10},
	{"id": "GOREV_MAVI_4", "tur": "gorev", "sayac": "mavi_ok", "hedef": 100, "odul": 20},
	# --- Kıskaç'ta ölme (toplam) ---
	{"id": "GOREV_KISKAC_1", "tur": "gorev", "sayac": "olum_KISKAC", "hedef": 5, "odul": 1},
	{"id": "GOREV_KISKAC_2", "tur": "gorev", "sayac": "olum_KISKAC", "hedef": 20, "odul": 3},
	{"id": "GOREV_KISKAC_3", "tur": "gorev", "sayac": "olum_KISKAC", "hedef": 50, "odul": 6},
	{"id": "GOREV_KISKAC_4", "tur": "gorev", "sayac": "olum_KISKAC", "hedef": 100, "odul": 10},
	# --- Kuşatma'da ölme (toplam) ---
	{"id": "GOREV_KUSATMA_1", "tur": "gorev", "sayac": "olum_KUSATMA", "hedef": 5, "odul": 1},
	{"id": "GOREV_KUSATMA_2", "tur": "gorev", "sayac": "olum_KUSATMA", "hedef": 20, "odul": 3},
	{"id": "GOREV_KUSATMA_3", "tur": "gorev", "sayac": "olum_KUSATMA", "hedef": 50, "odul": 6},
	{"id": "GOREV_KUSATMA_4", "tur": "gorev", "sayac": "olum_KUSATMA", "hedef": 100, "odul": 10},
	# --- Gizli: ilk okta öl ---
	{"id": "GOREV_ILK_OK", "tur": "gorev", "sayac": "ilk_ok_olum", "hedef": 1, "odul": 3, "gizli": true},
]


# Id ile tanım; yoksa boş sözlük.
static func bul(id: String) -> Dictionary:
	for tanim: Dictionary in LISTE:
		if String(tanim["id"]) == id:
			return tanim
	return {}


# Görevin grup anahtarı: tanımdaki "grup" varsa o, yoksa sayaç adı. Kademeli satırlar bu anahtarla
# gruplanır; aynı sayacı paylaşan iki grup (skor_kolay / skor_tek) karışmaz.
static func grup_anahtari(tanim: Dictionary) -> String:
	return String(tanim.get("grup", tanim["sayac"]))


# Sayacın hedefe kırpılmış değeri (ilerleme çubuğu ve satır metni bunu kullanır).
static func ilerleme(id: String, sayaclar: Dictionary) -> int:
	var tanim := bul(id)
	if tanim.is_empty():
		return 0
	var deger = sayaclar.get(String(tanim["sayac"]), 0)
	if typeof(deger) != TYPE_INT:
		return 0
	return mini(int(deger), int(tanim["hedef"]))


static func tamam_mi(id: String, sayaclar: Dictionary) -> bool:
	var tanim := bul(id)
	if tanim.is_empty():
		return false
	return int(sayaclar.get(String(tanim["sayac"]), 0)) >= int(tanim["hedef"])


static func tamamlananlar(sayaclar: Dictionary) -> Array[String]:
	var sonuc: Array[String] = []
	for tanim: Dictionary in LISTE:
		var id := String(tanim["id"])
		if tamam_mi(id, sayaclar):
			sonuc.append(id)
	return sonuc


# Bitmeye en yakın görevler: gizli olmayan görevler arasından, her grupta (grup anahtarı) yalnızca en
# küçük hedefli bitmemiş görev aday olur. İlerleme oranına göre azalan; eşitlikte LISTE sırası.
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
	# Oranlar çapraz çarpımla karşılaştırılır (bölme yok, tam sayı taşması yok).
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
# Görevler ekranı her grubu tek satırda gösterir; sonraki kademe öncekisi bitene kadar gizli kalır.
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


# Çeviri anahtarları: ad = id, açıklama = id + "_ACIKLAMA".
static func ceviri_ad(id: String) -> String:
	return id


static func ceviri_aciklama(id: String) -> String:
	return id + "_ACIKLAMA"
