# Hayalet öğretici, Kıskaç uyarısı, Kuşatma ve ölüm müziği — uygulama planı

> **Uygulayıcıya:** Önce kökteki `AGENTS.md`'yi, sonra `docs/PLAN.md` §25'i (tasarım), §23'ü (eski
> öğretici; neyin kalıp neyin kalktığı §23'ün başındaki notta) ve §22'yi (Ant) oku. Adımlar `- [ ]` ile
> izlenir; her adımı sırayla yap, her komutun çıktısını oku ve "Beklenen" satırıyla karşılaştır.
> **İki yerde durup kullanıcının onayını beklersin:** Görev 1 Adım 4 (Ant adayları) ve Görev 8 Adım 2
> (ekran görüntüleri).

**Amaç:** Yavaş çekimli öğreticinin yerine, saldırıyı yarı saydam bir hayalet kalkanın kendisi
oynayarak gösterdiği "hayalet gösterim"; her Kıskaç'ta iki kez yanıp sönen ünlem; Kuşatma'nın ilk iki
haline ikişer ok; 1,5 kat hızlı ölüm müziği; menüde çok kısık arka tını.

**Mimari:**
- Hayaletin mantığı saf ve testli bir sınıfta (`HayaletAkis`): saldırının gerçek tanımını kendi
  `SaldiriAkisi`'nda kurar, yalnızca o saldırının olaylarını verir, serbest okları hiç vermez.
- Görüntüsü ayrı bir düğümde (`hayalet_gosterim.gd`): kendi ok üreticisi, ok kabı, kalkanı ve ayna
  kalkanı vardır; katmanın tamamı yarı saydamdır.
- `Ogretici` durum makinesi oyunu durdurup sırayla gösterim → "Sıra sende!" → oyun akışını yönetir.
- Kıskaç uyarısının zamanlaması saf bir sınıfta (`YanipSonme`). Kalp çizimi ve yetenek göstergesi
  parlaklığı her karede oradan okur.

**Teknoloji:** Godot 4.7 GDScript, Python (`araclar/ses_uret.py`). Testler `testler/calistir.gd`,
dumanlar `testler/duman_durum.gd` ve `testler/duman_oyun.gd`.

**Spec:** `docs/PLAN.md` §25.

## Başlangıç durumu
- Dal: `gemini/saldiri-ogreticileri`'nin son commit'inden **`gemini/hayalet-ogretici`** aç.
  Claude, senin önceki öğretici işini o dalda ara commit olarak kaydetti. `git status` temiz
  başlamalı (yalnızca `.claude/`, `AGENTS.md` ve plan dosyaları izlenmiyor).
- Önceki işten **kalanlar:**
  - `Kayit.ogretici_gordu/ogretici_gorulmus/ogreticileri_sifirla`
  - Ayarlar'daki sıfırlama satırı
  - `SaldiriAkisi.saldiri_kalan_varis()`
  - HUD'daki `ogretici_yazisi` (yalnızca ayna öğreticisi için)
- Önceki işten **kalkanlar:** yavaş çekim, `ogretici_cizim.gd`, saldırı cümleleri.

## Global kısıtlar
- Sabit piksel yok: uzunluklar kısa kenar `S` (`arena.kisa_kenar`) oranı.
- Ayar sayıları dosyanın başında `const`, tek yerde.
- Renkler yalnızca `Tema.renk(...)` / `Tema.efekt(...)`; yeni renk anahtarı ekleme.
- Ekrandaki her metin `tr()` ile; `ceviri/metinler.csv` (`keys,en,tr`), satır sonu gerekirse tek satırda
  `\n`. CSV değişince `--import`.
- Türkçe adlar/yorumlar; dosyalar **LF** ve UTF-8. Windows'ta Python CRLF yazarsa `sed -i 's/\r$//'`.
- Görseller `_draw()` ile; yeni PNG yok.
- Commit/push/merge yok (`AGENTS.md`).

## İnceleme odağı (testlerin tam kapsamadığı, kullanıcıyı en çok etkileyebilecekler)
1. Gösterim sürerken ekran döner: hayalet kalkan, oklar ve uyarılar yeni arenaya geçmeli; çökme yok.
2. Gösterim sürerken duraklat → Ana menü: gösterim temizlenir, saldırı görülmemiş kalır, gerçek kalkan
   ve oklar sonraki oyunda normal (görünür, soluk değil).
3. Gösterim sırasında gerçek oyuna hiçbir girdi gitmez: kaydırma, ok tuşları, çift dokunuş, Boşluk.
   "Sıra sende!"de girdi açılır.
4. Kıskaç hayaleti: hayalet ayna gerçek `cifte`'ye dokunmaz (gerçek ayna hakkı harcanmaz); hayaletin
   blokları skora/40 blok sayacına sayılmaz, blok melodisini ilerletmez.
5. Ping-Pong hayaletinde duyuru ışıkları hayalet katmanında (soluk) yanar ve ping/pong sesleri çalar;
   gerçek oyunun ışıkları bundan etkilenmez.

---

### Task 1: Ant 126 BPM ve arka katman adayları

**Dosyalar:** `araclar/ses_uret.py`, `scriptler/muzik.gd`, `testler/test_muzik.gd`,
`sesler/{neon,fiziksel}/kaybetme_dongusu.ogg`.

