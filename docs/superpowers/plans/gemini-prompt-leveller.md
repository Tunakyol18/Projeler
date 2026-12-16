# Gemini görevi: Leveller (ezber tabanlı 20 bölüm) — 2026-12-16

Önce `CLAUDE.md` ve `docs/PLAN.md`'yi oku. Kurallar: sabit piksel yok, renk yalnızca `Tema`'dan,
ekrandaki her metin `tr()` (TR + EN), çizimler `_draw()`, ayar sayıları tek yerde, Türkçe adlar.
Her adımdan sonra ilgili testleri çalıştır; en sonda tam test + iki duman testi.

## Amaç (kullanıcı kararları)
- Bölümler ekranı iki sekme: **Ustalıklar** (bugünkü saldırı bölümleri, değişmez) + **Leveller**.
- Level = **elle tasarlanmış, her denemede birebir aynı** ok/saldırı dizisi (ezber). Rastgelelik yok
  gibi hissettirmeli: aynı saldırı aynı yerden, aynı sırayla.
- Bitiş: **hedef skor** — leveldeki `hedef` kadar oku blokla → level geçildi.
- **Tek hata = baştan.** Devam satın alma yok; kaybedince tek dokunuşla anında yeniden dene.
- **20 level**, sırayla açılır (öncekini geçince sonraki). Yeni level = tabloya sözlük ekle, kod değişmez.
- Ödül: yeni para birimi **yok**; mevcut **mavi ok** (`Kayit.mavi_ok`). Her level **yalnızca ilk
  geçişte** ödül verir; 5/10/15/20. levellerde büyük ödül. (Yıldız sistemi şimdilik yok — tek canla
  anlamlı kriteri yok; sonra düşünülecek.)
- Zorluk acımasız: kullanıcı bölümlerde 5. seviyede takılıp kalmayı seviyor. Level 1–3 öğretir,
  sonrası sert artar.

## Mimari
### 1. `scriptler/level_tablolari.gd` (yeni, `class_name LevelTablolari`) — tüm level verisi burada
```gdscript
const LEVELLER := [
  { "tohum": 1001, "hiz": 260.0, "asiri": 0.0, "hedef": 25, "odul": 3,
    "akis": [
      { "serbest": 6.0 },                         # bu kadar saniye tekli oklar
      { "saldiri": "PINGPONG", "t": 120.0 },      # Saldirilar.bul(ad); "t" = Saldiri.hal/varyant zaman girdisi
      { "serbest": 3.0 },
      { "saldiri": "KISKAC", "t": 90.0 },
    ] },
  # ... 20 level
]
static func sayi() -> int
static func level(i: int) -> Dictionary   # 0 tabanlı
static func odul(i: int) -> int
```
- `hiz`: `hiz_saniyesi()` olarak dönen zorluk zamanı (BolumAkisi.hiz_saniyesi ile aynı anlam).
- Saldırı adları `Saldirilar`'daki adlar; level 1–3 sadece serbest + tek kolay saldırı, sonra
  karışık diziler. Bumerang dahil tüm saldırılar kullanılabilir. Ödüller: normal 2–5, 5/10/15/20.
  levelde 15/25/40/60 (tabloda, sabit kodda değil).

### 2. `scriptler/level_akisi.gd` (yeni, `class_name LevelAkisi extends RefCounted`)
`BolumAkisi`'nin kardeşi; `OkUretici`'ye aynı arayüzü sunar: `ilerle(delta, _t) -> Array`,
`hiz_saniyesi()`, `asiri()`, `ayna_bagla(ayna)`, `tamamlandi`.
- **Determinizm:** kendi `RandomNumberGenerator`'ını oluşturur, `seed = level["tohum"]`; içteki
  `SaldiriAkisi.new(rng)` buna bağlı. Oyunun genel rng'si KULLANILMAZ. Mavi ok kapalı
  (`mavi_ok_acik = false`), öğretici bekleme callback'leri boş.
- `akis` listesini sırayla yürütür: `serbest` adımında `_akis.serbest_baslat(sure)` + bitene kadar
  `_akis.ilerle`; `saldiri` adımında `_akis.saldiri_kur(Saldirilar.bul(ad), t)` ve iç akış
  `SERBEST`'e dönünce sonraki adım. Liste biterse hedefe kadar tekli oklarla devam (güvenlik ağı;
  tasarımda buna düşülmemeli — test denetler).
- İç akışın olayları (uyari, kart, duyuru …) aynen geçirilir. LevelAkisi skoru bilmez;
  hedef kontrolü oyun.gd'de yapılır.
- Not: `SaldiriAkisi._serbest_ilerle` serbest süre bitince havuzdan rastgele saldırı seçer; bunu
  önlemek için serbest adımı bitiminde (veya `zorunlu_tanim` ile) sıradaki tablo saldırısını
  ver. En temiz yol: sıradaki adım saldırıysa `zorunlu_tanim`ı ona ayarla; serbest adımı listenin
  sonuysa uzun serbest süre ver.

### 3. `oyun.gd` entegrasyonu
- `bolumu_baslat`'ın yanına `level_baslat(i: int)`: `level_akisi = LevelAkisi.new(i)`,
  `uretici.baslat(level_akisi)`, can = 1, HUD'da üstte `ilerleme_cubugu` / `seviye_cizgisi`
  benzeri **skor / hedef** göstergesi (yeni dosya gerekirse `arayuz/level_gostergesi.gd`).
