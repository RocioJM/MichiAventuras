extends Sprite2D

@export var radio := Vector2(296, 22)
@export_range(3.0, 40.0) var periodo := 15.0
@export_range(0.0, 6.29) var fase := 0.0
@onready var centro := position
var tiempo := 0.0

func _process(delta):
    tiempo += delta
    var a = TAU*tiempo/periodo + fase
    var avance = cos(a)
    position = centro + radio * Vector2(-sin(a), sin(2.0*a)) + Vector2(0, 2.0*sin(5.0*tiempo))
    flip_h = avance < 0
    rotation = 0.065*sin(tiempo*4.2) - 0.10*cos(2.0*a)*signf(avance)