**Üretir:**
- `ANT_TEMPO = 126`; `ANT_DONGU` aynı formülle 15,238 sn (tam 672.000 örnek).
- `ANT_ARKA = "..."`: kullanıcının seçtiği aday; `"ayni"`, `"yumusak"` ya da `"nabiz"`.
- `ant_dongusu(stil, arka=ANT_ARKA)`. Arka katmanı `arka`ya göre:
  - `"ayni"`: bugünkü `_ant_pad`.
  - `"yumusak"`: `_ant_pad` gibi, ama
    - dalga her iki stilde `"triangle"`,
    - sapma yok (tek osilatör, `[0]`),
    - kesim neon 600 / fiziksel 450,
    - düzey `ANT_YUMUSAK_DUZEY = 0.5` ile çarpılır.
  - `"nabiz"`: sürekli akor yerine her vuruşta kısa akor vuruşu. Her vuruş başında üçlünün notaları
    (bugünkü pad dalgası ve kesimiyle), zarf `lin(0.01, 1) → exp(0.18 sn, 0.001)`, düzey
    `ANT_NABIZ_DUZEY = 0.6`.
- Melodi ve `_ant_bas` aynen kalır.
- `Muzik.KAYBETME_TEMPO := 126.0`.

- [ ] **Adım 1 — Testi güncelle:** `test_muzik.gd`'de `KAYBETME_TEMPO` beklentisi `126.0`.
  `"<godot>" --headless --path . --script res://testler/calistir.gd -- test_muzik test_ses test_kaybetme`
  Beklenen: tempo testi KALDI (84 geldi).
- [ ] **Adım 2 — Uygula:** `ANT_TEMPO`, `ant_dongusu`'nun `arka` parametresi ve üç arka katman,
  `KAYBETME_TEMPO`.
- [ ] **Adım 3 — Önizlemeler:** Üretici zaten `build/ses_deneme/kaybetme_{stil}.wav` yazıyor (iki tur).
  Buna ek olarak her aday için `build/ses_deneme/kaybetme_{stil}_{ayni,yumusak,nabiz}.wav` yaz (altı
  dosya, iki tur). Sonra `python araclar/ses_uret.py` ve `python araclar/ses_uret.py --denetle`.
  Beklenen: `DENETIM GECTI`. Ardından **eski `.ogg`'leri HEAD ile çözüp karşılaştır**
  (`AGENTS.md` → Bilinen tuzaklar). Aynıysa `git checkout -- sesler/` ile döndür; yalnızca iki
  `kaybetme_dongusu.ogg` değişmiş kalmalı.
- [ ] **Adım 4 — DUR, kullanıcıya sor:** Altı önizleme dosyasının yolunu ver ve şunu sor: "Ant 1,5 kat
  hızlı; arka katman için hangisi: aynı, yumuşak, nabız?" **Cevap gelmeden Adım 5'e geçme.**
- [ ] **Adım 5 — Seçimi uygula:** `ANT_ARKA = "<seçilen>"`, yeniden üret, `--denetle`, eski `.ogg`'leri
  yine karşılaştırıp döndür, `--import`.
  `calistir.gd -- test_muzik test_ses test_kaybetme` → Beklenen: `TUMU GECTI`.

### Task 2: Menüde arka tını çok kısık

**Dosyalar:** `autoload/ses.gd`, `testler/test_ses.gd`.

**Mevcut:** `MENU_PAD_DB := -8.0` hem pad'i (`_hedef_seviye`, `_pad_seviye`) hem menü demosu
notalarını (`_cal` içinde `hacim_hesapla(linear_to_db(_hedef_seviye), duzey)`) kısıyor.

**Üretir:**
- `const MENU_PAD_DB := -22.0`
- `const MENU_NOTA_DB := -8.0`
- `var _nota_seviye := 1.0`. `menu_modu(menude)` onu `db_to_linear(MENU_NOTA_DB)` ya da `1.0` yapar.
- `_cal` notaları `_nota_seviye` ile kısar.
- Pad yolu (`_hedef_seviye`, tween, `pad_seviyesi()`) aynı mantıkla `MENU_PAD_DB` kullanır.

- [ ] **Adım 1 — Testleri yaz** (`test_ses.gd`):
  - `test_menude_pad_cok_kisik`: `menu_modu(true)` →
    `is_equal_approx(ses.pad_seviyesi(), db_to_linear(-22.0))`.
  - `test_menude_notalar_ayri_kisik`: `menu_modu(true)`, bir nota çal (testteki mevcut nota çalma
    yolunu kullan) → `is_equal_approx(ses.son_nota_db(), Ses.hacim_hesapla(-8.0, ses.duzey))`.
    `menu_modu(false)` sonrası nota → `hacim_hesapla(0.0, duzey)`.
- [ ] **Adım 2 — Kaldığını gör:** `calistir.gd -- test_ses` → yeni iki test KALDI.
- [ ] **Adım 3 — Uygula.**
- [ ] **Adım 4 — Aynı komut** → `TUMU GECTI`. Duman: `duman_durum.gd`'deki "menüde pad kısık çalmalı"
  kontrolü geçmeye devam etmeli (sonra tam koşuda bakılır).

