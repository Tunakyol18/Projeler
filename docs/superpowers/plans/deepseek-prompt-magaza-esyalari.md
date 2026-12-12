TheShield (Godot 4.7, GDScript) projesinde "Mağaza eşyaları + ayna yalnız Kıskaç'ta" özelliğini uygulayacaksın.

ÇALIŞMA KLASÖRÜ (yalnızca burada çalış, başka klasöre YAZMA):
C:\Users\tunak\Projeler\.claude\worktrees\vigorous-payne-9f606a

Önce sırayla oku:
1. CLAUDE.md (proje kuralları — uy)
2. docs/superpowers/specs/2026-12-12-magaza-esyalari-design.md (tasarım ve tüm sayılar)
3. docs/superpowers/plans/2026-12-12-magaza-esyalari.md (uygulama planı: 6 görev)

EN ÖNEMLİ: Planın "UI KURALLARI" bölümü. Kullanıcı bu projede aynı arayüz hatalarını (Geri düğmesinin yeri,
küçük düğmeler, çalışmayan kaydırma, autowrap'ın düğmeyi ekran dışına itmesi, "+8" gibi çıplak yazı, oyun içi
düğmeye dokunuşun oyuna sızması) tekrar görmek istemiyor. Her kuralın testini yaz ve geçir.

Kurallar:
- Görevleri SIRAYLA yap (Task 1 → Task 6). Her görevde TDD: önce testleri yaz, çalıştırıp kırmızıyı gör,
  sonra kodu yaz, yeşile çevir. Görev sonunda tam test koşusu (TUMU GECTI).
- Plandaki adları, imzaları, id'leri ve sayıları AYNEN kullan. Planın bıraktığı küçük kararları kendin ver ve
  raporunda yaz. Planla çelişen bir şey bulursan kodun gerçeğine uy ve raporda belirt.
- "Dokunma listesi"ndekileri DEĞİŞTİRME (bölüm devam bedelleri, görev mantığı, Görevler/duraklatma yerleşimi).
- Sabit piksel yok, renkler Tema'dan, ekrandaki her metin tr() + ceviri/metinler.csv (tr ve en).
  CSV'yi değiştirince ve yeni class_name ekleyince: <godot> --headless --path . --import
- Mevcut testleri bozma; değiştirmen gereken eski test iddialarını yalnızca planın değiştirdiği davranış için
  değiştir ve raporda listele.
- Git commit YAPMA.
- Godot: C:\Users\tunak\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe
  - Script hatası: <godot> --headless --path . --quit
  - Testler: <godot> --headless --path . --script res://testler/calistir.gd   (yalnız ilgililer: sonuna -- test_esyalar test_kayit)
  - Duman: --script res://testler/duman_oyun.gd → DUMAN GECTI ; --script res://testler/duman_durum.gd → DUMAN DURUM GECTI
- Her görevin sonunda kısa rapor yaz ve ONAY BEKLEMEDEN sonraki göreve geç. Yalnızca çözemediğin bir engelde dur.
- Task 6'da tablete yükleme: adb cihaz görmüyorsa yüklemeyi atla, raporda söyle.
- En sonda tüm görevlerin özet raporu: ne yapıldı, plandan sapmalar ve nedenleri, test sonuçları, kullanıcının nasıl test edeceği.
