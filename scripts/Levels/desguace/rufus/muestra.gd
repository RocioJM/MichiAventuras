extends Node2D
func _ready():
    var tam = get_viewport_rect().size
    $Camara.zoom = Vector2.ONE * minf(tam.x/920.0,tam.y/460.0)
    $Mecanismo.collar = $Rufus/Collar
    while true:
        $Mecanismo.reiniciar()
        $Rufus.position.x = -55
        for paso in [["dormir",1.6],["despertar",1.0],["vigilar",0.6],["alerta",0.85],["grunir",0.7],["ladrar",1.0],["agacharse",0.4],["rascar_suelo",1.2],["embestir",0.9],["frenar",0.6],["aturdido",1.5],["recuperarse",0.8],["escuchar",1.1],["caminar",1.4],["olfatear",1.0],["morder_hueso",0.7],["distraido",1.5],["triste",1.3],["mover_cola",1.4],["lameton",1.2],["derribar_verja",1.1]]:
            $Rufus.reproducir(paso[0],paso[0]=="caminar")
            if paso[0]=="embestir": create_tween().tween_property($Rufus,"position:x",-282.0,0.9)
            if paso[0]=="caminar": create_tween().tween_property($Rufus,"position:x",-55.0,1.4)
            if paso[0]=="triste": $Mecanismo.liberar()
            await get_tree().create_timer(paso[1]).timeout
