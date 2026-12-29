extends Node2D

signal nivel_superado
@onready var p = $Player
@onready var cam = $FollowCamera
@onready var ave = $Nido/Posadero/DonaPica
@onready var casa = ave.global_position
@onready var guia = $Mariposa
@onready var aviso = $UI_Layer/Aviso
var pistas := {}
var llamado := false
var paso := false
var entregado := false
var intercambio := false
var fin := false
var altura := 660.0
var combate := false
var picando := false
var en_nido := true
var recogido := false
var seguro := Vector2(2360,658)

func _ready():
    guia.ventana_aviso.position = Vector2(740,225)
    guia.texto_bocadillos.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var gato = p.animated_sprite_2d
    if gato.sprite_frames.has_animation("juimp_right") and not gato.sprite_frames.has_animation("jump_right"):
        gato.sprite_frames = gato.sprite_frames.duplicate()
        gato.sprite_frames.rename_animation("juimp_right","jump_right")
    p.energia_cambiada.connect($UI_Layer/HUD._on_player_energia_cambiada)
    p.vida_cambiada.connect($UI_Layer/HUD._on_player_vida_cambiada)
    $Pippin.tiron.connect(abrir_reja)
    $Pippin.reproducir("reposo",true)
    $Reflejos.nido_iluminado.connect(iluminar)
    ave.devolver_cascabel.connect(devolver)
    $Salida.acceso_a_la_casona.connect(terminar)
    cam.position = Vector2(640,altura)
    fondos()

func pista(clave: String, texto: String, repetir := false):
    if pistas.has(clave) and not repetir: return
    pistas[clave] = true
    guia.frases[clave] = texto
    guia.pista_actual(clave)
    guia.lectura = 4.3

func efecto(tipo, lugar):
    var fx = load("res://scenes/efectos_parque/"+tipo+".tscn").instantiate()
    fx.position = lugar
    fx.z_index = 7
    add_child(fx)

func fondos():
    var x = cam.position.x
    var y = cam.position.y
    $Fondos/Cielo.position = Vector2(x, y-210)
    $Fondos/Jardin.position = Vector2((x-640)*0.82,y-566)
    $Fondos/Setos.position = Vector2((x-640)*0.56,y-550)
    if p.is_on_floor(): altura = p.position.y-130
    var alto = smoothstep(7810,8300,p.position.x)*(1.0-smoothstep(9040,9470,p.position.x))
    cam.zoom = Vector2.ONE*lerpf(1.5,1.34,alto)
    cam.position.x = clampf(p.position.x+100,640,9344)

func llamar():
    llamado = true
    $Pippin.reproducir("senalar")
    await get_tree().create_timer(0.65,false).timeout
    $Pippin.reproducir("gatear")
    await create_tween().tween_property($Pippin,"position:x",3983.0,0.94).finished
    $Pippin.reproducir("tirar")

func abrir_reja():
    $Palanca.activar()
    efecto("destellos",$Palanca.position-Vector2(12,48))
    await create_tween().tween_property($Reja,"position:y",866.0,0.8).set_trans(Tween.TRANS_SINE).finished
    $Reja/Forma.set_deferred("disabled",true)
    $Reja.hide()
    paso = true
    $Pippin.reproducir("celebrar")
    pista("elevar","¡Sube a la rama con flores! Salta a la derecha cuando llegue arriba.")

