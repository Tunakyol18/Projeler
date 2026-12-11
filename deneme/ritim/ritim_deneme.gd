extends Node

# Ritim modu DENEMESİ: şarkının `analiz.json`undan koreografi haritası kurar ve oyun
# sahnesini o haritayla oynatır. Asıl oyuna dokunmaz: sahne menüden açılmaz.
#   godot --path . res://deneme/ritim/ritim_deneme.tscn -- --sarki <yol> [--analiz <json>] [--zorluk kolay|orta|zor]
#   --eski: analiz yerine ilk denemedeki VurusBulucu + RitimHaritasi yolunu kullanır.
# Yol verilmezse dosya seçici açılır. Bu dosyadaki geliştirici yazıları geçicidir (oyuncuya gitmez).

const ON_BOSLUK := 2.5          # Şarkı başlamadan önceki öndeki boşluk (sn); saat eksi değerden sayar.
const GECIKME_ADIMI := 0.01     # Hata ayıklama: gecikme ayarı adımı (sn).
const GECIKME_SINIRI := 0.5     # Gecikme ayarı sınırı (sn).
const SAYAC_ARALIGI := 0.1      # Sayaç yazısının güncellenme aralığı (sn).
const YAZI_BOYU_ORANI := 0.026  # Geliştirici yazısı boyu (kısa kenar oranı).
const TIK_SOGUMA := 0.2         # Tık sesi: bu kadar eski vuruşa tık çalınmaz (sn).
# Kullanıcı (2026-12-11): ritim modunda ok yok; yaylar oynatır (oklar refleksi yanlış ana çekiyor).
const OKSUZ := true
const ANALIZ_KLASORU := "res://build/ritim"
const ANALIZ_EKI := "_beat_this_analiz.json"
# Web denemesi (telefon): şarkı dosyası oyuncunun cihazından seçilir, pakete girmez.
# Hazır analizler (yalnız vuruş/bölüm verisi, ses yok); şarkı süresiyle eşleşir.
const WEB_ANALIZLER: Array[String] = [
	"res://deneme/ritim/analizler/GangamStyle_beat_this_analiz.json",
	"res://deneme/ritim/analizler/Despacito_beat_this_analiz.json",
	"res://deneme/ritim/analizler/feelgoodinc-beatit_beat_this_analiz.json",
	"res://deneme/ritim/analizler/HipsDontLie_beat_this_analiz.json",
	"res://deneme/ritim/analizler/LetMeLoveYou_beat_this_analiz.json",
]
const WEB_SURE_PAYI := 1.0      # Seçilen şarkının süresi analizdekinden bu kadar sapabilir (sn); en yakını seçilir.
const WEB_GECIKME_ADIMI := 0.01 # Ekrandaki −/+ tuşlarının adımı (sn).
const MOBIL_SARKILAR := "user://sarkilar"  # Android: şarkılar buraya adb ile konur (pakette ses yok).
const SURUM_DOSYASI := "res://deneme/ritim/surum.txt"  # Yayın betiği dışa aktarırken yazar ("Son güncelleme").
const MOBIL_DUGME_ORANI := 0.07   # Android menü düğmesi yüksekliği (kısa kenar oranı).
const DOKUNUS_OLU_ORAN := 0.04  # Dokunma modunda merkeze bu kadar yakın dokunuş yön vermez (kısa kenar oranı).
const AYAR_DOSYASI := "user://ritim_ayar.cfg"  # Gecikme cihazda saklanır (kullanıcı +70 ms buldu).
# Kıvrık tutma (B: açılı sürükleme): parmak joystick gibi döner, kalkan serbest açıyı izler.
const JOYSTICK_ESIK_ORANI := 0.03  # Basma noktasından bu kadar (kısa kenar) uzaklaşınca joystick.
const KALKAN_DONUS_ATLA := 10.0    # `_donus_gecen`e yazılır: kalkan dönüş animasyonu araya girmesin.
# Sayfanın üstüne gerçek HTML öğeleri: iOS dosya seçiciyi yalnız doğrudan dokunuşla açar.
const WEB_HTML := """(function(){
var eski=document.getElementById('ritimBar'); if(eski) eski.remove();
var d=document.createElement('div'); d.id='ritimBar';
d.style.cssText='position:fixed;top:8px;left:8px;z-index:10;display:flex;gap:8px;flex-wrap:wrap;font:16px sans-serif;';
d.innerHTML='<label id="ritimSec" style="padding:10px 14px;border:1px solid;border-radius:20px;background:Canvas;color:CanvasText">Şarkı seç'
 +'<input id="ritimDosya" type="file" accept="audio/mpeg,audio/ogg,audio/wav,.mp3,.ogg,.wav" style="display:none"></label>'
 +'<select id="ritimZorluk" style="padding:8px;border-radius:12px"><option value="0">Kolay</option>'
 +'<option value="1" selected>Orta</option><option value="2">Zor</option><option value="3">Uzman</option></select>'
 +'<button id="ritimEksi" style="padding:8px 14px;border-radius:12px">− gecikme</button>'
 +'<button id="ritimArti" style="padding:8px 14px;border-radius:12px">+ gecikme</button>';
document.body.appendChild(d);
document.getElementById('ritimDosya').onchange=function(e){
 var f=e.target.files[0]; if(!f) return;
 document.getElementById('ritimSec').firstChild.textContent='Şarkı yükleniyor…';
 setTimeout(function(){ f.arrayBuffer().then(function(b){ window.ritimDosya(f.name, b, document.getElementById('ritimZorluk').value); }); }, 50);
};
document.getElementById('ritimEksi').onclick=function(){ window.ritimGecikme(-1); };
document.getElementById('ritimArti').onclick=function(){ window.ritimGecikme(1); };
})();"""
const WEB_GIZLE := "['ritimSec','ritimZorluk','ritimSurum'].forEach(function(i){var e=document.getElementById(i);if(e)e.style.display='none';});"

