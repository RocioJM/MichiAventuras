extends Node2D

## Conecta esta señal a la palanca o al cable cuando haya que moverlo.
signal tiron
@onready var sprite: AnimatedSprite2D = $Sprite

func _ready():
    sprite.animation_finished.connect(_al_terminar)
    sprite.frame_changed.connect(_al_cambiar)
    sprite.play(&"reposo")

func reproducir(accion: StringName, izquierda := false):
    if not sprite.sprite_frames.has_animation(accion):
        return
    sprite.flip_h = izquierda
    sprite.play(accion)

func _al_cambiar():
    if sprite.animation == &"tirar" and sprite.frame == 3:
        tiron.emit()

func _al_terminar():
    sprite.play(&"dormido" if sprite.animation == &"dormir" else &"reposo")

