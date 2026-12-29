extends Node2D
signal liberado
@export var collar: Node2D
var abierto := false
var giro := 0.0
var caida := 0.0
var extremo := Vector2(-230,-80)

func _ready():
    for parte in [$Cerrado, $Abierto, $Pasador]:
        parte.z_index = 2
    $Cadena.texture = preload("res://assets/Level3/mecanismos_rufus/cadena.png")
    reiniciar()

func _process(delta):
    if not abierto and is_instance_valid(collar):
        extremo = to_local(collar.global_position)
    if giro > 0:
        var paso = minf(delta,giro)
        $Engranaje.rotation += paso * 2.8
        $Pinon.rotation -= paso * 4.2
        giro -= paso
    var puntos = PackedVector2Array()
    for i in 25:
        var t = i / 24.0
        var p = Vector2(0,-6).lerp(extremo,t)
        p.y = lerpf(minf(-6,p.y + 46 * sin(PI*t)), -6, caida)
        puntos.append(p)
    $Cadena.points = puntos

func liberar():
    if abierto: return
    abierto = true
    giro = 0.9
    $Cerrado.hide()
    $Abierto.show()
    $Pasador.show()
    var tween = create_tween()
    tween.tween_property($Pasador,"position:x",38.0,0.28)
    tween.tween_property(self,"caida",1.0,0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
    await tween.finished
    liberado.emit()

func reiniciar():
    abierto = false
    caida = 0.0
    giro = 0.0
    $Engranaje.rotation = 0
    $Pinon.rotation = PI/8
    $Pasador.position.x = 0
    $Cerrado.show()
    $Abierto.hide()
    $Pasador.hide()
