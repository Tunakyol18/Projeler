# Tatmin paketi: seri şarkıyı kurar, arka halkalar, kıl payı ve seri sayacı yenilemesi

Tarih: 2026-12-13 · Planlayan: Claude · Uygulayan: Gemini (Antigravity)

## 0. Başlamadan önce (zorunlu)

1. `CLAUDE.md` ve `docs/PLAN.md` dosyalarını oku. Oradaki kurallar bu plandan önce gelir:
   - Sabit piksel yok; boyutlar kısa kenara oranla hesaplanır.
   - Renkler yalnızca `Tema.renk("...")` ile alınır, scriptte renk sabiti yazılmaz (`Color.WHITE` ile lerp
     mevcut kodda kullanılıyor; o kadarı serbest).
   - Ekranda görünen her metin `tr()` ile gelir. Yeni anahtarı `ceviri/metinler.csv` dosyasına TR+EN ekle.
   - Görseller `_draw()` ile çizilir; PNG eklenmez. Sesler `araclar/*.py` ile kodla üretilir.
   - Oyun ayarı sayıları tek yerde, `const` olarak tutulur.
   - Değişken, fonksiyon ve yorumlar Türkçe yazılır.
2. Godot yolu ve test komutları `CLAUDE.md` → "Araçlar" bölümünde. Her adımda yalnızca ilgili testleri
   çalıştır; tam koşu (`calistir.gd`, iki duman testi) en sonda bir kez yapılır.
3. Adımlar sırayla yapılır. **Her adımın sonunda dur, kullanıcıya tablette nasıl test edeceğini söyle
   ve onayını bekle.** Commit atma; commit'i kullanıcı ister.
4. Kodu değiştirmeden önce ilgili dosyayı baştan sona oku. Aşağıdaki satır numaraları yaklaşıktır.

## 1. Neden bu iş? (tanı)

- **Seri sayacı ve kıl payı tatmin etmiyor.** Görselleri sağ üstteki küçük kutuda kalıyor
  (`arayuz/seri_gostergesi.gd`), oysa oyuncunun gözü ekranın merkezinde. Sesleri kendilerine ait değil:
  `Ses.seri_basamak()` ve `Ses.kil_payi()` görev ödülü "topla" seslerini kullanıyor
  (`autoload/ses.gd` ~154–177). Kıl payı sesi, 50 serideki akorla aynı dosya (`topla_son`).
- **Müzik büyümüyor.** Her blok, 16 notalık sabit melodinin sıradaki notasını çalıyor
  (`scriptler/muzik.gd`). 5. blok da 80. blok da kulağa aynı geliyor.
- **Arka tını (pad) çok kısık.** Ok notalarının arkasındaki katmanlar neredeyse duyulmuyor.

**Hedef:** Seri arttıkça şarkı katman katman kurulsun, arena arkasında dairesel halkalar büyüsün.
Seri kırılınca bunlar duyulur ve görünür biçimde çöksün. Kıl payı ve seri basamağı merkezde, kendi
sesleriyle hissedilsin. Bütün yeni sesler tek bir **kalkan motifi** üzerine kurulur; oyunun ses kimliği
bu motif olacak.

## 2. Ortak kavram: seri katmanı

`scriptler/seri_sayaci.gd` dosyasına ekle:

```gdscript
# Seri katmanları (tatmin paketi): seri bu eşikleri geçtikçe müzik ve arka halkalar büyür.
const KATMAN_ESIKLERI: Array[int] = [10, 25, 50]

# 0 = çıplak melodi, 1 = bas, 2 = armoni, 3 = nakarat.
static func katman_bul(sayi_: int) -> int:
	var k := 0
	for esik in KATMAN_ESIKLERI:
		if sayi_ >= esik:
			k += 1
	return k

func katman() -> int:
	return katman_bul(sayi)
```

