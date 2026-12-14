class_name SeriSayaci
extends RefCounted

# Seri sayacı (PLAN.md §47): kaçırmadan bloklanan okları sayar; her BASAMAK'ta bir basamak (10x, 20x…).
# Skoru etkilemez. Yalnız ana oyunda, BASLANGIC_KADEMESI'nden itibaren sayar. Koruma halkası kırılınca
# (ok kaçınca) ve Devam edilince sıfırlanır. Kıl payı kurtarışı KIL_PAYI_PUANI sayar.

const BASAMAK := 10
const BASLANGIC_KADEMESI := 2
const KIL_PAYI_PUANI := 2
# Seri katmanları (tatmin paketi): seri bu eşikleri geçtikçe müzik ve arka halkalar büyür.
const KATMAN_ESIKLERI: Array[int] = [10, 25, 50]

var sayi := 0


# 0 = çıplak melodi, 1 = bas, 2 = armoni, 3 = nakarat.
static func katman_bul(sayi_: int) -> int:
	var k := 0
	for esik in KATMAN_ESIKLERI:
		if sayi_ >= esik:
			k += 1
	return k


func katman() -> int:
	return katman_bul(sayi)


# Blok sayar (kademe yeterliyse). Sayı bir BASAMAK katını geçtiyse yeni basamağı (10, 20…) döndürür,
# geçmediyse 0. Kıl payı +2 ile 9'dan 11'e sıçrayınca da basamak atlar.
func blok(kademe: int, puan: int = 1) -> int:
	if kademe < BASLANGIC_KADEMESI or puan <= 0:
		return 0
	var eski := sayi
	sayi += puan
	if sayi / BASAMAK > eski / BASAMAK:
		return basamak()
	return 0


# Ekranda gösterilen değer: son geçilen BASAMAK katı (0 = henüz görünmez).
func basamak() -> int:
	return sayi / BASAMAK * BASAMAK


# Sıfırlar; görünen bir basamak vardıysa true (sıfırlanma animasyonu oynamalı).
func sifirla() -> bool:
	var gorunuyordu := basamak() > 0
	sayi = 0
	return gorunuyordu
