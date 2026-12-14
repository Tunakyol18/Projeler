# Mağaza Eşyaları + Ayna Yalnız Kıskaç'ta — Uygulama Planı

> Uygulayıcı: DeepSeek. Görevleri SIRAYLA yap, her görevde önce test (kırmızı), sonra kod (yeşil).

**Hedef:** Mağaza'da satın alınan 3 tek oyunluk eşya (Kalkan savurması, Hızlı başlangıç, Mavi ok şansı ×2);
ayna kalkanı yalnızca Kıskaç'ta; sol alttaki yetenek ikonları kalkar.

**Tasarım:** [docs/superpowers/specs/2026-12-12-magaza-esyalari-design.md](../specs/2026-12-12-magaza-esyalari-design.md)
— önce onu oku. Tüm sayılar ve kararlar orada; bu plan onları koda bağlar.

**Teknoloji:** Godot 4.7 GDScript, `_draw()` ile çizim, testler `testler/calistir.gd`.

## Genel kurallar (CLAUDE.md'den, her görev için geçerli)
- Sabit piksel YOK: tüm ölçüler `Yerlesim.ui_taban(ekran)` (kısa kenar × ölçek) çarpanı.
- Renkler yalnızca `Tema.renk(...)`. Ekrandaki her metin `tr()` + `ceviri/metinler.csv` (keys,en,tr). CSV sonrası `--import`.
- Görseller kodla çizilir; PNG yok. Çarpışma mesafe + yönle, fizik yok.
- Oyun ayarı sayıları tek yerde: `scriptler/esyalar.gd`.
- Türkçe ad ve yorum. Git commit YAPMA.

## UI KURALLARI — bu projede daha önce yapılan hatalar, TEKRARLANMAYACAK
Kullanıcı bu hataları gördü ve "aynı hataları görmeyeceğim" dedi. Her kuralın bir testi var (Task 3 ve 4'te).
1. **Geri düğmesi sağ altta**, Mağaza ölçüleriyle (`GERI_EN_YATAY/GERI_EN_DIKEY/GERI_BOY`). Mağaza'nın mevcut
   Geri düğmesine dokunma.
2. **Dokunulan her düğme en az `0.085 × taban` boyunda, en az `0.20 × taban` eninde.** Oyun içi eşya düğmeleri
   daha büyük: en az `0.11 × taban` boy, `0.30 × taban` en. Yazı en az `0.028 × taban`.
3. **Kaydırma ham dokunuşla (`DikeyKaydirma`)**; düğme içeren çıplak `ScrollContainer` sürüklemesine güvenme.
   Örnek: `arayuz/gorevler_ekrani.gd` `_input` / `_process` / `_odul_bul`.
4. **Yüksekliği hesaplanan bir kutunun içinde autowrap'lı Label YOK** (autowrap en küçük boyu şişirip düğmeyi
   ekran dışına itti). Gerekirse `OVERRUN_TRIM_ELLIPSIS` + `clip_text`.
5. **Ödül/fiyat yazısı tek başına "+8" olmaz**: mavi ok ikonu ile gösterilir (`OdulRozeti` ya da Mağaza'nın
   skin kartı fiyat çizimi). Kilit simgesi kullanma.
