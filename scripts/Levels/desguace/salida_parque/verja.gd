extends Node2D
signal abierta
signal acceso_al_parque(jugador: Node2D)

const IMPACTO = preload("res://scenes/levels/desguace/efectos/impacto.tscn")
const POLVO = preload("res://scenes/levels/desguace/efectos/polvo.tscn")
var derribada := false
var en_caida := false
var escala_panel: Vector2

func _ready():
    escala_panel = $Panel.scale

func efecto(recurso: PackedScene, punto: Vector2, factor: float):
    var instancia = recurso.instantiate()
    instancia.position = punto
    instancia.scale = Vector2.ONE * factor
    instancia.z_index = 4
    add_child(instancia)

# Llamar cuando Rufus golpea la verja desde la izquierda.
func derribar():
    if en_caida or derribada:
        return
    en_caida = true
    efecto(IMPACTO, Vector2(-85,-85), 0.9)
    var golpe = create_tween()
    golpe.tween_property($Panel,"position:x",8.0,0.05)
    golpe.tween_property($Panel,"position:x",-3.0,0.05)
    golpe.tween_property($Panel,"position:x",0.0,0.05)
    golpe.tween_property($Panel,"scale:y",escala_panel.y*0.13,0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
    golpe.parallel().tween_property($Panel,"skew",0.22,0.34)
    await golpe.finished
    $Panel.hide()
    $Restos.show()
    for x in [-73,0,73]:
        efecto(POLVO, Vector2(x,-68),0.83)
    $Bloqueo/Forma.set_deferred("disabled",true)
    $Paso/Forma.set_deferred("disabled",false)
    derribada = true
    en_caida = false
    abierta.emit()

func _al_entrar(cuerpo: Node2D):
    if derribada and cuerpo.is_in_group("player"):
        acceso_al_parque.emit(cuerpo)

func reiniciar():
    if en_caida:
        return
    derribada = false
    $Restos.hide()
    $Panel.position = Vector2.ZERO
    $Panel.skew = 0.0
    $Panel.scale = escala_panel
    $Panel.show()
    $Bloqueo/Forma.set_deferred("disabled",false)
    $Paso/Forma.set_deferred("disabled",true)
