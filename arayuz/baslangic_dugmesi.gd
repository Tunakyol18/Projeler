class_name BaslangicDugmesi
extends Button

# Ana menüde Ayarlar'ın solundaki hızlı başlangıç seçici (kullanıcı, 2026-12-19). Ayarlar ile aynı
# yükseklikte, eni boyunun 2 katı; içinde seçili türün adı, altında her tür için bir çizgi (seçili kalın ve
# parlak, açık normal, kilitli çok sönük). Her basış sıradaki açık türe geçer; seçim Kayit'a yazılır.
# Rekor ilk türün şartına (250) varana dek gizlidir. Türler ve şartlar Ilerleme.BASLANGIC_*'ta.

const EN_ORANI := 2.0          # En / boy.
const YAZI_ORANI := 0.34       # Yazı boyu / düğme boyu.
const YAZI_DOLULUK := 0.84     # Yazının sığacağı en / düğme eni.
const YAZI_Y := 0.44           # Yazı satırının ortası (boy oranı).
const CIZGI_Y := 0.74          # Çizgilerin ortası (boy oranı).
const CIZGI_ALAN := 0.7        # Çizgilerin kapladığı en / düğme eni.
const CIZGI_DOLULUK := 0.62    # Her çizginin kendi diliminin bu kadarı (kalanı boşluk).
const CIZGI_KALINLIK := 0.05   # Normal çizgi kalınlığı / boy; seçili 2 katı.
const ACIK_ALFA := 0.55
const KILITLI_ALFA := 0.15

var rekor := 0
var tur := 0


func _init() -> void:
	name = "BaslangicButonu"
	focus_mode = Control.FOCUS_NONE
	text = ""
	pressed.connect(_basildi)


func _notification(bildirim: int) -> void:
	if bildirim == NOTIFICATION_TRANSLATION_CHANGED:
		queue_redraw()


# Rekoru ve kayıtlı seçimi okur; ilk tür açılmadıysa gizlenir.
func ayarla(rekor_: int) -> void:
	rekor = rekor_
	tur = Ilerleme.gecerli_baslangic(Kayit.baslangic_turu, rekor)
	visible = Ilerleme.baslangic_acik_mi(1, rekor)
	queue_redraw()


# Ayarlar ikon tuşunun stilini alır; boy = Ayarlar'ın kenarı.
func boyutla(boy: float) -> void:
	ArayuzStil.ikon_tusu(self, "cark", boy)
	remove_meta("ikon_adi")  # Ortak ikon çizimi değil, kendi yazı + çizgilerimiz.
	custom_minimum_size = Vector2(boy * EN_ORANI, boy)
	size = custom_minimum_size
	queue_redraw()


func _basildi() -> void:
	tur = Ilerleme.sonraki_baslangic(tur, rekor)
	Kayit.baslangic_turu = tur
	Kayit.kaydet()
	queue_redraw()


func _draw() -> void:
	var renk: Color = Tema.renk("dugme")
	var h: float = size.y
	var font: Font = ArayuzStil.BASLIK_FONTU
	var yazi: String = tr(Ilerleme.BASLANGIC_ADLARI[tur])
	var boy: int = maxi(roundi(h * YAZI_ORANI), 8)
	var en: float = font.get_string_size(yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x
	if en > size.x * YAZI_DOLULUK:
		boy = maxi(int(boy * size.x * YAZI_DOLULUK / en), 6)
	var taban_y: float = h * YAZI_Y + (font.get_ascent(boy) - font.get_descent(boy)) * 0.5
	draw_string(font, Vector2(0.0, taban_y), yazi, HORIZONTAL_ALIGNMENT_CENTER, size.x, boy, renk)
	var adet: int = Ilerleme.BASLANGIC_REKOR.size()
	var dilim: float = size.x * CIZGI_ALAN / adet
	var sol: float = size.x * (1.0 - CIZGI_ALAN) * 0.5
	for i in adet:
		var a: float = 1.0 if i == tur else (ACIK_ALFA if Ilerleme.baslangic_acik_mi(i, rekor) else KILITLI_ALFA)
		var k: float = maxf(h * CIZGI_KALINLIK * (2.0 if i == tur else 1.0), 1.0)
		var x0: float = sol + dilim * i + dilim * (1.0 - CIZGI_DOLULUK) * 0.5
		var c := Color(renk.r, renk.g, renk.b, renk.a * a)
		draw_line(Vector2(x0, h * CIZGI_Y), Vector2(x0 + dilim * CIZGI_DOLULUK, h * CIZGI_Y), c, k, true)
