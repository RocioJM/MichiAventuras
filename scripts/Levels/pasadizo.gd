extends Area2D

@export var destino: Marker2D
@export var obstaculo: Node2D

@onready var panel_sugerencia = $PanelSugerencia
@onready var punto_llegada = $Marker2D


var jugador_cerca: bool = false

func _ready():
	panel_sugerencia.visible = false

func _process(_delta):
	panel_sugerencia.visible = jugador_cerca and not esta_bloqueado()

func _on_area_entered(area: Area2D):
	if area.get_parent().is_in_group("player"):
		jugador_cerca = true
		panel_sugerencia.visible = not esta_bloqueado()


func _on_area_exited(area: Area2D):
	if area.get_parent().is_in_group("player"):
		jugador_cerca = false
		panel_sugerencia.visible = false

func interactuar(jugador):
	if esta_bloqueado():
		return
	if not jugador_cerca or not is_instance_valid(destino):
		return

	if jugador.interactuando:
		return

	# Bloqueamos temporalmente al jugador.
	jugador.interactuando = true
	jugador.corriendo = false
	jugador.velocity = Vector2.ZERO
	jugador.panel_inventario.visible = false
	panel_sugerencia.visible = false

	# Obtenemos nuestro sistema de efectos de pantalla.
	var efectos = jugador.get_node("../UI_Layer/EfectosPantalla")

	# Cerramos los ojos.
	await efectos.fundir_a_negro(0.4)

	# Teletransportamos a Michi.
	jugador.global_position = destino.global_position

	# Actualizamos la cámara.
	var camara = get_viewport().get_camera_2d()

	if camara != null:
		camara.reset_smoothing()

	# Mantenemos la pantalla negra un instante.
	await get_tree().create_timer(0.2).timeout

	# Abrimos los ojos.
	await efectos.quitar_fundido(0.4)

	# Devolvemos el control al jugador.
	jugador.interactuando = false

	print("[PASADIZO] Teletransporte realizado")

func esta_bloqueado() -> bool:
	return is_instance_valid(obstaculo)
