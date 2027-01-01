extends Node2D


func _ready() -> void:
	SignalManager.on_new_game_started.emit()
