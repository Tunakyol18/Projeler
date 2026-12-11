# Ritim Modu — Tasarım (2026-12-11)

## 1. Amaç ve neden
Oyuncu **kendi şarkısını** seçer; oyun şarkıyı telefonda "dinler" ve ona özel, ritimli ve ruhlu bir bölüm üretir.
Amaç oyuncunun özgür olması: istediği şarkıyı dinleyerek ona özel güzel bir oyun oynayabilmesi. Yanında, oyunla
gelen ve oyuncu istekleriyle büyüyen lisanslı/özgür bir **hazır şarkı havuzu** olur.

İlk deneme (2026-12-11, `deneme/ritim/`, basit vuruş sesi yakalama) kullanıcının sözüyle **"yavaş, ruhsuz"** çıktı.
Bu tasarım o dersten doğdu: ruh, her vuruşu ok yapmaktan değil, oyunun **şarkının yapısına tepki vermesinden** gelir.

## 2. Oyuncu deneyimi (hedeflenen son hâl)
1. Ana menü → **Ritim**. İlk açılışta birkaç hazır şarkı vardır (mod boş görünmez).
2. **Şarkı ekle** → Android dosya seçici → MP3/OGG/WAV.
3. **"Şarkı dinleniyor…"** ekranı: çekirdek müzikle atar, ilerleme çubuğu. Harita önbelleğe yazılır; ikinci açılış anında.
4. **Şarkı kartı:** ad/sanatçı (dosya etiketinden), süre, tempo, zorluk (kolay/orta/zor), o şarkının rekoru.
5. **Oyun:** şarkı çalar; sakin bölümler yumuşak, nakaratta büyük saldırılar; oklar müzikle atılır.
   Sonda isabet yüzdesi, skor, derece (S/A/B/C).
6. **Kütüphane:** eklenen şarkılar ve her birinin rekoru.
7. İlk kullanımda bir kez **gecikme ayarı** ("vuruşu duyunca dokun", ~10 sn; Bluetooth kulaklıkta önemli).

## 3. Kullanıcının kararları
- **Şarkıya özel hissi veren şey koreografi** (melodi takibi değil):
  - Doğru saldırı doğru zamanda: şarkının bölümleri (kıta, nakarat, köprü, drop…) oyunun saldırılarıyla eşleşir;
    saldırı bölümün başladığı vuruşta başlar.
  - Oklar ritme göre hızlanıp yavaşlar, **ikisi birlikte**:
    - **A — bölüme göre hız** (temel): sakin bölümde oklar yavaş ve seyrek, yoğun bölümde hızlı ve sık.
    - **B — vuruşa göre nabız** (modun **imzası**): ok yolda düz akmaz; her vuruşta ileri atılır, iki vuruş arasında
      yavaşlar. Ok yine **tam vuruş anında** çekirdeğe varır (adillik bozulmaz).
- **Kaybetme: can barı** (osu! gibi): ıskaladıkça azalır, sıfırda şarkı biter; **iyi gidince iyileşir.**
- **Analiz kalitesi: en iyisi.** Yapay zekâ modeli yolu seçildi; telefona taşımanın yolu 2. aşamada bulunacak.
- İş, her biri karar kapısıyla biten aşamalara bölünür (§8). 1. aşama **iki şarkıyla** denenir:
  **Gangnam Style** (net tempo) ve **Despacito** (zor, dembow ritmi). Dosyalar `build/ritim/sarkilar/`.

## 4. Hedefler, hedef olmayanlar, anti-hedefler
**Hedefler:** oyuncunun dosyasından otomatik, şarkıya özel bölüm; vuruş ızgarasına kusursuz oturan oklar;
bölüm yapısına göre saldırı koreografisi; telefonda (Poco Pad) çalışan analiz.

**Hedef olmayanlar (şimdilik):**
- Spotify / YouTube Music / Apple Music şarkıları: DRM'li, başka uygulama okuyamaz. Teknik olarak mümkün değil.
- İnternetten ortak liderlik tablosu ve ses parmak iziyle şarkı tanıma: "Sonra" aşaması.
- Oyuncunun haritayı elle düzenlemesi.
- Melodi/vokal takibi ("bloklar şarkıyı çalsın"): koreografi için gerekmiyor.

**Anti-hedefler (çalışsa bile başarısızlık sayılır):**
- Yavaş ve ruhsuz bölüm: şarkının her yerinde aynı davranan oyun.
- Vuruştan kayan oklar: ok, müziğin vuruşuyla aynı anda varmıyorsa mod başarısızdır.
- Telifli şarkıyı bizim dağıtmamız (oyunla vermek ya da sunucuya yükletip saklamak).

