TheShield (Godot 4.7) projesindesin. Önce CLAUDE.md'yi oku. `uzun-oyun` dalındasın
(`git branch --show-current` ile doğrula); dal değiştirme, commit atma, push yapma.
Bu adımı **2. adım (rastgele saldırılar) commit'lendikten sonra** yap.

## Görev: Mağaza eşyalarını (Mavi Şans, Kalkan Savurması) oyundan kaldır

Kullanıcı kararı (2026-12-14): mağazadaki eşya bölümü tamamen kalkıyor, ileride farklı bir şey
düşünülene kadar. Eski kod git geçmişinde duruyor (geri getirmek gerekirse oradan).

Kaldırılacaklar:
- `scriptler/esyalar.gd`, `scriptler/kalkan_savurmasi.gd`, `arayuz/esya_cubugu.gd` (+ .uid, varsa sahneleri).
- Oyun başı eşya seçme penceresi, oyun içi eşya düğmeleri (HUD), savurma dolum düğmesi.
- Mağaza/skinler ekranındaki eşya kartları (`arayuz/skinler_ekrani.gd`). Skinler ve temalar **kalır**.
- `scriptler/oyun.gd`, `arayuz/hud.gd`, `araclar/olum_goruntu.gd` içindeki eşya/savurma bağları.
- Artık kullanılmayan çeviri satırları (`ceviri/metinler.csv`; sonra .translation dosyalarını yeniden üret,
  projede nasıl yapılıyorsa).
- İlgili testler: `test_esyalar.gd`, `test_esya_cubugu.gd`, `test_kalkan_savurmasi.gd` silinir;
  `test_kayit.gd`, `test_skinler_ekrani.gd`, `duman_oyun.gd`, `duman_durum.gd` içindeki eşya kısımları
  çıkarılır (testlerin geri kalanı korunur).

Dikkat:
- **Mavi ok ve mavi ok bakiyesi kalır** (skin/tema alımında kullanılıyorsa). Sadece eşya harcaması kalkar.
- **Eski kayıt dosyası bozulmamalı** (`autoload/kayit.gd`): içinde eşya stoğu olan eski bir kayıt
  yüklenince hata vermemeli; o alanlar yok sayılır. Bunun için bir test ekle/koru.
- Eşyalar bölümlerde ve öğreticide zaten kullanılmıyordu; o modlar etkilenmemeli.
- `grep -rn "Esyalar\|esya\|SAVURMA\|MAVI_SANS\|savurma"` ile artık hiçbir yerde (worktree ve .dsh-gecici
  hariç) kalıntı olmadığını doğrula; kalanı raporda açıkla.
- `docs/PLAN.md`'de eşyaları anlatan bölümlere (§43, §47 civarı) "2026-12-14: kaldırıldı" notu düş.
- Yeni `class_name` silindiği için önce `--headless --path . --import`.

Doğrulama (godot = `C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`):
- `"<godot>" --headless --path . --quit` → script hatası yok
- Tam koşu `--script res://testler/calistir.gd` → `TUMU GECTI`
- `duman_oyun.gd` → `DUMAN GECTI`, `duman_durum.gd` → `DUMAN DURUM GECTI`

Bitince: kısa özet, silinen/değişen dosya listesi, `docs/PLAN.md` → "İlerleme"ye bir satır,
kullanıcının nasıl test edeceği (mağaza ekranı, oyun başı, eski kayıtla açılış).
