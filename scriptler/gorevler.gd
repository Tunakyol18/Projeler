class_name Gorevler
extends RefCounted

# Görev ve başarım tanımları (PLAN.md §41). Tek kaynak: ekran, sayaçlar ve bildirimler bu tablodan
# okur. Sıra = ekranda gösterim sırası. Ödüller mavi ok; "skin" alanı doluysa onun yerine o kalkan
# skini açılır (patron kalkanı yalnızca başarımla açılır).

const LISTE: Array = [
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


# Bitmeye en yakın görevler: gizli olmayan görevler arasından, her grupta (aynı sayaç) yalnızca en
# küçük hedefli bitmemiş görev aday olur. İlerleme oranına göre azalan; eşitlikte LISTE sırası.
static func en_yakin(sayaclar: Dictionary, adet: int) -> Array[String]:
	var grup: Dictionary = {}  # sayaç adı → gruptaki aday görev id'si
	for tanim: Dictionary in LISTE:
		if String(tanim["tur"]) != "gorev" or bool(tanim.get("gizli", false)):
			continue
		var id := String(tanim["id"])
		if tamam_mi(id, sayaclar):
			continue
		var sayac := String(tanim["sayac"])
		if not grup.has(sayac) or int(tanim["hedef"]) < int(bul(String(grup[sayac]))["hedef"]):
			grup[sayac] = id
	var adaylar: Array[String] = []
	for tanim: Dictionary in LISTE:
		if String(tanim["tur"]) == "gorev" and String(grup.get(String(tanim["sayac"]), "")) == String(tanim["id"]):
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


# Kademeli görevler: aynı sayacı paylaşan görevler bir grup, hedefe göre sıralı kademelerdir.
# Görevler ekranı her grubu tek satırda gösterir; sonraki kademe öncekisi bitene kadar gizli kalır.
static func gruplar(tur: String) -> Array[String]:
	var sonuc: Array[String] = []
	for tanim: Dictionary in LISTE:
		var sayac := String(tanim["sayac"])
		if String(tanim["tur"]) == tur and not sonuc.has(sayac):
			sonuc.append(sayac)
	return sonuc


static func grup_kademeleri(sayac: String) -> Array[String]:
	var sonuc: Array[String] = []
	for tanim: Dictionary in LISTE:
		if String(tanim["sayac"]) == sayac:
			sonuc.append(String(tanim["id"]))
	sonuc.sort_custom(func(a: String, b: String) -> bool: return int(bul(a)["hedef"]) < int(bul(b)["hedef"]))
	return sonuc


# Grubun şu anki kademesi: bitmemiş ilk kademe; hepsi bittiyse sonuncusu.
static func grup_simdiki(sayac: String, sayaclar: Dictionary) -> String:
	var kademeler := grup_kademeleri(sayac)
	for id: String in kademeler:
		if not tamam_mi(id, sayaclar):
			return id
	return kademeler[kademeler.size() - 1] if not kademeler.is_empty() else ""


# Çeviri anahtarları: ad = id, açıklama = id + "_ACIKLAMA".
static func ceviri_ad(id: String) -> String:
	return id


static func ceviri_aciklama(id: String) -> String:
	return id + "_ACIKLAMA"
