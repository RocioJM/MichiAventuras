class_name Piedra
extends Collectible

# Indica si la piedra ha sido lanzada por Michi.
var piedra_lanzada: bool = false

func lanzar(velocidad: Vector2):
	piedra_lanzada = true
	linear_velocity = velocidad
