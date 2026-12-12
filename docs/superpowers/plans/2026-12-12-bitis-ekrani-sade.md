# Bitiş ekranı sadeleştirme + Mavi Ok çubuğu ok şeklinde + elle toplama — Uygulama Planı

> **For agentic workers:** Görevleri sırayla, TDD ile uygula (önce test, kırmızıyı gör, sonra kod). Commit YAPMA. Tablete yükleme YAPMA.

**Neden (kullanıcı, 2026-12-12, tablette yatay deneme sonrası):** Yatay bitiş ekranı çok karışık: "Sıradaki görev"
kartı ağlayan çekirdeğin ve sözün üstüne biniyor, mavi ok sayısı iki kez yazıyor, rekor yazısı küçük, söz
("Bu kadar zor olmamalı" vb.) görünmüyor. Ödüllerin kendiliğinden toplanması da istenmiyor: oyuncu oklarını
Görevler'den **elle** toplasın, toplama anı animasyonlu ve sesli olsun.

**Bağlam:** `CLAUDE.md`, `docs/PLAN.md` §41 ve §44, önceki planlar `2026-12-12-odul-dongusu.md` (Global Constraints:
komutlar, klasör) ve `2026-12-12-caylak-gorevlere.md`. Çalışma klasörü:
`C:\Users\tunak\Projeler\.claude\worktrees\gifted-archimedes-e03c76`.

**Kurallar hatırlatma:** sabit piksel yok (boyutlar kısa kenardan), renk yalnız `Tema.renk(...)`, metin yalnız
`tr()` + `ceviri/metinler.csv` (en, tr), görsel `_draw()` ile, ayar sayıları dosya başında `const`.

## Review Focus
1. Ana oyun ölümünde artık **hiçbir ödül kendiliğinden toplanmaz**; bitiş ekranı yalnızca bilgi verir.
2. Bitiş ekranında hiçbir öğe ağlayan çekirdek alanına (`_aglayan_alani`) ve birbirine binmez — yatayda ve dikeyde.
   `test_bitis_ekrani` buna yatay (1600×1000) ve dikey (1000×1600) için çakışma testi içerir.
3. Mavi ok sayısı ekranda **tek yerde** yazar.
4. Görev bildirim kuyruğu ve toplama animasyonu düğmeleri hiç engellemez (`mouse_filter = IGNORE`).

---

### Task 1: Kendiliğinden toplama kalkar, koşuda bitenler listelenir

**Files:** `scriptler/oyun.gd`, `autoload/kayit.gd`, `arayuz/odul_cubugu.gd`; testler ilgili dosyalar.
- `oyunu_bitir`'deki `Kayit.gorevleri_topla()` çağrısı kalkar. `gorevleri_topla` başka yerde kullanılmıyorsa fonksiyon ve
  testleri silinir.
- `oyun.gd`: `var _kosuda_bitenler: Array[String] = []` — koşu başında (ana oyun ve bölüm, devamla değil yeni koşuda)
  temizlenir; `_gorev_bitti(idler)` her çağrıda bunlara ekler (yinelenmez). Koşu sonu sayaçları (`kosu`, `skor_tek`,
  ölüm sayaçları vb.) dönen id'leri de mutlaka `_gorev_bitti`'den ya da aynı listeye ekleyerek geçirir — hiçbir yol atlanmaz.
  Liste hem görev hem başarım id'si tutabilir.
- `_bitis_hazirla` ve bölüm bitişi: `"gorev_odulleri"` kalkar, yerine `"biten_gorevler": _kosuda_bitenler.duplicate()`.
  `bakiye_once` yalnızca çubuktan kazanılanı düşer.
- `OdulCubugu`'dan görev ödülü fazı tamamen kalkar (`FAZ_GOREV`, `GOREV_ARASI`, `GOREV_AZAMI`, görev satırı ve özet,
  `baslat`'ın `gorevler` parametresi). `_siradaki_gorev()` ve `"siradaki_gorev"` anahtarı da kalkar (Task 3'te kart silinir).
- [ ] Testler: ölümden sonra biten görev toplanmamış kalır (`toplanan_gorevler` değişmez, `mavi_ok` yalnız çubuk kadar artar);
  koşuda biten id'ler `biten_gorevler`'de, yeni koşuda liste boş; devamda önceki bitenler korunur.

### Task 2: Mavi Ok çubuğu → büyük yatay mavi ok

**Files:** `arayuz/odul_cubugu.gd`, `scriptler/mavi_ok_cizim.gd`, `arayuz/bitis_ekrani.gd`; Test `test_odul_cubugu.gd`.

