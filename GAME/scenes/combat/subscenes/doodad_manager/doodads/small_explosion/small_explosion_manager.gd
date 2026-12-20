extends Node

const SMALL_EXPLOSION = preload("uid://dijg824voq240")

var __pool: Array[SmallExplosion] = []


func _ready() -> void:
	SignalManager.do_make_small_explosion.connect(_do_make_small_explosion)
	for i: int in 5:
		generate_new()


func generate_new() -> SmallExplosion:
	var e: SmallExplosion = SMALL_EXPLOSION.instantiate()
	#e.on_explosion_finished.connect(_on_explosion_finished)
	self.add_child(e)
	__pool.append(e)
	return e


func _do_make_small_explosion(loc: Vector2, my_color: Statics.COLORS) -> void:
	var small_exp: SmallExplosion
	for s: SmallExplosion in __pool:
		if !s.active:
			s.active = true
			small_exp = s
			break
	if !small_exp:
		small_exp = generate_new()
	
	small_exp.explode(loc, my_color)
