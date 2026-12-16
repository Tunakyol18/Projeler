extends SceneTree

# Geliştirme aracı (PLAN.md §56.2): öğretici elini 4 temada ve 3 basınç değerinde çizip
# build/el_onizleme.png olarak kaydeder. PNG oyuna girmez.
#   godot --path . --rendering-driver opengl3 --script res://araclar/el_onizleme.gd

const BOYUT := Vector2i(1200, 800)
const TEMALAR := ["neon", "synthwave", "zumrut", "kehribar"]
const BASINCLAR := [0.0, 0.5, 1.0]
const EL_BOYU := 140.0
const CIKTI := "res://build/el_onizleme.png"


class Onizleme extends Control:
	var el_betik: Script
	var tema: Node

	func _draw() -> void:
		if el_betik == null or tema == null:
			return
		var satir_h: float = size.y / float(TEMALAR.size())
		var sutun_en: float = size.x / float(BASINCLAR.size())
		for satir in TEMALAR.size():
			var tema_adi: String = TEMALAR[satir]
			var arka: Color = tema.renk_temadan(tema_adi, "arka_plan")
			var yazi: Color = tema.renk_temadan(tema_adi, "yazi")
			var ic: Color = tema.renk_temadan(tema_adi, "arka_plan_ic")
			for sutun in BASINCLAR.size():
				var kutu := Rect2(Vector2(float(sutun) * sutun_en, float(satir) * satir_h), Vector2(sutun_en, satir_h))
				draw_rect(kutu, arka)
				# Kartı andıran yumuşak bir iç zemin: elin konturu arka_plan rengindedir.
				var ic_kutu := kutu.grow(-sutun_en * 0.04)
				draw_rect(ic_kutu, Color(ic, 0.55))
				var basinc: float = BASINCLAR[sutun]
				var uc := Vector2(kutu.position.x + sutun_en * 0.5, kutu.position.y + satir_h * 0.16)
				el_betik.ciz(self, uc, EL_BOYU, basinc, 1.0, yazi, arka)


var _onizleme: Onizleme
var _kare := 0


func _initialize() -> void:
	var vp := SubViewport.new()
	vp.size = BOYUT
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	_onizleme = Onizleme.new()
	_onizleme.size = Vector2(BOYUT)
	_onizleme.el_betik = load("res://scriptler/parmak_cizim.gd")
	_onizleme.tema = root.get_node_or_null("Tema")
	vp.add_child(_onizleme)
	_onizleme.queue_redraw()


func _process(_delta: float) -> bool:
	_kare += 1
	if _kare < 3:
		return false
	var vp: SubViewport = _onizleme.get_parent() as SubViewport
	var resim: Image = vp.get_texture().get_image()
	var yol: String = ProjectSettings.globalize_path(CIKTI)
	DirAccess.make_dir_recursive_absolute(yol.get_base_dir())
	var hata: Error = resim.save_png(yol)
	if hata == OK:
		print("EL ONIZLEME: " + yol)
	else:
		printerr("EL ONIZLEME kaydedilemedi: %s" % error_string(hata))
	return true