Görsel (MaviOkCizim ikonunun aynı deseni, yatay ve uzun):
- Yeni `static func yatay_ok_ciz(tuval, sol: Vector2, uzunluk: float, kalinlik: float, dolum: float, zaman: float, alfa := 1.0)`
  `MaviOkCizim`'e eklenir: kuyruk solda (tüy/fletching iki çizgi), gövde, sağda üçgen ok başı — `ikon_ciz` ile aynı renk
  anahtarları (`mavi_ok`, `mavi_ok_parilti`, `mavi_ok_cekirdek`) ve oranlar (baş eni ≈ 2× gövde kalınlığı).
  - **Boş kısım:** gövde ve baş soluk (`mavi_ok`, alfa 0.22) + ince dış hat.
  - **Dolu kısım:** kuyruktan `dolum` (0..1, gövde boyunca) noktasına kadar tam `mavi_ok` + parlak iç çekirdek çizgisi +
    hale (`Isima`) + yalnız dolu kısım içinde kayan beyaz parıltı (glint). Ok başı yalnız dolum 1.0 olunca tam parlar.
- **Yıldız kıvılcımları:** `YILDIZ_ORANLARI := [0.12, 0.28, 0.44, 0.60, 0.76, 0.92]` — sırayla gövdenin **üstünde ve
  altında** (tek-çift), gövdeden ~1.6 kalınlık uzakta, `yildiz_ciz` ile. Dolum o orana ulaşmadıysa küçük (0.55×) ve
  sönük (alfa 0.25), yanıp sönmez; ulaşınca tam boy, `ikon_ciz`'deki gibi yanıp söner ve **yandığı an** 0.25 sn'lik
  büyüyüp-oturma (1.0→1.6→1.0) + küçük ışık patlaması yapar.
- Boy: ok uzunluğu üst kutu eninin ~%62'si, gövde kalınlığı kısa kenarın ~%2.6'sı (const; eskisinden belirgin büyük).
- **Sayaç yazısı:** ok başının sağında `"9/35"` (`dolum/hedef`), skorla aynı yazı tipi (bitiş ekranındaki skor fontu),
  renk `mavi_ok_cekirdek`, boy kısa kenarın ~%4'ü, gövdeyle dikey ortalı. Dolum animasyonunda sayı da tık tık artar.
- Kalkanlar: çubuğun eski balance sayısı ve `CUBUK_KALAN` ("Sonraki mavi oka … ok") ipucu kalkar (çeviri satırı da,
  başka yerde kullanılmıyorsa). Günün ilki ×2 / rekor +10 rozeti okun üstünde ortalı küçük yazı olarak kalır, okla çakışmaz.
- **Tek bakiye:** mavi ok bakiyesi yalnız bitiş ekranının alt stok sayacında (`_mavi_stok_ciz`) yazar. Ok dolunca kopan
  küçük mavi ok o sayaca uçar: `OdulCubugu.bakiye_hedefi: Vector2` (global) bitiş ekranınca verilir; stok sayacı
  `odul_cubugu.gosterilen_bakiye()` değerini gösterir ve her varışta zıplar (mevcut `ZIBRIT_SONME`). Dolum tıkları ve
  doluşta `"hak"` sesi mevcut haliyle kalır.
- [ ] Testler: `yatay_ok_ciz` hata vermeden çizer (dolum 0, 0.5, 1); yanan yıldız sayısı dolumla doğru (`yanan_yildiz_sayisi(dolum)`
  gibi saf bir yardımcı); sayaç metni `"9/35"` biçiminde; çubukta artık bakiye yazısı yok.

### Task 3: Bitiş ekranı yerleşimi

**Files:** `arayuz/bitis_ekrani.gd` (ve sahnesi gerekiyorsa), `arayuz/ikon_cizim.gd`; Test `test_bitis_ekrani.gd`.
- **Sıradaki görev kartı tamamen kalkar** (`siradaki_*` düğümleri/alanları, `_gorev_satirlarini_kur`, `_siradaki_gorevi_goster`,
  `_siradaki_kart_yerlesimi`, `KART_EN`, ilgili çeviriler başka yerde kullanılmıyorsa).
- Dikey sıra (yatay ve dikeyde aynı, tek sütun, ortalı): başlık → **skor satırı** → **söz** → **mavi ok çubuğu** →
  (ağlayan çekirdek alanı) → stok sayacı → düğmeler. Yatayda dikey boşluk yetmezse önce söz ve çubuk küçülür
  (mevcut `olcek` mantığı), hiçbir şey üst üste binmez.
- **Rekor:** "Rekor" kelimesi kalkar. Skorun sağında, dikey ortalı: yeni `IkonCizim` ikonu `"kupa"` (kupa silueti, kodla
  çizilir) + rekor sayısı; boy skor yazısının ~%50'si (eskisinden belirgin büyük), renk `rekor`. Yeni rekorda bu öğe
  gizlenir (skor zaten rekor; mevcut yeni-rekor gösterisi aynen kalır). `REKOR_*` çevirisi kullanılmıyorsa silinir.
- **Söz:** boyu mevcut söz boyunun ~1.4 katı, renk `vurgu` + neon ışıma (`_neon_etiket`), hafif nabız (mevcut tween)
  kalır; skor satırının hemen altında, ortalı, en fazla 2 satır.
- [ ] Testler: yatay 1600×1000 ve dikey 1000×1600'de başlık, skor, rekor, söz, çubuk, stok, düğme dikdörtgenleri ve
  `_aglayan_alani` ikişer ikişer kesişmez; rekor etiketinde "Rekor" kelimesi yok; yeni rekorda rekor öğesi gizli.

