---
trigger: always_on
description: TheShield için Godot 4 (2D) GDScript 2.0 kodlama standartları
---

# Godot 4 (2D) Kodlama Standartları — TheShield

Proje kuralları `AGENTS.md` ve `CLAUDE.md`'dedir; bu dosya onlarla çelişirse onlar geçerlidir.

## 1. GDScript 2.0 ve statik tipleme
- Değişkenlerde, parametrelerde ve dönüş değerlerinde **statik tipleme** kullan:
  - Doğru: `var hiz: float = 200.0`, `func hasar_al(miktar: int) -> void:`
  - Yanlış: `var hiz = 200`, `func hasar_al(miktar):`
- Adlar ve yorumlar **Türkçe**; Godot API'si olduğu gibi.
- `@export` / `@onready` Godot 4 biçiminde (`@onready var etiket: Label = $Etiket`).

## 2. Bu projeye özgü
- Çarpışma fizik motoruyla değil **mesafe + yön** ile hesaplanır (PLAN.md §7);
  `CharacterBody2D`, `Area2D` ya da fizik gövdeleri kullanma.
- Görseller `_draw()` ile kodla çizilir; konum ve boyutlar ekran merkezi ve kısa kenara göre.
- Sinyalleri Godot 4 biçiminde bağla: `dugme.pressed.connect(_on_dugme_pressed)`.

## 3. Mimari: "Call Down, Signal Up"
- Üst düğüm alt düğümün fonksiyonlarını doğrudan çağırabilir.
- Alt düğüm üste ulaşmak için `get_parent().get_parent()` zinciri kurmaz; `signal` yayar.
- Bağımsız sistemler autoload'dadır: `Kayit`, `Tema`, `Ses`.

## 4. Çıktı disiplini
- Çalışan kodu gereksiz yere baştan yazma; yalnızca ilgili fonksiyonu veya bloğu güncelle.
- Karmaşık matematik varsa kısa, tek satırlık açıklayıcı yorum bırak.
