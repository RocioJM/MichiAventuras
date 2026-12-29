extends AnimatableBody2D

@export var recorrido := Vector2(144, -65)
@export_range(1.0, 20.0) var periodo := 4.5
@export_range(0.0,0.2) var espera_extremos := 0.0
@onready var origen := position
var tiempo := 0.0

func _physics_process(delta):
    tiempo += delta
    var fase = 1.0 - absf(fmod(tiempo / periodo, 1.0) * 2.0 - 1.0)
    fase = clampf((fase-espera_extremos)/(1.0-2.0*espera_extremos), 0.0, 1.0)
    position = origen + recorrido * (0.5 - 0.5 * cos(PI * fase))

