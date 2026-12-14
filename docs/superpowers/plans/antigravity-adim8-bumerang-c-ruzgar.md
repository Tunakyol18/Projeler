TheShield (Godot 4.7) projesindesin. Önce CLAUDE.md'yi ve docs/superpowers/plans/2026-12-14-uzun-oyun-taslak.md
(madde 2, Bumerang) dosyalarını oku. `uzun-oyun` dalındasın (`git branch --show-current` ile doğrula);
dal değiştirme, commit atma, push yapma.

Bumerang alt adımları: 5a ok döngüsü (**bitti**), 5b sarı (**bitti**), **5c rüzgar görüntüsü (bu adım)**,
5d saldırı tanımı. Saldırı tanımı YOK.

## Görev 5c: Bumerangın rüzgar kalkanı ve dağılma efekti

Kullanıcı tarifi: "Okların önünde kendi şeffaf, rüzgarımsı bir kalkanı olur; kalkana çarptıklarında hemen
yok olmazlar, kalkanları düşer ve geri sekerler."

1. **Rüzgar kalkanı (RUZGARLI durumda):** Okun ucunun önünde, merkeze bakan, hafif kavisli şeffaf bir
   rüzgar yayı/perdesi. Rüzgar hissi: birkaç ince, kıvrımlı, akan çizgi (zamanla akar/dalgalanır), düşük
   saydamlık. Okun normal görüntüsünü ve sıradaki (sarı) rengini kapatmamalı, okunurluğu bozmamalı.
   Okla birlikte döner/ölçeklenir (`olcek()`, doğuş büyümesi).
2. **Dağılma (ilk çarpmada, `sek()` anında):** Rüzgar kalkanı ~0,3–0,4 sn içinde dağılır: çizgiler dışa
   savrulup söner (parçacık ya da açılan yay). Normal blok kıvılcımı da çıkabilir (`_blok_efekti` /
   `efektler.gd`); ikisi birlikte abartılı olmasın. Kısa bir ses: mevcut seslerden uygun olanı kullan
   (yeni ses dosyası ekleme); yoksa yalnızca mevcut blok sesi.
3. SEKIYOR/BEKLIYOR/DONUYOR durumlarında rüzgar yok (5b'deki soluk sarı aynen kalır).

Kurallar:
- Görseller kodla çizilir (`_draw()`), PNG yok. Ok skin çizimleri (`ok_cizim.gd`) kendi kimlik renklerini
  korur; **rüzgarın rengi temadan** (`Tema.renk(...)`): uygun mevcut anahtar yoksa yeni anahtarı
  `Tema.TEMALAR`'daki **tüm** temalara ekle (`test_tema` denetler).
- Sabit piksel yok: ölçüler `_kisa_kenar` oranı. Ayar sayıları `bumerang.gd`'de.
- Göz yormasın: flaş/hızlı titreme yok. Işımalı temada (`Tema.efekt("isima")`) hafif ışıma olabilir.
- Performans: kare başına az çizim çağrısı (önceden ayrılmış `PackedVector2Array`, tek `draw_polyline`/
  `draw_multiline` tercih). Aynı anda 4 bumerang + normal oklar akıcı kalmalı.

Testler (önce kırmızı):
- Rüzgar yalnızca RUZGARLI durumda çizilecek durumda (ör. `ruzgar_gorunur()` sorgusu); `sek()` sonrası
  dağılma başlar ve süresi sonunda biter.
- Rüzgar rengi tema anahtarından geliyor; tüm temalarda anahtar var.
- Mevcut testler aynen geçer.

Görsel kontrol (rapora yaz): başsız ortamda görüntü alınabiliyorsa (projede `araclar/olum_goruntu.gd` benzeri
araç var), rüzgarlı bir bumerangın ve dağılma anının birer görüntüsünü `build/` altına kaydet ve yolunu ver.

Doğrulama (godot = `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`):
- Çalışırken: `"<godot>" --headless --path . --script res://testler/calistir.gd -- test_bumerang test_ok test_tema`
- Sonda bir kez: tam koşu → `TUMU GECTI`; sırayla `duman_oyun.gd` → `DUMAN GECTI`, `duman_durum.gd` → `DUMAN DURUM GECTI`.

Bitince: kısa özet, `docs/PLAN.md` → "İlerleme"ye bir satır.