### Task 4: "Görev Tamam" bildirim kuyruğu (sol üst)

**Files:** yeni `arayuz/gorev_kuyrugu.gd` (`class_name GorevKuyrugu`, Control), `arayuz/bitis_ekrani.gd`, `ceviri/metinler.csv`;
Test yeni `testler/test_gorev_kuyrugu.gd` (+ `calistir.gd` listesine ekle).
- Bitiş ekranı açılınca `biten_gorevler` boş değilse, güvenli alanın **sol üst** köşesinde kutucuklar belirir.
  Kutu: koyu panel (`arka_plan_ic` zemin, `durum_rengi("tamam")` ince kenar ve hafif ışıma), solda `IkonCizim` `"tik"`;
  üst satır küçük **"Görev Tamam"** (başarımsa **"Başarım Açıldı"**), renk `durum_rengi("tamam")`; alt satır görevin adı
  (`tr(id)`), kalın, `yazi`. En kısa kenarın ~%36'sı en; yükseklik içerikten.
- Davranış (sabitler dosya başında): `GORUNEN_EN_FAZLA := 2`, `KALMA := 1.8`, `KAYMA := 0.3`, `BASLAMA_GECIKMESI := 0.6`.
  1. Başta ilk iki kutu üst üste belirir (ikincisi 0.15 sn sonra; soldan hafif kayıp solarak gelir).
  2. `KALMA` sonra **üstteki yukarı kayıp solarak kaybolur**, alttaki üst yuvaya kayar; sırada başka varsa o
     **aşağıdan gelip** alt yuvaya yerleşir (solarak).
  3. Liste bitene kadar sürer; son kutular da `KALMA` sonra aynı şekilde çıkar (ekran temiz kalır).
  4. Her kutu belirirken `Ses.cubuk_tiki(i)` (yükselen nota). Kuyruk `mouse_filter = IGNORE`; düğmeleri engellemez.
  5. Bitiş ekranı kapanınca/yeniden açılınca kuyruk sıfırlanır.
- Bölüm zaferindeki `basarim_etiket` kalkar; aynı bilgi bu kuyrukla gösterilir.
- Çeviri: `GOREV_TAMAM` = "Mission Complete" / "Görev Tamam"; `BASARIM_TAMAM` = "Achievement Unlocked" / "Başarım Açıldı".
- [ ] Testler (zamanı elle ilerleterek, `_process(delta)` çağırarak): 3 id → başta 2 görünür; `KALMA+KAYMA` sonra ilk
  gitmiş, 2. üstte, 3. altta; sonunda hiç kutu yok; boş listede hiç kutu yok; başarım id'si "Başarım Açıldı" başlığı alır.

### Task 5: Görevler ekranında elle toplama animasyonu ve sesi

**Files:** `arayuz/gorevler_ekrani.gd`, yeni `arayuz/toplama_gosterisi.gd` (`class_name ToplamaGosterisi`, Control, çizim katmanı);
Test `test_gorevler_ekrani.gd`.
- Görevler ekranı başlığının sağına **bakiye hapı** eklenir (mavi ok ikonu + `Kayit.mavi_ok`, ana menüdeki rozetin aynısı).
- `topla(id)` başarılı olunca (Kayit hemen güncellenir, mantık değişmez):
  1. Topla düğmesi 0.25 sn büyüyüp oturur (1.0→1.25→1.0) + küçük ışık patlaması.
  2. Düğmeden bakiye hapına **ödül kadar** küçük mavi ok (`MaviOkCizim.ikon_ciz`, en fazla 8 görsel) 0.08 sn arayla,
     hafif kavisli yolla 0.45 sn'de uçar.
  3. Her varışta hap sayısı +1 artar ve zıplar, `Ses.cubuk_tiki(i)` (yükselen nota); ödül 8'den büyükse son varış
     kalanı ekler. Son varışta `Ses.an_cal("hak")`.
  4. Hap animasyon sırasında gösterilen değeri, bitince `Kayit.mavi_ok`'u gösterir. Animasyon dokunuşu engellemez;
     art arda toplanan görevlerin okları birlikte uçabilir.
- [ ] Testler: topla sonrası gösteri aktif ve uçan ok sayısı `min(odul, 8)`; zaman ilerletilince hap değeri
  `Kayit.mavi_ok`'a ulaşır; toplanamayan görevde gösteri başlamaz.

### Task 6: Bitiriş
- [ ] Tam koşu `TUMU GECTI`, iki duman, `--quit` temiz.
- [ ] `docs/PLAN.md` §44'e not: "2026-12-12: bitiş ekranı sadeleşti (sıradaki görev kartı kalktı, sol üstte Görev Tamam
  kuyruğu), mavi ok çubuğu ok şeklinde, ödüller yine Görevler'den elle toplanır (animasyonlu)". İlerleme'ye bir satır.
- [ ] Rapor: ne yapıldı, sapmalar, test sonuçları. APK derleme yapma (Claude yapar).
