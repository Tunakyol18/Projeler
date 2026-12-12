# Ödül Döngüsü — Paket 1 (ilk 5 dakika) — Uygulama Planı

> **For agentic workers:** Görevleri sırayla, TDD ile uygula (önce test, kırmızıyı gör, sonra kod).
> Adımlar `- [ ]` ile işaretli. Commit YAPMA (kullanıcı isteyince Claude yapar).

**Goal:** Yeni oyuncu ilk dakikada ilk mavi okunu, ilk ~2–4 dakikada ilk skinini alsın; kötü geçen oyun bile
bir şey kazandırsın. Dört parça: **Mavi Ok Çubuğu**, **Çaylak görevleri**, **başlangıç rafı** (ucuz skinler),
**satın alma gösterisi** + Mağaza noktası.

**Tasarım:** `docs/PLAN.md` §44 (önce oku). Mağaza eşyaları (§43, `scriptler/esyalar.gd`) zaten var; dokunma. Mevcut görev sistemi: §41 (`scriptler/gorevler.gd`, `autoload/kayit.gd`).
Proje kuralları: `CLAUDE.md`.

**Architecture:** Sayılar ve saf hesap yeni `Odul` sınıfında. Çubuk durumu `Kayit`'ta kalıcı. `oyun.gd` ölümde
(ve yarıda bırakılan koşuda) bloğu çubuğa ekler, biten çaylak görevlerini otomatik toplar ve sonucu bitiş
ekranına verir. Bitiş ekranı yalnızca **gösterir** (mantık önceden bitmiştir; animasyon atlanabilir, düğmeler
hep basılabilir). Çaylak görevleri `Gorevler.LISTE`'ye `tur: "caylak"` ile girer.

**Tech Stack:** Godot 4.7 GDScript, kendi test koşucusu (`testler/calistir.gd`, `extends TestTemel`, `dogrula`).

## Global Constraints
- Sabit piksel yok; ölçüler kısa kenar (`s`) / `Yerlesim` / `ArayuzStil` oranlarından.
- Renkler yalnızca `Tema.renk(...)`; istisna skin çizimleri (yeni İnci/Tel skinlerinin kendi kimlik renkleri).
- Ekrandaki her metin `tr()` + `ceviri/metinler.csv` (tr + en). CSV değişince `--headless --path . --import`.
- Merkezdeki şekle "çekirdek" denir. Değişken/fonksiyon adları ve yorumlar Türkçe.
- Görsel = kod (`_draw()`), PNG yok. Oyun ayarı sayıları tek yerde (`Odul`, `Gorevler.LISTE`, `*Cizim.FIYATLAR`).
- Yeni `class_name` ekleyince önce `--headless --path . --import`.
- Komutlar (Godot = `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`):
  - Script hatası: `"<godot>" --headless --path . --quit` (SCRIPT ERROR olmamalı)
  - İlgili testler: `"<godot>" --headless --path . --script res://testler/calistir.gd -- test_odul test_kayit`
  - Tam koşu (her görev sonunda bir kez): `... calistir.gd` → `TUMU GECTI`
  - Duman: `--script res://testler/duman_oyun.gd` → `DUMAN GECTI`; `--script res://testler/duman_durum.gd` → `DUMAN DURUM GECTI`
- Çalışma klasörü: `C:\Users\tunak\Projeler\.claude\worktrees\gifted-archimedes-e03c76` — başka klasöre YAZMA.

## Review Focus
1. **Çift sayım yok:** devamla (ücretsiz / mavi okla) sürdürülen koşuda ikinci ölüm yalnızca **yeni** blokları
   çubuğa ekler; rekor ikramiyesi koşu başına bir kez. Yarıda bırakılan koşu (pause → Menü/Tekrar) da eklenir.
2. **Günün ilk oyunu ×2** koşu başına bir kez belirlenir (`_kosu_carpani`) ve o koşunun bütün eklemelerine uygulanır;
   hak yalnızca blok > 0 olan ilk eklemede kullanılır (0 skorla ölmek hakkı yakmaz).
3. Çubuktan gelen mavi oklar `mavi_ok` **görev sayacını artırmaz** (o görev oyunda yakalanan oku sayar).
4. Mavi ok, bitiş ekranı açılmadan **önce** eklenir: aynı ekrandaki "mavi okla devam" bu okları kullanabilir.
5. Eski kayıt dosyası (`[cubuk]`, `[magaza]` yok) sorunsuz yüklenir; geçersiz türler varsayılana döner.
6. Bölümlerde çubuk yok (bölümde skor yok); Bölümler'in test modunda hiçbir sayaç artmaz (mevcut `_gorev_sayilir`).
7. Animasyon düğmeleri kilitlemez; boş yere dokunmak animasyonu sona atlar; bitiş ekranı gizlenince sesler/tweenler durur.
8. Kademeli görev fonksiyonları (`grup_kademeleri`, `grup_simdiki`) çaylak görevlerini skor/mavi gruplarına **karıştırmaz**
   (aynı sayacı paylaşırlar: `skor_tek`, `mavi_ok`).

