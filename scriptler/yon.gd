class_name Yon

# Dört yön. Bir okun yönü, geldiği taraftır; kalkan o tarafa bakarsa oku bloklar.

enum { YUKARI, SAG, ASAGI, SOL }

const YOK := -1
const HEPSI := [YUKARI, SAG, ASAGI, SOL]


static func vektor(y: int) -> Vector2:
	match y:
		YUKARI:
			return Vector2.UP
		SAG:
			return Vector2.RIGHT
		ASAGI:
			return Vector2.DOWN
		SOL:
			return Vector2.LEFT
	return Vector2.ZERO


static func aci(y: int) -> float:
	return vektor(y).angle()


# Vektörün baskın eksenine göre yön; sıfır vektörde YOK.
static func vektorden(v: Vector2) -> int:
	if v == Vector2.ZERO:
		return YOK
	if absf(v.x) > absf(v.y):
		return SAG if v.x > 0 else SOL
	return ASAGI if v.y > 0 else YUKARI


# Karşı taraf (yukarı ↔ aşağı, sağ ↔ sol).
static func ters(y: int) -> int:
	return (y + 2) % 4
