extends Node2D
## La rejilla marca el origen. Sólo el chorro a presión hace daño.
@export_range(0.0, 4.0) var desfase := 0.0
const ALTURAS = [0,0,0,0,0,0,72,93,102,102,102,102,68,0,0,0]
var reloj := 0.0
@onready var jugador = get_tree().get_first_node_in_group("player")

func _ready():
	reloj = desfase

func _physics_process(delta):
	reloj = fmod(reloj + delta, 4.0)
	var i := mini(15, int(reloj / 0.14))
	$Chorro.frame = i
	$Rejilla.modulate = Color(1.0,0.65,0.34) if i < 6 else Color.WHITE
	if ALTURAS[i] == 0 or not jugador or jugador.descansando:
		return
	var p: Vector2 = to_local(jugador.global_position)
	if absf(p.x) < 31 and p.y + 31 > -ALTURAS[i] and p.y < 21:
		jugador.recibir_daño("peligroEscenario")

