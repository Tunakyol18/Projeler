extends SceneTree

# Başsız test çalıştırıcı:
#   godot --headless --path . --script res://testler/calistir.gd
# res://testler/ altındaki her test_*.gd dosyasındaki test_ ile başlayan metotları çalıştırır.

const KLASOR := "res://testler/"


func _initialize() -> void:
	var basarisiz := 0
	var toplam := 0
	for dosya in DirAccess.get_files_at(KLASOR):
		if not dosya.begins_with("test_") or not dosya.ends_with(".gd") or dosya == "test_temel.gd":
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
			ornek.call(ad)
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
