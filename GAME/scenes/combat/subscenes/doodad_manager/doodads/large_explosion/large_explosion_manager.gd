extends Node

const LARGE_EXPLOSION = preload("uid://d4igrq250jujn")


var __pool: Array[LargeExplosion] = []


func _ready() -> void:
	SignalManager.on_make_large_explosion.connect(_on_make_large_explosion)
	for i: int in 5:
		generate_new()


func generate_new() -> LargeExplosion:
	var e: LargeExplosion = LARGE_EXPLOSION.instantiate()
	self.add_child(e)
	__pool.append(e)
	return e


func _on_make_large_explosion(loc: Vector2, my_color: Statics.COLORS) -> void:
	var large_exp: LargeExplosion
	for le: LargeExplosion in __pool:
		if !le.active:
			le.active = true
			large_exp = le
			break
	if !large_exp:
		large_exp = generate_new()
	
	large_exp.explode(loc, my_color)