var oyun: Node
var akis: RitimAkisi
var harita: Array[Dictionary] = []
var bpm := 0.0

var _ses: AudioStream
var _calar: AudioStreamPlayer
var _etiket: Label
var _secici: FileDialog
var _saat := 0.0        # Şarkının duyulan saniyesi (başta eksi).
var _caliyor := false
var _bitti := false
var _sayac := 0.0
var _gecikme := 0.0     # Kullanıcı ayarı (sn): + ise oklar geç gelir.
var _tikler := false
var _tik_sira := 0
var _gonderilen := 0
var _isiklanan := 0
var _zorluk := RitimKoreografi.ORTA
var _dosya_adi := ""
var _yay: RitimYay
var _geribildirim: Node2D
var _vuruslar := PackedFloat64Array()  # Nabız ve tutma kıvılcımı için vuruş anları.           # Sıradaki hamlenin yaklaşma yayı + dönüş zamanlaması.
var _web_cb: Array = []      # JavaScript geri çağrıları (silinmesinler diye tutulur).
var _web_bekliyor := false   # Şarkı hazır; ses kilidi için ekrana dokunuş bekleniyor.
var _analiz_yolu := ""
var _eski := false
var _bolum_no := 0
var _bolum_sayisi := 0
var _saldiri_adi := ""
var _dokunma := 0            # Ekrandaki parmak sayısı (uzun nota tutma bilgisi).
var _mobil_menu: VBoxContainer
var _dokunma_kontrol := false  # true: ekranın bir tarafına dokunmak kalkanı o yöne çevirir (kaydırma yok).
var _mobil_gecikme: HBoxContainer
var _fare_basili := false    # Fare sol tuşu basılı mı (uzun nota tutma bilgisi).
var _parmaklar := {}         # { indeks: konum } — kıvrık tutma bitince kaydırma sıfırlanır.
var _joystick_referans := Vector2.ZERO
var _joystick_konum := Vector2.ZERO
var _joystick_var := false   # Dokunma/fare basılı mı (joystick açısı için).
var _kivrik_toplam := 0      # Haritadaki kıvrık notalar.
var _kivrik_tuttu := 0
var _kivrik_koptu := 0


func _ready() -> void:
	_etiket = Label.new()
	_etiket.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var katman := CanvasLayer.new()
	katman.layer = 100
	add_child(katman)
	katman.add_child(_etiket)
	_etiket.add_theme_color_override("font_color", Tema.renk("yazi"))
	get_viewport().size_changed.connect(_yerlesim)
	_yerlesim()
	_gecikme_yukle()
	if OS.has_feature("web"):
		_web_kur()
		return
	if OS.has_feature("android"):
		_mobil_kur()
		return
	var yol := ""
	var argumanlar := OS.get_cmdline_user_args()
	var i := 0
	while i < argumanlar.size():
		match argumanlar[i]:
			"--sarki":
				if i + 1 < argumanlar.size():
					yol = argumanlar[i + 1]
					i += 1
			"--analiz":
				if i + 1 < argumanlar.size():
					_analiz_yolu = argumanlar[i + 1]
					i += 1
			"--zorluk":
				if i + 1 < argumanlar.size():
					_zorluk = _zorluk_coz(argumanlar[i + 1])
					i += 1
			"--eski":
				_eski = true
		i += 1
	if yol != "":
		_baslat(yol)
	else:
		_secici = FileDialog.new()
		_secici.access = FileDialog.ACCESS_FILESYSTEM
		_secici.file_mode = FileDialog.FILE_MODE_OPEN_FILE
		_secici.filters = PackedStringArray(["*.mp3, *.ogg, *.wav"])
		_secici.use_native_dialog = true
		_secici.current_dir = ProjectSettings.globalize_path("res://build/ritim/sarkilar")
		_secici.file_selected.connect(_baslat)
		_secici.canceled.connect(func(): _hata("Şarkı seçilmedi."))
		add_child(_secici)
		_secici.popup_centered()
		_etiket.text = "Şarkı seç…"


func _web_kur() -> void:
	_web_cb = [JavaScriptBridge.create_callback(_web_dosya), JavaScriptBridge.create_callback(_web_gecikme)]
	var pencere = JavaScriptBridge.get_interface("window")
	pencere.ritimDosya = _web_cb[0]
	pencere.ritimGecikme = _web_cb[1]
	JavaScriptBridge.eval(WEB_HTML, true)
	_etiket.text = "Üstten şarkıyı seç: Gangnam Style, Despacito, Feel Good Inc × Beat It, Hips Don't Lie ya da Let Me Love You (mp3).\nIska ölüm değil. Ayna kalkanı: çift dokunuş."


