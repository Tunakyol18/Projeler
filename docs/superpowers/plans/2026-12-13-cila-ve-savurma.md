# Cila turu + Kalkan Savurması dolum yeteneği — Uygulama Planı

> **For agentic workers:** Görevleri sırayla, TDD ile uygula (önce test, kırmızıyı gör, sonra kod). Commit YAPMA.
> APK derleme ve tablete yükleme YAPMA. `build/` klasörüne dokunma.

**Kaynak:** kullanıcının tablet denemesi (2026-12-13). Bağlam: `CLAUDE.md`, `docs/PLAN.md` §41, §43, §44, önceki plan
`2026-12-12-bitis-ekrani-sade.md`. Çalışma klasörü: `C:\Users\tunak\Projeler\.claude\worktrees\gifted-archimedes-e03c76`.

**Kurallar hatırlatma:** sabit piksel yok (boyutlar kısa kenardan), renk yalnız `Tema.renk(...)`, metin yalnız `tr()` +
`ceviri/metinler.csv` (en, tr), görsel `_draw()` ile, ayar sayıları dosya başında `const`.

**ÖNEMLİ — sesler:** `araclar/ses_uret.py`'yi **tamamını çalıştırma**. `sesler/cekirdek/` altındaki dosyalar elle
üretilmiş deneme müzikleridir (PLAN.md §45); üretici onları ezmemeli. Yalnızca Task 4'teki yeni sesleri üreten bir
fonksiyon/komut ekle ve yalnızca onu çalıştır.

## Review Focus
1. Hiçbir metin kutusundan taşmaz: sığmazsa yazı küçülür (alt sınır), yine sığmazsa "…" ile kırpılır.
2. Savurma düğmesi dokunuşu tüketir (kalkan dönmez); savurma yalnızca o oyunda etkinleştirildiyse görünür.
3. `sesler/cekirdek/` değişmez.

---

### Task 1: Uzun mavi okun kuyruğu (tüyler)

**Files:** `scriptler/mavi_ok_cizim.gd` (`yatay_ok_ciz`); Test `test_odul_cubugu.gd`.
Şu anki iki çizgilik kuyruk çirkin görünüyor. Yerine gerçek ok tüyü:
- Kuyruğun son ~%14'ünde **iki çift dolu tüy kanadı** (üstte ve altta simetrik, toplam 4 çokgen), geriye doğru yatık
  paralelkenar: kanat başı gövdede, arka ucu gövdeden ~1.8 gövde kalınlığı dışarıda ve geriye kaymış. Çiftler arası
  küçük boşluk.
- Tüy dolgusu `mavi_ok_parilti` (alfa 0.85), kenarı ince `mavi_ok_cekirdek`; her kanadın içinde gövdeye paralel tek
  ince açık çizgi (tüy damarı).
- En arkada küçük **çentik** (V biçimli gedik): gövde ucu düz kesilmez.
- Dolum 0 iken tüyler soluk (alfa 0.3), dolum başlayınca tam renk; hale/ışıma tüylere de hafifçe vurur.
- [ ] Test: `yatay_ok_ciz` dolum 0 / 0.5 / 1'de hatasız; tüy çokgenleri gövdenin sol ucunun sağında ve gövde
  dikdörtgeninin dışına taşan kısmı simetrik (saf yardımcı `kuyruk_cokgenleri(sol, uzunluk, kalinlik)` döndürür, test bunu ölçer).

### Task 2: Oyun içi "Görev Tamam" bildirimi temaya uygun ve sığar

**Files:** `arayuz/hud.gd`, gerekirse `arayuz/gorev_kuyrugu.gd`; Test ilgili HUD testi / `duman_durum.gd`.
- Şu anki tek satır "Görev Tamam · ad · +N" taşıyor ve temaya uymuyor. Yerine bitiş ekranındaki Görev Tamam
  kutucuğunun **aynı görsel dili, daha küçük** hali: koyu panel (`arka_plan_ic`, alfa ~0.85), `durum_rengi("tamam")`
  ince kenar ve hafif ışıma, solda `IkonCizim` `"tik"`, üstte küçük "Görev Tamam" (başarımda "Başarım Açıldı"),
  altta görev adı; sağda küçük "+N" ve mavi ok ikonu (skin ödülüyse `ODUL_SKIN`).
