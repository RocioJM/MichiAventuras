extends Control

const TIEMPO_APARICION = 1.5
const TIEMPO_MENSAJE = 4.0
const TIEMPO_DESAPARICION = 1.5
const TIEMPO_DESCANSO = 2.0

signal descanso_finalizado

func _ready():
	# Comenzamos con toda la pantalla invisible.
	modulate.a = 0.0

	iniciar_descanso()


func iniciar_descanso():
	# Aparece progresivamente la pantalla de descanso.
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, TIEMPO_APARICION)
	await tween.finished

	# Dejamos tiempo para leer el mensaje.
	await get_tree().create_timer(TIEMPO_MENSAJE).timeout

	# Desaparecen Michi, la mariposa y el mensaje.
	tween = create_tween()

	for nodo in [$Michi, $Mariposa, $Bocadillo, $Label]:
		tween.parallel().tween_property(
			nodo, "modulate:a", 0.0, TIEMPO_DESAPARICION
		)

	await tween.finished

	# Permanecemos completamente a oscuras.
	await get_tree().create_timer(TIEMPO_DESCANSO).timeout

	# Avisamos de que Michi ha terminado de descansar.
	descanso_finalizado.emit()

	# Volvemos progresivamente al escenario.
	tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, TIEMPO_APARICION)
	await tween.finished

	# Eliminamos la pantalla de descanso.
	queue_free()