func _web_dosya(args: Array) -> void:
	if args.size() < 3:
		return
	if oyun != null or _web_bekliyor:
		_hata("Yeni şarkı için sayfayı yenile.")
		return
	var zorluk := clampi(int(str(args[2])), RitimKoreografi.KOLAY, RitimKoreografi.UZMAN)
	if not _baytlardan_hazirla(str(args[0]), JavaScriptBridge.js_buffer_to_packed_byte_array(args[1]), zorluk):
		return
	_web_bekliyor = true
	_etiket.text = "%s hazır (gecikme %+.0f ms). Başlamak için ekrana dokun." % [_dosya_adi, _gecikme * 1000.0]


# Web ve Android ortak: şarkı baytlarından sesi açar, süresiyle hazır analizi bulur, haritayı kurar.
func _baytlardan_hazirla(ad: String, veri: PackedByteArray, zorluk: int) -> bool:
	_dosya_adi = ad
	_zorluk = zorluk
	var ses := _baytlardan_ses(_dosya_adi, veri)
	if ses == null or ses.get_length() <= 0.0:
		_hata("Dosya açılamadı (mp3, ogg ya da wav olmalı): " + _dosya_adi)
		return false
	var analiz: RitimAnalizi = null
	var en_az := WEB_SURE_PAYI
	for yol in WEB_ANALIZLER:
		var aday := RitimAnalizi.yukle(yol)
		if aday != null and absf(aday.sure - ses.get_length()) <= en_az:
			analiz = aday
			en_az = absf(aday.sure - ses.get_length())
	if analiz == null:
		_hata("Bu şarkının analizi yok (%.0f sn). Şimdilik yalnız Gangnam Style, Despacito, Feel Good Inc × Beat It, Hips Don't Lie ve Let Me Love You." % ses.get_length())
		return false
	bpm = analiz.bpm
	_bolum_sayisi = analiz.bolumler.size()
	harita = RitimKoreografi.olustur(analiz, _zorluk, _dokunma_kontrol)
	_vuruslar = analiz.izgara()
	_ses = ses
	return true


# Android: şarkı listesi (user://sarkilar), zorluk ve gecikme düğmeleri; seçince hemen başlar.
func _mobil_kur() -> void:
	var ekran := get_viewport().get_visible_rect().size
	var kisa := minf(ekran.x, ekran.y)
	var boy := int(kisa * MOBIL_DUGME_ORANI)
	var yazi := int(boy * 0.45)
	var katman := CanvasLayer.new()
	katman.layer = 101
	add_child(katman)
	_mobil_menu = VBoxContainer.new()
	_mobil_menu.position = Vector2(kisa * 0.05, kisa * 0.05)
	_mobil_menu.size = Vector2(ekran.x - kisa * 0.1, ekran.y * 0.7)
	_mobil_menu.add_theme_constant_override("separation", int(boy * 0.25))
	katman.add_child(_mobil_menu)
	var zorluk := OptionButton.new()
	for ad in ["Kolay", "Orta", "Zor", "Uzman"]:
		zorluk.add_item(ad)
	zorluk.select(RitimKoreografi.ORTA)
	zorluk.custom_minimum_size.y = boy
	zorluk.add_theme_font_size_override("font_size", yazi)
	_mobil_menu.add_child(zorluk)
	var kontrol := Button.new()
	kontrol.custom_minimum_size.y = boy
	kontrol.add_theme_font_size_override("font_size", yazi)
	var kontrol_yaz := func(): kontrol.text = "Kontrol: DOKUNMA (ekranın o tarafına dokun)" if _dokunma_kontrol \
		else "Kontrol: KAYDIRMA"
	kontrol_yaz.call()
	kontrol.pressed.connect(func():
		_dokunma_kontrol = not _dokunma_kontrol
		_ayar_kaydet()
		kontrol_yaz.call())
	_mobil_menu.add_child(kontrol)
	var sarkilar := DirAccess.get_files_at(MOBIL_SARKILAR) if DirAccess.dir_exists_absolute(MOBIL_SARKILAR) \
		else PackedStringArray()
	for ad in sarkilar:
		if not (ad.ends_with(".mp3") or ad.ends_with(".ogg") or ad.ends_with(".wav")):
			continue
		var dugme := Button.new()
		dugme.text = ad.get_basename()
		dugme.custom_minimum_size.y = boy
		dugme.add_theme_font_size_override("font_size", yazi)
		dugme.pressed.connect(func(): _mobil_sec(MOBIL_SARKILAR.path_join(ad), ad, zorluk.selected))
		_mobil_menu.add_child(dugme)
	# Gecikme düğmeleri oyun sırasında da kalır (sol üst köşe).
	var gecikme := HBoxContainer.new()  # Sağ altta: sol üstteki oyun göstergesiyle çakışmasın.
	gecikme.position = Vector2(ekran.x - boy * 5.2 - kisa * 0.03, ekran.y - boy * 0.8 - kisa * 0.03)
	gecikme.add_theme_constant_override("separation", int(boy * 0.2))
	for adim in [-1, 1]:
		var g := Button.new()
		g.text = "− gecikme" if adim < 0 else "+ gecikme"
		g.custom_minimum_size = Vector2(boy * 2.4, boy * 0.8)
		g.add_theme_font_size_override("font_size", int(yazi * 0.8))
		g.focus_mode = Control.FOCUS_NONE
		g.pressed.connect(func(): _gecikme_degistir(adim * WEB_GECIKME_ADIMI))
		gecikme.add_child(g)
	gecikme.visible = false
	katman.add_child(gecikme)
	_mobil_gecikme = gecikme
	var surum := FileAccess.get_file_as_string(SURUM_DOSYASI).strip_edges() if FileAccess.file_exists(SURUM_DOSYASI) else ""
	_etiket.text = ("Şarkı seç. Gecikme: %+.0f ms" % (_gecikme * 1000.0)) + ("\n" + surum if surum != "" else "")
	if _mobil_menu.get_child_count() <= 2:
		_hata("Şarkı yok: adb ile %s içine mp3 koy." % ProjectSettings.globalize_path(MOBIL_SARKILAR))


