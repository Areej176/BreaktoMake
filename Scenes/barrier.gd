extends Node2D
# Solid barrier that opens with E if the requirement is met (KEY for this one)

const REQUIREMENT: String = "KEY"
const INTERACT_ACTION: String = "INTERACT"

@export var wall_width: float = 60.0
@export var trigger_size: Vector2 = Vector2(160, 220)

var sprite: Sprite2D
var wall_body: StaticBody2D
var wall_shape: CollisionShape2D
var trigger: Area2D
var trigger_shape: CollisionShape2D

var player_inside: bool = false
var opened: bool = false

func _ready() -> void:
	set_process_unhandled_input(true)
	_ensure_wall()
	_ensure_trigger()
	_update_visual()

func _unhandled_input(event: InputEvent) -> void:
	if not player_inside: return
	if event.is_action_pressed(INTERACT_ACTION):
		_try_pass()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_try_pass()

# ---- setup ----
func _ensure_wall() -> void:
	sprite = get_node_or_null("Sprite2D") as Sprite2D

	wall_body = get_node_or_null("WALL") as StaticBody2D
	if wall_body == null:
		wall_body = StaticBody2D.new()
		wall_body.name = "WALL"
		add_child(wall_body)
	wall_body.collision_layer = 1
	wall_body.collision_mask = 1

	wall_shape = _find_shape(wall_body)
	if wall_shape == null:
		wall_shape = CollisionShape2D.new()
		wall_body.add_child(wall_shape)

	var rect: RectangleShape2D = wall_shape.shape as RectangleShape2D
	if rect == null:
		rect = RectangleShape2D.new()
		wall_shape.shape = rect

	var h: float = get_viewport_rect().size.y
	if h <= 0.0: h = 720.0
	var w: float = wall_width
	if sprite and sprite.texture:
		w = max(w, float(sprite.texture.get_size().x))
	rect.size = Vector2(max(12.0, w), h)

	wall_shape.disabled = false  # solid until opened

func _ensure_trigger() -> void:
	trigger = get_node_or_null("TRIGGER") as Area2D
	if trigger == null:
		trigger = Area2D.new()
		trigger.name = "TRIGGER"
		add_child(trigger)

	trigger.collision_layer = 1
	trigger.collision_mask = 1
	trigger.monitoring = true
	trigger.monitorable = true

	trigger_shape = _find_shape(trigger)
	if trigger_shape == null:
		trigger_shape = CollisionShape2D.new()
		trigger.add_child(trigger_shape)

	var r: RectangleShape2D = trigger_shape.shape as RectangleShape2D
	if r == null:
		r = RectangleShape2D.new()
		trigger_shape.shape = r
	r.size = trigger_size

	if not trigger.body_entered.is_connected(_on_trigger_body_entered):
		trigger.body_entered.connect(_on_trigger_body_entered)
	if not trigger.body_exited.is_connected(_on_trigger_body_exited):
		trigger.body_exited.connect(_on_trigger_body_exited)

# ---- logic ----
func _try_pass() -> void:
	var main: Node = get_tree().current_scene
	var hud: Node = null
	if main != null:
		var hv: Variant = main.get("hud")
		if typeof(hv) != TYPE_NIL: hud = hv as Node
		if hud == null: hud = main.get_node_or_null("HUD/HUDRoot") as Node

	if opened:
		if hud != null: hud.call("show_hint", "Path is clear.", 1.2)
		return

	var ok: bool = false
	if main != null and main.has_method("has_requirement"):
		ok = bool(main.call("has_requirement", REQUIREMENT))

	if ok:
		opened = true
		wall_shape.disabled = true
		_update_visual()
		if hud != null: hud.call("show_hint", "Unlocked. Proceed.", 1.6)
	else:
		if hud != null: hud.call("show_hint", "Need: Key (sacrifice a hand for +1)  Press E", 2.0)

# ---- ui/visuals ----
func _update_visual() -> void:
	var s: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D
	if s != null:
		s.modulate = Color(0.2, 0.55, 0.25) if opened else Color(0.5, 0.2, 0.2)

func _on_trigger_body_entered(body: Node) -> void:
	if _is_player(body):
		player_inside = true
		var main: Node = get_tree().current_scene
		var hud: Node = null
		if main != null:
			var hv: Variant = main.get("hud")
			if typeof(hv) != TYPE_NIL: hud = hv as Node
			if hud == null: hud = main.get_node_or_null("HUD/HUDRoot") as Node
		if hud != null:
			var msg: String = "Press E to pass" if opened else "Need: Key (sacrifice a hand for +1)  Press E"
			hud.call("show_hint", msg, 1.5)

func _on_trigger_body_exited(body: Node) -> void:
	if _is_player(body):
		player_inside = false
		var main: Node = get_tree().current_scene
		var hud: Node = null
		if main != null:
			var hv: Variant = main.get("hud")
			if typeof(hv) != TYPE_NIL: hud = hv as Node
			if hud == null: hud = main.get_node_or_null("HUD/HUDRoot") as Node
		if hud != null:
			hud.call("hide_hint")

# ---- helpers ----
func _is_player(b: Node) -> bool:
	if b == null: return false
	if b.name == "PLAYER": return true
	if b.is_in_group("player"): return true
	return b is CharacterBody2D

func _find_shape(p: Node) -> CollisionShape2D:
	var cs: CollisionShape2D = p.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs != null: return cs
	for c: Node in p.get_children():
		if c is CollisionShape2D: return c as CollisionShape2D
	return null
