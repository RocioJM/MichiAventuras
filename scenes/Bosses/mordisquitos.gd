extends "res://scripts/Bosses/enemies.gd"

const HUD = preload("res://assets/bosses/Mordisquitos/Burbujas de diálogo del jefe rata пера.png")
@onready var animated_sprite_2d = $CharacterBody2D/AnimatedSprite2D
@onready var collision_idle = $CharacterBody2D/CollisionShape2D
@onready var collision_walk = $CharacterBody2D/CollisionWalk

var atacando := false

# Called when the node enters the scene tree for the first time.
func _ready():
	rellenar_variables()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func rellenar_variables():
	regiones = {
		"0": Rect2(0, 0, 779.034, 199.976),
		"1": Rect2(788.0, 12.782, 741.545, 199.976),
		"2": Rect2(24.781, 204.937, 741.545, 209.113),
		"3": Rect2(775.864, 210.604, 741.545, 209.113),
		"4": Rect2(18.924, 414.102, 741.545, 185.95),
		"5": Rect2(785.963, 415.172, 741.545, 185.95),
		"6": Rect2(27.734, 601.186, 741.545, 208.5),
		"7": Rect2(783.064, 602.796, 741.545, 208.5),
		"8": Rect2(18.32, 811.053, 775.637, 208.5),
		"9": Rect2(796.0, 815.0, 726.068, 197.467)
	}

	frases_reposo = [1, 2, 3, 5, 6, 8, 9]
	frases_amenaza = [0, 4, 7]

	super._ready()

func _on_animated_sprite_2d_animation_changed():
	if not is_node_ready():
		return
	
	if animated_sprite_2d.animation in ["walk_left", "walk_right", "BocadoDer", "BocadoIzq"]:
		collision_idle.set_deferred("disabled", true)
		collision_walk.set_deferred("disabled", false)
	else:
		collision_idle.set_deferred("disabled", false)
		collision_walk.set_deferred("disabled", true)

func mostrar_bocadillo():
	if atacando:
		return
	
	super.mostrar_bocadillo()
	
	if bocadillos.visible:
		animated_sprite_2d.play("talking")

func ocultar_bocadillo():
	super.ocultar_bocadillo()
	
	if atacando:
		return
	
	if en_alerta:
		animated_sprite_2d.play("alert")
	else:
		animated_sprite_2d.play("idle")

func _on_zona_deteccion_area_entered(area):
	super._on_zona_deteccion_area_entered(area)
	animated_sprite_2d.play("alert")

func _on_zona_deteccion_area_exited(area):
	super._on_zona_deteccion_area_exited(area)
	animated_sprite_2d.play("idle")

func atacar(jugador):
	if atacando:
		return

	atacando = true

	ocultar_bocadillo()

	if jugador.global_position.x < animated_sprite_2d.global_position.x:
		animated_sprite_2d.play("BocadoIzq")
	else:
		animated_sprite_2d.play("BocadoDer")

	while animated_sprite_2d.frame < 2:
		await animated_sprite_2d.frame_changed

	if is_instance_valid(jugador):
		jugador.recibir_daño("mordisco", animated_sprite_2d.global_position)

	await animated_sprite_2d.animation_finished

	atacando = false

	if en_alerta:
		animated_sprite_2d.play("alert")
	else:
		animated_sprite_2d.play("idle")
