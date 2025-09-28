extends Node2D

@onready var spr: Sprite2D = $Sprite2D

func _ready() -> void:
	if spr == null or spr.texture == null:
		return
	_fit_to_screen()
	var vp: Viewport = get_viewport()
	if vp != null:
		vp.size_changed.connect(_fit_to_screen)

func _fit_to_screen() -> void:
	var vp_size: Vector2 = get_viewport_rect().size
	var tex_size: Vector2 = spr.texture.get_size()
	if tex_size.x == 0.0 or tex_size.y == 0.0:
		return
	var sx: float = vp_size.x / tex_size.x
	var sy: float = vp_size.y / tex_size.y
	var k:  float = (sx if sx > sy else sy)   # cover screen
	spr.scale = Vector2(k, k)
	spr.position = vp_size * 0.5
	spr.z_index = -100                        # always behind world & HUD
