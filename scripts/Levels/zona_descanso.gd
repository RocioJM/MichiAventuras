extends Control

signal descanso_finalizado

const TIEMPO_APARICION := 1.5
const TIEMPO_DESCANSO := 4.0
const TIEMPO_DESAPARICION := 1.5

func _ready() -> void:
	modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, TIEMPO_APARICION)
	tween.tween_interval(TIEMPO_DESCANSO)
	tween.tween_callback(descanso_finalizado.emit)
	tween.tween_property(self, "modulate:a", 0.0, TIEMPO_DESAPARICION)
	tween.tween_callback(queue_free)
