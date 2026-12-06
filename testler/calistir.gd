extends SceneTree

# Başsız test çalıştırıcı:
#   godot --headless --path . --script res://testler/calistir.gd
# res://testler/ altındaki her test_*.gd dosyasındaki test_ ile başlayan metotları çalıştırır.
# Yalnızca bazı dosyalar için (çalışırken hızlı döngü): ... calistir.gd -- test_akis test_saldiri

const KLASOR := "res://testler/"


# Testin içinde çalışma anı hatası (SCRIPT ERROR) olursa test sessizce yarıda kesilir;
# bu kaydedici hataları sayar, böylece öyle bir test "geçti" sayılmaz.
class HataSayaci extends Logger:
	var sayi := 0

	func _log_error(_fonksiyon: String, _dosya: String, _satir: int, _kod: String, _aciklama: String,
			_editor: bool, _tur: int, _iz: Array[ScriptBacktrace]) -> void:
		sayi += 1


func _initialize() -> void:
	var hata_sayaci := HataSayaci.new()
	OS.add_logger(hata_sayaci)
	var basarisiz := 0
	var toplam := 0
	var secilenler := OS.get_cmdline_user_args()
	for dosya in DirAccess.get_files_at(KLASOR):
		if not dosya.begins_with("test_") or not dosya.ends_with(".gd") or dosya == "test_temel.gd":
			continue
		if not secilenler.is_empty() and not secilenler.has(dosya.get_basename()):
			continue
		var betik: Script = load(KLASOR + dosya)
		if betik == null or not betik.can_instantiate():
			toplam += 1
			basarisiz += 1
			print("  KALDI  %s :: dosya yüklenemedi (derleme hatası?)" % dosya)
			continue
		var ornek: TestTemel = betik.new()
		for metot in ornek.get_method_list():
			var ad: String = metot["name"]
			if not ad.begins_with("test_"):
				continue
			toplam += 1
			ornek.hatalar.clear()
			var onceki_hata := hata_sayaci.sayi
			ornek.call(ad)
			if hata_sayaci.sayi > onceki_hata:
				ornek.hatalar.append("çalışma anı hatası (yukarıdaki SCRIPT ERROR'a bak)")
			if ornek.hatalar.is_empty():
				print("  GECTI  %s :: %s" % [dosya, ad])
			else:
				basarisiz += 1
				print("  KALDI  %s :: %s" % [dosya, ad])
				for hata in ornek.hatalar:
					print("         - " + hata)
	if basarisiz == 0:
		print("TUMU GECTI (%d test)" % toplam)
	else:
		print("%d BASARISIZ / %d test" % [basarisiz, toplam])
	quit(1 if basarisiz > 0 else 0)