---

### Task 1: `Odul` sınıfı ve kalıcı çubuk

**Files:**
- Create: `scriptler/odul.gd` (`class_name Odul`)
- Modify: `autoload/kayit.gd`
- Test: `testler/test_odul.gd` (yeni), `testler/test_kayit.gd` (ekle)

**Interfaces (Produces):**
```gdscript
class_name Odul
extends RefCounted

# Ödül döngüsü sayıları ve saf hesaplar (PLAN.md §44). Oyun ayarı sayıları yalnızca burada.
const CUBUK_ILK := 20          # İlk çubuğun boyu (blok).
const CUBUK_ARTIS := 5         # Her doluşta çubuk bu kadar uzar...
const CUBUK_TAVAN := 100       # ...ve bu boyda sabitlenir.
const REKOR_IKRAMIYESI := 10   # Yeni rekorlu koşuya ek blok (koşu başına bir kez).
const GUNUN_ILKI_CARPANI := 2  # Günün ilk (blok > 0) koşusu.
const AZ_KALDI_ORANI := 0.25   # Kalan / hedef bu oranın altındaysa "az kaldı" parlaması.

# Toplam `sayi` kez dolmuş çubuğun şimdiki hedefi.
static func hedef(sayi: int) -> int:
	return mini(CUBUK_ILK + CUBUK_ARTIS * maxi(sayi, 0), CUBUK_TAVAN)

# Saf hesap: (dolum, sayi) durumuna `eklenen` blok eklenince yeni durum. "adimlar" bitiş animasyonu içindir:
# her öğe {"bas": int, "son": int, "hedef": int, "doldu": bool}; eklenen 0 ise boş dizi.
static func hesapla(dolum: int, sayi: int, eklenen: int) -> Dictionary:
	var s := maxi(sayi, 0)
	var d := clampi(dolum, 0, hedef(s) - 1)
	var kalan := maxi(eklenen, 0)
	var kazanilan := 0
	var adimlar: Array[Dictionary] = []
	while kalan > 0:
		var h := hedef(s)
		var bosluk := h - d
		if kalan >= bosluk:
			adimlar.append({"bas": d, "son": h, "hedef": h, "doldu": true})
			kalan -= bosluk
			d = 0
			s += 1
			kazanilan += 1
		else:
			adimlar.append({"bas": d, "son": d + kalan, "hedef": h, "doldu": false})
			d += kalan
			kalan = 0
	return {"dolum": d, "sayi": s, "hedef": hedef(s), "kazanilan": kazanilan, "adimlar": adimlar}
```
- `Kayit`:
  - `var cubuk_dolum: int = 0`, `var cubuk_sayisi: int = 0`, `var cubuk_son_gun: String = ""`,
    `var magaza_gorulen_bakiye: int = 0` (Task 6 kullanır; burada yalnızca kayıt/yükleme).
  - `func gunun_ilki_mi(gun: String) -> bool` = `gun != cubuk_son_gun`; `func gunu_isaretle(gun: String)` (kaydetmez).
  - `func cubuk_ekle(blok: int, yeni_rekor: bool, carpan: int = 1) -> Dictionary`:
    `eklenen = maxi(blok, 0) * maxi(carpan, 1) + (REKOR_IKRAMIYESI if yeni_rekor else 0)`; `Odul.hesapla` ile durumu
    güncelle, `mavi_ok += kazanilan` (**`mavi_ok_ekle` değil, görev sayacına dokunma**), bir kez `kaydet()`.
    Dönüş: hesap sözlüğü + `"eklenen"`, `"gunun_ilki"` (= carpan > 1), `"rekor_ikramiyesi"` (= yeni_rekor),
    `"onceki_dolum"`, `"onceki_hedef"`.
  - `func cubuk_durumu() -> Dictionary` → `{"dolum", "sayi", "hedef"}` (menü için).
  - Dosya: bölüm `"cubuk"` anahtarlar `"dolum"`, `"sayi"`, `"son_gun"`; bölüm `"magaza"` anahtar `"gorulen_bakiye"`.
    Yüklemede tür denetimi (int ≥ 0, String); `cubuk_dolum` `Odul.hedef(cubuk_sayisi) - 1`'e kırpılır.
  - `rekoru_sifirla()` çubuğa dokunmaz.