## 5. Kısıtlar
- **Telif:** Oyuncunun kendi dosyasını kendi cihazında oynaması sorun değil (dağıtmıyoruz). Hazır havuzdaki her parçanın
  lisansı (veya telifinin bitmiş olması ve kaydın bize ait olması) kontrol edilir. Bu belge hukuki danışmanlık değildir.
- **Model lisansı:** Seçilen modelin ve ağırlıklarının **ticari kullanıma** izin vermesi şart (bazı müzik modelleri
  ticari kullanıma kapalı; ör. madmom ağırlıkları). 1a'da lisans tablosu çıkarılır; ticariye kapalı olan elenir.
- **Platform:** Godot 4.7 (GL Compatibility), Android; ana cihaz Poco Pad. Web/iPhone sürümü bu modu ilk etapta
  desteklemek zorunda değil.
- **Ses gecikmesi:** cihazdan cihaza değişir; ses saati + gecikme ayarı zorunlu (ilk denemedeki `RitimAkisi` mantığı).
- **Proje kuralları** (AGENTS.md/CLAUDE.md) aynen: renkler temadan, sabit piksel yok, görünen metin `tr()`, görseller
  kodla çizilir, çarpışma mesafe + yön, Türkçe adlar. Şarkı dosyaları ve Python ortamı repoya girmez (`build/`).

## 6. Yaklaşımlar (analiz nasıl yapılır)
Ortak karar: **koreografi motoru baştan Godot'da** yazılır ve analizden sabit biçimli bir dosya (`analiz.json`, §7.1)
okur. Analizi kim yaparsa yapsın (bilgisayarda Python, telefonda model, sunucu) motor değişmez.

| Yol | Artısı | Eksisi |
|---|---|---|
| **1. Yapay zekâ modeli** (Beat This!, All-In-One gibi) | En iyi kalite; zor ritimlerde de güçlü; bölüm etiketi (nakarat, kıta…) verebilir | Telefona taşıma belirsiz; model ağırsa ek modül veya ayrı uygulama gerekebilir |
| 2. Klasik algoritmalar (vuruş takibi, öz-benzerlikle bölüm bulma, enerji) | Hafif, telefonda kolay | Kalite daha düşük olabilir (özellikle reggaeton) |
| 3. İkisini yarıştırmak | Telefon kararı ölçümle verilir | Kullanıcı en iyi kaliteyi istedi; yarıştırma gereksiz uzatma |

**Seçilen: 1 — yapay zekâ modeli** (kullanıcı: "en iyi kaliteyi istiyorum, bir yolu bulunur"). Modelin gerekmediği
basit ölçümler (ör. enerji eğrisi = ses yüksekliği) klasik yöntemle yapılır.

## 7. Mimari
```
şarkı dosyası ──► ANALİZ (değiştirilebilir) ──► analiz.json ──► KOREOGRAFİ MOTORU (Godot) ──► harita ──► oyun
                  1a: Python (bilgisayar)                        saldırı seçimi, hız (A),         oyun.tscn +
                  2 : telefonda model                            nabız (B), ok yerleşimi          ritim akışı
```

