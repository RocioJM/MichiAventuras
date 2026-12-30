extends Node2D
@onready var perro = $Rufus
@onready var mundo = get_parent()
var activo := false
var primera_carga := true
var estado := "dormir"
var reloj := 0.0
var sentido := -1
var destino := 0.0
var liberado := false
var paso := false
var objeto: RigidBody2D
var cebo := ""
var pista_mecanismo := ""

func indicar(clave: String):
    if pista_mecanismo == clave: return
    var guia = mundo.get_node("Mariposa")
    if clave != "":
        guia.pista_actual(clave)
    elif guia.texto_bocadillos.text == guia.frases.get(pista_mecanismo, ""):
        guia.lectura = 0.0
    pista_mecanismo = clave

func _ready():
    $Mecanismo.collar = $Rufus/Collar
    $Rufus/Cuerpo.frame_changed.connect(golpe)
    $Verja.abierta.connect(func(): paso = true)

func accion(nueva, duracion):
    estado = nueva
    reloj = duracion
    perro.reproducir(nueva,sentido>0)

func golpe():
    var cuerpo = $Rufus/Cuerpo
    if cuerpo.animation == &"derribar_verja" and cuerpo.frame == 3:
        $Verja.derribar()

func fx(nombre, punto):
    var anim = load("res://scenes/levels/desguace/efectos/"+nombre+".tscn").instantiate()
    anim.position = punto
    anim.z_index = 7
    add_child(anim)

func seguir_lanzamiento(proyectil: RigidBody2D):
    if liberado or proyectil.tipo_objeto not in ["hueso","lata"]: return
    proyectil.contact_monitor = true
    proyectil.max_contacts_reported = 4
    proyectil.linear_damp_mode = RigidBody2D.DAMP_MODE_REPLACE
    proyectil.linear_damp = 0
    proyectil.body_entered.connect(al_impactar.bind(proyectil), CONNECT_ONE_SHOT)

func al_impactar(_suelo, proyectil):
    if liberado: return
    var punto = to_local(proyectil.global_position)
    if punto.x < 7600 or punto.x > 9230 or absf(perro.position.x-punto.x)>1150:
        mundo.pista("fuera")
        return
    activo = true
    primera_carga = false
    objeto = proyectil
    cebo = objeto.tipo_objeto
    fx("eco",punto)
    distraer(punto.x)

func distraer(x: float):
    fx("sospecha",perro.position+Vector2(0,-242))
    destino = clampf(x+85,7920,8910)
    sentido = 1 if perro.position.x<destino else -1
    accion("escuchar",0.6)

func esta_distraido() -> bool:
    return estado in ["escuchar","caminar","morder_hueso","distraido","olfatear"]

func avanzar(delta,p) -> String:
    if liberado:
        return "Cruza el arco hacia el parque" if paso else ""
    var x: float = p.position.x
    if not activo:
        if x<7750: return "Acércate con cuidado al territorio de Rufus"
        activo = true
        accion("despertar",1.0)
    reloj -= delta
    var distraido = esta_distraido()
    var cerca = absf(x-$Mecanismo.position.x)<105 and p.position.y>718
    var usar = Input.is_action_just_pressed("inspeccionar") and p.objeto_equipado=="" and not p.interactuando
    if cerca and usar and (distraido or estado=="aturdido") and p.consumir_objeto("aceitera"):
        liberar()
        return ""
    if usar and not primera_carga and not distraido and x>7700 and not cerca and not p.inventario.has("hueso") and not p.inventario.has("lata"):
        for area in p.get_node("HurtBox").get_overlapping_areas():
            if area.get_parent().is_in_group("collectibles"): return "E   ·   Recoger"
        objeto = null
        cebo = "eco"
        Progreso.audio_juego.sonar("maullido")
        fx("eco",Vector2(8080,770))
        distraer(8080)
        indicar("engranajes")
        return ""
    match estado:
        "escuchar":
            if reloj<=0: accion("caminar",3)
        "caminar":
            perro.position.x = move_toward(perro.position.x,destino,delta*265)
            if perro.position.x==destino:
                sentido = -1
                if cebo=="hueso" and is_instance_valid(objeto) and not objeto.is_queued_for_deletion():
                    objeto.queue_free()
                    accion("morder_hueso",0.7)
                else: accion("olfatear",5.5)
        "morder_hueso":
            if reloj<=0: accion("distraido",9.0)
        "olfatear","distraido":
            if reloj<=0 or (estado=="olfatear" and p.corriendo and absf(x-perro.position.x)<120):
                objeto = null
                accion("alerta",0.9)
        "despertar","recuperarse","vigilar":
            if reloj<=0 and x>7700:
                sentido = 1 if x>perro.position.x else -1
                fx("alerta",perro.position+Vector2(0,-244))
                accion("ladrar",0.79)
                Progreso.audio_juego.sonar("ladridos")
        "alerta","ladrar":
            if reloj<=0:
                accion("rascar_suelo",1.12)
                fx("polvo",perro.position+Vector2(sentido*70,-47))
        "rascar_suelo":
            if reloj<=0:
                destino = 8910 if sentido>0 else 7920
                accion("embestir",2)
        "embestir":
            perro.position.x = move_toward(perro.position.x,destino,delta*555)
            if absf(x-perro.position.x)<115 and p.position.y>706:
                p.recibir_daño("mordisco",perro.position)
            if perro.position.x==destino:
                fx("impacto",perro.position+Vector2(80*sentido,-80))
                accion("frenar",0.46)
        "frenar":
            if reloj<=0:
                primera_carga = false
                accion("aturdido",3)
        "aturdido":
            if reloj<=0: accion("recuperarse",0.65)
    distraido = esta_distraido()
    var clave := ""
    if cerca and not p.inventario.has("aceitera"):
        clave = "falta_aceite"
    elif cerca and (distraido or estado=="aturdido"):
        clave = "engrasar"
    elif distraido:
        clave = "engranajes"
    indicar(clave)
    if x<7650 or clave != "": return ""
    if p.objeto_equipado in ["hueso","lata"]: return "Clic izquierdo   ·   Lanzar"
    if primera_carga: return "Esquiva la embestida   ·   Usa los neumáticos"
    if cerca: return "Aléjate un poco y distrae a Rufus"
    if p.inventario.has("hueso") or p.inventario.has("lata"): return "I   ·   Elegir qué lanzar"
    return "E   ·   Maullar para distraer a Rufus"

func liberar():
    liberado = true
    indicar("libre")
    objeto = null
    sentido = 1 if perro.position.x<mundo.p.position.x else -1
    accion("triste",0)
    await $Mecanismo.liberar()
    sentido = 1
    accion("caminar",0)
    await create_tween().tween_property(perro,"position:x",mundo.p.position.x-117,0.95).finished
    accion("lameton",0)
    fx("corazones",perro.position+Vector2(75,-210))
    await get_tree().create_timer(1.0).timeout
    accion("embestir",0)
    await create_tween().tween_property(perro,"position:x",9320.0,1.05).finished
    accion("derribar_verja",0)
    await create_tween().tween_property(perro,"position:x",9394.0,0.27).finished
    await $Verja.abierta
    accion("mover_cola",0)

