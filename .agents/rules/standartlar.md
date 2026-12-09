---
trigger: always_on
description: Godot 4 2D GDScript 2.0 kodlama standartları ve mimari kuralları
---

# Godot 4 (2D) Kodlama Standartları

## 1. GDScript 2.0 ve Statik Tipleme
- Tüm değişkenlerde, fonksiyon parametrelerinde ve dönüş değerlerinde **statik tipleme** kullan:
  - Doğru: `var speed: float = 200.0`, `func take_damage(amount: int) -> void:`
  - Yanlış: `var speed = 200`, `func take_damage(amount):`
- `@export` ve `@onready` notasyonlarını modern Godot 4 formatında kullan (`@onready var sprite: Sprite2D = $Sprite2D`).
- `get_node()` yerine mümkünse `$NodeYolu` veya `@export` ile referans bağla.

## 2. 2D Fizik ve Düğüm Standartları
- Karakter hareketleri için `CharacterBody2D` ve `move_and_slide()` (parametresiz) kullan.
- Fizik hesaplamalarını `_physics_process(delta: float)` içinde, görsel/UI güncellemelerini `_process(delta: float)` içinde yap.
- Sinyalleri Godot 4 formatında bağla: `button.pressed.connect(_on_button_pressed)`.

## 3. Mimari: "Call Down, Signal Up"
- Üst düğüm (Parent), alt düğümün (Child) fonksiyonlarını doğrudan çağırabilir.
- Alt düğüm (Child), üst düğüme veya başka sahnelere ulaşmak için asla `get_parent().get_parent()` zinciri kurmaz; bunun yerine `signal` yayar (`emit()`).
- Bağımsız sistemler (ses, skor, sahne geçişi) için mümkünse Autoload (Global) yapısını öner.

## 4. Çıktı Disiplini
- Mevcut çalışan kodu gereksiz yere baştan yazma, sadece ilgili fonksiyonu veya bloğu güncelle.
- Kod içinde karmaşık matematik veya fizik mantığı varsa kısa, tek satırlık açıklayıcı yorumlar bırak.