func _mobil_sec(yol: String, ad: String, zorluk: int) -> void:
	var veri := FileAccess.get_file_as_bytes(yol)
	if not _baytlardan_hazirla(ad, veri, zorluk):
		return
	_mobil_menu.visible = false
	_mobil_gecikme.visible = true
	_sarki_kur()


func _web_gecikme(args: Array) -> void:
	var yon := signf(float(args[0])) if args.size() > 0 else 0.0
	_gecikme_degistir(yon * WEB_GECIKME_ADIMI)


func _gecikme_degistir(fark: float) -> void:
	_gecikme = clampf(snappedf(_gecikme + fark, 0.001), -GECIKME_SINIRI, GECIKME_SINIRI)
	_ayar_kaydet()
	_yaz()


func _ayar_kaydet() -> void:
	var ayar := ConfigFile.new()
	ayar.set_value("ritim", "gecikme", _gecikme)
	ayar.set_value("ritim", "dokunma", _dokunma_kontrol)
	ayar.save(AYAR_DOSYASI)


func _gecikme_yukle() -> void:
	var ayar := ConfigFile.new()
	if ayar.load(AYAR_DOSYASI) == OK:
		_gecikme = clampf(float(ayar.get_value("ritim", "gecikme", 0.0)), -GECIKME_SINIRI, GECIKME_SINIRI)
		_dokunma_kontrol = bool(ayar.get_value("ritim", "dokunma", OS.has_feature("android")))
	else:
		_dokunma_kontrol = OS.has_feature("android")


static func _baytlardan_ses(ad: String, veri: PackedByteArray) -> AudioStream:
	if veri.is_empty():
		return null
	match ad.get_extension().to_lower():
		"mp3":
			var mp3 := AudioStreamMP3.new()
			mp3.data = veri
			return mp3
		"ogg":
			return AudioStreamOggVorbis.load_from_buffer(veri)
		"wav":
			return AudioStreamWAV.load_from_buffer(veri)
	return null


# Joystick açısı: basma noktasından `konum`a vektörün açısı (radyan). Eşiğin altındaysa NAN.
# Godot ekran açısı sağ 0, aşağı +PI/2: `Yon.aci` ile aynı düzlem (YUKARI -PI/2, SAG 0…).
static func joystick_acisi(referans: Vector2, konum: Vector2, esik: float) -> float:
	var fark := konum - referans
	if fark.length() < esik:
		return NAN
	return fark.angle()


func _zorluk_coz(ad: String) -> int:
	match ad.to_lower():
		"kolay":
			return RitimKoreografi.KOLAY
		"zor":
			return RitimKoreografi.ZOR
		"uzman":
			return RitimKoreografi.UZMAN
	return RitimKoreografi.ORTA


func _yerlesim() -> void:
	if _etiket == null:
		return
	var ekran := get_viewport().get_visible_rect().size
	var kisa := minf(ekran.x, ekran.y)
	var boy := int(maxf(kisa * YAZI_BOYU_ORANI, 10.0))
	_etiket.add_theme_font_size_override("font_size", boy)
	_etiket.position = Vector2(kisa * 0.02, ekran.y - boy * 4.4)
	_etiket.size = Vector2(ekran.x - kisa * 0.04, boy * 4.2)


func _hata(mesaj: String) -> void:
	_etiket.text = "HATA: " + mesaj
	print("[ritim] HATA: ", mesaj)


# Şarkı adından analiz dosyasını bulur (--analiz verilmişse o).
func _bul_analiz(yol: String) -> String:
	if _analiz_yolu != "" and FileAccess.file_exists(_analiz_yolu):
		return _analiz_yolu
	var aday := "%s/%s%s" % [ANALIZ_KLASORU, yol.get_file().get_basename(), ANALIZ_EKI]
	return aday if FileAccess.file_exists(aday) else ""


# Şarkıyı işler: analiz varsa koreografi haritası, yoksa tek satır uyarı.
func _baslat(yol: String) -> void:
	_dosya_adi = yol.get_file()
	_etiket.text = "Çözümleniyor… " + _dosya_adi
	await get_tree().process_frame
	if _eski:
		_baslat_eski(yol)
		return
	var analiz_dosyasi := _bul_analiz(yol)
	if analiz_dosyasi == "":
		_hata("Analiz yok: önce `ritim_dene.bat` ile aç (Python analizi otomatik çalışır)")
		return
	_baslat_analiz(yol, analiz_dosyasi)