### Task 3: Kuşatma'nın ilk iki haline ikişer ok

**Dosyalar:** `scriptler/saldirilar.gd`, `testler/test_saldiri.gd`.

**Üretir** (`KUSATMA` tanımı; sürelere ve aralıklara dokunma):
- Temel hal (60. sn): `[0,2,1,3,0,2,1]`, her adım `0.65, 1.5` → 7 ok.
- `"den": 120.0` hali: `[0,2,1,3,0,1,2,3,0,2]`, her adım `0.6, 2.0` → 10 ok.
- `"den": 180.0` hali: aynen (12 ok).
- Yorumları güncelle: "1,5 kat yavaş, 7 ok", "2 kat yavaş, 10 ok".

- [ ] **Adım 1 — Test yaz** (`test_saldiri.gd`, dosyadaki `_tanim(ad)` yardımcısıyla):
  `test_kusatma_ok_sayilari`:
  - `_tanim("KUSATMA")["adimlar"].size() == 7`;
  - `haller[0]["adimlar"].size() == 10`;
  - `haller[1]["adimlar"].size() == 12`.
- [ ] **Adım 2 — Kaldığını gör:** `calistir.gd -- test_saldiri test_bolum_akisi` → yeni test KALDI.
- [ ] **Adım 3 — Uygula.**
- [ ] **Adım 4 — Aynı komut** → `TUMU GECTI`. `test_bolum_akisi`'nde Kuşatma ok sayısına bağlı bir
  beklenti kalırsa yeni sayıya göre düzelt ve bunu kararlarına yaz.

### Task 4: Kıskaç uyarısı — ünlem, kalp ve ayna simgesi birlikte iki kez

**Dosyalar:**
- Oluştur `scriptler/yanip_sonme.gd`; test `testler/test_yanip_sonme.gd`.
- Değiştir `scriptler/arena_cizim.gd`, `arayuz/yetenek_gostergesi.gd`, `arayuz/hud.gd`,
  `scriptler/oyun.gd`.
- Duman `testler/duman_durum.gd`.

