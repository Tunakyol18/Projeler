TheShield (Godot 4.7) projesindesin. Önce CLAUDE.md'yi ve docs/superpowers/plans/2026-12-14-uzun-oyun-taslak.md
(madde 2, Bumerang) dosyalarını oku. `uzun-oyun` dalındasın (`git branch --show-current` ile doğrula);
dal değiştirme, commit atma, push yapma.

Bumerang alt adımları: 5a ok döngüsü, 5b sarı, 5c rüzgar — **hepsi bitti** (`scriptler/bumerang.gd`,
`ok.gd`, `testler/test_bumerang.gd`). **5d: saldırının kendisi (bu adım).** Rüzgar görüntüsüne dokunma.

## Görev 5d: BUMERANG saldırısı (sonsuz mod, 250. sn'den sonra)

Kullanıcının tarifi (birebir): "Saat yönünde her yönden birer ok gelsin. İlk ok sağdan geldi, çarptı,
geriye dönerken alttan biri daha geldi, onu da blokladık; diğerleri de geldi ve en son üstteki oku da geri
yolladık. Kalkanı tekrar sağa çevirdiğimizde bumerang ok tam geri dönerken arkasından daha hızlı 2 ok gelsin.
Aynı şekilde aşağıdan da. Belli bir ritim olmalı, öğrenilebilmeli. İlk gelişi normal ok ile aynı hızda.
Bumerang, geri dönen oklar biraz hız kaybettiği ve arkadan gelen düz oklar daha hızlı kaldığı için çakma
bir Aldatmaca olsun."

Kalıp (250–500, sabit ritim):
| Aşama | Olan |
|---|---|
| 1. tur | Başlangıç kenarı **rastgele** (4 kenardan biri), sonra saat yönünde 4 kenardan birer **rüzgarlı bumerang**, normal hızda, eşit aralıklarla. Her biri kalkana çarpıp kendi kenarına seker ve **bekler**. |
| 2. tur | 4. bumerang bloklandıktan sonra, **1. turdaki sırayla** her kenarın bumerangı tek tek geri döner (biraz yavaş). Her dönüşte **aynı kenardan, arkasından 2 hızlı düz ok** çıkar ve bumerangı sollayıp **ondan önce** varır. Oyuncunun o kenardaki sırası: hızlı, hızlı, bumerang. Sonra sıradaki kenar. |
Toplam 4 bumerang + 8 düz ok. Sarı yalancıdır (`"yalanci_sari": true`, 5b hazır): sarı bumerangda kalır.

500+ (rastgele kalıp): başlangıç kenarı, dönüş yönü (saat / ters), arkadan gelen hızlı ok sayısı (1–3)
rastgele. Bu, madde 4'teki `"cesitli_den"` / `Saldiri.varyant()` yapısıyla yapılmalı (zaten var).

**Önemli zamanlama sorunu (çöz ve raporla):** 5a'da sekme+bekleme süresi tek bir sabit
(`Bumerang.DONUS_GECIKMESI` = 1 sn). Ama bu kalıpta bumeranglar **4. blok bitene kadar bekleyip sırayla**
dönmeli; yani her bumerangın bekleme süresi farklı. Çözüm: dönüş gecikmesi **ok başına** verilebilsin
(saldırı adımından gelen deterministik değer; verilmezse sabit). Yine kare hızından bağımsız ve kesin olsun
(5a'daki delta birikimi kuralı aynen). Varış/adillik hesapları (`ikinci_varis_suresi`, `SaldiriAkisi` varışları,
`Saldiri.gereken_gecikme`) ok başına gecikmeyi kullansın.

**Sollama garantisi:** hızlı oklar bumerangın dönüşü başladıktan sonra (ya da aynı anda) aynı kenardan
çıkmalı ve **kesin** ondan önce varmalı; aralarında adillik sınırı (`Saldiri.ASGARI_AYNI_YON` vb.) korunmalı.
Gerekirse hızlı okların süre çarpanını (<1) ve/veya `Bumerang.DONUS_SURE_CARPANI`'nı ayarla. Kullanıcı
dönüş için "birazcık hız kaybetsin" dedi; şu an 1.45 — sollama için gerekmedikçe artırma, mümkünse azalt.
Saldırı tanımına ritmi (aralıklar, hızlı ok hızı, dönüş gecikmeleri) okunur sabitlerle yaz.

Saldırı tanımı:
- `scriptler/saldirilar.gd` → `LISTE`'ye `"ad": "BUMERANG"`, `"giris": 250.0`, uygun `"agirlik"`.
  Bölümler sırasına (`SIRA`) **ekleme** (kullanıcı sonra karar verecek).
- `ceviri/metinler.csv`: `SALDIRI_BUMERANG` → TR "Bumerang", EN "Boomerang"; .translation dosyalarını
  projede nasıl yapılıyorsa yeniden üret. İsim kartı diğer saldırılardaki gibi çıksın.
- Bumerang saldırısı sürerken (bekleyen/dönen bumerang varken) yeni saldırı ya da serbest ok başlamasın
  (5a'daki "saldırı bitmiş sayılmaz" düzeneğiyle).
- Mavi ok bu saldırının oklarından olmasın.

Testler (önce kırmızı):
- t < 250: BUMERANG havuzda yok; t ≥ 250: var.
- 250–500: 4 bumerang 4 farklı kenardan saat yönünde, başlangıç kenarı tohuma göre değişiyor.
- Dönüş sırası 1. turun sırasıyla aynı; hiçbir bumerang 4. blok bitmeden dönmüyor.
- Her dönüşte aynı kenardan 2 hızlı ok bumerangdan **önce** varıyor (farklı tohumlarda, 30/60 fps).
- 500+: dönüş yönü ve hızlı ok sayısı (1–3) değişebiliyor; kurallar yine geçerli.
- Saldırı boyunca bot kusursuz oynayınca (testlerdeki benzer düzenle) ölüm yok, skor +12 (4×2 + 8... kendi
  sayımını doğrula: 4 bumerang × 2 vuruş + 8 düz ok = 16).
- Mevcut testler aynen geçer.

Doğrulama (godot = `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`):
- Yeni `class_name` eklersen önce `--headless --path . --import`.
- Çalışırken: `"<godot>" --headless --path . --script res://testler/calistir.gd -- test_bumerang test_saldiri test_akis`
- Sonda bir kez: tam koşu → `TUMU GECTI`; sırayla `duman_oyun.gd` → `DUMAN GECTI`, `duman_durum.gd` → `DUMAN DURUM GECTI`.

Bitince: kısa özet, ritmin sayıları (aralıklar, gecikmeler, hız çarpanları), `docs/PLAN.md` → "İlerleme"ye
bir satır, ve kullanıcının hemen deneyebilmesi için: `"giris"`'i geçici olarak düşürmenin yolunu söyle.
