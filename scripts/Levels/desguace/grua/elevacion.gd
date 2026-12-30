extends Node2D
# El carro recorre el raíl y el cable se enrolla sin estirar la textura.
var reloj := 0.0
var motor := AudioStreamPlayer2D.new()
@onready var carro = $Carro
@onready var elevador = $Carro/Elevador

func _ready():
    for soporte in [$SoporteIzq, $SoporteDer]:
        soporte.scale.y *= 1.18
        soporte.position.y = 357
    $Carro/Elevador/Viga.top_level = true
    motor.name = "Motor"
    motor.stream = preload("res://assets/Sounds/Level3/grua.wav")
    motor.bus = "Efectos"
    motor.volume_db = -3
    motor.max_distance = 1150
    motor.attenuation = 0.8
    carro.add_child(motor)
    colocar(0.0)

func _physics_process(delta):
    var antes = reloj
    reloj = fmod(reloj + delta, 11.0)
    if (antes < 2.5 and reloj >= 2.5) or (antes < 8.0 and reloj >= 8.0):
        motor.play()
    var t = smoothstep(2.5, 5.5, reloj) - smoothstep(8.0, 11.0, reloj)
    colocar(t)

func colocar(t):
    carro.position.x = lerpf(-256, 256, t)
    elevador.position.y = lerpf(542, 222, t)
    $Carro/Elevador/Viga.global_position = elevador.global_position + Vector2(0,118)
    $Carro/Cable.region_rect.size.y = (elevador.position.y - 130.0) / $Carro/Cable.scale.y

