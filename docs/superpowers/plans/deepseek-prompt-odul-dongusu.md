TheShield (Godot 4.7, GDScript) projesinde "Ödül Döngüsü — Paket 1" özelliğini uygulayacaksın.

ÇALIŞMA KLASÖRÜ (yalnızca burada çalış, başka klasöre YAZMA):
C:\Users\tunak\Projeler\.claude\worktrees\gifted-archimedes-e03c76

Önce sırayla oku:
1. CLAUDE.md (proje kuralları — uy)
2. docs/PLAN.md §41 (görev sistemi), §43 (mağaza eşyaları) ve §44 (bu özelliğin tasarımı)
3. docs/superpowers/plans/2026-12-12-odul-dongusu.md (uygulama planı: 7 görev)

Kurallar:
- Planın görevlerini SIRAYLA yap (Task 1 → Task 7). Her görevde TDD: önce testleri yaz, çalıştırıp kırmızıyı gör,
  sonra kodu yaz, testleri yeşile çevir. Görev sonunda tam test koşusu (TUMU GECTI).
- Plandaki adları, imzaları, id'leri ve sayıları AYNEN kullan. Planın bıraktığı küçük kararları kendin ver
  ve raporunda yaz. Planla çelişen bir şey bulursan kodun gerçeğine uy ve raporda belirt.
- Sabit piksel yok, renkler Tema'dan (skin çizimleri hariç), ekrandaki her metin tr() + ceviri/metinler.csv
  (tr ve en). CSV'yi değiştirince: Godot --headless --path . --import
- Yeni class_name ekleyince önce --import.
- Mevcut testleri bozma; bir testi değiştirmen gerekirse yalnızca planın değiştirdiği davranış için değiştir.
- Git commit YAPMA.
- Godot: C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe
  - Script hatası: <godot> --headless --path . --quit
  - Testler: <godot> --headless --path . --script res://testler/calistir.gd   (yalnız ilgililer: sonuna -- test_odul test_kayit)
  - Duman: --script res://testler/duman_oyun.gd → DUMAN GECTI ; --script res://testler/duman_durum.gd → DUMAN DURUM GECTI
- Her görevin sonunda kısa rapor yaz ve ONAY BEKLEMEDEN sonraki göreve geç. Yalnızca çözemediğin bir engelde dur.
- Task 7'de tablete yükleme: adb cihaz görmüyorsa yüklemeyi atla, raporda söyle.
- En sonda tüm görevlerin özet raporu: ne yapıldı, plandan sapmalar ve nedenleri, test sonuçları, kullanıcının nasıl test edeceği.
