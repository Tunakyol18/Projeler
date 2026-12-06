extends Control

# Oyun bitince skoru, rekoru ve (varsa) yeni rekor uyarısını gösterir. Bölümde (PLAN.md §14)
# saldırının adını, ulaşılan kademeyi ve "Bu hızdan" / "Bölümler" butonlarını gösterir.

signal tekrar_istendi
signal menu_istendi

@onready var arkaplan: ColorRect = $Arkaplan
@onready var baslik: Label = $Kutu/Baslik
@onready var skor_basligi: Label = $Kutu/SkorBasligi
@onready var skor_degeri: Label = $Kutu/SkorDegeri
@onready var rekor: Label = $Kutu/Rekor
@onready var yeni_rekor: Label = $Kutu/YeniRekor
@onready var tekrar_butonu: Button = $Kutu/Butonlar/Tekrar
@onready var menu_butonu: Button = $Kutu/Butonlar/Menu


func _ready() -> void:
	tekrar_butonu.pressed.connect(tekrar_istendi.emit)
	menu_butonu.pressed.connect(menu_istendi.emit)
	visible = false


func goster(skor: int, en_yuksek: int, yeni_mi: bool) -> void:
	_stil_uygula()
	baslik.text = tr("OYUN_BITTI")
	skor_basligi.text = tr("SKOR")
	skor_degeri.text = str(skor)
	rekor.text = "%s: %d" % [tr("REKOR"), en_yuksek]
	rekor.visible = true
	yeni_rekor.text = tr("YENI_REKOR")
	yeni_rekor.visible = yeni_mi
	tekrar_butonu.text = tr("YENIDEN")
	menu_butonu.text = tr("ANA_MENU")
	_ac()


# kademe: 0 tabanlı, ulaşılan kademe; tamam: son kademe de geçildi.
func bolum_goster(saldiri_metni: String, kademe: int, tamam: bool) -> void:
	_stil_uygula()
	baslik.text = saldiri_metni
	skor_basligi.text = tr("ULASILAN_HIZ")
	skor_degeri.text = "%d/%d" % [kademe + 1, BolumAkisi.KADEMELER.size()]
	rekor.visible = false
	yeni_rekor.text = tr("TAMAMLANDI")
	yeni_rekor.visible = tamam
	tekrar_butonu.text = tr("YENIDEN") if tamam else tr("BU_HIZDAN")
	menu_butonu.text = tr("BOLUMLER")
	_ac()


func _stil_uygula() -> void:
	arkaplan.color = Color(Tema.renk("arka_plan"), 0.85)
	ArayuzStil.yazi(baslik, 64, true)
	ArayuzStil.yazi(skor_basligi, 28)
	ArayuzStil.yazi(skor_degeri, 120, true)
	ArayuzStil.yazi(rekor, 32)
	ArayuzStil.yazi(yeni_rekor, 36, true, "vurgu")
	ArayuzStil.buton(tekrar_butonu, 36)
	ArayuzStil.buton(menu_butonu, 36)


func _ac() -> void:
	modulate.a = 0.0
	visible = true
	create_tween().tween_property(self, "modulate:a", 1.0, 0.25)


func gizle() -> void:
	visible = false
