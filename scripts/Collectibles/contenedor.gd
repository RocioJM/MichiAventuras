extends Node2D

@onready var panel_sugerencia = $PanelSugerencia
@onready var panel_inventario = $Panel_Inventario

@export var inventario: Array[String] = []

# Called when the node enters the scene tree for the first time.
func _ready():
	panel_inventario.objeto_seleccionado.connect(
		_on_objeto_seleccionado
	)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func toggle_ver_contenido():
	panel_inventario.visible = not panel_inventario.visible
	if panel_inventario.visible:
		panel_inventario.inventario = inventario
		panel_inventario.tipo = panel_inventario.TipoInventario.Contenedor
		panel_inventario.actualizar_inventario()
	

func _on_hurtbox_area_entered(area):
	panel_sugerencia.visible = true


func _on_hurtbox_area_exited(area):
	panel_sugerencia.visible = false
	panel_inventario.visible = false

func _on_objeto_seleccionado(indice):
	var jugador = get_tree().get_first_node_in_group("player")

	if jugador == null:
		return

	var objeto = inventario[indice]

	if jugador.agregar_objeto(objeto):
		inventario.remove_at(indice)
		panel_inventario.actualizar_inventario()
	else:
		panel_inventario.parpadear_lleno()
