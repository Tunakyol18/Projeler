# Proje 2 — Arayüz Yenilemesi: Devir Notu (2026-12-10)

> **2026-12-11 güncellemesi:** Beyin fırtınası bitti; tasarım:
> `docs/superpowers/specs/2026-12-11-proje2-arayuz-design.md` (kullanıcı onayladı). Plan:
> `docs/superpowers/plans/2026-12-11-proje2-arayuz.md`. Sıradaki iş: planı uygulamak.
>
> **Tamamlandı (2026-12-11):** Proje 2'nin 1–6. görevleri bitti (çoklu tema, kapsül tuşlar ve ikonlar,
> yeni ana menü + ızgara, Mağaza'da Temalar sekmesi, kalan ekranların uyumu). Kalan ekranlarda tek
> düzeltme: Ayarlar/duraklat penceresi küçük ekranda eski ölçülerin asgari enine takılıp taşabiliyordu,
> ölçüler artık boyuttan önce uygulanıyor. Tam koşu: 395 birim testi, `duman_oyun`, `duman_durum`
> (yeni `_diger_ekranlar_tasmaz` denetimiyle) geçti; tablette elle deneme kullanıcıda.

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

## Proje 1'den ertelenen küçük işler (Proje 2'de ele alınabilir) — hepsi bitti (2026-12-11)
- [x] Skinler listesi uçlarda esnemiyor (lastik hesaplanıyor ama görünmüyor; `_kaydirmayi_isle` clamp).
  → Lastik payı artık ızgaraya görsel kayma olarak uygulanıyor (`DikeyKaydirma.tasma`), bırakınca yayla geri dönüyor.
- [x] Kayan listeyi durdurmak için yapılan dokunuş "kısa dokunuş" sayılıyor (satın alamaz;
  sahip olunan skini takabilir / önizleme açabilir). → `DikeyKaydirma.hareketli()` ile durdurma dokunuşu
  ayrılıyor: yalnızca listeyi durdurur, `dokunus_bitti()` çağrılmaz.
- [x] `skinler_ekrani.gd`: çekirdek demo halkasında `Color(1,1,1,…)` ve gölgede `Color.BLACK` hâlâ
  temadan gelmiyor. → Tüm renkler `Tema`'dan (karartma `arka_plan`, kilitli ad `yazi` + alfa,
  halka `yazi`, kart zemini `arka_plan.darkened`).
- [x] Skinler'de sekme yazısı telefonda küçük kaldı (büyütünce dikeyde Geri tuşu taşıyordu).
  → Yazı boyu hedefi 0,042; dört sekme sığmazsa `sekme_yazi_boyu()` ölçerek küçültüyor (TR + EN).

## Test ve yükleme
- Testler / duman testleri / APK / adb komutları: `CLAUDE.md` → Araçlar.
- Tablet kablosuz adb ile bağlanıyor (eşleme kodunu kullanıcı kendi girer; sonra
  `adb connect <ip>:<port>`). adb sunucusu yeniden başlarsa bağlantı düşer → tekrar `connect`.
- iPhone/telefon web sürümü: `araclar/web_yayinla.ps1` → https://tunakyol18.github.io/theshield-web/
  (yalnızca kullanıcı isteyince yayınla).
