class_name Collectible
extends RigidBody2D

@export_enum("llave", "manzana", "piedra", "lata", "raspa")
var tipo_objeto: String = "piedra"

@onready var panel_sugerencia = $PanelSugerencia

var jugador_cerca: bool = false

const HUD = preload("res://assets/Level1/inventario/Tira de iconos pixel art de objetos.png")

@onready var sprite_2d = $Sprite2D

var objetos_sueltos = {
	"llave": Rect2(94.0, 203.649, 358.82, 357.351),
	"manzana": Rect2(506.0, 194.5, 337.0, 358.5),
	"piedra": Rect2(905.0, 248.5, 328.0, 289.5),
	"lata": Rect2(1299.0, 223.5, 328.0, 324.5),
	"raspa": Rect2(1669.0, 216.5, 417.0, 312.5)
}

func _ready():
	actualizar_textura()

func _process(_delta):
	panel_sugerencia.global_rotation = 0.0
	panel_sugerencia.global_position = global_position + Vector2(0, -30)
	panel_sugerencia.visible = sleeping and jugador_cerca

func _on_zona_recogida_body_entered(body):
	if body.is_in_group("player"):
		jugador_cerca = true
		#print("[COLLECTIBLE] Michi cerca de: ", tipo_objeto)

func _on_zona_recogida_body_exited(body):
	if body.is_in_group("player"):
		jugador_cerca = false

func recoger():
	print("[COLLECTIBLE] Intentando recoger: ", tipo_objeto)
	print("[COLLECTIBLE] Sleeping: ", sleeping)
	print("[COLLECTIBLE] Jugador cerca: ", jugador_cerca)
	if not sleeping or not jugador_cerca:
		return

	var jugador = get_tree().get_first_node_in_group("player")

	if jugador == null:
		return

	if jugador.agregar_objeto(tipo_objeto):
		queue_free()
	else:
		jugador.panel_inventario.parpadear_lleno()


func actualizar_textura():
	if not objetos_sueltos.has(tipo_objeto):
		return

	var atlasText = AtlasTexture.new()
	atlasText.atlas = HUD
	atlasText.region = objetos_sueltos[tipo_objeto]

	sprite_2d.texture = atlasText
