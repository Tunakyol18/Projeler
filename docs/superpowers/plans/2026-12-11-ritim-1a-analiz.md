# Ritim Modu 1a — Analiz (bilgisayarda yapay zekâ modeliyle) — Uygulama Planı

> **Uygulayıcı için:** Görevleri sırayla uygula (`- [ ]`). Commit yapma (Claude inceleyip commit'ler).
> Kullanıcı ~1 saat yok: soru sorma, takıldığın yerde makul kararı ver, "(uygulayıcı)" diye raporla.

**Amaç:** İki şarkıdan (Gangnam Style, Despacito) yapay zekâ modelleriyle `analiz.json` üretmek ve kulakla
kontrol edilebilir tıklı kayıtlar çıkarmak; model adaylarını kalite, lisans, boyut ve süre açısından karşılaştırmak.

**Mimari:** Python betikleri repoda (`araclar/ritim_analiz/`), Python ortamı ve çıktılar `build/ritim/` altında
(gitignore + `.gdignore`, repoya ve APK'ya girmez). Godot tarafına bu aşamada dokunulmaz.

**Teknoloji:** Python 3.12 (`py -3.12`, kurulu), PyTorch **CPU** sürümü, aday modeller: **Beat This!**
(CPJKU, vuruş + ölçü başı), **All-In-One Music Structure Analyzer** (`allin1`: vuruş, ölçü başı, bölüm etiketleri),
enerji için `librosa` (RMS). Ses okuma/yazma: `soundfile` / `librosa`.

**Spec:** `docs/superpowers/specs/2026-12-11-ritim-modu-design.md` (özellikle §7.1 şema ve §8.1). İkisini de oku.

## Global Constraints
- Kullanıcı Python kurulumunu (~2–3 GB indirme) **onayladı**. Yalnızca PyPI / resmî GitHub depolarından kur.
- Sanal ortam: `C:/Users/tunak/Projeler/build/ritim/py/` (`py -3.12 -m venv`). Sistem Python'una paket kurma.
- PyTorch CPU: `pip install torch torchaudio --index-url https://download.pytorch.org/whl/cpu` (CUDA kurma).
- Şarkılar: `build/ritim/sarkilar/GangamStyle.mp3`, `build/ritim/sarkilar/Despacito.mp3`. Kopyalama, repoya ekleme.
- Repoya giren dosyalar yalnızca `araclar/ritim_analiz/` (betikler, `requirements.txt`, testler) ve `docs/PLAN.md` notu.
- Adlar, yorumlar ve konsol çıktıları Türkçe; dosyalar LF + UTF-8.
- Godot dosyalarına dokunma. Tam Godot test koşusu yapma (gerek yok). APK yok, commit yok.
- **Bitiş işareti:** en son adımda `build/ritim/1a_rapor.md` yazılır (Claude bu dosyanın oluşmasını bekliyor).
  Takılıp bitiremezsen de bu dosyayı yaz ve nerede takıldığını anlat.

## Review Focus (Claude sonda bunlara bakacak)
1. **Zaman kayması:** `analiz.json` zamanları şarkının gerçek başından mı? (MP3 kodlayıcı gecikmesi / model kare
   kayması). Tıklı kayıtta tıklar vuruşla aynı anda duyulmalı; sentetik testte kayma ≤ 20 ms.
2. **Ölçü başları:** `olcu_baslari` gerçekten `vuruslar`ın alt kümesi ve 4/4'te kabaca her 4 vuruşta bir.
3. **Bölümler:** bitişik, boşluksuz, şarkının tamamını kapsıyor; etiketler §7.1 kümesinde.
4. **Lisans:** her modelin kodu **ve ağırlıkları** için ticari kullanım durumu kaynağıyla yazılmış.
5. **Kurulamayan aday:** çökme değil; raporda gerekçe ve varsa yedek yol.

---

### Görev 1: Ortam ve aday kurulumu
- [ ] `build/ritim/py/` sanal ortamı kur; `pip install --upgrade pip`.
- [ ] Ortak paketler: `torch`/`torchaudio` (CPU), `librosa`, `soundfile`, `numpy`, `pytest`.
- [ ] **Beat This!:** resmî depodan (`pip install https://github.com/CPJKU/beat_this/archive/main.zip` veya
  README'deki yol). Örnek bir dosyada çalıştığını gör.
- [ ] **All-In-One (`allin1`):** README'deki kurulumu izle (madmom'u git'ten, `natten` vb.). Windows'ta
  `natten` veya başka bağımlılık kurulmazsa **en çok ~20 dakika** uğraş; olmazsa bırak ve Görev 3'teki yedek
  bölüm yöntemine geç (raporda gerekçe).
- [ ] Kurulu paket sürümlerini `araclar/ritim_analiz/requirements.txt`'ye yaz (torch satırına CPU index notu).
- [ ] Her modelin kod ve ağırlık lisansını resmî kaynaktan (README, LICENSE, model kartı) oku ve not al (Görev 5'e).

### Görev 2: Ortak şema ve doğrulama (TDD)
**Dosyalar:** `araclar/ritim_analiz/sema.py`, `araclar/ritim_analiz/test_analiz.py`

**Arayüz:**
- `ETIKETLER = {"intro","verse","chorus","bridge","inst","solo","break","outro","start","end"}`
- `def dogrula(analiz: dict) -> list[str]` → hata listesi (boş = geçerli). Denetler: `surum == 1`; `sure > 0`;
  `vuruslar` artan ve `0 ≤ t ≤ sure`; `olcu_baslari ⊂ vuruslar` (±1 ms); `bolumler` artan, bitişik
  (`bit[i] == bas[i+1]` ±1 ms), ilki ≤ ilk vuruş, sonuncusu ≈ `sure` (±0,5 sn), etiketler `ETIKETLER` içinde;
  `enerji.degerler` 0..1 ve uzunluğu ≈ `sure / adim` (±2).
- `def yaz(analiz: dict, yol: str) -> None` (UTF-8, `ensure_ascii=False`, 2 boşluk girinti).

- [ ] Testler: `test_gecerli_ornek_gecer`, `test_olcu_basi_vurus_degilse_hata`, `test_bolum_boslugu_hata`,
  `test_bilinmeyen_etiket_hata`, `test_enerji_araligi_hata`. Önce kaldığını gör
  (`build/ritim/py/Scripts/python -m pytest araclar/ritim_analiz -q`), sonra yaz, geçsin.

### Görev 3: `analiz.py` (şarkı → analiz.json)
**Dosya:** `araclar/ritim_analiz/analiz.py`
- Kullanım: `python analiz.py <şarkı> --yontem beat_this|allin1 [--cikti <yol>]`
  Varsayılan çıktı: `build/ritim/<ad>_<yontem>_analiz.json`. Konsola: süre, BPM, vuruş/ölçü başı/bölüm sayısı,
  her aşamanın süresi (sn).
- **beat_this:** vuruş + ölçü başı Beat This!'ten. Bölümler bu yöntemde **yedek yöntemle**:
  `librosa` ile öz-benzerlik (ör. McFee'nin Laplacian segmentasyonu veya `librosa.segment.agglomerative`, ölçü
  başlarına hizalı, 6–12 bölüm). Etiket: tekrar eden ve enerjisi en yüksek küme → `chorus`, en düşük enerjili ilk
  bölüm → `intro`, son → `outro`, diğerleri `verse`; (uygulayıcı daha iyi bir kural bulursa raporla).
  Bölüm sınırları en yakın ölçü başına çekilir.
- **allin1:** vuruş, ölçü başı ve bölüm etiketleri doğrudan modelden (kurulabildiyse). Model `allin1` Demucs ile
  kaynak ayırıyorsa süreyi ayrıca yaz.
- **Enerji (iki yöntemde aynı):** mono RMS, `adim = 0.1` sn, şarkı içinde 0..1'e normalize (5.–95. yüzdelik
  aralığına göre kırpıp ölçekle).
- `bpm`: ardışık vuruş aralıklarının medyanından (60 / medyan).
- `kaynak`: `{"vurus": "<paket adı + sürüm>", "bolum": "<paket/yöntem + sürüm>"}`.
- Çıktı yazılmadan önce `sema.dogrula` çalışır; hata varsa yazılmaz, hata listesi basılır, çıkış kodu 1.
- **Zaman hizası:** modelin kendi okuduğu sesle `librosa.load` uzunluğu ve başlangıç kayması karşılaştırılır
  (MP3 başındaki kodlayıcı boşluğu). Fark varsa zamanlar düzeltilir ve raporda yazılır.

- [ ] Test (yavaş testler `@pytest.mark.yavas`): `test_sentetik_120_bpm` — testin içinde 120 BPM, 4/4, 30 sn
  sentetik davul WAV üret (her ölçü başında daha güçlü kick + snare 2 ve 4'te + hi-hat sekizlikte), `beat_this`
  ile analiz et: BPM 119–121; beklenen vuruşların ≥ %95'i 20 ms içinde; ölçü başlarının ≥ %90'ı doğru;
  `dogrula` boş. (allin1 kurulduysa aynısı onun için.)
- [ ] İki şarkı × kurulu yöntemler için çalıştır.

### Görev 4: Tıklı kayıt v2
**Dosya:** `araclar/ritim_analiz/tik_kaydi.py`
- Kullanım: `python tik_kaydi.py <şarkı> <analiz.json>` → `build/ritim/<ad>_<yontem>_tik.wav` (şarkının **kendi
  örnek hızında**, stereo, 16 bit) ve `build/ritim/<ad>_<yontem>_bolumler.txt` (her satır `mm:ss.s  etiket`).
- Sesler (şarkıya eklenir, şarkı −3 dB kısılır, kırpılma önlenir):
  - ölçü başı: 1500 Hz, 30 ms, güçlü;
  - diğer vuruşlar: 1000 Hz, 20 ms, hafif (ölçü başının yarısı genlik);
  - bölüm değişimi: 600 → 1200 Hz yükselen 150 ms "vınnn" (vuruş tıkının üstüne).
- [ ] Her iki şarkı ve kurulu her yöntem için üret.

### Görev 5: Karşılaştırma raporu (bitiş işareti)
- [ ] `docs/PLAN.md` sonuna kısa bölüm: "§38 Ritim modu 1a — analiz (2026-12-11)": dosyalar, nasıl çalıştırılır,
  özet sonuç (ayrıntı raporda).
- [ ] **En son** `build/ritim/1a_rapor.md` yaz:
  1. Kurulum: hangi adaylar kuruldu/kurulmadı, neden; toplam indirme boyutu.
  2. Tablo — şarkı × yöntem: BPM, vuruş / ölçü başı / bölüm sayısı, analiz süresi (CPU), bölüm listesi özeti.
  3. Lisans tablosu — model × (kod lisansı, ağırlık lisansı, ticari kullanım: evet/hayır/belirsiz, kaynak bağlantısı).
  4. Telefon notları (2. aşama girdisi): model dosya boyutu, bağımlılıklar (Demucs, natten…), ONNX'e
     dönüştürülebilirlik hakkında bulabildiğin bilgi.
  5. Kendi gözlemin: zaman kayması var mı, hangi yöntem hangi şarkıda daha iyi görünüyor.
  6. Dinlenecek dosyaların tam yolları.
  7. Çalıştırdığın her test/komutun son satırı; `git status --short`; "(uygulayıcı)" kararları.
