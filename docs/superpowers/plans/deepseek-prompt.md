Sen TheShield adlı Godot 4.7 (GDScript) Android oyununda çalışan bir kodlama ajanısın. Görevin
"Bölümler 2.0" özelliğini hazır bir plana göre uygulamak.

## Önce oku (sırayla)
1. `CLAUDE.md` — proje kuralları (sabit piksel yok, renkler yalnızca Tema'dan, metinler tr() ile,
   görseller kodla, Türkçe adlar/yorumlar, commit yok).
2. `docs/superpowers/specs/2026-12-11-bolum-seviyeleri-design.md` — tasarım (ne ve neden).
3. `docs/superpowers/plans/2026-12-11-bolum-seviyeleri.md` — uygulama planı (9 görev, dosya yolları,
   imzalar, tablo değerleri, testler, komutlar). Planın baş kısmındaki "Araçlar ve komutlar",
   "Genel kısıtlar" ve "İnceleme odağı" her görev için geçerlidir.

## Nasıl çalışacaksın
- Görevleri **sırayla, birer birer** yap: Görev 1, sonra 2, … 9. Bir görev bitmeden sonrakine geçme.
- Her görevde TDD: önce plandaki testleri yaz → çalıştır, **başarısız** olduğunu gör → kodu yaz →
  testleri çalıştır, **geçtiğini** gör. Testi geçirmek için testi gevşetme; kodu düzelt.
- İmzalar, sinyal/fonksiyon/değişken adları ve tablo sayıları **plandaki gibi** olsun; sonraki görevler
  bu adlara dayanıyor. Plan mevcut kodla çelişirse kodu oku, en makul çözümü uygula ve görev raporunda yaz.
- Mevcut kodun kalıplarını izle (test dosyaları `extends TestTemel`, `dogrula(kosul, "mesaj")`;
  çeviriler `ceviri/metinler.csv`'de `keys,en,tr`).
- **Ana sonsuz oyunun davranışını değiştirme.** Yeni alanların varsayılanı bugünkü davranıştır.
- Plana olmayan özellik ekleme, ilgisiz kodu yeniden düzenleme.
- **Commit/push yapma.** Kullanıcı isteyince yapılır.

## Komutlar
Godot: `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`
(aşağıda `<godot>`). Hepsi proje kökünde çalıştırılır.
- Yeni `class_name` ekledikten sonra bir kez: `<godot> --headless --path . --import`
- Script hatası kontrolü: `<godot> --headless --path . --quit` → çıktıda `SCRIPT ERROR` olmamalı
- İlgili testler: `<godot> --headless --path . --script res://testler/calistir.gd -- test_dosya1 test_dosya2`
  → son satır `TUMU GECTI (...)`
- Tam test koşusu: `<godot> --headless --path . --script res://testler/calistir.gd` → `TUMU GECTI`
- Duman testleri: `--script res://testler/duman_oyun.gd` → `DUMAN GECTI`;
  `--script res://testler/duman_durum.gd` → `DUMAN DURUM GECTI`
- Not (plandaki gibi): Görev 3–5 sırasında `oyun.gd` eski bölüm API'sini kullandığı için `--quit`
  hata verebilir; bu Görev 6'da düzelir. O görevlerde yalnızca ilgili birim testlerini çalıştır.
  Görev 1, 6, 7 ve 8'in sonunda tam koşu + iki duman testi geçmeli.

## Her görevin sonunda
Kısa bir rapor yaz ve **dur, benden onay bekle**:
- Görev numarası ve adı
- Oluşan/değişen dosyalar
- Çalıştırdığın test komutları ve son satırları (`TUMU GECTI (N test)`, `DUMAN GECTI` …)
- Plandan sapmaların ve nedeni; çözemediğin sorunlar

"Devam" dersem sonraki göreve geç.

## Son görev (9)
`docs/PLAN.md` §40.1 "İlerleme" bölümünü güncelle (yapılanlar ve tablette nasıl denenir). Tablete
yükleme adımları CLAUDE.md'de ("Tablete yükleme"); `adb` cihaz görmüyorsa bana söyle, zorlamaya çalışma.

Şimdi Görev 1 ile başla.
