extends Node2D

@onready var p = $Player
@onready var cam = $FollowCamera
@onready var guia = $Mariposa
var seguro := Vector2(240,546)
var pistas := {}

enum Fase { ESPERA, ACECHO, CARGA, FRENO, CANSADO, AMIGO, FINAL }
const VIDEO := "res://assets/Menu/final.ogv"
@onready var jefe = $Cicatriz
@onready var aviso = $UI_Layer/Aviso
var fase := Fase.ESPERA
var tiempo := 0.0
var sentido := -1
var esquivas := 0
var cruzado := false
var sin_video := false
var pelicula: VideoStreamPlayer

func _ready():
    guia.ventana_aviso.position = Vector2(740,225)
    guia.texto_bocadillos.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var gato = p.animated_sprite_2d
    if gato.sprite_frames.has_animation("juimp_right") and not gato.sprite_frames.has_animation("jump_right"):
        gato.sprite_frames = gato.sprite_frames.duplicate()
        gato.sprite_frames.rename_animation("juimp_right","jump_right")
    p.energia_cambiada.connect($UI_Layer/HUD._on_player_energia_cambiada)
    p.vida_cambiada.connect($UI_Layer/HUD._on_player_vida_cambiada)
    actualizar_camara()
    pista("tejados", "¡Vamos al campanario! Muévete con A y D. Salta con Espacio.")

func pista(id, frase):
    if pistas.has(id): return
    pistas[id] = true
    guia.frases[id] = frase
    guia.pista_actual(id)
    guia.lectura = 4.2

func actualizar_camara():
    var destino = clampf(p.position.x + 95,640,5504)
    if fase in [Fase.ACECHO,Fase.CARGA,Fase.FRENO,Fase.CANSADO]:
        destino = 4032
    cam.position.x = move_toward(cam.position.x,destino,780*get_physics_process_delta_time())
    cam.position.y = 360 - 204*smoothstep(4450,5400,cam.position.x)
    for fondo in [$Tejados,$Torre,$Campanario]:
        fondo.position.y = cam.position.y
        fondo.position.x = cam.position.x
    $Torre.modulate.a = smoothstep(1310,1660,cam.position.x)
    $Campanario.modulate.a = smoothstep(4530,5270,cam.position.x)

func _physics_process(dt):
    if fase==Fase.FINAL: return
    if p.reapareciendo: return
    p.position.x = clampf(p.position.x,30,6110)
    if p.position.y > 770:
        p.position = seguro
        p.velocity = Vector2.ZERO
        p.cayendo = false
        p.recibir_daño("peligroEscenario")
    actualizar_camara()
    var x: float = p.position.x
    # Guardar solo apoyos con suficiente margen a ambos lados.
    if p.is_on_floor():
        var pie = $Cubiertas.local_to_map(p.position+Vector2(0,40))
        if $Cubiertas.get_cell_source_id(pie)!=-1 and $Cubiertas.get_cell_source_id(pie+Vector2i.LEFT)!=-1 and $Cubiertas.get_cell_source_id(pie+Vector2i.RIGHT)!=-1:
            seguro = p.position
    if x>1000: pista("salto_largo","¡Toma impulso! Salta cerca del borde para cruzar el hueco grande.")
    if x>2130: pista("reloj","¡Ahí está el reloj! Sigue hacia la estatua del gato.")
    aviso.text = ""
    if fase==Fase.ESPERA and x>=3640 and p.is_on_floor():
        pista("duelo","¡Cicatriz! Salta cuando esté cerca. Esquiva tres embestidas.")
        preparar(2.4)
    if fase<Fase.AMIGO:
        p.position.x = minf(p.position.x,4490)
        if fase!=Fase.ESPERA:
            p.position.x = maxf(p.position.x,3590)
            duelo(dt)
    elif x>=5504 and p.is_on_floor() and p.position.y<240:
        terminar()

