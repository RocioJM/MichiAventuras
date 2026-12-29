extends Node2D
func _ready():
    var tam = get_viewport_rect().size
    $Camara.zoom = Vector2.ONE * minf(tam.x/940,tam.y/490)
    $Rufus/Cuerpo.frame_changed.connect(_fotograma)
    while true:
        $Verja.reiniciar()
        $Rufus.position.x = -295
        $Rufus.reproducir("vigilar",true)
        await pausa(0.5)
        efecto("eco",Vector2(-120,-120))
        await pausa(0.25)
        $Rufus.reproducir("escuchar",true)
        efecto("sospecha",Vector2(-258,-248))
        await pausa(0.9)
        $Rufus.reproducir("alerta",true)
        efecto("alerta",Vector2(-258,-248))
        await pausa(0.8)
        $Rufus.reproducir("rascar_suelo",true)
        await pausa(0.49)
        efecto("polvo",Vector2(-259,-43))
        await pausa(0.63)
        $Rufus.reproducir("embestir",true)
        await create_tween().tween_property($Rufus,"position:x",-75.0,0.55).finished
        $Rufus.reproducir("derribar_verja",true)
        create_tween().tween_property($Rufus,"position:x",30.0,0.27)
        await $Verja.abierta
        $Rufus.reproducir("mover_cola",true)
        efecto("corazones",Vector2(45,-221))
        await pausa(2.4)

func pausa(t: float):
    await get_tree().create_timer(t).timeout

func _fotograma():
    var cuerpo = $Rufus/Cuerpo
    if cuerpo.animation == &"derribar_verja" and cuerpo.frame == 3:
        $Verja.derribar()

func efecto(nombre: String, punto: Vector2):
    $Verja.efecto(load("res://scenes/levels/desguace/efectos/"+nombre+".tscn"), punto-$Verja.position, 0.58)
