extends Area2D

@onready var panel_sugerencia = $PanelSugerencia
@onready var label = $PanelSugerencia/Label
@onready var llave = $Llave

const ALTURA_ANIMACION_LLAVE = 60.0
const DURACION_ANIMACION_LLAVE = 1.2

var desbloqueando: bool = false
var desbloqueado: bool = false
var jugador_cerca: bool = false

func _ready():
	panel_sugerencia.visible = false
	label.text = "E"


# Michi entra en la zona del refugio.
func _on_area_entered(area: Area2D):
	if area.get_parent().is_in_group("player"):
		jugador_cerca = true
		panel_sugerencia.visible = true


# Michi sale de la zona del refugio.
func _on_area_exited(area: Area2D):
	if area.get_parent().is_in_group("player"):
		jugador_cerca = false
		panel_sugerencia.visible = false

# Gestiona la interacción de Michi con el refugio.
func interactuar(jugador):
	if not jugador_cerca or desbloqueando:
		return

	# Si ya está abierto, descansamos directamente.
	if desbloqueado:
		jugador.descansar()
		return

	# Intentamos consumir una llave.
	if jugador.consumir_objeto("llave"):

		desbloqueando = true
		jugador.interactuando = true
		jugador.corriendo = false
		jugador.velocity = Vector2.ZERO
		jugador.panel_inventario.visible = false
		panel_sugerencia.visible = false

		# Reproducimos la animación de la llave.
		await animar_llave()

		# Desbloqueamos el refugio.
		desbloqueado = true
		desbloqueando = false

		print("[REFUGIO] Refugio desbloqueado")

		# Iniciamos el descanso.
		jugador.interactuando = false
		await jugador.descansar()

		panel_sugerencia.visible = jugador_cerca

	else:
		# Michi no tiene ninguna llave.
		var mariposa = get_tree().get_first_node_in_group("mariposa")

		if mariposa != null:
			mariposa.mostrar_aviso("refugio_cerrado")


# Hace aparecer la llave, la eleva y la desvanece.
func animar_llave():
	var posicion_original = llave.position

	llave.modulate.a = 1.0
	llave.visible = true

	var tween = create_tween()

	# Elevamos la llave.
	tween.tween_property(
		llave, "position:y",
		posicion_original.y - ALTURA_ANIMACION_LLAVE,
		DURACION_ANIMACION_LLAVE
	)

	# Desvanecemos la llave simultáneamente.
	tween.parallel().tween_property(
		llave, "modulate:a",
		0.0,
		DURACION_ANIMACION_LLAVE
	)

	await tween.finished

	# Restauramos sus propiedades.
	llave.visible = false
	llave.position = posicion_original
	llave.modulate.a = 1.0