- `_process`'teki `bolum_akisi.hiz_saniyesi()/asiri()` dallarına level dalı ekle.
- Skor `hedef`e ulaşınca: üretimi durdur, ekrandaki okları bitir (ya da temizle), zafer efekti
  (bölüm zaferindeki efekt yeniden kullanılır), `Kayit.level_gec(i)` → ilk geçişse
  `Kayit.mavi_ok += odul` ve ödül gösterisi, sonra level sonu ekranı: "Sonraki level" / "Menü".
- Hata: tek darbe = kayıp. Kısa kayıp ekranı (yeni küçük panel ya da pause_ekrani deseni):
  "Tekrar" (aynı level, sıfırdan, aynı tohum) / "Leveller". Bitiş ekranının skor/rekor/devam
  akışı levellerde **kullanılmaz**. Deneme sayacı `Kayit`'ta tutulur (görevler için ileride).
- Geri tuşu / pause mevcut davranışla çalışmalı (duman_durum testi).

### 4. Kayıt (`Kayit` autoload)
- `level_acik_en_yuksek: int` (0 tabanlı, başlangıç 0), `level_gecildi: Array[bool]` veya set,
  `level_denemeleri: Dictionary`. Mevcut kayıt sürüm/göç desenine uy; eski kayıtlar sorunsuz açılsın.
- `level_gec(i) -> bool` (ilk geçiş mi), `level_acik_mi(i) -> bool`.

### 5. Bölümler ekranı: iki durumlu akordeon (`arayuz/bolumler_ekrani.gd`) — kullanıcı tasarımı
Sekme düğmesi YOK. Ekranın iki durumu var, aralarında animasyonlu geçiş:
- **Durum A (varsayılan, ekran açılınca):** Üstte genişçe bir **"Leveller" kutusu** (başlık +
  kısa ilerleme özeti, ör. "7 / 20"; yüksekliği kısa kenarın ~%18–22'si). Altında **"Ustalıklar"**
  başlığı ve bugünkü saldırı kartları (kaydırma, seviye seçici, Oyna — davranış aynen).
- **Leveller kutusuna dokun → Durum B:** Leveller kutusu ~0.35 sn ease-out ile **aşağı doğru uzar**
  ve ekranı kaplar; içinde level ızgarası belirir (fade-in). Aynı anda Ustalıklar bölümü aşağı
  kayıp küçülür ve ekranın altında **ince, tam genişlikte bir bant**a dönüşür (telefon bildirimi
  gibi: alt kenara yapışık, yüksekliği kısa kenarın ~%10–12'si, üstünde "Ustalıklar" yazısı,
  kartlar gizli). Güvenli alanı (alt çentik/gezinme çubuğu) hesaba kat.
- **Alttaki Ustalıklar bandına dokun → Durum A:** ters animasyon (Leveller kutusu yukarı kısalır,
  Ustalıklar açılır).
- Geri tuşu: Durum B'de önce Durum A'ya döner; Durum A'da bugünkü gibi ekranı kapatır.
- Geçiş sırasında girdiler yok sayılır; animasyon tek bir `acilma: float` (0=A, 1=B) değerinden
  tüm yerleşimi hesaplasın (Tween ile), böylece ara karelerde de yerleşim tutarlı olur.
- Leveller arka planına ileride hareketli süs gelecek (kullanıcı: "cila, şimdilik dursun") —
  çizimi ayrı bir `_draw` katmanına bırak ki sonra eklenebilsin.
- Adım 2'deki geçici "Level 1" debug düğmesi kaldırılır.
- Level ızgarası: 20 kutuluk ızgara (yatayda 5×4, dikeyde 4×5; kısa kenara oranlı). Kutu: numara,
  geçildiyse işaret, kilitliyse `kilit_simgesi`, ödüllü levelde (5/10/15/20) küçük mavi ok rozeti.
  Açık kutuya dokun → `oyun.level_baslat(i)`. Renkler tema anahtarlarından (yeni anahtar gerekirse
  tüm temalara ekle; `test_tema` denetler).
- Çeviriler: TR + EN tüm yeni metinler ("Level", "Tekrar", "Sonraki level", "Level geçildi!",
  "Hedef", sekme adları).

## Testler (`testler/` mevcut desen)
- `test_level_tablolari.gd`: 20 level var; her levelde tohum/hiz/hedef/odul/akis geçerli; her saldırı
  adı `Saldirilar.bul` ile bulunuyor.
- `test_level_akisi.gd`:
  - **Determinizm:** aynı leveli iki kez, farklı delta dizileriyle (ör. sabit 1/60 ve 1/30) 120 sn
    simüle et; üretilen `uyari` olaylarının (yön, yol, sıra) dizileri aynı olmalı.
  - **Hedef ulaşılabilir:** her level için, akış listesi bitmeden en az `hedef` ok üretiliyor.
  - Level başka rastgele saldırı seçmiyor (yalnızca tablodaki adlar kart olur, sırası aynı).
- `test_kayit` / ilgili: açılma sırası, ilk geçiş ödülü bir kez, eski kayıt göçü.
- Duman: `duman_oyun.gd`'ye level 1'i başlatıp birkaç saniye ilerleten adım (hata yok).

## Adım sırası (her biri ayrı test edilebilir)
1. LevelTablolari (önce 3 level) + LevelAkisi + determinizm testi.
2. oyun.gd entegrasyonu: tek can, hedef göstergesi, kazan/kaybet panelleri (geçici olarak debug
   girişiyle level 1 açılabilir).
3. Kayit alanları + ödül.
4. Bölümler ekranı akordeonu (Leveller kutusu / Ustalıklar bandı, §5) + level ızgarası.
5. 20 levelin tamamı (zorluk eğrisi), hedef-ulaşılabilir testi, tam test + duman.
Bittiğinde `docs/PLAN.md` → İlerleme'ye kısa not ekle.
