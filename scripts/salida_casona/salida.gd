extends Node2D
signal abierta
signal acceso_a_la_casona(jugador: Node2D)

## Asigna el nodo DonaPica que emite devolver_cascabel, o llama abrir() desde el nivel.
@export var dona_pica: Node
@export var abierta_al_inicio := false
var desbloqueada := false
var abriendo := false
var cruzada := false

func _ready():
    $Paso.body_entered.connect(_cruzar)
    if dona_pica and dona_pica.has_signal("devolver_cascabel"):
        dona_pica.connect("devolver_cascabel", abrir)
    if abierta_al_inicio:
        _abrir_hojas(1.0)
        _habilitar()

func abrir():
    if desbloqueada or abriendo: return
    abriendo = true
    $Destellos.reproducir()
    var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    tween.tween_method(_abrir_hojas,0.0,1.0,1.25)
    await tween.finished
    _habilitar()

func _abrir_hojas(t: float):
    for hoja in [$Izquierda,$Derecha]:
        hoja.scale.x = 0.195 * cos(t*1.455)
        hoja.skew = (0.035 if hoja == $Izquierda else -0.035)*sin(t*PI)
        hoja.modulate = Color.WHITE.lerp(Color("9892b5"),t*0.62)

func _habilitar():
    abriendo = false
    desbloqueada = true
    $Bloqueo/Forma.set_deferred("disabled",true)
    $Paso/Forma.set_deferred("disabled",false)
    abierta.emit()

func _cruzar(cuerpo: Node2D):
    if not desbloqueada or cruzada or not cuerpo.is_in_group("player"): return
    cruzada = true
    acceso_a_la_casona.emit(cuerpo)

