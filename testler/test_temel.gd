class_name TestTemel
extends RefCounted

# Tüm test dosyalarının ortak tabanı. Çalıştırıcı her testten sonra `hatalar` listesine bakar.

var hatalar: Array[String] = []


func dogrula(kosul: bool, mesaj: String) -> void:
	if not kosul:
		hatalar.append(mesaj)


# Script yoksa testi hata ile işaretler ve null döner (çalıştırıcı çökmeden devam eder).
func ornek_olustur(yol: String) -> Object:
	if not ResourceLoader.exists(yol):
		dogrula(false, "Script bulunamadı: " + yol)
		return null
	return load(yol).new()