func _baslat_analiz(yol: String, analiz_dosyasi: String) -> void:
	var t0 := Time.get_ticks_msec()
	var ses := VurusBulucu.dosya_yukle(yol)
	if ses == null:
		_hata("Dosya açılamadı: " + _dosya_adi)
		return
	var analiz := RitimAnalizi.yukle(analiz_dosyasi)
	if analiz == null:
		_hata("Analiz okunamadı: " + RitimAnalizi.son_hata)
		return
	bpm = analiz.bpm
	harita = RitimKoreografi.olustur(analiz, _zorluk, _dokunma_kontrol)
	_vuruslar = analiz.izgara()
	var t1 := Time.get_ticks_msec()
	if harita.is_empty():
		_hata("Harita boş: " + _dosya_adi)
		return
	_bolum_sayisi = analiz.bolumler.size()
	var ok_sayisi := 0
	var uzun_sayisi := 0
	var kivrik_sayisi := 0
	var kivrik_90 := 0
	var kivrik_180 := 0
	var ornekler: Array[String] = []
	for olay in harita:
		if str(olay["tur"]) != "ok":
			continue
		ok_sayisi += 1
		if float(olay.get("bitis", 0.0)) > 0.0:
			uzun_sayisi += 1
		var kivrim := float(olay.get("kivrim", 0.0))
		if absf(kivrim) > 0.0001:
			kivrik_sayisi += 1
			if absf(absf(kivrim) - PI) <= 0.001:
				kivrik_180 += 1
			else:
				kivrik_90 += 1
			if ornekler.size() < 5:
				ornekler.append("%.2f(%d→%d,%d°)" % [
					float(olay["zaman"]), int(olay["yon"]), int(olay.get("bitis_yon", olay["yon"])),
					int(round(rad_to_deg(kivrim)))])
	print("[ritim] %s | ses %.1f sn | %.0f ms | bölüm %d | vurgu %d | uzun %d/%d | harita %d ok (zorluk %d) | kıvrık %d (90: %d, 180: %d)" % [
		_dosya_adi, ses.get_length(), t1 - t0, analiz.bolumler.size(), analiz.vurgular.size(),
		uzun_sayisi, analiz.uzunlar.size(), ok_sayisi, _zorluk,
		kivrik_sayisi, kivrik_90, kivrik_180])
	if not ornekler.is_empty():
		print("[ritim] kıvrık örnek: " + " ".join(ornekler))
	_ses = ses
	_sarki_kur()


# İlk denemedeki yol: VurusBulucu → RitimHaritasi (yalnız --eski).
func _baslat_eski(yol: String) -> void:
	_dosya_adi = yol.get_file()
	_etiket.text = "Çözümleniyor… " + _dosya_adi
	await get_tree().process_frame
	var t0 := Time.get_ticks_msec()
	var ses := VurusBulucu.dosya_yukle(yol)
	if ses == null:
		_hata("Dosya açılamadı: " + _dosya_adi)
		return
	var cozum := VurusBulucu.pcm_coz(ses)
	var ornekler: PackedFloat32Array = cozum["ornekler"]
	if ornekler.is_empty():
		_hata("Ses çözülemedi: " + _dosya_adi)
		return
	var t1 := Time.get_ticks_msec()
	var vuruslar := VurusBulucu.vuruslari_bul(ornekler, int(cozum["hiz"]))
	var t2 := Time.get_ticks_msec()
	if vuruslar.is_empty():
		_hata("Vuruş bulunamadı (sessiz dosya?): " + _dosya_adi)
		return
	var tempo := VurusBulucu.tempo_bul(vuruslar)
	bpm = float(tempo["bpm"])
	var izgara := VurusBulucu.izgara_uygula(vuruslar, tempo)
	print("[ritim] tempo güveni %.2f (ızgara %s)" % [float(tempo["guven"]), "açık" if float(tempo["guven"]) >= VurusBulucu.IZGARA_GUVEN else "kapalı"])
	harita = RitimHaritasi.olustur(izgara, _zorluk)
	var t3 := Time.get_ticks_msec()
	if harita.is_empty():
		_hata("Harita boş: " + _dosya_adi)
		return
	_bolum_sayisi = 0
	print("[ritim] %s | ses %.1f sn | çözme %d ms (%d örnek) | vuruş %d ms (%d vuruş) | tempo+harita %d ms (%d ok, BPM %.1f)" % [
		_dosya_adi, ses.get_length(), t1 - t0, ornekler.size(), t2 - t1, vuruslar.size(),
		t3 - t2, harita.size(), bpm])
	_ses = ses
	_sarki_kur()


