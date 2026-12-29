extends AnimatableBody2D

@export_range(0.15, 5.0) var aviso := 0.65
@export_range(0.5, 12.0) var espera := 2.5
var rota := false

func _physics_process(_dt):
    if rota: return
    for actor in get_tree().get_nodes_in_group("player"):
        if not actor is CharacterBody2D or not actor.is_on_floor(): continue
        for i in actor.get_slide_collision_count():
            var golpe = actor.get_slide_collision(i)
            if golpe.get_collider() == self and golpe.get_normal().y < -0.7:
                romper()
                return

func romper():
    rota = true
    var temblor = create_tween().set_loops(5)
    temblor.tween_property($Rama, "position:y", 3.0, aviso / 10)
    temblor.tween_property($Rama, "position:y", 0.0, aviso / 10)
    await temblor.finished
    $Suelo.set_deferred("disabled", true)
    var caida = create_tween().set_parallel()
    for mitad in $Rama.get_children():
        var lado = signf(mitad.position.x)
        caida.tween_property(mitad, "rotation", -lado * 1.15, 0.5)
        caida.tween_property(mitad, "position:y", 175.0, 0.56).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
    caida.tween_property($Rama, "modulate:a", 0.0, 0.32).set_delay(0.24)
    await caida.finished
    await get_tree().create_timer(espera).timeout
    for mitad in $Rama.get_children():
        mitad.position.y = 0.0
        mitad.rotation = 0.0
    await create_tween().tween_property($Rama, "modulate:a", 1.0, 0.32).finished
    $Suelo.set_deferred("disabled", false)
    rota = false

