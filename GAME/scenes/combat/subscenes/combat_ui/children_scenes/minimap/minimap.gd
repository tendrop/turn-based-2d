extends PanelContainer

func _ready() -> void:
	SignalManager.on_add_minimap_marker.connect(_on_add_minimap_marker)
	#SignalManager.on_force_remove_minimap_marker.connect(_on_remove_minimap_marker)


func _on_add_minimap_marker() -> void:
	pass


func _on_remove_minimap_marker() -> void:
	pass