func _sarki_kur() -> void:
	oyun = load("res://sahneler/oyun.tscn").instantiate()
	add_child(oyun)
	await get_tree().process_frame
	oyun.deneme_olumsuz = true
	oyun.deneme_iskalandi.connect(func(): _isiklanan += 1)
	oyun.bolumu_baslat("YAGMUR", 0)
	# Vuruş anı = okun kalkana değdiği an (blok sesi müzikle aynı anda): uçuşun kalkana kadarki kısmı.
	akis = RitimAkisi.new(harita, _simdiki_saat, func() -> float:
		return oyun.uretici.varis_suresi * (1.0 - Arena.KALKAN_VARIS_ORANI))
	akis.oksuz = OKSUZ
	akis.ayna_hakki_geldi.connect(_ayna_hakki)
	akis.bolum_basladi.connect(_bolum_basladi)
	oyun.uretici.baslat(akis)
	_yay = RitimYay.new()
	add_child(_yay)
	_yay.kur(oyun, harita, _simdiki_saat, bpm, _basili_getir, _joystick_aci_getir)
	_yay.dokunma_modu = _dokunma_kontrol
	if _dokunma_kontrol:
		oyun.set_process_unhandled_input(false)  # Kaydırma ve çift dokunuş (ayna) kapalı; girdi `_unhandled_input`ta.
	_yay.kivrik_tutma_basladi.connect(_kivrik_basladi)
	_yay.kivrik_tutma_bitti.connect(_kivrik_bitti)
	_geribildirim = preload("res://deneme/ritim/ritim_geribildirim.gd").new()
	add_child(_geribildirim)
	_geribildirim.kur(oyun, _yay, _simdiki_saat, _vuruslar)
	oyun.uretici.ok_dogdu.connect(func(_ok): _gonderilen += 1)
	Ses.pad_sustur(0.1)  # Oyun müziği şarkıyla çakışmasın.
	_calar = AudioStreamPlayer.new()
	_calar.stream = _ses
	_calar.finished.connect(_sarki_bitti)
	add_child(_calar)
	_saat = -ON_BOSLUK
	_caliyor = false
	_bitti = false
	_gonderilen = 0
	_isiklanan = 0
	_tik_sira = 0
	_bolum_no = 0
	_saldiri_adi = ""
	_kivrik_toplam = 0
	_kivrik_tuttu = 0
	_kivrik_koptu = 0
	for olay in harita:
		if str(olay.get("tur", "")) == "ok" and absf(float(olay.get("kivrim", 0.0))) > 0.0001:
			_kivrik_toplam += 1
	_yaz()


func _ayna_hakki() -> void:
	if oyun != null:
		oyun.cifte.hak_ver()
		print("[ritim] ayna hakkı verildi")


func _bolum_basladi(no: int, saldiri: String) -> void:
	_bolum_no = no
	_saldiri_adi = saldiri
	print("[ritim] bölüm %d/%d: %s" % [no + 1, _bolum_sayisi, saldiri])


func _simdiki_saat() -> float:
	return _saat


# Ses saati: çalan konum + son karıştırmadan beri geçen - çıkış gecikmesi + kullanıcı ayarı.
# Saat geri gitmez (duraklat/devam sırasında sıçramasın).
func _saati_guncelle() -> void:
	var yeni := _calar.get_playback_position() + AudioServer.get_time_since_last_mix() \
		- AudioServer.get_output_latency() + _gecikme
	_saat = maxf(_saat, yeni)


func _process(delta: float) -> void:
	_olcum(delta)
	if oyun == null or not oyun.is_node_ready() or _bitti or _calar == null:
		return
	if oyun.durum != Durum.OYUN:
		if _calar.playing and not _calar.stream_paused:
			_calar.stream_paused = true
		return
	if _calar.stream_paused:
		_calar.stream_paused = false
	_kivrik_kalkani_ilerlet()
	if not _caliyor:
		_saat += delta  # Öndeki boşluk: şarkı başlamadan oklar yola çıkar.
		if _saat >= 0.0:
			_caliyor = true
			_saat = 0.0
			_calar.play()
		return
	_saati_guncelle()
	_tik_ilerle()
	_sayac += delta
	if _sayac >= SAYAC_ARALIGI:
		_sayac = 0.0
		_yaz()


# Hata ayıklama (donma araştırması): uzun kareleri ve her 5 sn'de nesne/çizim sayılarını logcat'e yazar.
const OLCUM_UZUN_KARE := 0.05
const OLCUM_ARALIGI := 5.0
var _olcum_sure := 0.0
var _olcum_kare := 0
var _olcum_en_uzun := 0.0


func _olcum(delta: float) -> void:
	_olcum_sure += delta
	_olcum_kare += 1
	_olcum_en_uzun = maxf(_olcum_en_uzun, delta)
	if delta >= OLCUM_UZUN_KARE:
		print("[olcum] UZUN KARE %d ms saat=%.2f surec=%.1f ms fizik=%.1f ms cizim=%d" % [
			int(delta * 1000.0), _saat, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
			Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))])
	if _olcum_sure >= OLCUM_ARALIGI:
		var kivilcim := -1
		var halka := -1
		if oyun != null and oyun.efektler != null:
			kivilcim = oyun.efektler.kivilcimlar.size()
			halka = oyun.efektler.halkalar.size()
		print("[olcum] fps=%.0f en_uzun=%d ms nesne=%d dugum=%d cizim=%d kivilcim=%d halka=%d bellek=%.0f MB saat=%.1f" % [
			_olcum_kare / _olcum_sure, int(_olcum_en_uzun * 1000.0),
			int(Performance.get_monitor(Performance.OBJECT_COUNT)),
			int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			kivilcim, halka, Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, _saat])
		_olcum_sure = 0.0
		_olcum_kare = 0
		_olcum_en_uzun = 0.0


# Hata ayıklama: şarkı saatiyle ok varışlarına tık sesi.
func _tik_ilerle() -> void:
	if not _tikler:
		return
	while _tik_sira < harita.size():
		var olay: Dictionary = harita[_tik_sira]
		if str(olay["tur"]) != "ok":
			_tik_sira += 1
			continue
		if float(olay["zaman"]) > _saat:
			break
		if _saat - float(olay["zaman"]) <= TIK_SOGUMA:
			Ses.cal("tik")
		_tik_sira += 1