6. **Her yeni denetimin yerleşimi üç ekranda test edilir:** 800×1280 (dikey tablet), 1280×800 (yatay),
   720×1600 (telefon). Denetim (a) ekranın içinde, (b) HUD skor kutusuyla (`Yerlesim.hud(ekran)["kutu"]`) ve
   duraklat düğmesiyle (`Yerlesim.hud(ekran)["duraklat"]`, yoksa hud.duraklat_butonu rect'i) kesişmez,
   (c) arena çemberinin dış karesiyle kesişmez, (d) yazısı kırpılmaz.
7. **Oyun içi düğmeye dokunuş oyuna sızmaz:** düğmeye dokunmak kalkanı döndürmez, çift dokunuş sayılmaz, savurma
   ya da ayna açmaz. (Oyun `_unhandled_input`'ta ham `InputEventScreenTouch` okur; Button'un fare emülasyonu bunu
   DURDURMAZ.) Çözüm Task 4'te.

## Dokunma listesi (DEĞİŞTİRME)
`BolumTablolari.DEVAM_BEDELLERI` (1,1,1,2,2,2,3,3,4), görev/başarım mantığı ve ödülleri (`gorevler.gd`),
Görevler ekranı ve duraklatma yerleşimi, Bölümler zorluğu.

## Review Focus (testsiz kalabilecek, en olası hatalar — her biri bir testle sabitlendi)
1. Başlangıç penceresinde iki düğmeye hızlı art arda dokunmak çift dokunuş sayılıp savurmayı tetikler → Task 4 testi.
2. Hızlı başlangıç sonrası hız oku/ses 1. kademede kalır → Task 4 testi.
3. Duraklatma/devam ya da ölüm sonrası "Devam" ile savurma ikinci kez kullanılır → Task 5 testi.
4. Kıskaç bitince kullanılmamış ayna hakkı kalır, Kıskaç dışında çift dokunuş ayna açar → Task 1 testi.
5. Mağaza'da 5 sekme dikeyde sığmaz, yazı okunmaz → Task 3 testi.

---

### Task 1: Ayna kalkanı yalnız Kıskaç'ta, yetenek ikonları kalkar

**Dosyalar:** `scriptler/cifte_kalkan.gd`, `scriptler/saldiri_akisi.gd`, `scriptler/oyun.gd`, `arayuz/hud.gd`,
`arayuz/hud.tscn`; sil: `arayuz/yetenek_gostergesi.gd(.uid)`, `testler/test_yetenek_gostergesi.gd(.uid)`;
testler: `testler/test_cifte_kalkan.gd` (yoksa oluştur), `test_akis.gd`, `test_mavi_ok.gd`, `test_hayalet_akis.gd`,
`duman_oyun.gd`, `duman_durum.gd`.

**Arayüzler:**
- `CifteKalkan`: `AYNA_BLOK`, `ayna_sayac`, `KAZANC_AYNA` kalkar. `blok_kaydet(kademe) -> int` yalnızca halka
  sayar (`KAZANC_HALKA`). `hak_ver()`, `ac()`, `hakki_kullan()` (halka) aynen kalır. Yeni: `hak_sil() -> void`
  (açık değilse `hak_var = false`).
- `SaldiriAkisi`: ana oyunda Kıskaç her zaman seçilebilir: `Saldiri.sec(t, aktif_ad, _rng, true)`.
  Kıskaç kartı başlarken `_ayna.hak_ver()`; Kıskaç bitince (`aktif_ad` KISKAC'tan başka bir şeye ya da boşa
  döndüğünde) `_ayna.hak_sil()`. `ayna_durumu` içindeki BEKLE dalı ölü kalırsa sil.
- `oyun.gd`: `_yetenekleri_guncelle`, `hud.yetenekleri_goster`, `hud.yetenek_vurgusu` çağrıları ve HUD'daki
  `YetenekGostergesi` düğümü silinir. Halka çizimi (`_halkayi_goster`, `arena_cizim.halka_*`) kalır.
  `Yerlesim.hud()` sözlüğündeki `"yetenek"` alanı da kalkar (kullanan testleri güncelle).
- `oyun.kiskac_aktif() -> bool`: ana oyunda `uretici.akis.aktif_ad == "KISKAC"`, bölümde `bolum_adi == "KISKAC"`.
- Bölüm Kıskaç'ı `uretici.hak_verildi` ile hak almaya devam eder; öğretici (`hayalet_gosterim.gd:111`) aynen.
- `ACIKLAMA_KISKAC` metni zaten doğru ("çift dokun; ayna kalkanı arkanı korur"); "30 blok" geçen başka metin
  varsa (tr+en) düzelt.

- [ ] **Adım 1 — testler:** `test_cifte_kalkan.gd`:
  - `test_blok_ayna_hakki_vermez`: `CifteKalkan.new()`, 100 kez `blok_kaydet(1)` → `hak_var == false`; `halka_var == true`.
  - `test_hak_sil`: `hak_ver()` → `hak_sil()` → `hak_var == false`; `hak_ver(); ac(); hak_sil()` → `acik == true` (açık ayna silinmez).
  - `test_akis_kiskac_ayna_hakki` (test_akis'e): ayna bağlı akışa `saldiri_kur(KISKAC tanımı)` → `_ayna.hak_var == true`;
    akış Kıskaç bitene kadar ilerletilince `hak_var == false`.
  - `test_kiskac_haksiz_secilebilir`: `hak_var == false` iken serbest akış yeterince ilerletilince Kıskaç seçilebiliyor
    (sabit tohumla en az bir kez `aktif_ad == "KISKAC"`).
  - Duman (`duman_durum.gd`): ana oyunda Kıskaç DIŞINDA `sahne.cifte_kalkan_ac()` → `sahne.cifte.acik == false`.
- [ ] **Adım 2:** kırmızıyı gör. **Adım 3:** kodu yaz. **Adım 4:** ilgili testler + tam koşu `TUMU GECTI`, iki duman.
  `cifte`/`YetenekGostergesi` kullanan eski test iddialarını yalnızca bu davranış değişikliği için güncelle; listele.

### Task 2: Eşya verisi ve kayıt

**Dosyalar:** oluştur `scriptler/esyalar.gd`; değiştir `autoload/kayit.gd`, `ceviri/metinler.csv`;
test `testler/test_esyalar.gd`, `testler/test_kayit.gd`.

**Arayüzler (sonraki görevler bunları kullanır):**
```gdscript
class_name Esyalar
const SAVURMA := "SAVURMA"
const HIZLI := "HIZLI"
const MAVI_SANS := "MAVI_SANS"
const LISTE: Array = [   # sıra = Mağaza ve oyun içi düğme sırası
	{"id": "HIZLI", "fiyat": 3, "ikon": "hizli", "baslangic": true},
	{"id": "MAVI_SANS", "fiyat": 5, "ikon": "mavi_sans", "baslangic": true},
	{"id": "SAVURMA", "fiyat": 6, "ikon": "savurma", "baslangic": false},
]
const AZAMI_STOK := 9
const OYUN_BASI_AZAMI := 2
const BASLANGIC_PENCERESI := 4.0     # sn
const HIZLI_BASLANGIC_SURESI := 40.0 # oyun saniyesi (2. hız kademesi)
const MAVI_SANS_CARPANI := 2.0
const SAVURMA_SURESI := 1.2          # sn: kalkan yarıçapından arena kenarına
static func bul(id: String) -> Dictionary
static func ceviri_ad(id: String) -> String        # "ESYA_" + id
static func ceviri_aciklama(id: String) -> String  # "ESYA_" + id + "_ACIKLAMA"
static func baslangic_idleri() -> Array[String]    # LISTE sırasıyla "baslangic": true olanlar
```
- `Kayit`: `var esya_stok: Dictionary` (id → int, kayda yazılır/okunur, bozuk değer 0 sayılır);
  `func esya_sayisi(id) -> int`; `func esya_al(id) -> bool` (bakiye ≥ fiyat ve stok < AZAMI_STOK ise fiyatı
  düşer, stok +1, kaydeder); `func esya_harca(id) -> bool` (stok > 0 ise −1, kaydeder).
- CSV (tr / en): `ESYALAR_SEKME` Eşyalar / Items; `ESYA_HIZLI` Hızlı Başlangıç / Head Start;
  `ESYA_HIZLI_ACIKLAMA` "Oyuna 2. hız kademesinden başla." / "Start the run at speed level 2.";
  `ESYA_MAVI_SANS` Mavi Ok Şansı ×2 / Blue Arrow Chance ×2; `ESYA_MAVI_SANS_ACIKLAMA`
  "Bu oyunda mavi ok iki kat sık gelir." / "Blue arrows come twice as often this run.";
  `ESYA_SAVURMA` Kalkan Savurması / Shield Burst; `ESYA_SAVURMA_ACIKLAMA`
  "Çift dokun: kalkanlar diğer 3 yöne savrulur, okları siler." / "Double-tap: shields burst to the other 3 sides and clear arrows.";
  `ESYA_STOK` "x%d" / "x%d"; `ESYA_BASILI_TUT` (Mağaza'daki mevcut "basılı tut" anahtarı varsa onu kullan).

- [ ] Testler: `test_esyalar.gd` → `bul("SAVURMA")["fiyat"] == 6`, `baslangic_idleri() == ["HIZLI","MAVI_SANS"]`,
  her id için `tr(ceviri_ad(id)) != ceviri_ad(id)` (çeviri var). `test_kayit.gd` → mavi_ok=5 iken `esya_al("SAVURMA")`
  false ve bakiye 5; mavi_ok=10 → true, bakiye 4, stok 1; stok 9 iken `esya_al` false; `esya_harca` 1→0 true, 0'da false;
  kaydet/yükle sonrası stok korunur.
- [ ] Kırmızı → kod → yeşil, tam koşu.

### Task 3: Mağaza'da "Eşyalar" sekmesi

**Dosyalar:** `arayuz/skinler_ekrani.gd`, `arayuz/ikon_cizim.gd`; test `testler/test_skinler_ekrani.gd`
(mevcut Mağaza testi hangi dosyadaysa oraya).

- `SEKMELER` sonuna `"esya"`; sekme yazısı `tr("ESYALAR_SEKME")`. Kartlar `Esyalar.LISTE` sırasıyla.
- Kart: üstte kodla çizilmiş ikon (`IkonCizim.ciz(..., "hizli" | "mavi_sans" | "savurma", ...)` — yeni üç ikon:
  hizli = ileri bakan çift ok/şimşek, mavi_sans = `MaviOkCizim.ikon_ciz` + küçük "×2", savurma = üç küçük kalkan
  yayı dışa açılan), ad, tek satır açıklama (autowrap yok, gerekirse küçük yazı/trim), fiyat (skin kartlarının
  fiyat çizimiyle aynı: sayı + mavi ok), sağ üst köşede stok `ESYA_STOK` ("x2"; 0 ise gösterme).
- Satın alma: skin kartlarıyla AYNI basılı tutma yolu (`dokunus_basladi/tutma_ilerle/dokunus_bitti`, kısa dokunuş
  satın almaz). Dolunca `Kayit.esya_al(id)`; skinlerden farkı: kart "sahip" olmaz, tekrar tekrar alınır; stok
  AZAMI_STOK'ta ise tutma başlamaz ve kart soluk görünür. Yetersiz bakiye: skinlerdeki titreme uyarısı.
- Eşya kartında "seç/tak" yok; önizleme demosu yok.
- **5 sekme sığmalı:** mevcut sekme yazısı küçültme döngüsü (`SEKME_YAZI_ASGARI`) 5 sekmeyle de çalışmalı.
  800×1280'de en küçük yazıya inmeden sığmıyorsa sekme yatay payını (`SEKME_YATAY_PAY`) düşür; yine sığmıyorsa
  ana kategoriler için kısa adlar kullan (rapor et).

- [ ] Testler:
  - `test_esya_sekmesi_kartlari`: `sekme_sec("esya")` (mevcut sekme API'si neyse) → 3 kart, sırası HIZLI, MAVI_SANS, SAVURMA.
  - `test_esya_basili_tutma_alir`: mavi_ok=10, HIZLI kartında tutma süresi kadar `tutma_ilerle` → stok 1, bakiye 7;
    kısa dokunuş (bas-bırak) → stok değişmez.
  - `test_esya_azami_stokta_tutma_baslamaz`: stok 9 → tutma sonrası stok 9, bakiye aynı.
  - `test_bes_sekme_sigar`: 800×1280, 720×1600, 1280×800'de her sekme düğmesinin metni kırpılmadan sığar
    (`font.get_string_size(text, ..., font_size).x <= dugme.size.x - iç paylar`) ve yazı boyu ≥ `SEKME_YAZI_ASGARI`.
  - `test_esya_karti_yerlesim`: üç ekranda kartlar ve Geri düğmesi pencere içinde; Geri sağ altta.
- [ ] Kırmızı → kod → yeşil, tam koşu.

### Task 4: Oyun başı eşya düğmeleri, Hızlı başlangıç, Mavi ok şansı ×2

**Dosyalar:** oluştur `arayuz/esya_cubugu.gd`; değiştir `arayuz/hud.gd` (+ `hud.tscn` gerekirse kodla ekle),
`scriptler/oyun.gd`, `scriptler/saldiri_akisi.gd`; test `testler/test_esya_cubugu.gd`, `testler/duman_durum.gd`.

**Arayüzler:**
```gdscript
class_name EsyaCubugu extends Control
signal esya_secildi(id: String)
func goster(idler: Array[String], ekran: Vector2, guvenli: Rect2) -> void  # sahip olunan başlangıç eşyaları
func gizle() -> void
func dugme(id: String) -> Button       # test için
func kalan_orani(oran: float) -> void  # pencerenin kalan süresi (0..1), düğmelerin altındaki ince çubuk
```
- **Yerleşim:** dikeyde arena çemberinin ALTINDA, ortalı, yan yana; yatayda arena çemberinin SAĞINDA, alt alta
  (altta yer yoksa). Düğme: `ArayuzStil.vurgulu_buton` kapsülü; solda kodla çizilmiş ikon (Task 3 ikonları),
  ad (tek satır), sağda stok "x2". Boyutlar UI KURALI 2. Altında kalan süre çubuğu (Tema rengi).
- **Dokunuş:** düğmeler `MOUSE_FILTER_IGNORE`; `EsyaCubugu._input` ham `InputEventScreenTouch` okur: basış bir
  düğmenin rect'i içindeyse olay `get_viewport().set_input_as_handled()` ile TÜKETİLİR (bırakış ve aynı parmağın
  sürüklemesi de), bırakış aynı düğmedeyse `esya_secildi.emit(id)`. Böylece oyunun `_unhandled_input`'u (kalkan
  yönü, çift dokunuş) bu dokunuşları hiç görmez. Düğme dışına dokunuş tüketilmez (oyun normal oynar).
- **oyun.gd:**
  - `var _kullanilan_esyalar: Array[String]` — koşu başında (`oyunu_baslat`) temizlenir; "Devam" ile sürer.
  - `func esya_kullanilabilir(id) -> bool`: ana oyun (`bolum_adi == ""`), öğretici aktif değil, Bölümler test modu
    değil, `Kayit.esya_sayisi(id) > 0`, `id` bu koşuda kullanılmamış, `_kullanilan_esyalar.size() < OYUN_BASI_AZAMI`.
  - `func esya_kullan(id) -> bool`: kullanılabilirse `Kayit.esya_harca(id)`, listeye ekle, etkiyi uygula.
  - `oyunu_baslat`: kullanılabilir başlangıç eşyası varsa **başlangıç penceresi** açılır: `BASLANGIC_PENCERESI` sn
    boyunca ok üretilmez (akış başlatılmaz) ve `gecen_sure` artmaz; süre yalnızca `Durum.OYUN`'da işler (duraklatınca
    durur). Pencere; süre bitince, `OYUN_BASI_AZAMI`'ya ulaşınca ya da seçilebilir eşya kalmayınca kapanır, çubuk gizlenir
    ve `_ana_oyun_akisini_kur(...)` çağrılır. Kullanılabilir eşya yoksa pencere yok, oyun eskisi gibi başlar.
  - `func esya_penceresi_acik() -> bool`.
  - **Hızlı başlangıç:** `gecen_sure = HIZLI_BASLANGIC_SURESI`; `arena_cizim.hiz_kademesi`, `hud.hiz_kademesi(k, false)`,
    `Ses.hiz_kademesi(k)` 2. kademeye; akış pencere kapanınca `_ana_oyun_akisini_kur(SaldiriAkisi.serbest_suresi(gecen_sure))`
    ile kurulur (devam yolundaki gibi).
  - **Mavi ok şansı ×2:** `SaldiriAkisi.mavi_carpani: float = 1.0` alanı; `_mavi_olasilik` sonucu bununla çarpılır;
    oyun akışı kurarken etkinse `MAVI_SANS_CARPANI` atanır. Soğuma (15 sn) değişmez.
- Öğreticiler (TEMEL vb.) aktifken ve Bölümler'de pencere açılmaz.

- [ ] Testler (`test_esya_cubugu.gd` + duman):
  - `test_yerlesim_uc_ekran`: 800×1280, 1280×800, 720×1600 için `goster(["HIZLI","MAVI_SANS"], ...)` → her düğme
    ekran/güvenli alan içinde, arena çemberinin dış karesiyle, HUD skor kutusuyla ve duraklat düğmesiyle kesişmez,
    boy ≥ 0.11·taban, en ≥ 0.30·taban, ad metni kırpılmamış.
  - `test_dokunus_tuketilir`: düğme merkezine `InputEventScreenTouch` (pressed true, sonra false) `Input.parse_input_event`
    / `viewport.push_input` ile → `esya_secildi` "HIZLI" ile bir kez yayıldı; olay işlenmiş (oyuna geçmedi).
  - Duman `_esya_penceresi`: stok HIZLI=1, MAVI_SANS=1, SAVURMA=1; `oyunu_baslat()` → `esya_penceresi_acik()`,
    pencerede `uretici` ok üretmiyor. HIZLI düğmesinin merkezine 2 hızlı dokunuş + MAVI_SANS'a 1 dokunuş (gerçek
    ScreenTouch, 80 ms arayla) → `kalkan.yon` değişmedi, `cifte.acik == false`, savurma başlamadı, `Kayit.esya_sayisi`
    HIZLI 0 ve MAVI_SANS 0, pencere kapandı (2 eşya), `HizOku.kademe_bul(gecen_sure) == 2`, HUD hız oku kademe 2,
    `uretici.akis.mavi_carpani == 2.0`. Sonra `esya_kullanilabilir("SAVURMA") == false` (en çok 2).
  - Duman `_esya_penceresi_sure_dolar`: stok yalnız MAVI_SANS=1, hiç dokunma, 4 sn sonra pencere kapalı, stok hâlâ 1.
  - Duman: stok yokken pencere açılmaz; bölüm başlatınca pencere açılmaz.