- [ ] **Step 1: Failing tests** `testler/test_odul.gd`:
  - `hedef(0) == 20`, `hedef(1) == 25`, `hedef(16) == 100`, `hedef(50) == 100`.
  - `hesapla(0, 0, 0)` → adimlar boş, dolum 0, kazanilan 0.
  - `hesapla(0, 0, 30)` → kazanilan 1, dolum 10, sayi 1, hedef 25, adimlar 2 öğe (ilki doldu=true, ikincisi 0→10).
  - `hesapla(15, 0, 5)` → tam dolar: kazanilan 1, dolum 0, adimlar 1 öğe.
  - `hesapla(0, 0, 70)` → 20 + 25 doldu (kazanilan 2), dolum 25, sayi 2 (hedef 30).
  - `hesapla(99, 50, 1)` → kazanilan 1. Tavan altında ve üstünde toplam blok korunur (eklenen = doluşların hedef
    toplamı − başlangıç dolumu + son dolum).
  `testler/test_kayit.gd`'ye ekle (geçici dosya yolu kalıbını kullan):
  - `cubuk_ekle(30, false, 2)` → eklenen 60, mavi ok +2 (20+25 doldu), dolum 15.
  - `gunun_ilki_mi("2026-12-12")` true → `gunu_isaretle` + kaydet/yükle → false; başka gün → true.
  - `yeni_rekor = true` → +10.
  - Kaydet → yeni Kayit örneğiyle yükle → dolum/sayi/son_gun/gorulen_bakiye korunur; bozuk türler → varsayılan.
  - Çubuktan gelen mavi ok `sayac("mavi_ok")`'u değiştirmez.
- [ ] **Step 2:** Kırmızıyı gör. **Step 3:** Kodu yaz. **Step 4:** İlgili testler + tam koşu yeşil.

---

### Task 2: Ses — çubuk tıkı ve ses kaynağı eşlemesi

**Files:** Modify `autoload/ses.gd`; Test `testler/test_ses.gd` (ekle)

- `const CUBUK_NOTALARI: Array[int] = [57, 59, 60, 62, 64, 67, 69]` (mevcut nota dosyaları).
- `func cubuk_tiki(adim: int) -> void` — `CUBUK_NOTALARI[clampi(adim, 0, 6)]` notasını **seçili okun** sesiyle
  (`ok_nota_yolu(ok_ses_kaynagi(ok_skin), nota, 1)`) çalar; `_cal_yol` ile, ses kapalıysa sessiz. Her doluşta
  0→6 yükselir; doluş anında çağıran ayrıca `an_cal("hak")` çalar.
