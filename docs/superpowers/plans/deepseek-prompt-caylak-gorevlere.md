# DeepSeek komutu — Çaylak görevleri → kademeli Görevler

TheShield (Godot 4.7, GDScript) projesinde küçük bir düzeltme uygulayacaksın: ayrı "Çaylak" sekmesi kalkıyor,
çaylak görevleri Görevler'de kademeli satırlar oluyor, ana oyun ölümünde biten görevler kendiliğinden toplanıyor.

ÇALIŞMA KLASÖRÜ (yalnızca burada çalış, başka klasöre YAZMA):
C:\Users\tunak\Projeler\.claude\worktrees\gifted-archimedes-e03c76

Önce sırayla oku:
1. CLAUDE.md (proje kuralları — uy)
2. docs/PLAN.md §41 (görev sistemi) ve §44 (ödül döngüsü)
3. docs/superpowers/plans/2026-12-12-caylak-gorevlere.md (uygulama planı: 4 görev). Global Constraints için
   docs/superpowers/plans/2026-12-12-odul-dongusu.md başındaki bölüme bak.

Kurallar:
- Görevleri SIRAYLA yap (Task 1 → Task 4), TDD: önce test, kırmızıyı gör, sonra kod. Her görev sonunda ilgili testler,
  en sonda tam koşu (TUMU GECTI).
- Plandaki id'leri, sayıları ve metinleri AYNEN kullan. Küçük kararları kendin ver ve raporda yaz. Planla çelişen bir şey
  bulursan kodun gerçeğine uy ve raporda belirt.
- Sabit piksel yok, renkler Tema'dan, ekrandaki her metin tr() + ceviri/metinler.csv (en ve tr).
  CSV'yi değiştirince: <godot> --headless --path . --import
- Mevcut testleri yalnızca planın değiştirdiği davranış için değiştir.
- Git commit YAPMA. Tablete yükleme YAPMA.
- Godot: C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe
  - Script hatası: <godot> --headless --path . --quit
  - Testler: <godot> --headless --path . --script res://testler/calistir.gd  (yalnız ilgililer: sonuna -- test_gorevler test_kayit)
  - Duman: --script res://testler/duman_oyun.gd → DUMAN GECTI ; --script res://testler/duman_durum.gd → DUMAN DURUM GECTI
- Ortam notu: dosya kumandası user:// yazımını engelliyorsa önceki oturumdaki gibi Godot APPDATA'sını worktree içindeki
  geçici bir klasöre yönlendir ve iş bitince o klasörü sil.
- Her görevin sonunda kısa rapor yaz ve ONAY BEKLEMEDEN sonraki göreve geç. Yalnızca çözemediğin bir engelde dur.
- En sonda özet rapor: ne yapıldı, plandan sapmalar ve nedenleri, test sonuçları.