- [ ] Kırmızı → kod → yeşil, tam koşu, iki duman.

### Task 5: Kalkan savurması

**Dosyalar:** oluştur `scriptler/kalkan_savurmasi.gd`; değiştir `scriptler/oyun.gd`, `scriptler/arena_cizim.gd`;
test `testler/test_kalkan_savurmasi.gd`, `testler/duman_durum.gd`.

**Arayüz:**
```gdscript
class_name KalkanSavurmasi extends RefCounted
var aktif := false
var yonler: Array[int] = []   # kalkanın yönü dışındaki 3 yön (Yon değerleri)
var oran := 0.0               # 0 = kalkan yarıçapı, 1 = arena kenarı
func baslat(kalkan_yon: int) -> void
func ilerle(delta: float) -> void            # oran += delta / Esyalar.SAVURMA_SURESI; 1'i geçince aktif = false
func vurur_mu(ok_yon: int, ok_oran: float) -> bool  # aktif, ok_yon yonler'de ve ok_oran <= oran
```
`ok_oran`: okun çekirdeğe uzaklığının (kalkan yarıçapı → arena kenarı) aralığındaki oranı; hesaplamayı
`Arena`/`Carpisma`'daki mevcut ölçülerle yap (sabit piksel yok).

- **Tetikleme (oyun.gd `cifte_kalkan_ac`):** `kiskac_aktif()` ise eskisi gibi ayna (`cifte.ac()`); değilse
  `esya_kullan("SAVURMA")` başarılıysa `savurma.baslat(kalkan.yon)`, `Ses.an_cal("ayna_ac")` (yeni ses dosyası yok);
  değilse hiçbir şey olmaz.