- Ortak kutu çizimini tek yere al (ör. `GorevKuyrugu` içinde statik çizim yardımcısı veya küçük bir `GorevKutusu`
  sınıfı); HUD ve bitiş ekranı aynı kodu kullanır, yalnız ölçek farklıdır.
- Yer: güvenli alanın üst ortası, HUD skorunun altında; çember/oyun alanının üstüne binmez (yatayda arena dışına
  kayabiliyorsa oraya). En kısa kenarın ~%42'si en. Görünme/sönme mevcut süre sabitleriyle; sırayla gelir.
- Metin sığdırma: ad yazısı kutuya sığmazsa yazı boyu 0.75 katına kadar küçülür, yine sığmazsa "…" ile kırpılır.
- [ ] Test: uzun adlı bir görev (CSV'deki en uzun görev adı) kutuyu taşırmaz (çizilen metin genişliği ≤ iç genişlik);
  başarım id'sinde başlık "Başarım Açıldı".

### Task 3: Bitiş ekranındaki Görev Tamam kutucukları daha küçük ve sığar

**Files:** `arayuz/gorev_kuyrugu.gd`; Test `test_gorev_kuyrugu.gd`.
- Kutu eni kısa kenarın ~%36'sından **~%28'ine**, yazılar orantılı küçülür (başlık ~%2.2, ad ~%2.8 kısa kenar).
- Task 2'deki sığdırma kuralı burada da geçerli (küçült → "…").
- [ ] Test: en uzun görev adıyla iki kutu yatay 1600×1000 ve dikey 1000×1600'de taşmaz ve birbirine binmez.

### Task 4: Görevlerden ok toplama sesleri (tatmin edici)

**Files:** `araclar/ses_uret.py` (yalnız yeni fonksiyon), `autoload/ses.gd`, `arayuz/toplama_gosterisi.gd` /
`arayuz/gorevler_ekrani.gd`; yeni ses dosyaları `sesler/arayuz/topla_1..8.ogg`, `topla_son.ogg`, `topla_firlat.ogg`,
`topla_patla.ogg`; Test `test_ses.gd`, `test_gorevler_ekrani.gd`.
Şu an varışlarda okların blok notaları çalıyor; oyun sesi gibi duruyor, ödül gibi değil. Yeni, ayrı bir "ödül" ses ailesi:
- **topla_1..8 (her varış):** parlak "ding" — sinüs f + 2f (alfa 0.35) + 3.01f (alfa 0.15), atak 2 ms, üstel sönme
  0.28 sn; başta 10 ms'lik f·0.97→f mini kayış; üstüne 6 kHz üstü süzülmüş 25 ms gürültü pırıltısı (alfa 0.12).
  Perdeler La minör pentatonik yükselen: **A5 C6 D6 E6 G6 A6 C7 D7** (i. varış → topla_i; 8'den sonrası topla_8).
- **topla_son (son varış):** La majör arpej **A5 C#6 E6 A6**, notalar 35 ms arayla, her biri yukarıdaki ding tınısı
  ama 0.9 sn sönme; altında yumuşak alçak oktav A4 sinüs (alfa 0.3); hafif yankı (mevcut `_yanki_tepkisi`).
- **topla_patla (düğme patlaması):** 60 ms "pop": 900→300 Hz hızlı inen sinüs + kısa bant geçiren gürültü.
- **topla_firlat (oklar fırlarken bir kez):** 0.22 sn yükselen süzgeçli gürültü "vuuş" (alfa düşük).
- Düzey: oyun sesleriyle uyumlu, tepe ≤ −3 dBFS. `Ses`'e `topla_sesi(i)`, `topla_son()`, `topla_patla()`,
  `topla_firlat()`; ses ayarı kapalıysa çalmaz, düzey ayarına uyar.
- Gösteri bağlantısı: Topla'ya basınca `topla_patla` + `topla_firlat`; her varışta `topla_sesi(i)` (eski `cubuk_tiki`
  yerine); son varışta `topla_son` (eski `an_cal("hak")` yerine). Ayrıca son varışta bakiye hapı 0.3 sn parlar.
- [ ] Testler: 11 dosya var ve yüklenir; `topla_sesi(1..9)` doğru dosyayı seçer (9 → topla_8); gösteri sırası doğru
  sesleri çağırır (`Ses.calindi` sinyaliyle).

### Task 5: Eşya adı "2x Mavi Ok"

**Files:** `ceviri/metinler.csv`; Test ilgili mağaza testi metin beklentisi varsa.
- `ESYA_MAVI_SANS` → TR "2x Mavi Ok", EN "2x Blue Arrows". `ESYA_MAVI_SANS_KISA` → TR "2x Mavi", EN "2x Blue".
  Açıklama aynen kalır. CSV sonrası `--import`.

### Task 6: Kalkan Savurması → sol altta dolum barlı yetenek

**Files:** `scriptler/esyalar.gd`, `scriptler/oyun.gd`, `scriptler/kalkan_savurmasi.gd`, yeni `arayuz/savurma_dugmesi.gd`
(`class_name SavurmaDugmesi`, Control), `scriptler/yerlesim.gd` (HUD alanı); `ceviri/metinler.csv`; Testler yeni
`testler/test_savurma_dugmesi.gd` (+ `calistir.gd`), `test_kalkan_savurmasi.gd`, `duman_durum.gd`.
Bugün: stoktan başlangıç penceresinde etkinleştirilir, sonra **çift dokunuşla oyun başına 1 kez** kullanılır. Yeni:
- Satın alma ve başlangıç penceresi **aynen kalır** (stoktan 1 harcanır, o oyunda yetenek açılır). Etkinleştirilmediyse
  hiçbir şey görünmez.
- Etkinleştirilince ekranın **sol altında** (güvenli alan içinde, yatayda arena dışında) yuvarlak bir **yetenek düğmesi**
  belirir: ortada `IkonCizim` `"savurma"` ikonu, çevresinde dairesel **dolum halkası**.
- `Esyalar.SAVURMA_DOLUM := 100` blok. Oyun **dolu** başlar (ilk kullanım hemen hazır). Kullanınca halka sıfırlanır,
  her blokta 1/100 dolar. Dolu olunca halka `durum_rengi("tamam")` ile nabız gibi parlar, ikon tam renk; dolmamışken
  ikon soluk, halka `kalkan` rengi.
- Kullanım: düğmeye **dokunmak** (dokunuş tüketilir, kalkan dönmez). **Çift dokunuşla savurma kaldırılır.**
  Dolu değilken dokunuş hiçbir şey yapmaz (küçük titreme). Kıskaç sırasında kullanılamaz (mevcut kural; düğme soluk).
- Devam (mavi okla devam) dolumu korur. Ölünce/menüde düğme gizlenir. Bölümlerde ve test modunda yok (mevcut kural).
- Düğme boyu kısa kenarın ~%11'i; ok gelişini kapatmaz (sol alt köşe, çemberden uzak).
- Duraklatma ekranı ve öğretici metinlerinde "çift dokun" geçen savurma açıklaması varsa güncelle
  (`ESYA_SAVURMA_ACIKLAMA`: TR "Sol alttaki tuşla kalkanı savur; her 100 blokta dolar.", EN "Swing your shield with the
  bottom-left button; recharges every 100 blocks.").
- [ ] Testler: etkin değilken düğme yok; etkinken dolu başlar, kullanınca 0, 100 blokta yeniden hazır (99'da değil);
  dolu değilken dokunuş savurma başlatmaz; çift dokunuş artık savurma başlatmaz; Kıskaç'ta başlatmaz; devamda dolum korunur.

### Task 7: Bitiriş
- [ ] Tam koşu `TUMU GECTI`, iki duman, `--quit` temiz. `git status` ile `sesler/cekirdek/` değişmediğini doğrula.
- [ ] `docs/PLAN.md` §43'e not (savurma artık dolum barlı yetenek, 100 blok) ve §44'e not (oyun içi Görev Tamam kutusu,
  toplama sesleri). İlerleme satırları.
- [ ] Rapor: ne yapıldı, sapmalar, test sonuçları.
