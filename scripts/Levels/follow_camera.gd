extends Camera2D

@onready var player = $"../Player"
@onready var x_inicial: float = global_position.x

# Variables para la vibración
var intensidad_vibracion: float = 0.0
var tiempo_vibracion: float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready():
	pass
	#player = get_tree().get_first_node_in_group("player")

func _process(delta):
	global_position.x = maxf(x_inicial, player.global_position.x)
	actualizar_vibracion(delta)

func vibrar(intensidad: float, duracion: float):
	intensidad_vibracion = intensidad
	tiempo_vibracion = duracion

func actualizar_vibracion(delta: float):
	if tiempo_vibracion > 0.0:
		tiempo_vibracion -= delta

		offset = Vector2(
			randf_range(-intensidad_vibracion, intensidad_vibracion),
			randf_range(-intensidad_vibracion, intensidad_vibracion)
		)
	else:
		offset = Vector2.ZERO
