extends Node2D
# El carro recorre el raíl y el cable se enrolla sin estirar la textura.
var reloj := 0.0
@onready var carro = $Carro
@onready var elevador = $Carro/Elevador

func _ready():
    for soporte in [$SoporteIzq, $SoporteDer]:
        soporte.scale.y *= 1.18
        soporte.position.y = 357
    $Carro/Elevador/Viga.top_level = true
    colocar(0.0)

func _physics_process(delta):
    reloj = fmod(reloj + delta, 11.0)
    var t = smoothstep(2.5, 5.5, reloj) - smoothstep(8.0, 11.0, reloj)
    colocar(t)

func colocar(t):
    carro.position.x = lerpf(-256, 256, t)
    elevador.position.y = lerpf(542, 222, t)
    $Carro/Elevador/Viga.global_position = elevador.global_position + Vector2(0,118)
    $Carro/Cable.region_rect.size.y = (elevador.position.y - 130.0) / $Carro/Cable.scale.y

