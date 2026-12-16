# DeepSeek görevi — Öğretici elini hazır ikonla değiştir (2026-12-16)

Kodla çizilen el (`scriptler/parmak_cizim.gd`) beğenilmedi. Yerine Google Material Symbols'ün tek renkli
**"touch_app"** ikonu kullanılacak (lisans: Apache 2.0, atıf zorunlu değil ama dosyaya not düşülür).

## 1. İkonu indir
- Kaynak (yalnız bu adres): 
  `https://raw.githubusercontent.com/google/material-design-icons/master/symbols/web/touch_app/materialsymbolsrounded/touch_app_fill1_48px.svg`
  (açılmazsa aynı klasördeki `touch_app_48px.svg`).
- Kaydet: `gorseller/el_touch_app.svg`. Dosyayı aç, sadece `<svg>` + `<path>` içerdiğini kontrol et (script vb. yok).
- `gorseller/LISANS.md` oluştur: ikon adı, kaynak, "Apache License 2.0, Google Material Symbols".
- Godot içe aktarma: `.import` ayarında `svg/scale` = 4 (büyük ölçekte keskin kalsın), `mipmaps/generate` açık.

## 2. `ParmakCizim`'i ikona bağla
- `scriptler/parmak_cizim.gd`'deki Curve2D çizimini, gölgeyi, boğum/tırnak çizgilerini **sil**.
- Dış arayüz AYNI: `static func ciz(ci, uc, boy, basinc, alfa, dolgu, kontur)`.
- `const DOKU := preload("res://gorseller/el_touch_app.svg")`.
- İkonda parmak ucu, dokunun içinde sabit bir noktadır: `const UC_ORANI := Vector2(x, y)` (doku boyutuna
  oran; ikonu açıp ölç, yaklaşık işaret parmağının üst ucu). `ciz` elin bu noktasını `uc`'ya oturtur.
- Çizim sırası: önce kontur (koyu çerçeve) — dokuyu `kontur` rengiyle 8 yönde `boy*0.025` kaydırarak çiz;
  sonra dokuyu `dolgu` rengiyle üstüne çiz (`draw_texture_rect(..., modulate)`). İkon beyaz/siyah tek renk
  olduğundan `modulate` tema rengini verir. Renkler çağırandan gelir (`yazi` / `arka_plan`), değişmez.
- `EGIM` ve basınç: `draw_set_transform(uc, EGIM, ...)` ile döndür; basınçta `BASINC_KUCULME` küçülmesi ve
  uca doğru `0.03*boy` iniş korunur. Sonda transform sıfırlanır.
- Not: ikonun altındaki "dokunuş yayları" halkaları ikonun kendi parçasıysa sorun değil; oyunun kendi basma
  halkası ayrıca çizildiği için çok kalabalık görünürse `touch_app` yerine aynı yoldan
  `back_hand`/`pan_tool` değil, **yine** `touch_app` kalsın — kararı Claude görselde verecek.

## 3. Kural istisnası
`CLAUDE.md` → "Görseller kodla çizilir" satırına ekle: "İstisna: öğretici eli `gorseller/el_touch_app.svg`
(Material Symbols, Apache 2.0)."

## 4. Test ve önizleme
- `testler/test_parmak_cizim.gd`: Curve2D testlerini kaldır; yerine `DOKU` yüklü, boyutu > 0, `UC_ORANI`
  0–1 aralığında testleri.
- `araclar/el_onizleme.gd` aynı kalsın, yeniden üret: `build/el_onizleme.png`.
- Çalıştır: `--import`, sonra `calistir.gd -- test_parmak_cizim test_ogretici`, sonra tam koşu
  (`TUMU GECTI`) ve iki duman testi.

Commit yapma. Plan dışı dosyaya dokunma. Bitince `docs/PLAN.md` §56.2'ye bir satır ekle ve raporla.