- `static func ok_ses_kaynagi(ad: String) -> String` — `OkCizim.SES_KAYNAGI.get(ad, ad)` (Task 5 doldurur; şimdilik
  boş sözlük `const SES_KAYNAGI: Dictionary = {}` `OkCizim`'e eklenir). `blok()`, `ok_onizle()` ve `ok_nota_yolu`
  yol/ad hesabında bu eşlemeyi kullanır (kaynağı `"kalp"` olan ok Neon notalarını çalar).
- `static func cekirdek_ses_kaynagi(ad: String) -> String` — `CekirdekCizim.SES_KAYNAGI.get(ad, ad)` (şimdilik
  boş). `cekirdek_arka_yolu` ve `cekirdek_stili` bunu kullanır.
- [ ] Testler: `cubuk_tiki(0)` ve `cubuk_tiki(6)` `calindi` sinyalinde sırasıyla 57 ve 69 notasının adını yayar;
  aralık dışı adım kırpılır; eşleme boşken mevcut `test_ses`/`test_muzik` davranışı değişmez.

---

### Task 3: Bitiş ekranında çubuk + oyuna bağlama

**Files:**
- Create: `arayuz/odul_cubugu.gd` (`class_name OdulCubugu extends Control`)
- Modify: `scriptler/oyun.gd`, `arayuz/bitis_ekrani.gd`, `ceviri/metinler.csv`
- Test: `testler/test_bitis_ekrani.gd` (ekle), `testler/test_odul_cubugu.gd` (yeni), `testler/duman_oyun.gd` gerekirse

**oyun.gd (yalnız ana oyun):**
- Yeni alanlar, `oyunu_baslat`'ta sıfırlanır: `_cubuga_sayilan := 0`, `_rekor_ikramiyesi_verildi := false`,
  `_kosu_carpani := 0` (0 = henüz belirlenmedi),
  `_son_cubuk: Dictionary = {}`, `_son_caylak: Array[String] = []` (Task 4 doldurur).
- `func _cubuga_ekle() -> Dictionary`: bölümdeyse `{}`. `eklenen = skor - _cubuga_sayilan`; `_cubuga_sayilan = skor`;
  `rekor = skor > _kosu_basi_rekor and not _rekor_ikramiyesi_verildi` (true ise bayrağı kaldır);
  `_kosu_carpani == 0 and eklenen > 0` ise: `gun = Time.get_date_string_from_system()`;
  `_kosu_carpani = Odul.GUNUN_ILKI_CARPANI if Kayit.gunun_ilki_mi(gun) else 1`; `Kayit.gunu_isaretle(gun)`.
  `return Kayit.cubuk_ekle(eklenen, rekor, maxi(_kosu_carpani, 1))`.
- `oyunu_bitir()`: `Kayit.rekor_dene(skor)`'un hemen ardından, **await'ten önce** `_son_cubuk = _cubuga_ekle()`
  (uygulama ölüm animasyonunda kapansa da ilerleme kalır). `_yarim_kosuyu_kaydet()` da `_cubuga_ekle()` çağırır
  (sonucu göstermez).
- `_bitis_hazirla()` sözlüğüne: `"cubuk": _son_cubuk`, `"caylak_odulleri": _son_caylak`,
  `"bakiye_once": Kayit.mavi_ok - kazanilan - çaylak ödülleri toplamı` (Task 4'e kadar çaylak toplamı 0).
  `mavi_devam_maliyet` hesabı mevcut haliyle `Kayit.mavi_ok`'u okur (yeni oklar dahil — Review Focus 4).

**OdulCubugu (yalnız görsel; Kayit'a dokunmaz):**
- `func baslat(cubuk: Dictionary, bakiye_once: int, caylaklar: Array[String], gecikme: float) -> void`,
  `func atla() -> void` (sona atlar, ses çalmaz), `func durdur() -> void`, `var bitti: bool`.
- Çizim (`_draw`, oranlar `s` = kısa kenar): kalın yuvarlak köşeli çubuk (iz `Tema "kilavuz"`, dolgu
  `Tema "mavi_ok"`, parıltı `Tema "mavi_ok_parilti"`); sağında mavi ok ikonu (OdulRozeti'nin kullandığı ikon
  çizimini ortak bir statik fonksiyona taşıyıp ikisi de onu çağırsın) + bakiye sayısı. Altında tek satır Label:
  `tr("CUBUK_KALAN") % kalan`; `kalan <= hedef * AZ_KALDI_ORANI` ise yazı `Tema "mavi_ok"` renginde nabız atar.
  Başta, varsa küçük rozet yazıları: `tr("CUBUK_GUNUN_ILKI")`, `tr("CUBUK_REKOR") % Odul.REKOR_IKRAMIYESI`.
- Akış: `gecikme` bekle → `adimlar` sırayla: dolgu `bas→son` doğrusal akar; tam çubuk `DOLUM_SURESI = 0.7` sn,
  toplam adım süresi `EN_UZUN = 3.0` sn'yi aşacaksa hepsi orantılı hızlanır. Dolgu her `hedef/7` sınırını geçince
  `Ses.cubuk_tiki(k)` (k = 0..6, her çubukta baştan). `doldu` ise: `Ses.an_cal("hak")`, çubuğun ucundan parlayan bir
  mavi ok ikonu `UCUS = 0.35` sn'de bakiye ikonuna kavis çizerek uçar, varınca bakiye +1 ve sayı 1.35→1.0 zıplar;
  çubuk 0'dan devam. Sonra her çaylak id için (Task 4): çubuğun altındaki **tek** satır (yerleşim büyümesin diye
  her ödül bir öncekinin yerine geçer) `CARPI + " " + tr(ad) + "  +N"` olur (`CARPI` = görevler ekranının zaten
  kullandığı "✓" sabiti; ortak bir yere taşı), `Ses.an_cal("hak")`, bakiye +N zıplar; aralarında
  `CAYLAK_ARASI = 0.5` sn. Son ödül satırı ekranda kalır. "Sonraki mavi oka" satırı o sırada aynı yerde değil,
  çubuğun sağ altında küçük yazıdır (iki satır üst üste binmez).
- `cubuk` boşsa (eklenen 0) yalnızca mevcut `Kayit.cubuk_durumu()` durağan gösterilir.
- Sabitler bu dosyanın başında; konumlar oranla.

**bitis_ekrani.gd:**
- `_gorev_satirlarini_kur` gibi bir kurulumla `odul_cubugu` düğümü `ust_kutu`'ya, `skor_satiri`'nın hemen altına
  (görev kartının üstüne) eklenir; eni `min(ust_en, s * KART_EN)`.
- `goster()`: `secenekler["cubuk"]` varsa `odul_cubugu.baslat(...)`; gecikme = açılış süresi, yeni rekor
  BAM'i varsa BAM bitimi sonrası. `bolum_goster()` ve `gizle()`: çubuk gizlenir / `durdur()`.
- Düğme dışında bir yere dokunmak (`_gui_input` / `_input`, düğmelerin dokunuşunu yemeden) `odul_cubugu.atla()`.
- Yerleşim yatay ve dikeyde taşmamalı: sığmazsa görev kartı açıklama satırı gizlenir (mevcut sığdırma kalıbına uy).

**Çeviri (tr / en):**
| Anahtar | TR | EN |
|---|---|---|
| `CUBUK_KALAN` | Sonraki mavi oka %d ok | %d more blocks to the next blue arrow |
| `CUBUK_GUNUN_ILKI` | Günün ilk oyunu ×2 | First game of the day ×2 |
| `CUBUK_REKOR` | Yeni rekor +%d | New best +%d |

- [ ] Testler: `test_odul_cubugu` — `baslat` + `atla` sonrası bakiye = `bakiye_once + kazanilan`, `bitti == true`;
  boş `cubuk` ile hata yok; `_process` adımlarıyla (sahte delta) her doluşta bir `"hak"` ve doluş başına 7 tık
  (`Ses.calindi` sinyalini say). `test_bitis_ekrani` — ana oyun `goster` çubuğu görünür yapar, `bolum_goster`
  gizler. `oyun.gd` için (mevcut sahne testleri/duman kalıbıyla): iki ölüm + arada devam → toplam eklenen blok =
  son skor × koşu çarpanı (çift sayım yok); rekor ikramiyesi bir kez; devamdan sonraki ekleme de aynı çarpanı alır.

---

### Task 4: Çaylak görevleri

**Files:** Modify `scriptler/gorevler.gd`, `autoload/kayit.gd`, `scriptler/oyun.gd`, `arayuz/gorevler_ekrani.gd`,
`arayuz/pause_ekrani.gd`, `arayuz/bitis_ekrani.gd` (kart), `arayuz/odul_cubugu.gd` (satırlar), `ceviri/metinler.csv`;
Test `testler/test_gorevler.gd`, `test_kayit.gd`, `test_gorevler_ekrani.gd`, `test_bitis_ekrani.gd`.

**Tablo** — `Gorevler.LISTE`'nin **başına** (sıra = görünme sırası), `"tur": "caylak"`:
| id | sayac | hedef | odul |
|---|---|---|---|
| `CAYLAK_BLOK` | `blok_toplam` | 10 | 1 |
| `CAYLAK_YON` | `dort_yon` | 4 | 1 |
| `CAYLAK_KOSU` | `kosu` | 3 | 2 |
| `CAYLAK_SKOR_30` | `skor_tek` | 30 | 2 |
| `CAYLAK_SALDIRI` | `saldiri_ilk` | 1 | 2 |
| `CAYLAK_SATIN` | `satin_alma` | 1 | 2 |
| `CAYLAK_KADEME` | `kademe_en` | 2 | 3 |
| `CAYLAK_HALKA` | `halka_kazan` | 1 | 2 |
| `CAYLAK_SKOR_75` | `skor_tek` | 75 | 3 |
| `CAYLAK_BOLUM` | `bolum_seviye` | 1 | 3 |
(Toplam 22 mavi ok.) Bilinçli olarak **mavi ok yakalama görevi yok**: 1. kademede mavi ok şansı %0,5 olduğu için
yeni oyuncuyu çaylak listesinde günlerce bekletebilirdi. Halka 1–2. kademede 50 blokta dolduğu için (`CifteKalkan`)
skor-75'in hemen önünde.

**Gorevler:**
- `grup_kademeleri(sayac: String, tur: String = "gorev")` ve `grup_simdiki(sayac, sayaclar, tur = "gorev")` yalnızca
  o türü döner (Review Focus 8). Tüm çağıranlar güncellenir (görevler ekranı, bitiş kartı, duraklatma).
- `static func caylak_gorunenler(toplanan: Array[String], adet: int = 3) -> Array[String]` — toplanmamış ilk `adet`
  çaylak id'si (LISTE sırasıyla; bitmiş ama toplanmamış olan da görünür).
- `static func caylak_bitti(toplanan: Array[String]) -> bool` — hepsi toplandı mı.
- `static func panel_gorevleri(sayaclar, toplanan, adet) -> Array[String]` — çaylak bitmediyse
  `caylak_gorunenler`, bittiyse mevcut `en_yakin`. Duraklatma paneli bunu kullanır.
- `en_yakin` değişmez (`tur == "gorev"` filtresi zaten var).

**Kayit:**
- `func caylaklari_topla() -> Array[String]` — toplanabilir tüm çaylak id'lerini `gorev_topla` mantığıyla toplar
  (tek `kaydet`), toplananları döner.
- `skin_satin_al` ve `esya_al`: gerçek satın almada `sayac_ekle("satin_alma", 1, false)` (takma sayılmaz).

**oyun.gd kancaları** (hepsi `_gorev_sayilir()` ile korunur, `_gorev_bitti(...)` ile bildirilir):
- `_blok_say`: ana oyunda `blok_toplam` +1. Okun **geldiği yön** koşu içi kümeye (`_kosu_yonleri`, `oyunu_baslat`'ta
  sıfırlanır) eklenir → `sayac_en_az("dort_yon", _kosu_yonleri.size(), false)`. (`_blok_say`'a yön parametresi
  ekle; BLOK ve KARSI_BLOK dallarından okun yönünü geçir — `Ok`'taki gerçek alan adını kontrol et.)
- Koşu: ana oyunda **koşunun ilk ölümünde** (`_kosu_sayildi` bayrağı) `sayac_ekle("kosu", 1, false)` (`_olum_say` içinde).
- Saldırı: ana oyunda bir saldırı başlayınca (`Kayit.saldiri_gordu` çağrılan yer) `sayac_en_az("saldiri_ilk", 1, false)`.
- Kademe: ana oyunda hız kademesi değişince (ya da `_process`'te kademe hesaplanan yerde)
  `sayac_en_az("kademe_en", HizOku.kademe_bul(gecen_sure), false)` (Hızlı Başlangıç eşyasıyla 2'den başlamak da sayılır).
- Halka: blokla yeni tam kalkan halkası kazanılınca (`_blok_say`'daki `kazanc != 0` dalı — gerçekten halka
  kazanımı olduğunu kontrol et) `sayac_en_az("halka_kazan", 1, false)`.
- Bölüm: `_seviye_basladi`'da `seviye >= 1` ve test modu değilken `sayac_en_az("bolum_seviye", 1)`.
- `oyunu_bitir`: `_son_cubuk`'tan hemen sonra `_son_caylak = Kayit.caylaklari_topla()` (yalnız ana oyun).
  `bakiye_once` çaylak ödüllerini de düşer.
- `_siradaki_gorev()`: çaylak bitmediyse bitmemiş görünen çaylaklardan rastgele biri; bittiyse mevcut davranış.

**Görevler ekranı:** çaylak bitmediyse **"Çaylak"** sekmesi ilk sekme ve açılışta seçili; satırları
`caylak_gorunenler` (3 satır, tek parçalı çubuk, mevcut Topla akışı). Çaylak bitince sekme hiç görünmez.

**Bitiş ekranı:** `OdulCubugu` çaylak satırlarını gösterir (Task 3'teki akış); bölüm modunda yok.

**Çeviri** (ad = id, açıklama = id + `_ACIKLAMA`; mevcut CSV'deki "Tam Kalkan" / "Bölümler" terimlerinin
İngilizcesini kontrol edip aynısını kullan):
| id | TR ad | TR açıklama | EN ad | EN açıklama |
|---|---|---|---|---|
| `CAYLAK_BLOK` | İlk Adım | 10 ok blokla. | First Step | Block 10 arrows. |
| `CAYLAK_YON` | Dört Bir Yan | Bir oyunda dört yönden de ok blokla. | All Sides | Block arrows from all four sides in one game. |
| `CAYLAK_KOSU` | Isınma Turu | 3 oyun oyna. | Warm-Up | Play 3 games. |
| `CAYLAK_SKOR_30` | Ayak Uydur | Bir oyunda 30 skor yap. | Keeping Up | Score 30 in one game. |
| `CAYLAK_SALDIRI` | İlk Saldırı | Bir saldırıyla karşılaş. | First Attack | Face an attack. |
| `CAYLAK_SATIN` | Yeni Görünüm | Mağazadan bir şey al. | New Look | Buy something in the shop. |
| `CAYLAK_KADEME` | Vites Yükselt | Bir oyunda 2. hız kademesine ulaş. | Shift Up | Reach speed level 2 in one game. |
| `CAYLAK_HALKA` | Ek Koruma | Tam kalkan kazan. | Extra Guard | Earn a full shield. |
| `CAYLAK_SKOR_75` | Isınıyorsun | Bir oyunda 75 skor yap. | Heating Up | Score 75 in one game. |
| `CAYLAK_BOLUM` | Bölüm Başı | Bölümler'de bir seviye geç. | Level Up | Clear a level in Levels. |
| `SEKME_CAYLAK` | Çaylak | — | Rookie | — |

- [ ] Testler: çaylak görünürlüğü (3'lü, toplanınca kayar); `grup_kademeleri("skor_tek")` çaylak id'si içermez;
  `caylaklari_topla` ödülü bir kez verir; satın alma sayacı yalnız gerçek alımda artar; geriye dönük yüklemede
  rekor ≥ 75 olan kayıtta `CAYLAK_SKOR_30/75` toplanabilir görünür; görevler ekranında çaylak sekmesi var/yok;
  duraklatma paneli çaylak varken çaylakları gösterir.

---

### Task 5: Başlangıç rafı — fiyatlar ve 3 yeni ucuz skin

**Files:** Modify `scriptler/cekirdek_cizim.gd`, `scriptler/kalkan_cizim.gd`, `scriptler/ok_cizim.gd`,
`autoload/kayit.gd` (skin listeleri), `autoload/ses.gd` (gerekirse), `ceviri/metinler.csv`; Test ilgili skin testleri
(`test_cekirdek` vb.) + `test_kayit`, `test_muzik`.

**Fiyat merdiveni (A + B):**
- **5 (yeni, B):** çekirdek `inci`, kalkan `tel`, ok `igne`.
- **10–15 (ucuzlayan, A):** ok `alev` 10, ok `kristal` 12, kalkan `alev` 12, çekirdek `kalp` 15.
- Geri kalan fiyatlar aynen.
- Yeni skinler `SIRA`'da ücretsiz varsayılanın **hemen arkasına** girer (mağazada ilk görünenler). `Kayit.SKINLER`,
  `KALKAN_SKINLERI`, `OK_SKINLERI` listelerine de ekle (ya da bu listeleri `*Cizim.SIRA`'dan türet).

**Yeni skinler (kodla çizim; kimlik renkleri skin'in kendisinde — CLAUDE.md istisnası):**
- **İnci (çekirdek):** yuvarlak inci gövde (inci beyazı `#F4EEE6`, pembe yansıma `#FFC9D9`, gölge `#B9AFC9`),
  sol üstte küçük parlak elips, ince ışıyan kenar, `nabiz` ile atar. `ana_renk("inci")` = inci beyazı.
  `olum_ciz`: daire ikiye çatlar, yarımlar ayrılır (kalp yarımlarının mantığını daire noktalarıyla kullanabilirsin);
  `tamir_ciz`: yarımlar birleşip parlar. Ses: `CekirdekCizim.SES_KAYNAGI = {"inci": "kristal"}` (müzik ve stil
  kristalinkini kullanır; yeni ses dosyası yok). Mağaza kart demosu da çalışmalı.
- **Tel (kalkan):** 90° yayın tamamını kaplayan **tek ince neon tel** (`#B388FF`, iç çizgi daha açık), iki uçta küçük
  yuvarlak başlık; ayna kalkanında aynı stilin yarı saydamı. Halka çizimi `_` varsayılanına düşebilir.
  90° çarpışma alanı değişmez.
- **İğne (ok):** ince uzun gövde (`kalinlik * 0.45`), dar sivri uç, kuyrukta küçük halka; renk **parametredeki
  kademe rengi** (ok renkleri korunur). Ses: `OkCizim.SES_KAYNAGI = {"igne": "kalp"}` (Neon notaları).
  Efektlerde `_` varsayılan parçalanmaya düşer.
- Çeviri: mevcut skin ad anahtarı kalıbıyla (`ceviri_anahtari()`): İnci/Pearl, Tel/Wire, İğne/Needle.

- [ ] Testler: yeni adlar `gecerli_mi`, fiyatlar beklenen; `test_muzik`'in "her ok için nota dosyası var" kontrolü
  `igne`'yi kaynağa (`kalp`) eşleyerek geçer; `inci` müzik yolu kristal klasörüne çözülür; eski kayıtta yeni
  skinler kilitli; satın alınca açılıp takılır. Script hatası yok (`--quit`).

---

### Task 6: Mağaza noktası ve satın alma gösterisi

**Files:** Create `arayuz/satin_alma_gosterisi.gd` (`class_name SatinAlmaGosterisi`); Modify `arayuz/skinler_ekrani.gd`,
`arayuz/ana_menu.gd`, `autoload/kayit.gd`, `ceviri/metinler.csv`; Test `test_kayit`, ilgili ekran testleri.

**Mağaza noktası:**
- `Kayit.alinabilir_var() -> bool` — üç skin kategorisinde (Eşyalar ve temalar hariç: eşyalar hep ucuz, nokta hiç sönmezdi) açılmamış, fiyatı `0 < fiyat <= mavi_ok` olan bir skin var mı
  (patron gibi `fiyat < 0` olanlar hariç).
- `Kayit.magaza_goruldu()` — `magaza_gorulen_bakiye = mavi_ok`, kaydet. Skinler ekranı `goster()`'da çağırır.
- Ana menü: Mağaza düğmesinde, Görevler'deki pembe nokta kalıbıyla nokta; görünür =
  `Kayit.alinabilir_var() and Kayit.mavi_ok > Kayit.magaza_gorulen_bakiye`. `nokta_guncelle()` ikisini birden günceller.

**Satın alma gösterisi** (skinler ekranının üstünde tam ekran katman, `mouse_filter = STOP`, başta gizli):
- `func goster(kategori: String, ad: String) -> void`, `signal kapandi`.
- 0–0.25 sn: zemin `Tema "arka_plan"` saydamlıktan ~0.9'a koyulaşır. Ortada skin büyük çizilir (`s * 0.16` yarıçap
  civarı): ölçek 0 → 1.15 → 1.0 (0.4 sn, yaylanma), arkasında `Tema "mavi_ok_parilti"` ile ışık patlaması ve
  genişleyen halka (`Isima` yardımcıları).
  - Çekirdek: `CekirdekCizim.ciz` nabızla; çekirdeğin müziği zaten `Ses.cekirdek_sec` ile çalıyor.
  - Kalkan: `KalkanCizim.ciz` açısı dört yöne sırayla döner (her dönüşte `Ses.cubuk_tiki` ile yükselen kısa nota).
  - Ok: ok soldan merkeze uçar, ortadaki klasik kalkana çarpar, halka parlaması + `Ses.ok_onizle(ad)`.
- 0.5 sn'de skin adı (`tr(...)`, büyük, `ArayuzStil` yazı boyları) ve altında `tr("TAKILDI")` belirir.
- 2.2 sn sonra kendiliğinden kapanır; 0.4 sn'den sonra dokunuşla erken kapanır. Kapanınca `kapandi`.
- `skinler_ekrani._satin_al` başarılıysa gösteriyi başlatır (mevcut `Ses.an_cal("hak")` kalır). Skinler ekranı
  gizlenince gösteri de kapanır.
- Çeviri: `TAKILDI` — Takıldı / Equipped (CSV'de varsa yeniden kullan).

- [ ] Testler: `alinabilir_var` (yetmeyen bakiye / açık skin / patron hariç); `magaza_goruldu` sonrası nokta söner,
  bakiye artınca yanar; gösteri `goster` → görünür, süre geçince (`_process` sahte delta) gizlenir ve `kapandi` yayar.

---

### Task 7: Bitiriş

- [ ] Tam koşu `TUMU GECTI`, `DUMAN GECTI`, `DUMAN DURUM GECTI`, `--quit` temiz.
- [ ] APK: `"<godot>" --headless --path . --export-debug Android build/theshield-debug.apk`; adb cihaz görüyorsa
  `adb install -r build/theshield-debug.apk` + launcher (CLAUDE.md). Görmüyorsa atla, raporda söyle.
- [ ] `docs/PLAN.md` §44.4: Paket 1 maddelerini işaretle, "Tablette nasıl denenir" ekle:
  1. Ayarlar'dan rekoru sıfırlamak yetmez; temiz deneme için uygulama verisini sil (ya da `ayarlar.cfg`'yi kaldır).
  2. İlk oyunu oyna, ~20 blokta öl: bitiş ekranında çubuk tık tık yükselen notalarla dolar, mavi ok uçup sayaca
     girer, "Günün ilk oyunu ×2" görünür, altında çaylak satırları (+1 …) belirir. Boş yere dokununca animasyon atlar;
     Tekrar her an basılabilir.
  3. 2–3 oyun sonra ana menüde Mağaza noktası yanar; Mağaza'da 5'lik İnci/Tel/İğne'den birini basılı tutarak al:
     gösteri oynar, "Takıldı". Görevler'de Çaylak sekmesi 3 görev gösterir, biri bitince sıradaki gelir.
  4. Oyun sırasında çaylak görevi bitince üstte "Görev tamamlandı" şeridi çıkar.
- [ ] Rapor: ne yapıldı, plandan sapmalar ve nedenleri, test sonuçları.
