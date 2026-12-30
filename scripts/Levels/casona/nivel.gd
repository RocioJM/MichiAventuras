extends Node2D
signal nivel_superado
enum Zona { SALON, BUHARDILLA, AVENIDA }
var zona := Zona.SALON
@onready var p = $Player
@onready var guia = $Mariposa
@onready var aviso = $UI_Layer/Aviso
@onready var camion = $Titan
var pistas := {}
var abierta := false
var rota := false
var reloj := 0.0
var frenado := false
var atascado := false
var terminado := false
var chorro := -1.0

func _ready():
    guia.ventana_aviso.position = Vector2(740,225)
    guia.texto_bocadillos.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var gato = p.animated_sprite_2d
    if gato.sprite_frames.has_animation("juimp_right") and not gato.sprite_frames.has_animation("jump_right"):
        gato.sprite_frames = gato.sprite_frames.duplicate()
        gato.sprite_frames.rename_animation("juimp_right","jump_right")
    p.energia_cambiada.connect($UI_Layer/HUD._on_player_energia_cambiada)
    p.vida_cambiada.connect($UI_Layer/HUD._on_player_vida_cambiada)
    $Luna.animation_finished.connect(func(): $Luna.play("reposo"))

func pista(id, frase, repetir=false):
    if pistas.has(id) and not repetir: return
    pistas[id] = true
    guia.frases[id] = frase
    guia.pista_actual(id)
    guia.lectura = 4.2

func cerca(obj, radio=88):
    return p.position.distance_to(obj.position)<radio

func cambiar(nueva, destino):
    zona = nueva
    p.position = destino
    p.velocity = Vector2.ZERO
    p.cayendo = false
    camara()
    $FollowCamera.reset_smoothing()

func camara():
    var izq = [640,3200,4480][zona]
    var der = [1920,3200,7040][zona]
    $FollowCamera.position.x = clampf(p.position.x + (-95 if zona==Zona.AVENIDA else 100),izq,der)

func _physics_process(dt):
    camara()
    aviso.text = ""
    if p.descansando or p.reapareciendo or terminado: return
    var usar = Input.is_action_just_pressed("inspeccionar") and not p.interactuando and not p.panel_inventario.visible and not p.equipando
    match zona:
        Zona.SALON:
            p.position.x = clampf(p.position.x,33,2527)
            salon(usar)
        Zona.BUHARDILLA:
            p.position.x = clampf(p.position.x,2593,3807)
            pista("descanso","Estás a salvo. Descansa en el cojín con E antes de salir a la avenida.")
            if absf(p.position.x-3200)<100:
                aviso.text = "E   ·   Descansar"
                if usar: p.descansar()
            elif absf(p.position.x-3625)<90:
                aviso.text = "E   ·   Salir a la Gran Avenida"
                if usar: cambiar(Zona.AVENIDA,Vector2(4440,590))
        Zona.AVENIDA:
            p.position.x = clampf(p.position.x,4200,7645 if frenado else 6970)
            avenida(dt,usar)