`oyun.gd` → `_blok_say()` içinde `seri.blok(...)` çağrısından önce `var eski_katman := seri.katman()`
al, sonra yeni katmanla karşılaştır. Değiştiyse yeni `_seri_katmani_degisti(yeni)` fonksiyonunu çağır.
Bu fonksiyon `Ses.seri_katmani(yeni)` ve `arka_plan.katman = yeni` atar; yükselişse `hud`/efekt
tarafındaki "katman açıldı" anını da tetikler (adım 3 ve 5).
Seri sıfırlanan her yerde (`oyun.gd` ~741 ve ~1457; `seri.sifirla()` çağrılan yerler) sıfırlamadan
önce katmanı oku. Katman ≥ 1 idiyse `Ses.seri_kirildi()` çağır ve arka planda çöküşü başlat.
Ardından katmanı 0'a çek. Yeni koşu başlarken (`oyun.gd` ~410, ~461, ~520) sessizce 0'a çek;
kırılma sesi çalmasın.

`IzgaraArkaPlan` düğümünün `oyun.gd` içinde nasıl adlandırıldığını bul (`grep -n IzgaraArkaPlan`).
Bölüm modunda (`bolum_adi != ""`) ve Rush E'de seri sayılmıyor; katman orada hep 0 kalır.

**Test:** `testler/test_seri_sayaci.gd` yoksa oluştur (diğer test dosyalarının yapısını kopyala).
`katman_bul(0)=0`, `(9)=0`, `(10)=1`, `(24)=1`, `(25)=2`, `(50)=3`, `(500)=3` kontrol edilsin.

## 3. Adım A: Arka plan halkaları ve blok dalgası (yalnızca görsel)

Dosya: `scriptler/izgara_arka_plan.gd`.

Kullanıcı önizlemede bunu sevdi: merkezden halkalar, seri büyüdükçe sayısı ve parlaklığı artar, nabız
gibi hafifçe büyüyüp küçülür.

Eklenecekler (sabitler dosyanın başında):

```gdscript
const HALKA_ILK_YARICAP := 0.42    # İlk halkanın yarıçapı / kısa kenar.
const HALKA_ARALIK := 0.11         # Halkalar arası / kısa kenar.
const HALKA_KALINLIK := 0.004      # Kısa kenar oranı.
const HALKA_SALINIM := 0.012       # Nabız genliği / kısa kenar.
const HALKA_ALFA := 0.22           # Temel saydamlık.
const HALKA_GECIS := 0.6           # Katman değişince yeni halkanın belirme / çöküş süresi (sn).
const DALGA_HIZI := 1.1            # Blok dalgasının genişleme hızı (kısa kenar / sn).
const DALGA_OMUR := 0.7
const DALGA_ALFA := 0.35
const COKUS_SURESI := 0.5
```

