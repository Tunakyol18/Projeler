# DeepSeek komutu — Bitiş ekranı sadeleştirme

TheShield (Godot 4.7, GDScript) projesinde bitiş ekranını sadeleştireceksin, Mavi Ok çubuğunu büyük yatay mavi ok
şekline getireceksin ve görev ödüllerini yeniden elle toplanır yapacaksın (toplama animasyonlu ve sesli).

ÇALIŞMA KLASÖRÜ (yalnızca burada çalış, başka klasöre YAZMA):
C:\Users\tunak\Projeler\.claude\worktrees\gifted-archimedes-e03c76

Önce sırayla oku:
1. CLAUDE.md (proje kuralları — uy)
2. docs/PLAN.md §41 ve §44
3. docs/superpowers/plans/2026-12-12-bitis-ekrani-sade.md (uygulama planı: 6 görev)

Kurallar:
- Görevleri SIRAYLA yap (Task 1 → Task 6), TDD: önce test, kırmızıyı gör, sonra kod. Her görev sonunda ilgili testler,
  en sonda tam koşu (TUMU GECTI) ve iki duman testi.
- Plandaki sayıları, adları ve metinleri AYNEN kullan. Küçük kararları kendin ver ve raporda yaz. Planla çelişen bir şey
  bulursan kodun gerçeğine uy ve raporda belirt.
- Sabit piksel yok (boyutlar kısa kenardan), renkler yalnız Tema'dan, ekrandaki her metin tr() + ceviri/metinler.csv
  (en ve tr). CSV'yi değiştirince ya da yeni class_name ekleyince: <godot> --headless --path . --import
- Mevcut testleri yalnızca planın değiştirdiği davranış için değiştir.
- Git commit YAPMA. APK derleme ve tablete yükleme YAPMA. build/ klasörüne dokunma.
- Dosya silme ya da tam erişim isteyen bir komut gerekirse yapma; raporda yaz.
- Godot: C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe
  - Script hatası: <godot> --headless --path . --quit
  - Testler: <godot> --headless --path . --script res://testler/calistir.gd  (yalnız ilgililer: sonuna -- test_bitis_ekrani test_odul_cubugu)
  - Duman: --script res://testler/duman_oyun.gd → DUMAN GECTI ; --script res://testler/duman_durum.gd → DUMAN DURUM GECTI
- Ortam notu: dosya kumandası user:// yazımını engelliyorsa Godot APPDATA'sını worktree içindeki geçici bir klasöre
  yönlendir ve iş bitince o klasörü sil.
- Her görevin sonunda kısa rapor yaz ve ONAY BEKLEMEDEN sonraki göreve geç. Yalnızca çözemediğin bir engelde dur.
- En sonda özet rapor: ne yapıldı, plandan sapmalar ve nedenleri, test sonuçları.
