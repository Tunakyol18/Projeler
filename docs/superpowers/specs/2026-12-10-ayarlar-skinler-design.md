# Tema sadeleştirme, Ayarlar düzeni, Skinler düzeltmeleri, Menü demosu — Tasarım (2026-12-10)

## 1. Amaç ve neden

Gemini döneminden sonra kullanıcı tablette ve telefonda şu sorunları yaşıyor:
- İki tema (Neon + Siyah-Beyaz) bakım yükü getiriyor; skinlerin sabit renkleri Siyah-Beyaz'da
  bozuk görünüyor. Kullanıcı Siyah-Beyaz'ı istemiyor.
- Ayarlar ekranı dağınık: tüm satırlar başlıksız tek ızgara.
- Skinler ekranı: kaydırma kötü çalışıyor; telefonda kartlar/tuşlar küçük; geri tuşu yanlış yerde;
  ayrı "Bitişi önizle" tuşu gereksiz; **ok seslerini dinlerken art arda dokunup yanlışlıkla skin
  satın aldı** (2 dokunuşlu onay, dinleme dokunuşuyla çakışıyor); Skinler açıkken altta ana menünün
  Ayarlar tuşu görünüyor ve basınca bir şey olmuyor.
- Ana menünün arkasındaki otomatik oynanış (demo) küçültülmüş; kullanıcı oyundaki boyutunda istiyor.

Bu iş, ardından gelecek **arayüz yenilemesinin** (yeni kodla çizilen tuş tasarımı, ana menünün
dolu görünmesi, Ayarlar tuş yerleşimi) öncesindeki temizlik adımıdır. Bu yüzden burada **yeni görsel
tuş tasarımı yapılmaz**; mevcut `ArayuzStil` kullanılır, yalnızca boyutlar büyütülür.

## 2. Hedefler, hedef olmayanlar, anti-hedefler

**Hedefler**
- Tek tema: Neon.
- Ayarlar: başlıklı bölümlerden oluşan tek liste (Ses / Dil / Görüntü / Oyun).
- Dil listesi çeviri tablosundan otomatik gelir (yeni dil = CSV'ye sütun).
- Skinler: dokunuş asla satın almaz; satın alma basılı tutarak; düzgün kaydırma; geri tuşu sağ altta;
  çekirdeğe dokununca bitiş önizlemesi; telefonda büyük kartlar; altta menü tuşu görünmez.
- Menü demosu oyundaki ölçekte.

**Hedef olmayanlar**
- Yeni tuş şekli/renk/ışıma tasarımı, ana menü yerleşimi, Ayarlar satır içi tuş yerleşimi
  (sonraki arayüz işi).
- Rekor sıfırlamayı kaldırmak (ileride ayrıca).
- Yeni dil eklemek (yalnızca altyapı).

**Anti-hedefler**
- Kaydırırken ya da sesi dinlerken yanlışlıkla satın alma — kesinlikle olmamalı.
- Mevcut kayıtların bozulması (açılmış skinler, mavi ok, rekor, dil kaybolmamalı).
- Eski kayıttaki `tema = "siyah_beyaz"` yüzünden çökme veya renksiz ekran.

## 3. Kısıtlar
- Proje kuralları (CLAUDE.md): sabit piksel yok (kısa kenara göre), arayüz renkleri `Tema`'dan,
  metinler `tr()`, görseller `_draw()`, Türkçe adlar, ayar sayıları dosya başında `const`.
- Skin çizimlerindeki kendi renkleri (`cekirdek_cizim`, `kalkan_cizim`, `ok_cizim`) **bilinçli istisna**
  olarak kalır: skinin kimliğidir. Bu istisna CLAUDE.md'ye yazılır.
- Testler: `calistir.gd` → `TUMU GECTI`, iki duman testi geçmeli.

## 4. Değerlendirilen yaklaşımlar

**Ayarlar şekli**
- **A) Tek liste, başlıklı bölümler — SEÇİLDİ (kullanıcı).** 9 ayar bir bakışta; telefonda gerekirse
  dikey kaydırma. Sekmeli yapı her sayfayı boşaltır, "boş görünmesin" isteğine ters.