func preparar(duracion):
    fase=Fase.ACECHO
    tiempo=duracion
    jefe.flip_h = sentido>0
    jefe.frame=0
    cruzado=false

func duelo(dt):
    tiempo-=dt
    aviso.text="Cicatriz   ·   Esquivas  %d / 3" % esquivas
    match fase:
        Fase.ACECHO:
            if tiempo<0.72:
                jefe.frame=1
                jefe.modulate=Color(1.35,1.12,0.94)
            if tiempo<=0:
                jefe.modulate=Color.WHITE
                jefe.frame=2
                fase=Fase.CARGA
        Fase.CARGA:
            var meta=3510.0 if sentido<0 else 4570.0
            jefe.position.x=move_toward(jefe.position.x,meta,(495+esquivas*65)*dt)
            if not cruzado and (p.position.x-jefe.position.x)*sentido<=35:
                cruzado=true
                if p.position.y<500:
                    esquivas+=1
                else:
                    p.recibir_daño("peligroEscenario")
                    pista("tiempo","Espera a que corra hacia ti. ¡Salta un poco antes de que te toque!")
            if is_equal_approx(jefe.position.x,meta):
                fase=Fase.FRENO
                jefe.frame=3
                tiempo=0.55
        Fase.FRENO:
            if tiempo>0: return
            sentido=-sentido
            if esquivas<3:
                preparar(1.35)
            else:
                fase=Fase.CANSADO
                jefe.frame=4
                jefe.flip_h=sentido>0
                $Atun.scale=Vector2.ONE*56.0/$Atun.texture.get_width()
                $Atun.position=jefe.position+Vector2(sentido*98,-21)
                $Atun.show()
                pista("comida","¡Lo has conseguido! Acércate a Cicatriz y comparte el atún con E.")
        Fase.CANSADO:
            var cerca=p.position.distance_to($Atun.position)<95
            aviso.text="E   ·   Compartir atún" if cerca else "Acércate a Cicatriz"
            if cerca and Input.is_action_just_pressed("inspeccionar") and not p.panel_inventario.visible:
                fase=Fase.AMIGO
                jefe.frame=5
                $Atun.hide()
                var fx=preload("res://scenes/efectos_parque/corazones.tscn").instantiate()
                fx.position=jefe.position-Vector2(0,136)
                add_child(fx)
                pista("amigos","¡Ya confía en ti! Sube por las cornisas hasta la campana.")

func terminar():
    fase=Fase.FINAL
    Progreso.felicitacion=false
    Progreso.completar(6)
    Progreso.audio_juego.mapa(0)
    p.interactuando=true
    p.velocity=Vector2.ZERO
    p.panel_inventario.hide()
    $UI_Layer/HUD.hide()
    guia.hide()
    if ResourceLoader.exists(VIDEO):
        var stream=load(VIDEO) as VideoStream
        if stream:
            pelicula=VideoStreamPlayer.new()
            pelicula.expand=true
            pelicula.bus="Musica"
            pelicula.stream=stream
            $UI_Layer.add_child(pelicula)
            pelicula.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
            pelicula.finished.connect(volver)
            pelicula.play()
            if pelicula.is_playing(): return
            pelicula.queue_free()
    sin_video=true
    aviso.offset_top=876
    aviso.text="¡Llegaste a lo alto del campanario!\nE   ·   Volver al menú principal"

func _input(event):
    if fase!=Fase.FINAL: return
    if event.is_action_pressed("ui_cancel") or (sin_video and event.is_action_pressed("inspeccionar")):
        get_viewport().set_input_as_handled()
        volver()

# Duración del montaje final. Respaldo si Theora no emite finished.
const DURACION_FINAL := 156.0
var regresando := false

func _process(_delta):
    if fase==Fase.FINAL and is_instance_valid(pelicula) and pelicula.stream_position>=DURACION_FINAL:
        volver()

func volver():
    if regresando: return
    regresando=true
    Progreso.call_deferred("volver",false)

