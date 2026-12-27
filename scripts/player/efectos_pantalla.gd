extends Control

@onready var panel_destello = $Destello
@onready var fundido_negro = $FundidoNegro

var tween_destello: Tween

# Genera un destello de color según el tipo de efecto.
func destello(tipo: String, intensidad: float, duracion: float):

	# Seleccionamos el color del destello.
	match tipo:
		"daño":
			panel_destello.color = Color.RED
		"cura":
			panel_destello.color = Color("#39E875")
		_:
			return

	# Cancelamos el destello anterior si existe.
	if tween_destello != null:
		tween_destello.kill()

	# Aplicamos la intensidad inicial.
	panel_destello.modulate.a = intensidad

	# Hacemos desaparecer el destello progresivamente.
	tween_destello = create_tween()
	tween_destello.tween_property(
		panel_destello, "modulate:a", 0.0, duracion
	)

func fundir_a_negro(duracion: float):
	var tween = create_tween()

	tween.tween_property(
		fundido_negro, "modulate:a", 1.0, duracion
	)

	await tween.finished


func quitar_fundido(duracion: float):
	var tween = create_tween()

	tween.tween_property(
		fundido_negro, "modulate:a", 0.0, duracion
	)

	await tween.finished
