class_name Esyalar

# Mağaza eşyaları (PLAN.md §43): mavi okla alınan tek oyunluk yardımlar. Bölümlerde,
# öğreticilerde ve Bölümler test modunda kullanılmaz. Tüm oyun ayarı sayıları burada.

const SAVURMA := "SAVURMA"
const HIZLI := "HIZLI"
const MAVI_SANS := "MAVI_SANS"

# Sıra = Mağaza kartlarının ve oyun içi düğmelerin sırası.
const LISTE: Array = [
	{ "id": "HIZLI", "fiyat": 3, "ikon": "hizli", "baslangic": true },
	{ "id": "MAVI_SANS", "fiyat": 5, "ikon": "mavi_sans", "baslangic": true },
	{ "id": "SAVURMA", "fiyat": 6, "ikon": "savurma", "baslangic": false },
]

const AZAMI_STOK := 9
const OYUN_BASI_AZAMI := 2
const BASLANGIC_PENCERESI := 4.0     # sn: oyun başında eşya seçme penceresi.
const HIZLI_BASLANGIC_SURESI := 40.0 # oyun saniyesi (2. hız kademesi).
const MAVI_SANS_CARPANI := 2.0
const SAVURMA_SURESI := 1.2          # sn: kalkan yarıçapından arena kenarına.
# Kalkan savurması dolum yeteneği (2026-12-13): stokta varsa sol altta düğme; koşu dolu başlar, her
# kullanımdan sonra bu kadar blokta yeniden dolar. Koşudaki ilk kullanım stoktan 1 düşer, sonrakiler bedava.
const SAVURMA_DOLUM := 100


# Eşyanın tanımı; yoksa boş sözlük.
static func bul(id: String) -> Dictionary:
	for tanim: Dictionary in LISTE:
		if String(tanim["id"]) == id:
			return tanim
	return {}


static func ceviri_ad(id: String) -> String:
	return "ESYA_" + id


static func ceviri_aciklama(id: String) -> String:
	return "ESYA_" + id + "_ACIKLAMA"


# Oyun içi eşya düğmesinin kısa adı: uzun ad dar düğmeye sığmaz (yazı küçültmek UI KURALI 2'yi bozardı).
static func ceviri_kisa(id: String) -> String:
	return "ESYA_" + id + "_KISA"


# Oyun başlarken düğmesi çıkan eşyalar (LISTE sırasıyla).
static func baslangic_idleri() -> Array[String]:
	var sonuc: Array[String] = []
	for tanim: Dictionary in LISTE:
		if bool(tanim.get("baslangic", false)):
			sonuc.append(String(tanim["id"]))
	return sonuc