### 7.1 `analiz.json` şeması (sürüm 1)
```json
{
  "surum": 1,
  "sure": 219.31,
  "bpm": 132.0,
  "vuruslar": [0.512, 0.967, ...],
  "olcu_baslari": [0.512, 2.330, ...],
  "bolumler": [ { "bas": 0.512, "bit": 15.06, "etiket": "intro" }, ... ],
  "enerji": { "adim": 0.1, "degerler": [0.12, 0.15, ...] },
  "kaynak": { "vurus": "<model adı + sürüm>", "bolum": "<model adı + sürüm>" }
}
// sürüm 2 (1b): "surum": 2, bölümlere "kume": int, ve
// "vurgular": [ { "t": 12.345, "guc": 0.8, "tur": "perkusif" }, ... ]  (bkz. §7.2.1)
```
- Zamanlar saniye, şarkının başından. `olcu_baslari` ⊂ `vuruslar`.
- `etiket` kümesi: `intro, verse, chorus, bridge, inst, solo, break, outro, start, end`
  (All-In-One'ın kümesi; başka model kullanılırsa bu kümeye eşlenir, eşlenemeyen `inst` olur).
- `enerji.degerler` 0..1 normalize (şarkı içinde), `adim` saniye aralıkla.

### 7.2 Koreografi motoru (Godot) — kararlar
- **Bölüm → saldırı:** her bölüme etiketine ve ortalama enerjisine göre bir saldırı (veya serbest akış) atanır.
  Yüksek enerjili nakarat/drop → sert saldırılar (Kıskaç, Girdap…); sakin kıta/intro → hafif akış (Yağmur gibi);
  break/köprü → nefes veya özel desen. Aynı etiketli bölümler (her nakarat) **aynı karakterde** saldırı alır, böylece
  oyuncu şarkının yapısını tanır.
- **Saldırının başlangıcı:** bölümün başındaki ölçü başı.
- **A — hız:** varış süresi bölüm enerjisinden türetilir (yüksek enerji → kısa varış). Geçiş bölüm sınırında olur.
- **B — nabız:** okun yol üzerindeki ilerlemesi zamana göre doğrusal değil; her vuruşun hemen ardından hızlı,
  sonraki vuruşa doğru yavaş ilerler (vuruş başına bir "atılma"). Toplam varış zamanı değişmez: ok tam vuruşta varır.
- **Ok zamanları** vuruş ızgarasına (vuruş, yarım vuruş; zorda çeyrek) oturur; yoğunluk = enerji × zorluk.
- **Adillik:** mevcut kurallar geçerli (`Zorluk.ASGARI_BOSLUK` 0,25 sn; ters yön için daha uzun boşluk).
- Ses saati ve kare gecikmesi telafisi ilk denemedeki `RitimAkisi` gibi (oklar müziğin gerçek konumuna bağlı).

### 7.2.1 Ritim desenleri — kullanıcı kararı (2026-12-11, 1a sonrası)
Saldırılar ritim modunda **rastgele oklarla kullanılmaz** (kullanıcı: "şu an olduğu gibi tamamen rastgele oklarla
kullanamayız"). Saldırı adı ve karakteri kalır (Kıskaç = zıt yönden çift ok, Ping-Pong = ışıklar sırayı gösterir…),
ama okların zamanı ve yönü müzikten gelir. Üçü birlikte:
1. **Tekrar eden yerler aynı desen:** müzikal olarak aynı bölümler (aynı küme) birebir aynı ok dizisini alır;
   ikinci nakaratta oyuncu deseni tanır. Aynı şarkı her zaman aynı haritayı verir (rastgelelik yok / sabit tohum).
2. **Oklar müzikteki gerçek seslere denk gelir:** yalnızca düz vuruş ızgarasına değil, davulun/vokalin vurduğu
   anlara (analize "vurgular" eklenir, §7.1 sürüm 2). Vurgular ızgaranın alt bölümlerine (½, ¼ vuruş) oturtulur.
3. **Yönler müziğin cümlesine uyar:** müzik 2 ölçülük (4/4'te 8 vuruş) cümlelere bölünür; bir cümle boyunca yön
   mantıklı bir desen izler, yeni cümlede desen değişir. Güçlü anlar (ölçü başı + güçlü vurgu) büyük hareketle
   karşılanır (ters yön, Kıskaç çifti).

**Analiz sürüm 2 eki:** `vurgular: [{ "t": float, "guc": 0..1, "tur": "perkusif"|"melodik" }]` (ızgaraya oturtulmuş)
ve her bölümde `kume: int` (müzikal olarak aynı bölümler aynı küme numarasını taşır).

### 7.2.2 Yay modu — oynayarak çıkan kararlar (2026-12-11, 1b sonrası)
- Ritim hissi okun kalkana değmesinden değil, **oyuncunun kalkanı vuruşta çevirmesinden** gelir: her hamle bir dönüş
  (ardışık aynı yön yok). Kıskaç şimdilik yok.
- Ritim modunda **ok yok**: sıradaki hamlenin tarafında kalkana doğru küçülen bir **yay**; değdiği an çevirme anı.
  Yay **2 vuruşta** kapanır; aynı anda sıradaki 3 hamle (soluklaşarak) görünür.
- **Zamanlama derecesi var** (önceki "zamanlama derecesi yok" kararı geri alındı): Mükemmel ±70 ms, İyi ±140 ms,
  Erken (erken dönüp bekleyen), Iska (varışta o yöne bakmayan). Yumuşak: Erken de vuruş sayılır.
- Zorluk = hamle sıklığı: kolay yalnız vuruşlar (sakinde iki vuruşta bir), orta + güçlü davul ara notaları, zor tüm vurgular.

### 7.3 Oyunlaşma — kararlar
- **Can:** ıskalama canı azaltır, sıfırda şarkı biter. Her isabet biraz can verir; art arda isabetlerde (kombo)
  iyileşme hızlanır. Can **çekirdekte** gösterilir: ıskaladıkça çatlar, iyileştikçe kapanır (yeni bar yok). *(Claude önerisi, kullanıcı onayladı.)*
- **Zorluk:** kolay / orta / zor → ok yoğunluğu, saldırı sertliği, can erime hızı. **Kolayda can bitmez.**
- **Skor:** blok başına puan × kombo çarpanı; sonda isabet yüzdesi ve derece (S/A/B/C).
- **Zamanlama notu yok** ("Mükemmel/İyi"): blok, dokunma zamanlamasına değil ok varınca kalkanın yönüne bağlı.

## 8. Program (aşamalar ve karar kapıları)
Kapıdan geçilmeden sonraki aşamaya başlanmaz. Her aşamanın planı o aşamaya gelince yazılır.

| Aşama | Ne yapılır | Kapı |
|---|---|---|
| **1a. Analiz** | Bilgisayarda Python ortamı; aday modellerle iki şarkıdan `analiz.json`. Kulak kontrolü için tıklı kayıt. Lisans tablosu; model boyutu ve süresi ölçülür. | Dinleyince vuruşlar, ölçü başları ve bölümler doğru. Lisansı uygun bir model seçildi. |
| **1b. Koreografi** | Godot'da motor (§7.2), `analiz.json` okur; deneme sahnesinde oynanır. | İki şarkıda kullanıcı "bu bölüm bu şarkı için yapılmış" diyor. |
| **1c. Oyunlaşma** | Çekirdekte can, kombo, skor, derece, zorluk (§7.3). | Oynaması keyifli, zorluk farkı hissediliyor. |
| **2. Telefon** | Seçilen modeli Poco Pad'de çalıştırmak. Seçenekler: (a) ONNX Runtime + GDExtension ile oyunun içinde, (b) ihtiyaca göre indirilen ek modül, (c) ayrı yardımcı uygulama, (d) son çare sunucu (telif/gizlilik nedeniyle istenmiyor). Gerekirse model küçültme (niceleme, damıtma). | Bir şarkının analizi tablette kabul edilebilir sürede (hedef < 30 sn) ve analiz 1a kalitesinde. |
| **3. Ürün** | Menüde Ritim, şarkı ekleme, kütüphane, önbellek, gecikme ayarı, hazır şarkılar, çeviriler. | Yayına hazır. |
| *Sonra* | Ortak liderlik tablosu, ses parmak iziyle şarkı tanıma, istek havuzu. | — |

### 8.1 Aşama 1a ayrıntısı
- **Python ortamı:** `build/ritim/py/` altında sanal ortam (repoya girmez). İndirme ~2–3 GB; kurulumdan önce
  kullanıcı onayı alınır.
- **Analiz betikleri repoda:** `araclar/ritim_analiz/` (Python). Çıktı: `build/ritim/<şarkı>_analiz.json`.
- **Aday modeller:** Beat This! (vuruş + ölçü başı) ve All-In-One Music Structure Analyzer (vuruş, ölçü başı,
  bölüm etiketleri). Enerji: ses yüksekliği (RMS), librosa veya benzeri. Kurulamayan/lisansı uymayan aday elenir,
  gerekçesi yazılır.
- **Kulak kontrolü (tıklı kayıt v2):** ölçü başında güçlü tık, diğer vuruşlarda hafif tık, bölüm değişiminde farklı
  bir ses; ayrıca bölüm listesi (zaman + etiket) konsola ve bir metin dosyasına. Kayıt tam kalitede (44,1/48 kHz).
- **Ölçümler (2. aşamanın girdisi):** her modelin dosya boyutu, bilgisayarda süresi, bağımlılıkları (PyTorch,
  Demucs vb.), ONNX'e dönüştürülebilirliği hakkında not.
- **Godot tarafı:** `analiz.json` okuyucusu + şema doğrulaması (test) 1b'nin ilk görevi olabilir; 1a'ya şart değil.

## 9. Builder'a (plan yazana) kalanlar
- 1a'da hangi Python sürümü/paket sürümleri; Windows'ta kurulum sorunlarının çözümü.
- Mevcut saldırıların (`saldirilar.gd`, `SaldiriAkisi`) vuruş ızgarasına nasıl oturtulacağı (1b planında):
  ritme özel saldırı varyantları mı, mevcut saldırıların zamanlarını ızgaraya yuvarlamak mı.
- Bölüm → saldırı eşleme tablosunun kesin değerleri, enerji → varış süresi eğrisi, nabız eğrisinin biçimi (1b).
- Can, kombo ve skor sayıları (1c).

## 10. İlgili
- İlk deneme: `deneme/ritim/` (ses saati, `RitimAkisi`, deneme sahnesi, kısayol `ritim_dene.bat`), plan
  `docs/superpowers/plans/2026-12-11-ritim-denemesi.md`. Ses saati/senkron kodu 1b'de yeniden kullanılabilir;
  vuruş bulucu (`VurusBulucu`) model analiziyle değiştirilecek.
