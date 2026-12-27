class_name Enemies
extends Node2D


@onready var bocadillos = $Bocadillos
@onready var timer_bocadillos = $TimerBocadillos

var regiones = {}

var frases_reposo: Array[int] = []
var frases_amenaza: Array[int] = []

var en_alerta := false

const TIEMPO_VISIBLE = 4.0
const TIEMPO_MIN = 5.0
const TIEMPO_MAX = 10.0

# Called when the node enters the scene tree for the first time.
func _ready():
	bocadillos.visible = false
	timer_bocadillos.one_shot = true
	timer_bocadillos.start(randf_range(TIEMPO_MIN, TIEMPO_MAX))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _on_timer_bocadillos_timeout():
	if bocadillos.visible:
		ocultar_bocadillo()
		timer_bocadillos.start(randf_range(TIEMPO_MIN, TIEMPO_MAX))
	else:
		mostrar_bocadillo()
		timer_bocadillos.start(TIEMPO_VISIBLE)

func ocultar_bocadillo():
	bocadillos.visible = false
	
func mostrar_bocadillo():
	var frases = frases_reposo

	if en_alerta:
		frases = frases_amenaza

	if frases.is_empty():
		return

	var frase = frases.pick_random()
	
	var atlasText = bocadillos.texture as AtlasTexture
	atlasText.region = regiones[str(frase)]
	bocadillos.visible = true


func _on_zona_deteccion_area_entered(area):
	en_alerta = true


func _on_zona_deteccion_area_exited(area):
	en_alerta = false

func advertir(jugador):
	pass

func atacar(jugador):
	pass

func reaccionar_ruido(posicion: Vector2):
	pass


func _on_zona_ataque_area_entered(area: Area2D):
	var jugador = area.get_parent()

	if jugador.is_in_group("player"):
		atacar(jugador)
