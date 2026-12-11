# Bitiş ekranı "DEVAM" (mavi ok) tuşu kapsül stiline — Uygulama Planı (2026-12-11)

**Sorun (kullanıcı):** Bitiş ekranındaki mavi okla devam tuşu oyunun arayüzüne uymuyor.
**Neden (Claude baktı):** `arayuz/bitis_ekrani.gd` → `_mavi_buton_stili()` kendi `StyleBoxFlat`'ini kuruyor:
köşe yarıçapı sabit `12`, kenar `2` piksel, parlama (gölge) yok. Diğer bütün tuşlar
`ArayuzStil._kutu()` ile **kapsül** (tam yuvarlak uç, boyuta göre kenar kalınlığı, `Tema.parlama`
açıkken ışıma, opak dolgu) çiziliyor. "Yeniden" / "Menü" tuşları zaten kapsül.

**Kapsam: yalnızca bu tuşun stili.** Yerleşim, boyutlar, tuşun içindeki çizim (`_mavi_buton_ciz`:
"DEVAM" yazısı + mavi ok ikonu + `×N`), sinyaller ve diğer ekranlar **değişmez**. Başka dosyaya dokunma.

## Global Constraints (AGENTS.md / CLAUDE.md)
- Renkler yalnızca temadan (`Tema.renk(...)`); renk sabiti yazma.
- Adlar ve yorumlar Türkçe; dosyalar LF + UTF-8.
- Commit/push yok. Testi önce yaz, kaldığını gör, sonra uygula.
- Tam test koşusu **yapma**; yalnızca aşağıdaki testleri çalıştır.

## Review Focus (Claude sonda bunlara bakacak)
1. Mavi devam tuşu "Yeniden"/"Menü" ile aynı kapsül biçiminde (köşe `ArayuzStil.KAPSUL_KOSE`, aynı kenar
   kalınlığı, parlama açıkken ışıma), ama mavi ok renklerini taşıyor.
2. Değişiklik yalnızca `_mavi_buton_stili()` + bir test; başka satır yok.
3. Tuşun içindeki yazı/ikon/`×N` aynı yerde, okunur (koyu dolguda beyaz yazı kaybolmamalı).

---

### Görev 1: Testi yaz (RED)
`testler/test_bitis_ekrani.gd` sonuna bir test ekle: `test_mavi_devam_butonu_kapsul_stilinde`.
- Mevcut `test_mavi_devam_butonu_sinyali_ve_oncelik` testinin ekranı kurduğu yolu izleyerek mavi devam
  tuşunu görünür hâle getir (maliyet > 0, ücretsiz devam yok, bölüm modu değil).
- `mavi_devam_butonu.get_theme_stylebox("normal")` bir `StyleBoxFlat` olmalı ve:
  - `corner_radius_top_left == ArayuzStil.KAPSUL_KOSE`,
  - `border_width_left` = `tekrar_butonu`'nun "normal" kutusundaki `border_width_left` ile aynı,
  - `bg_color.a == 1.0` (opak dolgu).
- Çalıştır: `<godot> --headless --path . --script res://testler/calistir.gd -- test_bitis_ekrani`
  Beklenen: yeni test **KALDI** (köşe 12 olduğu için).

### Görev 2: Stili kapsüle çevir (GREEN)
`arayuz/bitis_ekrani.gd` → `_mavi_buton_stili(yazi_boyu)`:
- Elle kurulan `StyleBoxFlat` (`normal` / `basili`, `set_corner_radius_all(12)`, `set_border_width_all(2)`)
  yerine `ArayuzStil._kutu(kenar_rengi, dolgu_opakligi, yazi_boyu, dolgu_rengi)` kullan:
  - kenar: `Tema.renk("mavi_ok_cekirdek")`,
  - normal ve hover dolgu: bugünkü renk (`mavi_ok.lerp(mavi_ok_parilti, 0.35)`), opaklık `1.0`,
  - pressed ve **hover_pressed** dolgu: bugünkü basılı renk (`mavi_ok_parilti.lerp(mavi_ok, 0.35)`), opaklık `1.0`.
  (`hover_pressed`'i de ekle: `ArayuzStil.buton` onu genel renkte bıraktığı için dokunmatikte basılı
  kalınca tuş griye dönüyor.)
- `ArayuzStil.buton(...)` çağrısı ve font satırları kalsın.
- Çalıştır: `... calistir.gd -- test_bitis_ekrani test_arayuz_stil` → `TUMU GECTI`.

### Görev 3: Duman testi, ekran görüntüsü, APK
1. `<godot> --headless --path . --script res://testler/duman_durum.gd` → `DUMAN DURUM GECTI`
   (çıktıyı `grep -E "^\s+-|DUMAN|SCRIPT ERROR"` ile oku; `SCRIPT ERROR` olmamalı).
2. Önceki gibi `build/` altındaki geçici betikle bitiş ekranını mavi devam tuşu görünürken çek:
   `1280x800` ve `540x1200` → `build/devam_tusu/yatay.png`, `build/devam_tusu/dikey.png`.
3. APK: `--export-debug Android build/theshield-debug.apk`, `adb install -r`, `monkey` ile başlat.
   Tablete dokunma.
4. `docs/PLAN.md` §36'nın sonuna tek madde ekle: "Bitiş ekranı mavi devam tuşu kapsül stiline geçti
   (`_mavi_buton_stili` → `ArayuzStil._kutu`)."

**Bitince:** yaptığını 3–4 satırda özetle; çalıştırdığın her komutun son satırını ve `git diff --stat`'ı ver.
Kendi kararın olduysa "(uygulayıcı)" diye yaz.