- `var katman := 0` (setter: yeni halka 0'dan `HALKA_GECIS` sürede belirir; azalırsa söner).
  Görünen halka sayısı `katman + 1`. 0. katmanda tek, soluk bir halka olur.
- Halka `i` için renk `Tema.renk("seri_%d" % (i + 1))` (1..4 zaten temada var). Saydamlık
  `HALKA_ALFA * (0.75 + 0.25 * sin(zaman * (2 + katman) + i))`. Yarıçap
  `(HALKA_ILK_YARICAP + i * HALKA_ARALIK) * kisa + sin(zaman * 3 + i) * HALKA_SALINIM * kisa * katman`.
  Merkez ekranın ortası değil **arena merkezi** olmalı; `ayarla(merkez: Vector2)` gibi bir setter ekle
  ve `oyun.gd` arena kurulduğunda çağırsın.
- `func dalga_baslat(guc: float = 1.0)`: listeye `{yas, guc}` ekler. Her karede yarıçap
  `kalkan_yaricapi + yas * DALGA_HIZI * kisa` büyür, saydamlık `DALGA_ALFA * guc * (1 - yas / DALGA_OMUR)`.
  Renk o anki katmanın rengi. Liste en fazla 6 dalga tutar.
- `func cokus_baslat()`: tüm halkalar `COKUS_SURESI` içinde merkeze doğru küçülür ve söner. Bir kez
  `Tema.renk("uyari")` renginde kısa bir parlama yapar. Bitince `katman = 0`.
- Izgara çizgileri: katman başına çizgi saydamlığı `%15` artsın (`cizgi.a *= 1.0 + 0.15 * katman`).
- `_process` şu an yalnızca `nabiz > 0` iken çiziyor. Halkalar sürekli kıpırdadığı için oyun sırasında
  her kare çizilmeli. Menüde mevcut davranış korunsun: `var canli := false` bayrağı ekle, oyun açıkken
  `oyun.gd` true yapsın.
- `Tema.parlama` kapalıysa halkalar ve dalgalar yine çizilsin, ama saydamlık yarıya insin.

`oyun.gd` → `_blok_say()`: her blokta `arka_plan.dalga_baslat(1.0)`. Kıl payında `2.0` (adım 4).

**Test:** `testler/test_izgara_arka_plan.gd` dosyasında katman setter'ı, `dalga_baslat` sonrası
liste uzunluğu (6 sınırı) ve `cokus_baslat` sonrası katmanın 0 olduğu sınansın (zamanı `_process(...)`
ile ilerlet). Ardından `duman_oyun.gd` çalıştırılsın.
**Tablette:** Seri 10, 25 ve 50'yi geçince arkada yeni halka belirmeli. Her blokta merkezden dalga
çıkmalı. Ok kaçınca halkalar içe çökmeli.

## 4. Adım B: Arka tınıyı (pad) duyulur yapmak

Dosya: `autoload/ses.gd`.

- Önce ölç. `araclar/ses_olc.py` adlı küçük bir betik yaz (numpy + `soundfile`; yoksa
  `pip install soundfile`). Betik, verilen `.ogg` dosyalarının RMS ve tepe dB değerlerini yazdırsın.
  Şu dosyaları ölç: `sesler/cekirdek/*/arka_1.ogg` ve bir ok notası (`sesler/neon/nota_64.ogg`).
  Sonucu kullanıcıya tablo olarak göster.
- `const ARKA_KAZANC_DB := 6.0` ekle. `_pad_sesi_guncelle()` içinde doğrusal değeri
  `db_to_linear(ARKA_KAZANC_DB)` ile çarp. (Godot `volume_db > 0` kabul eder.) Menü kısıklığı
  (`MENU_PAD_DB`) aynen çalışmaya devam etsin.
- Ölçümde pad ile nota arasındaki RMS farkı 12 dB'den büyükse başlangıç değerini 9 yap. Kullanıcı
  tablette 4, 6 ve 9 değerlerini deneyip seçecek; değer tek sabitte kalsın.
- Kırpma kontrolü: Master bus'a `AudioEffectLimiter` (ya da `AudioEffectHardLimiter`) ekli değilse
  `_ready()` içinde kodla ekle (eşik -1 dB). Böylece kazanç artınca ses patlamaz.

**Test:** Yalnızca `test_ses*` adlı testler (`ls testler | grep ses`).
**Tablette:** Oyunda arka tını notaların altında açıkça duyulmalı ama onları bastırmamalı.

## 5. Adım C: Seri şarkıyı kurar (ses katmanları ve kırılma)

### 5.1 Kalkan motifi (oyunun ses imzası)

`scriptler/muzik.gd` dosyasına ekle:

```gdscript
# Kalkan motifi: oyunun ses imzası. Seri basamağı, kıl payı ve katman açılışı bu motiften türer.
const KALKAN_MOTIFI: Array[int] = [64, 69, 71, 72]   # Mi–La–Si–Do (La minör), yükselen.
# Nakarat (seri katmanı 3): A bölümünün yerine geçen yükselen melodi.
const MELODI_B: Array[int] = [69, 71, 72, 71, 69, 67, 64, 67, 69, 72, 76, 74, 72, 71, 69, 64]
# Armoni: melodi notasının La minör dizisinde iki basamak üstü (üçlü).
const LA_MINOR: Array[int] = [57, 59, 60, 62, 64, 65, 67, 69, 71, 72, 74, 76, 77, 79]
const BAS_KOKLERI := {"am": 45, "f": 41, "c": 48, "g": 43}
```

- `var katman := 0` ekle. `blok_notasi()` katman 3 iken `MELODI_B`, değilse `MELODI` kullansın; ikisi
  aynı `_nota` sayacını paylaşsın.
- `static func armoni_notasi(midi: int) -> int`: `LA_MINOR` içinde notanın indeksini bulup iki
  basamak üstünü döndürür. Dizide yoksa `midi + 3`; dizi sonunu aşarsa son eleman.
- `func bas_notasi() -> int`: `BAS_KOKLERI[akor_adi()]`.

### 5.2 Yeni ses dosyaları

`araclar/katman_sesleri.py` adlı yeni bir betik yaz. Yapıyı `araclar/topla_sesleri.py` ve
`araclar/ses_uret.py` dosyalarından kopyala; ortak yardımcıları içe aktar, yeniden yazma. Betik
`sesler/katman/` klasörüne şu dosyaları üretsin:

| Dosya | Tarif |
|---|---|
| `bas_45.ogg`, `bas_41.ogg`, `bas_48.ogg`, `bas_43.ogg` | Kısa, yuvarlak bas (sinüs + hafif testere, alçak geçiren ~400 Hz), 0.45 sn, hızlı atak, üstel sönüm. Duyulur düzeyde: tepe -6 dBFS. |
| `parilti.ogg` | Katman 3'te her bloğa eşlik eden, iki oktav üstte kısa çan/ışıltı. 0.25 sn, tepe -14 dBFS. |
| `kirilma.ogg` | Kaset durması: La notasından (220 Hz) 30 Hz'e 0.7 sn'de üstel düşen testere dalga, artı 0.25 sn sönen gürültü çatlaması. Tepe -4 dBFS. |
| `katman_1.ogg` … `katman_3.ogg` | Katman açılış anı: kalkan motifinin 4 notası 70 ms arayla arpej. Katman 1: tek ses. Katman 2: üçlü armoniyle. Katman 3: oktavla ve bas kökle, daha uzun kuyruk. |
| `seri_basamak_1.ogg` … `seri_basamak_5.ogg` | Seri basamağı (10, 20 …): kalkan motifinin son iki notası (Si→Do) + alçak "bum" (60 Hz sinüs, 0.2 sn). Her basamakta bir yarım ton tizleşir; 5'ten sonra 3–4–5 döner (mevcut `seri_notasi` mantığı). |
| `kil_payi.ogg` | Ters zil kabarması (0.25 sn yükselen gürültü + filtre) ardından parlak metalik "ting" (kalkan motifinin Do'su, iki oktav üstte, hafif inharmonik kısmi) ve alçak bir darbe. Toplam ~0.6 sn. |

Armoni için yeni dosya gerekmez: seçili okun mevcut nota dosyası kullanılır
(`Ses.ok_nota_yolu(skin, midi, kademe)`). `MELODI_B` ve armoni notalarının (en tiz 79) tüm ok
skinleri için var olup olmadığını kontrol et. Eksikse ilgili üretici betikte (`araclar/ok_sesleri.py`)
nota aralığını genişletip yeniden üret ve bunu kullanıcıya bildir.

Betiği çalıştır, ardından `--headless --path . --import` ile içe aktar.

### 5.3 `autoload/ses.gd`

```gdscript
const KATMAN_KLASORU := "res://sesler/katman/"
const BAS_DB := -3.0          # Bas katmanı (ok notasına göre).
const ARMONI_DB := -7.0       # Armoni katmanı.
const PARILTI_DB := -6.0
const KIRILMA_SUSMA_DB := -12.0   # Kırılmada pad bu kadar kısılır…
const KIRILMA_SUSMA_SURE := 0.8   # …ve bu sürede eski düzeyine döner.
var seri_katman := 0
```

- `func seri_katmani(k: int)`: `seri_katman = k`, `muzik.katman = k`. Katman yükseldiyse
  `katman_<k>.ogg` çal.
- `blok()`: mevcut melodi notası aynen çalar. Ek olarak:
  katman ≥ 1 ise `bas_<muzik.bas_notasi()>.ogg` (`BAS_DB`);
  katman ≥ 2 ise aynı ok skininin `armoni_notasi(midi)` notası (`ARMONI_DB`);
  katman 3 ise `parilti.ogg` (`PARILTI_DB`).
  Hepsi mevcut `_cal_yol` ve `_nota_seviye` ile çalınsın. `NOTA_HAVUZU` 16'dır; aynı anda 4 ses
  çalabileceği için yetmiyorsa 24'e çıkar.
- `func seri_kirildi()`: `kirilma.ogg` çal. Pad'i `KIRILMA_SUSMA_DB` kadar kıs ve
  `KIRILMA_SUSMA_SURE` içinde geri getir (`_pad_seviye` ve tween mantığını kullan; menü seviyesiyle
  çakışmasın). Ardından `seri_katmani(0)`.
- Mağazadaki ok önizlemesi ve menü demosu katmanlardan etkilenmesin (katman yalnızca oyunda > 0).

**Test:** `test_ses*` testlerine şunları ekle: `armoni_notasi(64)==67`, `armoni_notasi(72)==76`;
katman 3'te `blok_notasi()` `MELODI_B[0]` döndürür; `sesler/katman/` altındaki bütün dosyalar
`ResourceLoader.exists` ile var.
**Tablette:** 10. seride bas, 25'te armoni, 50'de nakarat açıkça duyulmalı. Ok kaçınca kaset
durması sesi gelmeli, müzik çıplak melodiye dönmeli.

## 6. Adım D: Kıl payı yenilemesi

Şu an: 0.08 sn donma (`Carpisma.KIL_PAYI_DONMA`), merkezde küçük bir halka (`efektler.kil_payi`),
köşede "Kıl payı!" yazısı ve `topla_son` sesi.

Yeni his: **"Zaman bir an durdu, ucuz kurtardım."**

1. **Ağır çekim:** `oyun.gd` içine `var _zaman_olcegi := 1.0` ekle. Kıl payında 0.25'e düşsün, ardından
   `KIL_PAYI_YAVAS_SURE := 0.45` sn (gerçek zaman) içinde ease-out ile 1'e dönsün. Bu ölçek yalnızca
   okların hareketine ve üretici zamanlamasına uygulanır; arayüz animasyonlarına uygulanmaz.
   `Engine.time_scale` kullanma. `_donma_kalan` (~1397) nasıl çalışıyorsa onun hemen yanına koy.
   Donma 0.08'den 0.06'ya insin; önce kısa bir donma, sonra ağır çekimden çıkış gelir. Sabitler
   `scriptler/carpisma.gd` dosyasında, mevcut `KIL_PAYI_*` sabitlerinin yanında dursun.
2. **Merkezde görsel:**
   - `efektler.kil_payi`: halka 1.6 kat büyük ve 0.55 sn olsun; kıvılcım sayısı 16 → 28.
   - Kalkan yayı 0.3 sn boyunca `Tema.renk("vurgu")` rengine parlasın (kalkanı çizen yerde bir
     `kil_parlama` 0..1 değişkeni).
   - `arka_plan.dalga_baslat(2.0)`.
   - Ekran kenarında ince bir vinyet: `vurgu` renginde, 0.35 sn'de sönen kenar çerçevesi
     (efektler katmanında `_draw` ile, kalınlık kısa kenarın %3'ü).
   - "Kıl payı!" yazısı köşede kalsın (sayacın yanında). Ayrıca çekirdeğin hemen üstünde küçük ve
     0.5 sn'de solan ikinci bir kopya çıksın (aynı `KIL_PAYI` çeviri anahtarı).
3. **Ses:** `Ses.kil_payi()` artık `sesler/katman/kil_payi.ogg` çalsın (topla_son değil). Ağır çekim
   süresince pad'i -10 dB'e indir ve sonra geri getir; bu "nefes tutma" hissini verir.
4. **Titreşim:** Projede titreşim var mı bak (`grep -rn vibrate`). Yoksa
   `Input.vibrate_handheld(35)` ekle; ama yalnızca ayarlarda titreşim seçeneği varsa ona uy. Seçenek
   yoksa ekleme, kullanıcıya sor.

**Test:** İlgili test dosyaları (`grep -ln kil_payi testler/*.gd`) ve `duman_oyun.gd`.
**Tablette:** Oku son anda bloklayınca oyun bir an yavaşlamalı, kalkan parlamalı, kenarlar
parlamalı ve ayrı bir "ting" sesi gelmeli. Bu sesin seri sesinden farklı olduğu belli olmalı.

## 7. Adım E: Seri sayacı yenilemesi

Şu anki gösterge görsel olarak zengin, ama köşede kaldığı için hissedilmiyor ve sesi ödül sesleriyle
aynı.

1. **Basamak anı merkeze de yansısın:** `hud.seri_basamak()` çağrıldığında ayrıca
   `arka_plan.dalga_baslat(1.6)` olsun ve kalkan bir tur `seri_rengi` ile parlasın (kıl payındaki
   `kil_parlama` mantığını yeniden kullan, renk parametreli olsun). Katman eşiği geçildiyse
   (10/25/50) dalga gücü 2.5 olsun ve `SeriGostergesi`'nde mevcut şok halkası iki kat büyük çizilsin.
2. **Basamaklar arası dolum halkası:** Sayı görünürken etrafında, bir sonraki basamağa
   (`sayi % 10`) ne kadar kaldığını gösteren ince bir yay dolsun (`draw_arc`, `seri_rengi`,
   saydamlık 0.5). Sayı henüz görünmüyorken (ilk 10'dan önce) de yalnızca bu yay görünsün; oyuncu
   ilk basamağa yaklaştığını görsün. Bunun için `SeriGostergesi`'ne `func ilerleme_goster(sayi_: int)`
   ekle; `oyun.gd` her blokta çağırsın.
3. **Kendi sesi:** `Ses.seri_basamak(n)` artık `sesler/katman/seri_basamak_<seri_notasi(n)>.ogg`
   çalsın (topla dosyaları değil). Katman eşiğine denk gelen basamaklarda bunun yerine
   `katman_<k>.ogg` çalar; ikisi üst üste binmesin.
4. Sıfırlanma: mevcut harf dökülmesi kalsın; `uyari` renginde kısa bir parlama eklensin.
   Merkezdeki çöküş zaten `cokus_baslat()` ile geliyor.

**Test:** `test_seri_*` ve `test_hud*` testleri (varsa), `duman_oyun.gd`, `duman_durum.gd`.
**Tablette:** Her 10 blokta merkezde de bir "vuruş" hissedilmeli. Sayacın çevresindeki yay bir
sonraki basamağa yaklaşıldığını göstermeli. Ses, görev toplama sesinden farklı olmalı.

## 8. Bitiş

1. Tam test koşusu: `calistir.gd` → `TUMU GECTI`, `duman_oyun.gd` → `DUMAN GECTI`, `duman_durum.gd`
   → `DUMAN DURUM GECTI`.
2. `docs/PLAN.md` dosyasına yeni bir bölüm ("§ Tatmin paketi") ekle: katman eşikleri, kalkan motifi,
   ses dosyaları ve sabitlerin yerleri. "İlerleme" bölümüne "Gemini uyguladı" notuyla bir satır ekle.
3. Tablete yükleme adımları `CLAUDE.md`'de. Kullanıcı isterse yükle.
4. Commit atma.

## 9. Kapsam dışı (yapma)

- Ok skinlerinin seslerini değiştirmek (yalnızca eksik nota aralığı tamamlanabilir).
- Rush E modu ve bölüm modu: katman sistemi orada kapalı kalır.
- Yeni ayar seçeneği eklemek (kullanıcıya sormadan).
