extends Sprite2D
const RECOGIBLE = preload("res://scenes/Colectibles/collectible.tscn")
const ASTILLAS = preload("res://particles/explosion.tscn")

@export_enum("manzana", "llave") var contenido: String = "manzana"

func romper():
	if is_queued_for_deletion():
		return
	var mundo := get_parent().get_parent()
	var polvo = ASTILLAS.instantiate()
	mundo.add_child(polvo)
	polvo.global_position = global_position
	polvo.z_index = 4
	var premio = RECOGIBLE.instantiate()
	premio.tipo_objeto = contenido
	premio.position = mundo.to_local(global_position) - Vector2(0, 12)
	premio.linear_velocity = Vector2(0,-155)
	premio.z_index = 4
	mundo.add_child(premio)
	queue_free()