- B) Sekmeler (Ses/Dil/Görüntü/Oyun) — reddedildi.

**Satın alma**
- **Basılı tutma + soldan sağa dolan yarı saydam kaplama — SEÇİLDİ (kullanıcı).**
- Ayrı "Al" tuşu — kullanıcı basılı tutmayı seçti.
- Mevcut 2 dokunuşlu onay — kaldırılıyor (yanlış alıma yol açtı).

**Arayüz görünümü için hazır tema/repo** — reddedildi (bu iş için): hazır Godot temaları PNG ya da
standart StyleBox tabanlı, "dikdörtgen içinde yazı" görünümünü çözmüyor ve neon kimlikle uyuşmuyor.
Sonraki arayüz işinde kodla çizilen kendi tuşumuz yapılacak (Godot 4 UI Juice Kit, MIT, esin kaynağı).

**Kaydırma**
- **Kendi sürükleme takibimiz — SEÇİLDİ (Claude).** Godot `ScrollContainer` tuşların üstünde
  sürüklemeyi kötü yönetiyor (sürükleme sonunda kartın `pressed` tetiklenmesi). Bölümler ekranındaki
  sürükleme mantığı (eşik, fiske, uçta lastik direnç — `arayuz/bolumler_ekrani.gd`) dikey yöne
  uyarlanır. Sürükleme eşiği aşılınca o parmağın kart dokunuşu/basılı tutması iptal olur.

## 5. Kararlar (nasıl)

### 5.1 Tema kaldırma
- `autoload/tema.gd`: `siyah_beyaz` tanımı ve tema seçimi (`SIRA`, `sec`, `sonraki`, kayıttan okuma)
  kalkar; `Tema.renk()`, `Tema.efekt()`, `parlama` aynen kalır.
- `autoload/kayit.gd`: `tema` alanı kalkar; eski dosyadaki `ayarlar/tema` değeri okunmaz (yok sayılır).
- Ayarlar'daki Tema satırı ve `TEMA*` çevirileri kalkar.
- Testler (`test_tema`, `test_kayit`, `duman_durum`) güncellenir; Siyah-Beyaz'a özgü testler silinir.
- PLAN.md §5.7'ye not: tek tema Neon (2026-12-10).

### 5.2 Ayarlar — başlıklı tek liste
Sıra ve içerik:
```
SES       Ses [Açık|Kapalı] · Ses düzeyi (kaydırıcı) · Arka tını [Açık|Kapalı]
DİL       [Türkçe] [English] (+ ileride eklenenler)
GÖRÜNTÜ   Parlama [Açık|Kapalı] · FPS sayacı [Açık|Kapalı]
OYUN      Öğreticiler [Sıfırla] · Rekor [Sıfırla → Emin misin? → Sıfırlandı]
```
- Bölüm başlıkları vurgulu, satır adlarından büyük; yeni çeviri anahtarları: `AYAR_SES`, `AYAR_DIL`,
  `AYAR_GORUNTU`, `AYAR_OYUN` (TR + EN).
