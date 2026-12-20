extends Node

const FLOATING_COMBAT_TEXT = preload("uid://deq8p8hky0cat")


var __pool: Array[FloatingCombatText] = []


func _ready() -> void:
	SignalManager.do_make_floating_combat_text.connect(_do_make_floating_combat_text)
	for i: int in 5:
		generate_new()


func generate_new() -> FloatingCombatText:
	var fct: FloatingCombatText = FLOATING_COMBAT_TEXT.instantiate()
	self.add_child(fct)
	__pool.append(fct)
	return fct


func _do_make_floating_combat_text(loc: Vector2, my_text: String, my_color: Statics.COLORS) -> void:
	var floating_text: FloatingCombatText
	for fct: FloatingCombatText in __pool:
		if !fct.active:
			fct.active = true
			floating_text = fct
			break
	if !floating_text:
		floating_text = generate_new()
	
	floating_text.show_label(loc, my_text, my_color)
