extends Node2D

signal soltar_fruto(tipo: StringName)
signal devolver_cascabel
signal iniciar_picado

@onready var sprite: AnimatedSprite2D = $Sprite

func _ready():
    sprite.frame_changed.connect(_fotograma)
    sprite.animation_finished.connect(_terminar)
    sprite.play(&"vigilar")

func reproducir(accion: StringName, derecha := false):
    if not sprite.sprite_frames.has_animation(accion): return
    sprite.flip_h = derecha
    sprite.play(accion)

func _fotograma():
    if sprite.animation in [&"bellota", &"baya"] and sprite.frame == 2:
        soltar_fruto.emit(sprite.animation)
    elif sprite.animation == &"cascabel" and sprite.frame == 3:
        devolver_cascabel.emit()

func _terminar():
    match sprite.animation:
        &"despegar", &"picado", &"bellota", &"baya":
            sprite.play(&"volar")
        &"preparar":
            sprite.play(&"picado")
            iniciar_picado.emit()
        &"amistad":
            sprite.play(&"aliada")
        _:
            sprite.play(&"vigilar")