- **Ok döngüsü:** savurma aktifken her karede, `savurma.vurur_mu(ok.yon, ok_oran)` olan ok: normal oksa
  `_blok_efekti(ok)` + `queue_free()`, SKOR/BLOK/görev sayacı yok; mavi oksa mevcut VURUS mavi dalıyla AYNI toplama
  (o dalı `_mavi_ok_topla(ok)` fonksiyonuna çıkar, iki yer de onu çağırsın). Kalkanın kendi yönündeki oklara dokunma.
- **Çizim (`arena_cizim.gd`):** her `yonler` yönünde, seçili kalkan skininin yayı (`KalkanCizim` ile, oyunun kalkanıyla
  aynı stil) `oran`'a göre kalkan yarıçapından arena kenarına kayar, sona doğru saydamlaşır.
- Duraklatınca savurma da durur (oyun `_process` zaten OYUN'da ilerletir). Ölünce/menüye dönünce `aktif = false`.

- [ ] Testler:
  - `test_kalkan_savurmasi.gd`: `baslat(Yon.YUKARI)` → `yonler` 3 eleman, YUKARI yok; `ilerle(SAVURMA_SURESI/2)` →
    `oran ≈ 0.5`; `vurur_mu(SAG, 0.4) == true`, `vurur_mu(SAG, 0.6) == false`, `vurur_mu(YUKARI, 0.1) == false`;
    `ilerle(SAVURMA_SURESI)` → `aktif == false`.
  - Duman `_savurma_oklari_siler`: stok SAVURMA=1, Kıskaç dışı ana oyun; kalkan YUKARI; SAG ve SOL'dan normal ok,
    ASAGI'dan mavi ok yolla; `cifte_kalkan_ac()` → oklar kalbe varmadan silinir, `skor` değişmedi, mavi_ok +1, ölüm yok,
    stok 0. İkinci `cifte_kalkan_ac()` hiçbir şey yapmaz. Duraklat + devam sonrası da ikinci kez kullanılamaz.
  - Duman `_kiskacta_cift_dokunus_ayna`: stok SAVURMA=1, Kıskaç aktifken `cifte_kalkan_ac()` → `cifte.acik == true`,
    savurma başlamadı, stok 1.
  - Duman: bölümde `cifte_kalkan_ac()` (Kıskaç dışı) → savurma yok, stok değişmez.
- [ ] Kırmızı → kod → yeşil, tam koşu, iki duman.

### Task 6: Son kontrol

- [ ] `--headless --path . --quit` hatasız; tam test `TUMU GECTI`; `DUMAN GECTI`; `DUMAN DURUM GECTI`.
- [ ] `docs/PLAN.md`'ye yeni bölüm "## 43. Mağaza eşyaları ve ayna yalnız Kıskaç'ta (2026-12-12)": tasarıma bağlantı,
  kısa özet ve "### 43.1 İlerleme" maddeleri.
- [ ] Tablete yükle (CLAUDE.md'deki adımlar; cihaz yoksa atla ve raporda söyle).
- [ ] Rapor: ne yapıldı, plandan sapmalar ve nedenleri, değiştirdiğin eski test iddiaları, kullanıcının nasıl test edeceği.
