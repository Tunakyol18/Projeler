class_name RushE
extends RefCounted

# Rush E modu (özel dal `rush-e`; docs/superpowers/specs/2026-12-13-rush-e-modu-design.md).
# Tüm ayar sayıları burada. araclar/rush_e_harita.py aynı değerleri kullanır
# (test_rush_e_harita.py ikisini karşılaştırır) — burayı değiştirince haritayı yeniden üret.

const KLASOR := "res://rush_e/"
const ESKI_SARKI := ""            # Klasör kökündeki asıl Rush E; diğer şarkılar rush_e/<ad>/ altındadır.

static var sarki := ESKI_SARKI    # Şu an seçili şarkı (klasör adı).
const ON_BOSLUK := 2.0             # Şarkıdan önceki boşluk (sn): ilk okun uçuşu taşmasın.
const VARIS_SURESI := 0.8          # Okun kalkana uçuşu (sn); ana oyunun 4. kademesi 0.7.
const KOMSU_BOSLUK := 0.12         # Komşu (90°) yön için ardışık oklar arası en az (sn).
const TERS_BOSLUK := 0.18          # Ters (180°) yön için en az (sn).
const SIFRA_SICRAMA := 12          # Perde farkı (yarım ton) bundan büyükse yön ters döner.
const EN_KISA_ARALIK: Array[float] = [0.15, 0.13, 0.12]  # Bölüm sırasıyla ardışık oklar arası en az (sn).
const BOLUM_BASLARI: Array[float] = [0.0, 60.0, 90.0]    # Bölümlerin şarkı saniyesi.
const BOLUM_ADLARI: Array[String] = ["RUSH_E_TEK", "RUSH_E_CIFT", "RUSH_E_FINAL"]


# Seçili şarkının klasörü (sonunda "/").
static func klasor() -> String:
	return KLASOR if sarki == ESKI_SARKI else KLASOR + sarki + "/"


# Harita üretilmiş şarkılar: "" (asıl Rush E) ve rush_e/<ad>/harita.json bulunan alt klasörler.
static func sarkilar() -> Array[String]:
	var liste: Array[String] = []
	if FileAccess.file_exists(KLASOR + "harita.json"):
		liste.append(ESKI_SARKI)
	for ad in DirAccess.get_directories_at(KLASOR):
		if FileAccess.file_exists(KLASOR + ad + "/harita.json"):
			liste.append(ad)
	return liste


static func sarki_adi(ad: String) -> String:
	return "Rush E" if ad == ESKI_SARKI else ad.replace("_", " ").capitalize()