func _physics_process(dt):
    cam.position.y = lerpf(cam.position.y,altura,1-exp(-6*dt))
    fondos()
    aviso.text = ""
    if p.descansando or p.reapareciendo or fin: return
    var x: float = p.position.x
    var usar = Input.is_action_just_pressed("inspeccionar") and not p.interactuando and not p.panel_inventario.visible
    if x<16 or x>9968: p.position.x = clampf(x,16,9968)
    if x>2220 and x<3600:
        if p.is_on_floor() and x<2390: seguro=Vector2(2360,658)
        if p.is_on_floor() and x>3500: seguro=Vector2(3530,658)
        if p.position.y>768:
            efecto("salpicadura",Vector2(x,720))
            efecto("ondas",Vector2(x,720))
            p.velocity=Vector2.ZERO
            p.position=seguro
            p.cayendo=false
            p.recibir_daño("peligroEscenario")
            return
    if x<610: pista("entrada","¡Doña Pica se llevó tu cascabel! ¡Sigue la pluma azul!")
    elif x<1170: pista("gotas","¡Cuidado con las gotas! Espera a que pare el aspersor.")
    elif x<1760: pista("fruta","Pulsa E para recoger las bayas rojas. Cómelas desde la mochila con I.")
    elif x>2000 and x<3100: pista("estanque","¡Salta de nenúfar en nenúfar! Si caes al agua, volverás a la orilla.")
    if not llamado and x>3420:
        pista("raton","¡Es Pippin! Pulsa E junto a él para que te abra la reja.")
        if absf(x-3830)<90:
            aviso.text="E   ·   Pedir ayuda a Pippin"
            if usar: llamar()
    if x>4830 and x<5360: pista("seco","¡Las ramas secas se parten! Las de flores te sostendrán.")
    if x>5330 and x<5800 and not $Objetos/Caja.rota:
        pista("caja","Rompe la caja agrietada con Q y recoge la llave del refugio con E.")
        if absf(x-5560)<79: aviso.text="Q   ·   Romper caja"
    if x>6110 and x<6940 and not p.inventario.has("tapon_brillante"):
        pista("metal","¡Recoge el tapón brillante con E! A Doña Pica le encantan los tesoros.")
    if x>6940 and not combate and not $Reflejos.resuelto:
        combate=true
        atacar()
    if picando and p.position.distance_to(ave.global_position-Vector2(0,49))<66:
        p.recibir_daño("peligroEscenario")
    if x>7700 and not intercambio and not p.inventario.has("tapon_brillante"):
        pista("vuelve","Falta el tapón azul. Está junto al tronco, antes de las zarzas.")
    if x>7920 and not $Reflejos.resuelto:
        pista("espejos","Pulsa E junto a cada cristal. Guía el rayo del sol hasta el nido.")
    if en_nido and $Reflejos.resuelto and not intercambio and absf(x-8910)<115:
        aviso.text = "E   ·   Ofrecer tapón" if p.inventario.has("tapon_brillante") else ""
        if usar and p.inventario.has("tapon_brillante") and not p.equipando:
            if p.objeto_equipado!="": p.desequipar_objeto()
            if p.consumir_objeto("tapon_brillante"):
                intercambio=true
                ave.reproducir("cascabel")
        elif not p.inventario.has("tapon_brillante"):
            pista("buscar","El tapón está junto al tronco, pasado el refugio. ¡Tráelo al nido!")
    if entregado and not recogido:
        if p.inventario.size() < 4:
            recogido = p.agregar_objeto("cascabel")
            $Salida.abrir()
            pista("salida","¡Has recuperado el cascabel! Cruza la verja hacia la casona.")
        else:
            pista("espacio","Pulsa I y suelta algo con el botón derecho para guardar el cascabel.")

func iluminar():
    efecto("cristales",$Nido.global_position)
    if en_nido: ave.reproducir("deslumbrada")
    pista("trato","¡El nido brilla! Acércate bajo el nido y ofrece el tapón con E.")

func devolver():
    if entregado: return
    entregado=true
    efecto("corazones",ave.global_position-Vector2(0,100))
    await get_tree().create_timer(0.45,false).timeout
    ave.reproducir("amistad")

func terminar(jugador):
    if jugador!=p or fin or not entregado: return
    fin=true
    nivel_superado.emit()

func volar(destino: Vector2, segundos: float):
    ave.reproducir("volar",destino.x>ave.global_position.x)
    await create_tween().tween_property(ave,"global_position",destino,segundos).set_trans(Tween.TRANS_SINE).finished

func atacar():
    en_nido=false
    pista("ataque","¡Mira las sombras! Esquiva las bellotas y las bayas moradas.")
    ave.reproducir("despegar")
    await get_tree().create_timer(0.44,false).timeout
    for fruta in ["bellota","baya"]:
        if p.position.x>8030: break
        var x = clampf(p.position.x+120,6670,7950)
        var y = 448 if x<6720 else 512 if x<7040 else 576 if x<7552 else 640
        await volar(Vector2(x,y-265),0.72)
        var caida = load("res://scenes/levels/peligros/"+fruta+".tscn").instantiate()
        caida.position = Vector2(x,y)
        caida.automatico = false
        caida.altura_caida = 280
        caida.z_index = 4
        add_child(caida)
        caida.lanzar()
        await get_tree().create_timer(0.35,false).timeout
        ave.reproducir(fruta)
        await get_tree().create_timer(1.25,false).timeout
        caida.queue_free()
    if not $Reflejos.resuelto:
        var blanco = clampf(p.position.x+65,7060,8150)
        var suelo = 640 if blanco>=7552 else 576
        await volar(Vector2(blanco+310,suelo-228),0.67)
        if p.position.x<7920: pista("picado","¡Va a lanzarse en picado! Salta cuando se acerque.")
        efecto("alerta",ave.global_position-Vector2(0,123))
        ave.reproducir("preparar")
        await get_tree().create_timer(0.72,false).timeout
        picando=true
        var picado=create_tween()
        picado.tween_property(ave,"global_position",Vector2(blanco+65,suelo+10),0.43)
        picado.tween_property(ave,"global_position",Vector2(blanco-170,suelo+10),0.42)
        await picado.finished
        picando=false
        efecto("plumas",ave.global_position-Vector2(0,66))
        ave.reproducir("aturdida")
        await get_tree().create_timer(0.78,false).timeout
    await volar(casa,0.93)
    en_nido=true
    if not intercambio: ave.reproducir("deslumbrada" if $Reflejos.resuelto else "vigilar")


