extends AnimatableBody2D

@export var amplitud := Vector2(16, 5)
@export_range(1.0, 12.0) var periodo := 3.6
@export_range(0.0, 6.29) var fase := 0.0
@onready var origen := position
var t := 0.0

func _physics_process(delta):
    t += delta
    var angulo = TAU * t / periodo + fase
    position = origen + amplitud * Vector2(sin(angulo), sin(angulo * 2.0)) * minf(t * 2.0, 1.0)