func salon(usar):
    var x: float = p.position.x
    if x<440: pista("hola","¡Es Luna! Acércate y pulsa E para saludarla.")
    if absf(x-535)<95:
        aviso.text = "E   ·   Hablar con Luna"
        if usar:
            $Luna.play("saludar")
            pista("salto","Luna señala los libros. Salta por las repisas hasta la llave dorada.",true)
    elif cerca($Diario):
        aviso.text = "E   ·   Leer el diario"
        if usar: pista("diario","«Dale cuerda a la caja de música y la buhardilla se abrirá».",true)
    if x>930 and x<1370: pista("tabla","¡Salta sin parar! La tabla agrietada cede al pisarla.")
    if not rota and p.is_on_floor() and absf(x-1420)<104 and absf(p.position.y-351)<10:
        romper()
    if $Llave.visible and cerca($Llave):
        aviso.text = "E   ·   Recoger llave de cuerda"
        if usar and p.agregar_objeto("llave"):
            $Llave.hide()
            pista("caja","¡Muy bien! Baja por la cuerda y usa E junto a la caja de música.")
    if not abierta and cerca($Caja):
        aviso.text = "E   ·   Dar cuerda"
        if usar:
            if p.objeto_equipado=="llave": p.desequipar_objeto()
            if p.consumir_objeto("llave"):
                abierta = true
                $Caja.hide()
                $Abierta.show()
                var fx=preload("res://scenes/efectos_parque/destellos.tscn").instantiate()
                fx.position=$Abierta.position
                add_child(fx)
                pista("abre","¡Se ha abierto la puerta de la luna! Entra con E.")
            else: pista("buscar","La llave dorada está en la librería alta. Sube por los estantes.",true)
    if absf(x-2420)<94:
        aviso.text = "E   ·   Subir a la buhardilla" if abierta else "Puerta cerrada"
        if abierta and usar: cambiar(Zona.BUHARDILLA,Vector2(2810,542))
        elif not abierta: pista("cierre","Necesitas darle cuerda a la caja con la llave de la estantería.")

func romper():
    rota=true
    var t=create_tween()
    t.tween_property($Fragil,"rotation",0.05,0.38)
    t.tween_callback(func(): $FragilBase/Forma.set_deferred("disabled",true))
    t.tween_property($Fragil,"position:y",730.0,0.42)
    t.tween_interval(1.4)
    t.tween_callback(func():
        $Fragil.rotation=0
        $Fragil.position.y=395.5
        $FragilBase/Forma.set_deferred("disabled",false)
        rota=false)

func avenida(dt,usar):
    reloj+=dt
    var x: float=p.position.x
    if not frenado:
        pista("corre","¡Titán-900! Corre a la derecha y salta las cajas y el agua.")
        if x>5770: pista("carton","Pulsa E junto al montón de cartón para atascar el cepillo.")
        if absf(x-6865)<110:
            aviso.text="E   ·   Soltar cartón"
            if usar:
                frenado=true
                chorro=-1
                queue_redraw()
                for caja in [$Carton1,$Carton2,$Carton3]:
                    create_tween().tween_property(caja,"position:x",6610.0,0.35)
        if reloj<1.6:
            if camion.animation!="alerta": camion.play("alerta")
            return
        if camion.animation!="carga": camion.play("carga")
        camion.position.x+=clampf(273+(x-camion.position.x-390)*0.45,180,405)*dt
        if camion.position.x>x-195:
            p.recibir_daño("peligroEscenario")
            camion.position.x=x-376
            reloj=0
        if chorro<0 and reloj>3.1 and x<6400:
            chorro=camion.position.x+155
            reloj=1.65
        if chorro>=0:
            chorro+=505*dt
            if absf(chorro-x)<42 and p.position.y>548:
                p.recibir_daño("peligroEscenario")
                chorro=-1
            if chorro>x+580: chorro=-1
            queue_redraw()
    elif not atascado:
        camion.position.x=move_toward(camion.position.x,6450,470*dt)
        if is_equal_approx(camion.position.x,6450):
            atascado=true
            camion.play("atascado")
            for caja in [$Carton1,$Carton2,$Carton3]: caja.hide()
            pista("fin","¡Lo has parado! Cruza la puerta de la derecha hacia los tejados.")
    elif absf(x-7540)<94:
        aviso.text="E   ·   Hacia los tejados"
        if usar:
            terminado=true
            nivel_superado.emit()

func _draw():
    if chorro<0: return
    for i in 12:
        var centro=Vector2(chorro-i*8,611+sin(reloj*18+i)*5)
        draw_circle(centro,16-i,Color("2773aa"))
        draw_circle(centro,13-i,Color("65dffb"))
        draw_circle(centro-Vector2(3,5),4,Color.WHITE)