- Liste pencereye sığmazsa dikey kaydırılır (5.4'teki sürükleme takibi burada da kullanılır).
- Satır içi tuş yerleşimi şimdilik mevcut haliyle kalır (sonraki arayüz işi).

### 5.3 Dil altyapısı
- `Kayit.DILLER` sabit listesi yerine diller çeviri tablosundan gelir: `TranslationServer`'a yüklü
  dillerden (`project.godot` → `locale/translations`) ya da CSV başlık satırından okunur
  (uygulayıcı seçer; Android/Web dışa aktarımında da çalışmalı).
- Her dilin kendi adı tabloda bir anahtarla durur: `DIL_ADI` (o dilin kendi dilinde: "Türkçe",
  "English"). Ayarlar'daki dil tuşları bu listeden ve bu adlardan otomatik kurulur.
- Yeni dil ekleme adımı belgeye yazılır (CSV'ye sütun + `DIL_ADI`, yeniden içe aktarma,
  `project.godot`'a çeviri dosyası). Kayıtlı dil artık listede yoksa sistem diline düşülür.

### 5.4 Skinler ekranı
- **Kaydırma:** 4. bölümdeki kendi sürükleme takibi; fiske ile kayma ve uçlarda lastik direnç.
- **Dokunuş (kısa):**
  - Ok sekmesi: okun sesini dinletir (bugünkü gibi sıradaki melodi notası).
  - Çekirdek sekmesi: o çekirdeğin bitiş (ölüm + "Ama reddetti") önizlemesi kartın içinde oynar ve
    çekirdeğin müziği dinletilir (kilitliyse geçici; ekrandan çıkınca kayıtlı çekirdeğe döner).
    Ayrı "Bitişi önizle" tuşu ve `SKIN_ONIZLE` çevirisi kalkar.
  - Kalkan sekmesi: önizleme yok (bugünkü gibi).
  - Açık (sahip olunan) skine kısa dokunuş: onu takar (bugünkü gibi) + yukarıdaki dinletme/önizleme.
  - Kilitli skine kısa dokunuş: **asla satın almaz**; yalnızca dinletir/önizler.
- **Satın alma — basılı tutma:**
  - Kilitli ve bakiyesi yeten bir kartta parmak basılı kalınca kart soldan sağa yarı saydam bir
    kaplamayla dolar (`SATIN_ALMA_TUTMA` ≈ 0,8 sn, ayar sabiti). Dolunca satın alınır, takılır,
    `hak` sesi çalar, kısa bir parlama olur.
  - Parmak erken kalkarsa ya da sürükleme eşiği aşılırsa dolum iptal olur ve kaplama hızla geri çekilir.
  - Bakiye yetmiyorsa dolum başlamaz; kart kısa bir "yetersiz" titremesi/rengi verir.
  - Kartta kilitliyken fiyat (mavi ok ikonu × N) ve küçük bir "basılı tut" ipucu görünür
    (`BASILI_TUT_AL` çevirisi). Kaplama rengi temadan (`mavi_ok` ailesi).
- **Geri tuşu:** sağ alt köşe, güvenli alana saygılı (Bölümler ekranındaki gibi). Başlık + bakiye üstte.
- **Telefon boyutları:** dikeyde 2 sütun korunur, kartlar ve sekme tuşları belirgin büyür
  (dokunma hedefi en az ~ kısa kenarın %12'si — uygulayıcı oranı ayar sabiti yapar). Tablet yatay
  3 sütun aynı kalır.
- **Altta görünen menü tuşu:** Skinler (ve Ayarlar) açıkken ana menü tuşları gizlenir/devre dışı
  kalır; pencere kapanınca geri gelir.

### 5.5 Menü demosu
- `Yerlesim.MENU_OLCEGI` 1,0 olur: menü arkasındaki demo arenası oyundaki boyutta. Menü öğeleri
  demoyla çakışırsa demo yine de tam boy kalır; menü yerleşimi sonraki arayüz işinde ele alınır.
  (Dikeyde sığma sınırı `sigan` mevcut kodda kalır; yalnızca sabit küçültme kalkar.)
- Menüden oyuna geçiş animasyonu ölçek farkı olmadan yalnızca konum kaydırır.

### 5.6 Kalan temizlikler (bu işe dahil, küçük)
- `test_muzik.gd :: test_melodi_notalari_dosyalarla_ayni` yeni ses düzenine göre yeniden yazılır
  (standart ok → `sesler/neon/nota_*`, diğer oklar → `sesler/oklar/<ok>/nota_<midi>_<k>.ogg`).
- `duman_oyun.gd` yeni tempoya (§31: 1. kademe 40 sn) uyarlanır; 6 koşuda 6 geçmeli.
- `araclar/web_yayinla.ps1` içindeki silinmiş `docs/iphone-rehberi.md` atfı kaldırılır.
- `AGENTS.md` eski kurallarıyla geri getirilir (Gemini'nin sildiği proje kuralları), skin rengi istisnası
  ve tek tema notu eklenir.
- PLAN.md: yeni §34 (bu iş, İlerleme + tablette deneme adımları), §32'deki "kalp ücretsiz" düzeltmesi
  (artık kristal ücretsiz, kalp 5), son commit'in (çekirdek müzikleri, ok sesleri, ses stili ayarının
  kalkması) kaydı, silinmiş plan dosyası bağlantılarının temizlenmesi.

### 5.7 Okuyucu kontrolünden sonra netleşenler (Claude'un kararı, kullanıcı düzeltebilir)
- **Girdi sahibi:** Skinler'de kartlar `Button.pressed` kullanmaz; dokunma, tutma, bırakma ve
  sürükleme tek bir ham dokunuş işleyicisinden gelir. Yalnızca ilk parmak izlenir.
  - Kısa dokunuş = sürükleme eşiğinden ve dolum bitmeden önce bırakma.
  - Dolum bitince satın alınır; parmak sonra kalkınca ayrıca dokunuş sayılmaz.
  - Eşiğin altındaki küçük kaymalar tutmayı bozmaz; eşik aşılınca tutma iptal, kaydırma başlar.
- **Zamanlama:** Ok sesi parmak değer değmez çalar (anında geri bildirim; tutarak alırken de çalması
  zararsız). Çekirdek bitiş önizlemesi ve müziği yalnızca kısa dokunuş bırakılınca başlar (tutarak
  alırken önizleme oynamaz). Takma (açık skin) de bırakınca olur.
- **Çekirdek önizlemesi:** mevcut kart içi demo (`_demo_t`, `CekirdekCizim.olum_ciz` / tamir) kullanılır,
  yeni bir bitiş ekranı çizimi yapılmaz. Aynı anda tek kart önizler; yeni dokunuş baştan başlatır.
- **Açık çekirdeğe dokunuş:** hemen takılır ve kaydedilir; müzik o çekirdekte kalır. Yalnızca kilitli
  önizlemelerde ekrandan çıkınca kayıtlı çekirdeğe dönülür.
- **Menü tuşları:** Skinler veya Ayarlar açıkken ana menü görünmez ve dokunuş almaz (diğer ekranlar
  zaten menüyü kapatıyorsa dokunulmaz).
- **Dil sırası:** Türkçe, İngilizce, sonra dil koduna göre.
- **Eski kayıt:** `ayarlar/tema` değeri okunmaz; bir sonraki kayıtta dosyaya yazılmadığı için kendiliğinden
  düşer. Rekor, dil, skinler ve mavi ok başka anahtarlarda durduğundan etkilenmez.
- **Ayarlar satırları:** bu işte boyutları değişmez (arayüz işine kalır); liste kaydırması aynı sürükleme
  takibiyle çalışır.

## 6. Sıra (her adım ayrı test edilir)
1. Kalan temizlikler (testler yeşile döner) — 5.6.
2. Tema kaldırma — 5.1.
3. Ayarlar başlıklı liste + dil altyapısı — 5.2, 5.3.
4. Skinler: kaydırma + geri tuşu + menü tuşlarını gizleme + telefon boyutları.
5. Skinler: dokunuş/önizleme + basılı tutarak satın alma.
6. Menü demosu tam boy — 5.5.
7. Tam test koşusu, APK, tablete yükleme; kullanıcı telefonda ve tablette dener.

## 7. Uygulayıcıya kalanlar
- Sürükleme takibinin Bölümler'den ortak bir yardımcıya mı çıkarılacağı yoksa Skinler'e mi
  uyarlanacağı.
- Dil listesinin kaynağı (TranslationServer mı CSV başlığı mı) — dışa aktarılmış oyunda çalışmalı.
- Kaplama animasyonunun ayrıntısı (kenar parlaması, geri çekilme süresi), "yetersiz" tepkisi.
- Oran ve süre sabitlerinin kesin değerleri.
