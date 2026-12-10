# Proje 2 — Arayüz Yenilemesi: Devir Notu (2026-12-10)

Yeni oturum bu dosyayla başlar. Önce `CLAUDE.md`, `docs/PLAN.md` (özellikle §27, §30, §32, §34)
ve bu notu oku. Proje 1 (Ayarlar/Skinler düzeni) bitti: spec
`docs/superpowers/specs/2026-12-10-ayarlar-skinler-design.md`, plan
`docs/superpowers/plans/2026-12-10-ayarlar-skinler.md`.

## Kullanıcının istediği (kendi sözlerinden)
- "Şu an tuşlar çok 'dikdörtgenler içindeki yazılar'a benziyor. Düzgün bir oyun UI istiyorum."
- Menüye dönünce ekran "çok bomboş" görünüyor; özellikle **telefonda daha dolu** görünmeli.
  "Tuşların yeterince büyümesi bile bunu çözebilir, ama güzel görünsün istiyorum."
- Konular: tuş yerleşimleri, tuş şekilleri, renkler, arka plan.
- Ayarlar'daki tuş yerleşimi "kötü" — Proje 2'de düzeltilecek (Proje 1'de bilerek dokunulmadı).
- **Tablette (yatay) menü tuşları ekranın altında kalmış** — kullanıcı 2026-12-10'da bildirdi.
  Muhtemel sebep: Proje 1'de `Yerlesim.MENU_OLCEGI` 0.72 → 1.0 oldu (arka demo büyüdü) ve
  menü sütunu/tuşlar buna göre yerleşmiyor. İlk iş bunu cihazda doğrulamak.
- Görsel kararlar için **tarayıcıda mockup** görmek istiyor (brainstorming'in görsel eşlikçisi).

## Çalışma şekli (kullanıcının seçtiği)
1. Beyin fırtınası (superpowers:brainstorming) → spec → kullanıcı onayı.
2. Ayrıntılı plan (superpowers:writing-plans).
3. Kodlamayı daha ucuz model yapar (superpowers:subagent-driven-development, implementer
   Sonnet), her görevi inceleme geçer; en sonda güçlü modelle bütün değişiklik incelemesi.
- Her yanıt Türkçe. Commit/push yalnızca kullanıcı isteyince.
- İterasyonda yalnızca ilgili testler; tam koşu + duman + tablete yükleme sonda bir kez.

## Kesin kurallar (CLAUDE.md'den, tasarımı sınırlar)
- Görseller kodla çizilir (`_draw()`); **yeni PNG yok** → tuşlar `StyleBox`/`_draw` ile neon çizilmeli.
- Renkler yalnızca `Tema.renk(...)` (tek tema Neon); sabit piksel yok (kısa kenar oranları).
- Ekrandaki her metin `tr()` (TR + EN).
- Ortak tuş/yazı stili `arayuz/arayuz_stil.gd` (`ArayuzStil.buton/secenek/yazi/pencere_stili`) —
  yeni tuş görünümü büyük ihtimalle burada merkezileşir.

## İlgili dosyalar
- Ana menü: `arayuz/ana_menu.gd` (+ `.tscn`): yatayda `sutun`, dikeyde `dikey` düzeni,
  `dugmeleri_gizle()`, rekor halesi `_draw`.
- Yerleşim hesapları: `scriptler/yerlesim.gd` (`menu()`, `gecis()`, `pencere()`, `MENU_OLCEGI`).
- Ayarlar: `arayuz/ayarlar_ekrani.gd`; Skinler: `arayuz/skinler_ekrani.gd`;
  Bölümler: `arayuz/bolumler_ekrani.gd`; bitiş ekranı ve duraklatma menüsü de aynı stili kullanıyor.

## Proje 1'den ertelenen küçük işler (Proje 2'de ele alınabilir)
- Skinler listesi uçlarda esnemiyor (lastik hesaplanıyor ama görünmüyor; `_kaydirmayi_isle` clamp).
- Kayan listeyi durdurmak için yapılan dokunuş "kısa dokunuş" sayılıyor (satın alamaz;
  sahip olunan skini takabilir / önizleme açabilir).
- `skinler_ekrani.gd`: çekirdek demo halkasında `Color(1,1,1,…)` ve gölgede `Color.BLACK` hâlâ
  temadan gelmiyor.
- Skinler'de sekme yazısı telefonda küçük kaldı (büyütünce dikeyde Geri tuşu taşıyordu).

## Test ve yükleme
- Testler / duman testleri / APK / adb komutları: `CLAUDE.md` → Araçlar.
- Tablet kablosuz adb ile bağlanıyor (eşleme kodunu kullanıcı kendi girer; sonra
  `adb connect <ip>:<port>`). adb sunucusu yeniden başlarsa bağlantı düşer → tekrar `connect`.
- iPhone/telefon web sürümü: `araclar/web_yayinla.ps1` → https://tunakyol18.github.io/theshield-web/
  (yalnızca kullanıcı isteyince yayınla).
