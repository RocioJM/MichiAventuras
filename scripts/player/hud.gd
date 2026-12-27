extends Control

@onready var vida_progress_bar = $MarginContainer/HBoxContainer/BarrasHueco/VidaProgressBar
@onready var energia_progress_bar = $MarginContainer/HBoxContainer/BarrasHueco/EnergiaProgressBar


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func actualizar_barra_energia(valor: float):
	energia_progress_bar.value = valor


func _on_player_energia_cambiada(valor):
	actualizar_barra_energia(valor)

func actualizar_barra_vida(valor: float):
	vida_progress_bar.value = valor


func _on_player_vida_cambiada(valor):
	actualizar_barra_vida(valor)
