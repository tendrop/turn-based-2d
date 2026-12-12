extends CanvasLayer
class_name CombatUi

var __current_selected: Node2D

func _ready() -> void:
	SignalManager.on_object_selected.connect(_on_object_selected)
	SignalManager.on_object_selection_cleared.connect(_on_object_selection_cleared)
	SignalManager.on_start_enemy_turn.connect(_on_start_enemy_turn)
	SignalManager.on_end_enemy_turn.connect(_on_end_enemy_turn)


func _on_object_selected(n: Node2D) -> void:
	if n is Mob or n is Actor:
		%SelectedName.text = n.display_name
		%SelectedIntegrity.text = "%d/%d" % [n.current_health, n.max_health]
		if is_instance_valid(__current_selected):
			__current_selected.on_health_changed.disconnect(_on_selection_health_changed)
		n.on_health_changed.connect(_on_selection_health_changed)
		__current_selected = n
		%SelectionInfoContainer.visible = true
	else:
		%SelectionInfoContainer.visible = false


func _on_object_selection_cleared() -> void:
	%SelectionInfoContainer.visible = false


func _on_start_enemy_turn(_number_of_actions: int) -> void:
	%TurnBanner.text = "OPPOSITION RESPONSE"
	%TurnBanner.self_modulate = Statics.ColorDict[Statics.COLORS.RED]
	%TurnBanner.visible = true
	RenderingServer.set_default_clear_color(Color("#0f0000"))
	%TurnBannerTimer.start()


func _on_end_enemy_turn() -> void:
	%TurnBanner.text = "CONTROL RESTORED"
	%TurnBanner.self_modulate = Color.WHITE
	%TurnBanner.visible = true
	RenderingServer.set_default_clear_color(Color("#000000"))
	%TurnBannerTimer.start()


func _on_turn_banner_timer_timeout() -> void:
	%TurnBanner.visible = false
	

func _on_selection_health_changed(n: Node2D, current_health: int, max_health: int) -> void:
	%SelectedIntegrity.text = "%d/%d" % [n.current_health, n.max_health]
