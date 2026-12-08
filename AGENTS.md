# Proje Özeti ve Ajan Talimatları

- **Motor ve Dil:** Godot 4.7 (2D Oyun), GDScript 2.0
- **Mimari Hedef:** Temiz, modüler, sinyal tabanlı (Signal Up, Call Down) 2D sahne mimarisi.

## Kesin Kurallar
1. **Sadece Godot 4.x Sözdizimi Kullan:** Asla Godot 3.x sınıfları veya sözdizimi (`KinematicBody2D`, `yield`, `export var`, `connect("signal", self, "func")`) kullanma.
2. **Önce Planla:** Büyük bir özellik veya birden fazla dosyayı etkileyen bir değişiklik yapmadan önce mutlaka kısa bir uygulama planı sun ve onay bekle.
3. **Mevcut Sahne Ağacına Sadık Kal:** `.tscn` dosyalarını doğrudan metin olarak düzenlerken UID'leri veya düğüm (node) yollarını bozma; mümkünse değişiklikleri `.gd` scriptleri üzerinden yönet veya sahne ağacında yapmam gereken adımları bana net listele.
4. **Hata Kontrolü:** Yeni bir kod yazdığında statik tipleme hatalarını, eksik `preload`/`load` yollarını ve null referans ihtimallerini kendin kontrol et.
5. **Superpowers Kullan:** `.agents/skills/` klasöründeki becerileri (özellikle yeni özelliklerde `brainstorming` ve `writing-plans`, hatalarda `systematic-debugging`) aktif olarak uygula.