**Üretir:**
- `class_name YanipSonme extends RefCounted` (Tema'ya bağlı değil):
  - Sabitler: `const YANMA := 0.3`, `const ARA := 0.15`, `const SAYI := 2`.
  - `static func parlaklik_an(t: float) -> float`: `k = 0..SAYI-1` için
    `bas = k * (YANMA + ARA)`. `t ∈ [bas, bas + YANMA]` ise `sin(PI * (t - bas) / YANMA)`, değilse 0.
  - `static func toplam_sure() -> float` = `SAYI * YANMA + (SAYI - 1) * ARA` (0,75).
  - `func baslat()`, `func ilerle(delta)`, `func parlaklik() -> float`, `func aktif() -> bool`.
- `arena_cizim.gd`:
  - `var uyari := 0.0` (0–1; setter `queue_redraw()`).
  - Sabitler: `UNLEM_ARA_ORANI := 0.045`, `UNLEM_BOY_ORANI := 0.075`, `UNLEM_KALINLIK_ORANI := 0.017`,
    `KALP_PARLAMA_KATI := 2.4`.
  - `_draw`'da `uyari > 0` iken:
    - **Kalbin arkasına** `Isima.parilti(self, merkez, kalp_yaricapi * KALP_PARLAMA_KATI, kalp rengi
      alfa 0.85 * uyari * isima)` çizilir (`isima = Tema.efekt("isima")`; 0 ise parıltı yok).
    - Kalp rengi `Tema.renk("kalp").lerp(Tema.renk("yazi"), 0.45 * uyari)`.
    - **Ünlem:** merkezi `merkez.y - (kalkan_yaricapi + UNLEM_ARA_ORANI * S + UNLEM_BOY_ORANI * S / 2)`.
      Üstte yuvarlak uçlu kalın çizgi (boyun %65'i), altta nokta (çap = kalınlık × 1,3). Renk
      `Tema.renk("vurgu")`, alfa `uyari`; arkasında aynı renkte `Isima.parilti` (alfa
      `0.6 * uyari * isima`).
- `yetenek_gostergesi.gd`: `var vurgu := 0.0` (setter `queue_redraw()`). Ayna simgesi `vurgu` ile:
  - parıltı alfası `PARILTI_ALFA + 0.6 * vurgu`;
  - yay kalınlığı `× (1 + 0.35 * vurgu)`;
  - yay rengi `kalkan.lerp(yazi, 0.4 * vurgu)`.
- `hud.gd`: `func yetenek_vurgusu(deger: float)` → `yetenekler.vurgu = deger`.
- `oyun.gd`:
  - `var kiskac_uyarisi := YanipSonme.new()`.
  - `saldiri_basladi`'da `ad == "KISKAC"` ise (ana oyun **ve** bölüm, yalnızca `Durum.OYUN`)
    `_kiskac_uyarisi_baslat()`. İstisna: o Kıskaç için hayalet gösterim başlıyorsa uyarı, Görev 7'de
    "Sıra sende!" ile başlar.
  - `_process`'te OYUN dalında **gerçek delta** ile
    `kiskac_uyarisi.ilerle(delta); arena_cizim.uyari = kiskac_uyarisi.parlaklik();
    hud.yetenek_vurgusu(arena_cizim.uyari)`.
  - `_ekranlari_kapat`, `oyunu_bitir`, `_bolum_bitir`, `_sahneyi_temizle` uyarıyı sıfırlar (iki değer 0).

- [ ] **Adım 1 — Testleri yaz:**
  - `test_yanip_sonme.gd` (`extends TestTemel`, betiği `load` ile):
    - `parlaklik_an(0.0) == 0`;
    - `parlaklik_an(0.15) ≈ 1`;
    - `parlaklik_an(0.375) == 0` (ara);
    - `parlaklik_an(0.6) ≈ 1`;
    - `parlaklik_an(0.8) == 0`;
    - `toplam_sure() ≈ 0.75`;
    - 0'dan 1 sn'ye 1/120 adımla örnekle, yerel tepe sayısı (0,9 üstü) **tam 2**;
    - `baslat()` sonrası `ilerle(0.8)` → `aktif() == false` ve `parlaklik() == 0`.
  - `duman_durum.gd` → `_kiskac_uyarisi`:
    - `kayit` Kıskaç'ı öğretilmiş saysın (`Kayit.ogretici_gordu("KISKAC")`);
    - oyun başlat, `sahne.uretici.saldiri_basladi.emit("KISKAC")`, 0,15 sn bekle →
      `sahne.arena_cizim.uyari > 0.5` ve `sahne.hud.yetenekler.vurgu > 0.5`;
    - 0,8 sn daha bekle → ikisi de 0;
    - başka bir saldırı (`"YAGMUR"`) emit → uyarı 0 kalır.
    - Sonunda menüye dön.
- [ ] **Adım 2 — Kaldığını gör:** `calistir.gd -- test_yanip_sonme` ve `duman_durum.gd` (grep
  `^\s+-|DUMAN|SCRIPT ERROR`) → yeni kontroller KALDI. Yeni `class_name` için önce `--import`.
- [ ] **Adım 3 — Uygula.**
- [ ] **Adım 4 — Aynı komutlar** → `TUMU GECTI`, `DUMAN DURUM GECTI`, `SCRIPT ERROR` yok.

### Task 5: `HayaletAkis` — saldırının yalnızca kendi okları

**Dosyalar:** Oluştur `scriptler/hayalet_akis.gd`; test `testler/test_hayalet_akis.gd`.

**Tüketir:**
- `SaldiriAkisi.new(rng)`, `saldiri_kur(tanim, t) -> Array` (ilk olay `"kart"`), `ilerle(delta, t)`,
  `bekle(delta)`, `asama`, `saldiri_kalan_varis()`, `ayna_bagla(ayna)`.
- `Saldirilar.bul(ad)`, `Saldirilar.SIRA`, `CifteKalkan`.

**Üretir:** `class_name HayaletAkis extends RefCounted`:
- `func _init(rng: RandomNumberGenerator, tanim: Dictionary, t: float, ayna: CifteKalkan = null)`:
  - kendi `SaldiriAkisi`'nı kurar;
  - `ayna` verildiyse `ayna_bagla(ayna)`;
  - `saldiri_kur(tanim, t)` çağırır ve dönen `"kart"` olayını atar.
- `func ilerle(delta: float, t: float) -> Array`:
  - **Üretim sürerken** iç akışın `ilerle`'sini çağırır ve `"kart"` olaylarını süzer. İç akış `SERBEST`'e
    döndüyse `_uretim_bitti = true` (aynı çağrıdaki son saldırı olayları yine döner).
  - **Üretim bittiyse** iç akışın `ilerle`'sini **hiç çağırmaz**; yalnızca `bekle(delta)` ile saati
    yürütür ve `[]` döner. Böylece serbest oklar hiç gelmez.
- `const ON_SURE := 0.3`: gösterimin başından ilk uyarıya kadar. Kıskaç **dışındaki** saldırılarda
  isim kartı beklemesi atlanır: `_init` `_atla = SaldiriAkisi.KART_SURESI + tanim.get("kart_sonrasi", 0.0)
  - ON_SURE` saklar; ilk `ilerle` çağrısında iç akışa `delta + _atla` verilir (`_atla` sonra 0).
  Kıskaç'ta (`tanim.get("isirik")`) atlama yok: o süre hayalet dokunuşlar ve aynanın açılması için.
- `func uretim_bitti() -> bool`.
- `func bitti() -> bool` = `_uretim_bitti and _akis.saldiri_kalan_varis() <= 0.0`.
- Ana oyunun `ilerle(delta, t) -> olaylar` arayüzünü sunduğu için `ok_uretici.baslat(kaynak)`'a
  verilebilir.

- [ ] **Adım 1 — Testleri yaz** (`test_hayalet_akis.gd`; yardımcı `_kos(ad, ayna) -> Dictionary`
  1/60 adımla, `t = Saldirilar.bul(ad)["giris"]`, en çok 30 sn koşar. `ayna` verildiyse her adımda
  `ayna.ilerle(dt)`. Döner: `{ "uyari": n, "duyuru": n, "kart": n, "isirik": n, "bitti_an": sn }`):
  - `test_her_saldiri_biter`: `Saldirilar.SIRA`'daki her ad için (Kıskaç'a hak verilmiş ve açılmış bir
    `CifteKalkan` ile) `bitti_an < 30`, `uyari > 0`, `kart == 0`.
  - `test_bitince_serbest_ok_yok`: `YAGMUR` bitince 5 sn daha `ilerle` → hiç olay yok, `bitti()` true
    kalır.
  - `test_kiskac_aynayla_isirir`: açık aynayla `isirik > 0` ve ısırık olayları çift sayıda.
  - `test_kiskac_aynasiz_isirmaz`: `ayna = null` → `isirik == 0` ve `bitti_an < 3` (ayna yoksa akış
    BITIR).
  - `test_pingpong_duyurur`: `PINGPONG` → `duyuru > 0` ve duyurular uyarılardan önce gelir.
  - `test_kart_beklemesi_atlanir`: `YAGMUR`'da ilk uyarı olayı ilk 0,35 sn içinde gelir; `KISKAC`'ta
    (açık aynayla) ilk ısırık 1,0 sn'den önce gelmez.
  - `test_ayni_tohum_ayni_desen`: aynı tohumlu iki `RandomNumberGenerator` ile `YAGMUR` → iki koşunun
    uyarı yön dizileri aynı.
- [ ] **Adım 2 — `--import`, kaldığını gör:** `calistir.gd -- test_hayalet_akis` → KALDI (betik yok).
- [ ] **Adım 3 — Uygula.**
- [ ] **Adım 4 — Aynı komut** → `TUMU GECTI`.

### Task 6: `Ogretici` durum makinesi — gösterim, "Sıra sende!", oyun

**Dosyalar:** `scriptler/ogretici.gd` (yeniden yaz), `testler/test_ogretici.gd` (yeniden yaz).

**Üretir** (`class_name Ogretici extends RefCounted`; eski `YAVAS/INIS/DONUS` kalkar):
- `enum Asama { YOK, GOSTERIM, SIRA_SENDE }`
- `const SIRA_SENDE_SURESI := 0.9`
- `const AZAMI_GOSTERIM := 14.0`
- `var asama`, `var ad`.
- `func basla(ad_) -> bool`: yalnızca `YOK`'tayken; `GOSTERIM`'e geçer.
- `func ilerle(gercek_delta: float, gosterim_bitti: bool) -> String`:
  - `GOSTERIM`: süre birikir; `gosterim_bitti` ya da süre ≥ `AZAMI_GOSTERIM` → `SIRA_SENDE`.
  - `SIRA_SENDE`: süre ≥ `SIRA_SENDE_SURESI` → biten adı döner ve `YOK`'a geçer.
  - Diğer her durumda `""`.
- `func hiz_carpani() -> float`: aktifken `0.0`, değilse `1.0`.
- `func girdi_acik() -> bool`: `asama != GOSTERIM`.
- `func aktif() -> bool`, `func iptal()`.

- [ ] **Adım 1 — Testleri yeniden yaz** (`test_ogretici.gd`):
  - `test_baslayinca_oyun_durur`: `basla` → `hiz_carpani() == 0`, `girdi_acik() == false`.
  - `test_gosterim_bitince_sira_sende`:
    - `ilerle(0.1, false) == ""` ve `asama == GOSTERIM`;
    - `ilerle(0.1, true)` → `asama == SIRA_SENDE`, `girdi_acik()`, `hiz_carpani() == 0`;
    - `ilerle(0.5, false) == ""`;
    - `ilerle(0.5, false) == "YAGMUR"` → `aktif() == false`, `hiz_carpani() == 1`.
  - `test_guvenlik_siniri`: hiç `true` gelmeden 14 sn → `SIRA_SENDE`.
  - `test_aktifken_ikinci_basla_reddedilir`.
  - `test_iptal_sifirlar`.
- [ ] **Adım 2 — Kaldığını gör:** `calistir.gd -- test_ogretici` → KALDI.
- [ ] **Adım 3 — Uygula.** (`oyun.gd` bu görevin sonunda derlenmeyebilir; derleme hatası varsa en
  küçük uyarlamayı yap, asıl bağlama Görev 7'de.)
- [ ] **Adım 4 — Aynı komut** → `TUMU GECTI`.

### Task 7: Hayalet gösterim düğümü ve oyuna bağlama

**Dosyalar:**
- Oluştur `scriptler/hayalet_gosterim.gd` (Tema'ya bağlı; `class_name` yok, `oyun.gd` preload eder).
- Değiştir `scriptler/oyun.gd`, `arayuz/hud.gd`, `arayuz/hud.tscn`, `ceviri/metinler.csv`.
- Duman `testler/duman_durum.gd`.

**Tüketir:**
- `HayaletAkis`, `Ogretici`, `Demo.kalkan_yonu(oklar)`;
- `Carpisma.ok_kontrol(ok, ok.mesafe(arena), kalkan_yon, arena, ayna_acik)` → `BLOK/KARSI_BLOK/VURUS`;
- `Ok.siradaki(oklar)`, `ok.siradaki_mi`, `ok.isirik`, `ok.cift`, `ok.esi_bloklandi`;
- `preload("res://scriptler/ok_uretici.gd")`: `arena`, `varis_suresi`, `baslat(kaynak)`, `durdur()`,
  `ilerle(delta, t)`, sinyaller `ok_dogdu(ok)` ve `duyuru_yandi(a)`;
- `preload("res://scriptler/kalkan.gd")`: `ayarla(arena)`, `cevir(yon)`, `parla()`, `karsi_goster(oran)`,
  `sifirla()`, `yon`;
- `CifteKalkan`: `hak_ver()`, `ac()`, `ilerle(delta)`, `karsi_blok()`, `acik`, `kalan_sure`, `SURE`.

**Üretir — `hayalet_gosterim.gd` (`extends Node2D`):**
- Sabitler:
  - `HAYALET_ALFA := 0.5` (düğümün `modulate.a`'sı);
  - `DOKUNUS_ANLARI := [0.35, 0.6]`, `AYNA_ACILIS := 0.75` (sn, gösterim başından);
  - `DOKUNUS_SURESI := 0.45`; `DOKUNUS_HALKA_ORANI := 0.09` (halkanın son yarıçapı, S oranı);
  - `DOKUNUS_KALINLIK_ORANI := 0.009`; `PARMAK_ORANI := 0.022` (parmak ucu dairesinin yarıçapı).
- Çocuklar (`_ready`'de kurulur, bu sırayla): ok üreticisi, ok kabı (`Node2D`), kalkan.
- `func baslat(ad: String, t: float, arena_: Arena) -> void`:
  - `tanim = Saldirilar.bul(ad)`;
  - Kıskaç ise `_ayna = CifteKalkan.new()` + `hak_ver()`, değilse `null`;
  - `_akis = HayaletAkis.new(rng, tanim, t, _ayna)`, rng `randomize()`;
  - üretici `baslat(_akis)`;
  - kalkanı `sifirla()`; `visible = true`; `_gecen = 0`; dokunuşları kur (yalnızca Kıskaç).
- `func ilerle(delta: float, t: float) -> void`, sırayla:
  1. `_gecen += delta`.
  2. Kıskaç'ta `_gecen ≥ AYNA_ACILIS` olunca bir kez `_ayna.ac()`.
  3. `_ayna != null` ise `_ayna.ilerle(delta)`; `kalkan.karsi_goster(_ayna.kalan_sure / SURE` açıksa,
     değilse 0`)`.
  4. Yoldaki hayalet oklar için `Demo.kalkan_yonu` → `kalkan.cevir`.
  5. Her ok `ilerle(delta)`, sonra `Carpisma.ok_kontrol(..., _ayna != null and _ayna.acik)`:
     - `BLOK` → `ok.queue_free()`, `kalkan.parla()`; ısırıksa eşine `esi_bloklandi = true`;
     - `KARSI_BLOK` → `queue_free`, `_ayna.karsi_blok()`;
     - `VURUS` → yalnızca `queue_free` (ses yok);
     - diğer → `ok.guncelle(arena)`.
  6. Sarıyı işaretle (`Ok.siradaki`).
  7. `uretici.varis_suresi = Zorluk.varis_suresi(t)`; `uretici.ilerle(delta, t)`.
  8. `queue_redraw()`.
- `func dokunus_ilerle(delta: float) -> void`: yalnızca dokunuş zamanlayıcısını yürütür ve
  `queue_redraw()` çağırır. **`oyun._process` bunu OYUN durumunda her karede** (gösterim olsun olmasın)
  gerçek delta ile çağırır; böylece hem Kıskaç hayaletinin hem ayna öğreticisinin dokunuşları akar.
  `AYNA_ACILIS` ise `ilerle`'nin kendi `_gecen` sayacına bağlıdır.
- `func bitti() -> bool` = `_akis.bitti()` ve kapta silinmeyi bekleyen dışında ok yok; `_akis == null` ise
  `true`.
- `func durdur() -> void`: oklar silinir, üretici `durdur()`, `visible = false`, `_akis = null`.
- `func cift_dokunus_goster(arena_: Arena) -> void`: akış kurmadan yalnızca iki dokunuşu oynatır (ayna
  öğreticisi için; `dokunus_ilerle` ile akar). Düğüm görünür olur, kalkan gizli kalır; dokunuşlar
  bitince düğüm kendini gizler.
- `func ayarla(arena_)`: kalkan, üretici ve oklar yeni arenaya.
- `func tema_degisti()`: kendisi ve çocukları `queue_redraw()`.
- `_draw`: her dokunuş için `DOKUNUS_SURESI` içinde ilerleme `p`:
  - kalp merkezinde parmak ucu dairesi, alfa `1 - p`;
  - genişleyen halka, yarıçap `DOKUNUS_HALKA_ORANI * S * p`, alfa `1 - p`.
  - Renk `Tema.renk("kalkan")`; düğüm zaten yarı saydam.
- Üreticinin `ok_dogdu` sinyali → ok kaba eklenir ve `guncelle(arena)` çağrılır. `duyuru_yandi(a)` →
  `Ses.an_cal("ping" if a else "pong")`. Blok/vuruşta `Ses` çağrısı **yok**.

**Üretir — `oyun.gd`:**
- `var hayalet: Node2D`. `_ready`'de `preload("res://scriptler/hayalet_gosterim.gd").new()` eklenir,
  `move_child` ile efektlerin hemen üstüne (kaybetmenin altında).
- `saldiri_basladi` (yalnızca ana oyun, `Durum.OYUN`): `not Kayit.ogretici_gorulmus(ad)` ve
  `ogretici.basla(ad)` ise `_gosterimi_baslat(ad)`:
  - `hayalet.baslat(ad, gecen_sure, arena)`;
  - `kalkan.visible = false`;
  - `oklar.modulate.a = GERCEK_SOLUK` ve `uretici.modulate.a = GERCEK_SOLUK` (`const GERCEK_SOLUK := 0.2`).
- `_process` OYUN dalı:
  - `od := delta * ogretici.hiz_carpani()` (gösterimde 0) aynen kalır.
  - `ogretici.aktif()` iken:
    - `GOSTERIM`'de `hayalet.ilerle(delta, t)` (**gerçek delta**, `t` o anki zorluk saniyesi).
    - `var onceki := ogretici.asama`, `var biten := ogretici.ilerle(delta, hayalet.bitti())`.
    - `onceki == GOSTERIM` ve şimdi `SIRA_SENDE` → `_sira_sende()`:
      - `hayalet.durdur()`, `kalkan.visible = true`;
      - `oklar` ve `uretici` `modulate.a` 0,3 sn'de 1'e;
      - `hud.sira_sende_goster()`;
      - ad `"KISKAC"` ise `_kiskac_uyarisi_baslat()`.
    - `biten != ""` → `Kayit.ogretici_gordu(biten)`, `Kayit.kaydet()`.
  - Eski `_ogretici_saldiri_gordu` / `saldiri_kalan_varis` tabanlı bitiş kontrolü kalkar.
- Girdi: `_yon_girdisi` ve `cifte_kalkan_ac`, `not ogretici.girdi_acik()` iken hiçbir şey yapmaz.
- `_ekranlari_kapat`, `oyunu_bitir`, `_bolum_bitir`, `_sahneyi_temizle`:
  - `ogretici.iptal()`, `hayalet.durdur()`, `kalkan.visible = true`;
  - `oklar` ve `uretici` `modulate.a = 1`;
  - `hud.sira_sende_gizle()`.
- `_ekran_degisti` → `hayalet.ayarla(arena)`; `_tema_degisti` → `hayalet.tema_degisti()`.

**Üretir — `hud.gd` / `hud.tscn`:**
- Yeni `Label` `SiraSende` (`@onready var sira_sende: Label = $SiraSende`), ortalı.
  - Yazı boyu `SIRA_SENDE_YAZI := 0.09 * S`.
  - Dikey konum `ekran.y * 0.5 - SIRA_SENDE_YUKSEKLIK * S` (`SIRA_SENDE_YUKSEKLIK := 0.3`).
  - Stil başlık yazısı gibi (`ArayuzStil`), renk Tema `yazi`.
- `func sira_sende_goster()`: metin `tr("OGRETICI_SIRA_SENDE")`. Ölçek 1,4 → 1 (0,25 sn), görünür.
  `Ogretici.SIRA_SENDE_SURESI`'nin son 0,25 sn'sinde alfa 1 → 0.
- `func sira_sende_gizle()`.
- `temizle()` onu da gizler.

**Çeviri:** `OGRETICI_SIRA_SENDE,Your turn!,Sıra sende!` ekle.

- [ ] **Adım 1 — Duman testlerini yaz** (`duman_durum.gd`; eski öğretici senaryolarından
  `_ogretici_ilk_saldirida` ve `_ogreticide_olunce_isaretlenmez` yerine bunlar):
  - `_hayalet_ilk_saldirida`:
    - temiz `ogretilen`; oyun başlat; `saldiri_basladi.emit("YAGMUR")`; 0,1 sn bekle →
      `ogretici.asama == GOSTERIM`, `ogretici.hiz_carpani() == 0`, `hayalet.visible`,
      `not kalkan.visible`, `oklar.modulate.a < 0.5`.
    - 2 sn içinde hayalet kapta en az bir ok görülmeli.
    - Gerçek `gecen_sure` gösterim boyunca artmamalı.
  - `_hayalet_bitince_sira_sende`: aynı başlangıç; en çok 16 sn bekle (döngüde `process_frame`)
    → `SIRA_SENDE` görülür, `hud.sira_sende` görünür, `kalkan.visible`. Sonra `YOK`,
    `Kayit.ogretici_gorulmus("YAGMUR")`, `hiz_carpani() == 1`, `oklar.modulate.a ≈ 1` (0,4 sn sonra).
  - `_hayalette_girdi_kapali`: `GOSTERIM`'de `sahne._yon_girdisi(Yon.SAG)` → `kalkan.yon` değişmez;
    `cifte.hak_ver(); sahne.cifte_kalkan_ac()` → `not cifte.acik`.
  - `_hayalet_kiskac_aynasi`: `emit("KISKAC")`, 1 sn bekle → hayaletin aynası açık
    (`hayalet._ayna.acik`) ve gerçek `cifte` hakkı değişmedi. Bitişte (`SIRA_SENDE`'ye geçince)
    `arena_cizim.uyari > 0` olmalı (Kıskaç uyarısı orada başlar).
  - `_hayalet_menuye_donunce_gorulmez`: `GOSTERIM`'deyken `sahne.ana_menuye_don()` →
    `not Kayit.ogretici_gorulmus(...)`, `not hayalet.visible`, `kalkan.visible`, `oklar.modulate.a == 1`.
  - Mevcut `_ogretici_bir_kez`, `_ogretici_bolumde_yok`, `_ogretici_sifirla` kalır, yeni API'ye uyarla.
  - Her senaryo sonunda menüye dön ve `ogretilen`'i senaryo öncesine getir.
- [ ] **Adım 2 — Kaldığını gör:** `duman_durum.gd` (grep) → yeni kontroller KALDI.
- [ ] **Adım 3 — Uygula** (düğüm, oyun, HUD, çeviri; `--import`).
- [ ] **Adım 4 — Aynı komut** → `DUMAN DURUM GECTI`, `SCRIPT ERROR` yok;
  `calistir.gd -- test_ogretici test_hayalet_akis test_ceviri` → `TUMU GECTI`.

### Task 8: Eski öğreticinin temizliği, ayna öğreticisi, görüntüler

**Dosyalar:**
- Sil `scriptler/ogretici_cizim.gd` (+ `.uid`).
- Değiştir `scriptler/oyun.gd`, `arayuz/hud.gd`, `ceviri/metinler.csv`, `testler/test_ceviri.gd`,
  `testler/duman_durum.gd`, `docs/PLAN.md`.

**Davranış:**
- `oyun.gd`'den `ogretici_cizim` ile ilgili her şey kalkar (kurulum, `guncelle`, `goster`, `gizle`,
  tema listesi).
- **Ayna öğreticisi** (`_blok_say`, hak ilk dolduğunda, ana oyun): `hud.ogretici_goster(tr("OGRETICI_AYNA"),
  AYNA_OGRETICI_SURESI)` aynen + `hayalet.cift_dokunus_goster(arena)`; kayıt aynen; oyun durmaz.
  Hayalet o an bir saldırıyı gösteriyorsa dokunuşları gösterme (yalnızca yazı).
- **CSV:** `OGRETICI_YAGMUR`, `_FIRTINA`, `_PINGPONG`, `_GIRDAP`, `_ALDATMACA`, `_KISKAC`, `_KUSATMA`
  satırları silinir. `OGRETICI_AYNA`, `OGRETICI_SIRA_SENDE` ve Ayarlar anahtarları kalır.
  `test_ceviri.gd` listesini buna göre güncelle; `--import`.
- `duman_durum.gd`'den `_ogretici_ipucu` silinir; `_ayna_ogreticisi` yazıya ek olarak hayalette dokunuş
  başladığını denetler.

- [ ] **Adım 1 — Uygula ve tam koşu** (`duman_oyun.gd` temiz kayıtla koşar; her ilk saldırıda oyun
  artık birkaç saniye durduğu için bozulursa **oyun mantığına dokunma**, o testin kurulumunda
  öğreticileri görülmüş say ve sonunda eski hâline döndür):
  - `--import`;
  - `calistir.gd` → `TUMU GECTI`;
  - `duman_durum.gd` ve `duman_oyun.gd` (grep) → `DUMAN DURUM GECTI`, `DUMAN GECTI`, `SCRIPT ERROR`
    yok;
  - `grep -rn "ogretici_cizim\|OGRETICI_YAGMUR" scriptler arayuz testler ceviri` → boş.
- [ ] **Adım 2 — Ekran görüntüleri, DUR:** Karalama dizininde bir `SceneTree` betiğiyle, yatay
  1280×800 ve dikey 540×1200 olmak üzere şunları kaydet:
  - Yağmur gösteriminin ortası (hayalet oklar ve hayalet kalkan, soluk gerçek oklar);
  - Kıskaç'ta ikinci dokunuş anı (≈0,6 sn) ve ayna açıkken bir ısırık anı;
  - Ping-Pong'da duyuru ışığı yanarken;
  - "Sıra sende!" anı;
  - Kıskaç uyarısının tepe anı (ünlem ve parlayan kalp, ≈0,15 sn).
  Görüntüleri kullanıcıya ver ve sor: "Hayalet yeterince belli mi, Sıra sende'nin yeri ve boyu, ünlem
  iyi mi?" **Onay gelmeden Adım 3'e geçme.** İstenen düzeltmeleri yap, aynı görüntüleri yenile.
- [ ] **Adım 3 — PLAN.md §25.3**'te biten maddeleri tarih ve kısa notla işaretle; kendi kararlarını
  §25.2'nin altına "(uygulayıcı)" diye ekle.
- [ ] **Adım 4 — Tablete yükle** (`AGENTS.md` → Tablet) ve kullanıcıya nasıl deneyeceğini söyle:
  1. Ayarlar → Öğreticileri sıfırla.
  2. Ana oyunda her yeni saldırıda: oyun durur, hayalet oynar, "Sıra sende!", oyun sürer.
  3. Kıskaç'ta iki hayalet dokunuş ve hayalet ayna; sonra ünlem ve kalp iki kez yanıp söner, ayna
     simgesi de onlarla.
  4. Bölüm modunda Kıskaç: hayalet yok, ünlem var.
  5. Kuşatma'nın başı daha kalabalık.
  6. Öl: Ant 1,5 kat hızlı, seçilen arka katmanla; ana menüde arka tını çok kısık.
