# Gemini görevi — Öğretici yeniden kurgu: Aşama C + D + son doğrulama (2026-12-16)

Bu iş yarıda kalan bir planın devamıdır. **Asıl plan:** `docs/superpowers/plans/deepseek-prompt-ogretici-yeniden.md`
— baştan sona oku; özellikle "Aşama C", "Aşama D", "Doğrulama", "Bitince" bölümleri senin işin.

## Durum (başka bir model yaptı, testleri geçiyor — YENİDEN YAPMA, BOZMA)
- **Aşama A bitti:** TEMEL = `[CEVIR, PRATIK]` (`scriptler/ogretici.gd`), okuma süresi, algılanan kaydırma
  yönü sayımı, yanlış yön uyarısı yok, kenarda nabız yayı (`deneme_isaretleri.gd`), el çekirdeğin üstünden
  geçmiyor (`hayalet_gosterim.gd` `_parmak_ciz`), 3 oklu pratik.
- **Aşama B bitti:** `scriptler/geri_sarma.gd` (`GeriSarma`, `baslat(arena, oklar)`, `bitti` sinyali,
  `GERI_SARMA_SURESI = 0.7`), `oyun.gd`'de `_geri_sarma_bitti`, pratikte kaçan ok sahnede kalıp geri sarılır
  (`hayalet_gosterim.gd` `ilerle` içinde `_pratik` dalı), `Ses.kirilma()`, `GERI_SAR` metni,
  `testler/test_geri_sarma.gd`.
- Odak testler şu an: `test_ogretici test_geri_sarma test_ceviri test_kaydirma` → `TUMU GECTI (55 test)`.
  İşe başlamadan bunu çalıştır ve gör.
- **Duman testleri (`duman_oyun.gd`, `duman_durum.gd`) eski akışa göre yazılı, şu an kalabilir** — onları
  Aşama C/D bittikten sonra yeni akışa uyarlamak senin işin.

## Senin işin
1. **Aşama C** — saldırı öğreticileri: `OKUMA` (kart, `SALDIRI_OKUMA_SURESI = 2.2`) → `GOSTERIM` (mevcut
   hologram) → `DENEME` (yeni `Ogretici.Asama`; aynı desen oyuncunun gerçek kalkanıyla; ok çekirdeğe
   değerse Aşama B'deki `GeriSarma` ile geri sar ve DENEME'yi baştan kur; tüm oklar karşılanınca biter).
   SIRA_SENDE kalkar; bitince bekleyen gerçek saldırı iptal, oyun serbest aralıktan devam. Geç tuşu
   saldırı öğreticilerinde kalır ve öğreticinin tamamını atlar. KISKAC'ın CIFT adımı DENEME'nin içine
   katılır (ısırık oku ayna olmadan geçilemez). HALKA / MAVI_OK'ta DENEME çok karmaşıksa o kipte atla,
   raporda yaz.
   - Uygulama ipucu: `hayalet_gosterim.gd`'deki `pratik_baslat` + `_pratik` dalını genelleştirerek
     `deneme_baslat(ad, arena)` yaz (hologram akışını `baslat`'taki gibi kur ama bot kalkan yerine
     `pratik_kalkan_yon` ve oyuncunun ayna durumu ile çarpışma). Kaçan ok için zaten `pratik_sonuc(false, ok)`
     yolu ve geri sarma var — onu kullan.
   - Testler: `test_ogretici`'ye saldırı akışı (OKUMA→GOSTERIM→DENEME, SIRA_SENDE yok, Geç tüm öğreticiyi
     atlar), `test_geri_sarma`'ya DENEME'de değme → geri sarma → yeniden kurulum.
2. **Aşama D** — kart küçülür, üst etiket/adım sayacı satırı kalkar, tek sürekli ilerleme çubuğu
   (`hud.tanitim_ilerleme(oran)` zaten var; bölümlü çizimi tek çubuğa çevir, tween ile dolsun). Sayılar
   asıl planda.
3. **Son doğrulama:** duman testlerini yeni akışa uyarla (TEMEL 2 adım; saldırı öğreticisi DENEME'yi bot
   girdisiyle geçer), sonra `--import`, tam koşu, iki duman testi.
4. `docs/PLAN.md`'ye "## 57. Öğretici yeniden kurgu — geri sarma" bölümü (A+B+C+D özet) + İlerleme satırı.

## Kurallar (CLAUDE.md'den, kesin)
- Sabit piksel yok (kısa kenar oranı), renkler yalnız `Tema.renk`, metin `tr()` + `ceviri/metinler.csv`
  (TR+EN, sonra `--import`), oyun sayıları dosya başında `const`, Türkçe değişken/fonksiyon/yorum.
- Godot: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`
  - Odak test: `"<godot>" --headless --path . --script res://testler/calistir.gd -- test_ogretici test_geri_sarma`
  - Tam: `... calistir.gd` → `TUMU GECTI`; `--script res://testler/duman_oyun.gd` → `DUMAN GECTI`;
    `--script res://testler/duman_durum.gd` → `DUMAN DURUM GECTI`.
  - Sahne kuran testler kapanışta ObjectDB sızıntı uyarısı basabilir; önemli olan `TUMU GECTI` satırı.
- Commit/push YAPMA. Plan dışı dosya değiştirme. Testi geçirmek için davranış testini silme — uyarla.
- Her aşamadan sonra kısa rapor ver ve dur (değişen dosyalar, kararlar, test çıktısı).