func _yaz() -> void:
	if _etiket == null:
		return
	var toplam := maxi(_gonderilen, 1)
	var isabet := maxi(_gonderilen - _isiklanan, 0)
	var bolum := ("bölüm %d/%d · %s" % [_bolum_no + 1, _bolum_sayisi, _saldiri_adi]) if _bolum_sayisi > 0 else "eski harita"
	var zamanlama := ""
	if _yay != null:
		var s: Dictionary = _yay.sayilar
		var zamanlama_sayisi := int(s[RitimYay.MUKEMMEL]) + int(s[RitimYay.IYI]) + int(s[RitimYay.ERKEN]) \
			+ int(s[RitimYay.GEC]) + int(s[RitimYay.ISKA])
		var vurulan := int(s[RitimYay.MUKEMMEL]) + int(s[RitimYay.IYI]) + int(s[RitimYay.ERKEN])
		zamanlama = "\nmükemmel %d · iyi %d · erken %d · geç %d · ıska %d · tuttu %d · koptu %d · isabet %%%.0f" % [
			s[RitimYay.MUKEMMEL], s[RitimYay.IYI], s[RitimYay.ERKEN], s[RitimYay.GEC], s[RitimYay.ISKA],
			s[RitimYay.TUTTU], s[RitimYay.KOPTU],
			100.0 * float(vurulan) / float(maxi(zamanlama_sayisi, 1))]
	var ok_bilgisi := "" if OKSUZ else " · ok %d · ıska %d · isabet %%%.0f" % [
		_gonderilen, _isiklanan, 100.0 * float(isabet) / float(toplam)]
	var kivrik := ""
	if _kivrik_toplam > 0:
		kivrik = " · kıvrık %d/%d (koptu %d)" % [_kivrik_tuttu, _kivrik_toplam, _kivrik_koptu]
	_etiket.text = "ritim · %s\n%s%s · BPM %.1f · gecikme %+.0f ms · tık %s%s%s" % [
		_dosya_adi, bolum, ok_bilgisi, bpm, _gecikme * 1000.0, "açık" if _tikler else "kapalı",
		kivrik, zamanlama]


func _sarki_bitti() -> void:
	if _bitti:
		return
	_bitti = true
	var isabet := maxi(_gonderilen - _isiklanan, 0)
	var oran := 100.0 * float(isabet) / float(maxi(_gonderilen, 1))
	print("[ritim] BİTTİ: %d ok, %d ıskalama, isabet %%%.1f, BPM %.1f" % [_gonderilen, _isiklanan, oran, bpm])
	_etiket.text = "bitti · %s\nok %d · ıska %d · isabet %%%.1f · BPM %.1f" % [
		_dosya_adi, _gonderilen, _isiklanan, oran, bpm]


# Uzun nota tutma bilgisi: o yönde girdi basılı mı?
# Klavyede `oyun.gd`deki TUS_YONLERI eşlemesinin o yöndeki tuşlarından biri, ekranda en az bir
# parmak ya da fare sol tuşu "basılı" sayılır (plan: A aşaması düz tutma).
func _basili_getir(yon: int) -> bool:
	if _dokunma > 0 or _fare_basili:
		return true
	if oyun == null:
		return false
	var betik: Script = oyun.get_script()
	if betik == null:
		return false
	var tuslar: Dictionary = betik.get_script_constant_map().get("TUS_YONLERI", {})
	for tus in tuslar:
		if int(tuslar[tus]) == yon \
				and (Input.is_physical_key_pressed(int(tus)) or Input.is_key_pressed(int(tus))):
			return true
	return false


# Joystick açısı: dokunma/fare varsa basma noktasından vektörün açısı, yoksa NAN (klavye).
func _joystick_aci_getir() -> float:
	if not _joystick_var or oyun == null or oyun.arena == null:
		return NAN
	if _dokunma_kontrol:  # Dokunma modunda parmak doğrudan kalkanın bakacağı yeri gösterir (merkeze göre).
		return joystick_acisi(oyun.arena.merkez, _joystick_konum, DOKUNUS_OLU_ORAN * oyun.arena.kisa_kenar)
	return joystick_acisi(_joystick_referans, _joystick_konum, JOYSTICK_ESIK_ORANI * oyun.arena.kisa_kenar)


# Kıvrık tutma başladı: oyunun kaydırma girdisini kapat (yoksa yön değişir → anında KOPTU).
func _kivrik_basladi() -> void:
	if oyun == null:
		return
	oyun.set_process_input(false)
	oyun.set_process_unhandled_input(false)


# Kıvrık tutma bitti: oyunun girdisini aç, kalkanı bitiş yönüne oturt, her parmağın
# kaydırma referansını şimdiki konuma çek (eski sürükleme yanlış yön üretmesin).
func _kivrik_bitti(bitis_yon: int, sonuc: String) -> void:
	if sonuc == RitimYay.TUTTU:
		_kivrik_tuttu += 1
	elif sonuc == RitimYay.KOPTU:
		_kivrik_koptu += 1
	if oyun == null:
		return
	oyun.set_process_input(true)
	oyun.set_process_unhandled_input(not _dokunma_kontrol)
	oyun.kalkan.cevir(bitis_yon)
	for indeks in _parmaklar:
		var konum: Vector2 = _parmaklar[indeks]
		oyun.kaydirma.basla(int(indeks), konum)
	_yaz()


# Tutma sırasında kalkan görüntüsünü serbest açıya koy: dokunmada joystick açısı,
# klavyede yolun şimdiki açısı. Dönüş animasyonu araya girmesin diye `_donus_*` alanları
# da aynı açıya çekilir.
func _kivrik_kalkani_ilerlet() -> void:
	if _yay == null or oyun == null or oyun.arena == null:
		return
	if _yay.tutulan_yon() < 0 or absf(_yay.tutulan_kivrim()) <= 0.0001:
		return
	var aci := _joystick_aci_getir()
	if is_nan(aci):
		aci = _yay.tutulan_aci()
	if is_nan(aci):
		return
	var kalkan: Node = oyun.kalkan
	kalkan.gorunen_aci = aci
	kalkan._donus_bas = aci
	kalkan._donus_hedef = aci
	kalkan._donus_gecen = KALKAN_DONUS_ATLA
	kalkan.queue_redraw()


# Dokunma/fare basılılığını say (uzun nota tutma) ve joystick referansını güncelle.
# Fare olayları dokunuştan da gelebilir (Android'de fare öykünmesi); ikisi ayrı sayılır.
func _girdi_say(olay: InputEvent) -> void:
	if olay is InputEventScreenTouch:
		if olay.pressed:
			_dokunma += 1
			_parmaklar[olay.index] = olay.position
			_joystick_referans = olay.position
			_joystick_konum = olay.position
			_joystick_var = true
		else:
			_dokunma = maxi(_dokunma - 1, 0)
			_parmaklar.erase(olay.index)
			if _parmaklar.is_empty() and not _fare_basili:
				_joystick_var = false
	elif olay is InputEventScreenDrag:
		_parmaklar[olay.index] = olay.position
		_joystick_konum = olay.position
	elif olay is InputEventMouseButton and olay.button_index == MOUSE_BUTTON_LEFT:
		_fare_basili = olay.pressed
		if olay.pressed:
			_joystick_referans = olay.position
			_joystick_konum = olay.position
			_joystick_var = true
		elif _parmaklar.is_empty():
			_joystick_var = false
	elif olay is InputEventMouseMotion and _fare_basili:
		_joystick_konum = olay.position


# Dokunma modu: ekranın merkeze göre hangi tarafına dokunulduysa kalkan o yöne döner ve hamle
# o an yargılanır (aynı yöne yeniden dokunmak da sayılır). Düğmeler olayı önce yakalar.
func _unhandled_input(olay: InputEvent) -> void:
	if not _dokunma_kontrol or oyun == null or _yay == null or oyun.arena == null:
		return
	if olay is InputEventScreenTouch and olay.pressed:
		_dokun(olay.position)
	elif olay is InputEventMouseButton and olay.pressed and olay.button_index == MOUSE_BUTTON_LEFT \
			and olay.device != InputEvent.DEVICE_ID_EMULATION:
		_dokun(olay.position)
	elif olay is InputEventKey and olay.pressed and not olay.echo:
		if olay.keycode == KEY_ESCAPE:
			oyun.duraklat()
			return
		var tuslar: Dictionary = oyun.get_script().get_script_constant_map().get("TUS_YONLERI", {})
		if tuslar.has(olay.keycode):
			_dokun_yon(int(tuslar[olay.keycode]))


func _dokun(konum: Vector2) -> void:
	var fark: Vector2 = konum - oyun.arena.merkez
	if fark.length() < DOKUNUS_OLU_ORAN * oyun.arena.kisa_kenar:
		return
	_dokun_yon(Yon.vektorden(fark))


func _dokun_yon(yon: int) -> void:
	if yon == Yon.YOK:
		return
	if _yay.tutulan_yon() >= 0 and absf(_yay.tutulan_kivrim()) > 0.0001:
		return  # Kıvrık tutmada kalkanı parmağın açısı sürer.
	oyun.kalkan.cevir(yon)
	_yay.dokunus(yon, _simdiki_saat())


func _input(olay: InputEvent) -> void:
	_girdi_say(olay)
	if _web_bekliyor and (olay is InputEventScreenTouch or olay is InputEventMouseButton) and olay.pressed:
		_web_bekliyor = false  # Dokunuş tarayıcının ses kilidini de açar.
		JavaScriptBridge.eval(WEB_GIZLE)
		get_viewport().set_input_as_handled()
		_sarki_kur()
		return
	if not (olay is InputEventKey) or not olay.pressed or olay.echo:
		return
	# Türkçe klavyede "+" ayrı tuş değil (Shift+4): karakterine de bakılır.
	if olay.unicode == "+".unicode_at(0):
		_gecikme_degistir(GECIKME_ADIMI)
		return
	match olay.keycode:
		KEY_T:
			_tikler = not _tikler
			_yaz()
		KEY_EQUAL, KEY_KP_ADD, KEY_PLUS:
			_gecikme_degistir(GECIKME_ADIMI)
		KEY_MINUS, KEY_KP_SUBTRACT:
			_gecikme_degistir(-GECIKME_ADIMI)
