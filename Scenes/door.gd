# res://scenes/door.gd
extends Node2D
# Ends the game when the door unlocks (press E) and/or when you walk out of the open door.

@export var locked: bool = true
@export var use_key: bool = true
@export var keys_needed: int = 1
@export var closed_color: Color = Color(0.55, 0.25, 0.20)   # reddish/brown
@export var open_color: Color   = Color(0.20, 0.70, 0.35)   # green when unlocked

# Ending behavior toggles
@export var end_on_unlock: bool = true   # show END immediately after a successful E unlock
@export var end_on_exit: bool   = true   # also end when leaving the trigger if door is open

const INTERACT_ACTION: String = "INTERACT"

var sprite: Sprite2D
var wall_shape: CollisionShape2D
var trigger: Area2D
var player_inside: bool = false

func _ready() -> void:
	set_process_unhandled_input(true)

	# Get children (ok if any are null; we guard below)
	sprite = get_node_or_null("Sprite2D") as Sprite2D
	wall_shape = get_node_or_null("WALL/CollisionShape2D") as CollisionShape2D
	trigger = get_node_or_null("TRIGGER") as Area2D

	# Configure trigger
	if trigger != null:
		trigger.monitoring = true
		trigger.monitorable = true
		trigger.collision_layer = 1
		trigger.collision_mask  = 1
		if not trigger.body_entered.is_connected(_on_trigger_body_entered):
			trigger.body_entered.connect(_on_trigger_body_entered)
		if not trigger.body_exited.is_connected(_on_trigger_body_exited):
			trigger.body_exited.connect(_on_trigger_body_exited)

	# Solid while locked; pass-through when open
	_set_wall_enabled(locked)
	_update_visual()

func _unhandled_input(event: InputEvent) -> void:
	if not player_inside:
		return
	var press_interact: bool = event.is_action_pressed(INTERACT_ACTION) \
		or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E)
	if press_interact:
		_try_open()

func _try_open() -> void:
	# Already open?
	if not locked:
		_show_hint("Door is open.", 1.2)
		if end_on_unlock:
			_call_finish_game()
		return

	var can_open: bool = true
	var main: Node = get_tree().current_scene

	# Check keys
	if use_key:
		var keys: int = 0
		if main != null:
			var v: Variant = main.get("lockpicks")
			if typeof(v) != TYPE_NIL:
				keys = int(v)
		if keys < keys_needed:
			can_open = false
			_show_hint("Need key ×" + str(keys_needed), 1.8)
		else:
			# consume keys and refresh HUD
			if main != null:
				main.set("lockpicks", keys - keys_needed)
				if main.has_method("_update_lockpicks_ui"):
					main.call("_update_lockpicks_ui")
				else:
					var hud_v: Variant = main.get("hud")
					if typeof(hud_v) != TYPE_NIL:
						(hud_v as Node).call("set_lockpicks", keys - keys_needed)

	if not can_open:
		return

	# OPEN the door now
	locked = false
	_set_wall_enabled(false)
	_update_visual()
	_show_hint("Unlocked. Go!", 1.6)

	# End immediately on unlock (configurable)
	if end_on_unlock:
		_call_finish_game()

func _on_trigger_body_entered(body: Node) -> void:
	if _is_player(body):
		player_inside = true
		var msg: String = "Locked. Press E"
		if use_key:
			msg = "Locked. Need key ×" + str(keys_needed) + ". Press E"
		if not locked:
			msg = "Open. Press E"
		_show_hint(msg, 1.5)

func _on_trigger_body_exited(body: Node) -> void:
	if _is_player(body):
		player_inside = false
		_hide_hint()
		# Backup: end when leaving the area if the door is open (configurable)
		if end_on_exit and not locked:
			_call_finish_game()

func _is_player(b: Node) -> bool:
	if b == null: return false
	if b.name == "PLAYER": return true
	if b.is_in_group("player"): return true
	return b is CharacterBody2D

func _set_wall_enabled(enabled: bool) -> void:
	if wall_shape != null:
		# enabled=true => solid; false => pass-through
		wall_shape.disabled = not enabled
		var body: Node = wall_shape.get_parent()
		if body is CollisionObject2D:
			(body as CollisionObject2D).collision_layer = 1
			(body as CollisionObject2D).collision_mask  = 1

func _update_visual() -> void:
	if sprite != null:
		sprite.modulate = open_color if not locked else closed_color

func _show_hint(text: String, seconds: float = 1.5) -> void:
	var main: Node = get_tree().current_scene
	if main == null: return
	var hud_v: Variant = main.get("hud")
	if typeof(hud_v) == TYPE_NIL: return
	(hud_v as Node).call("show_hint", text, seconds)

func _hide_hint() -> void:
	var main: Node = get_tree().current_scene
	if main == null: return
	var hud_v: Variant = main.get("hud")
	if typeof(hud_v) == TYPE_NIL: return
	(hud_v as Node).call("hide_hint")

func _call_finish_game() -> void:
	var main: Node = get_tree().current_scene
	if main != null and main.has_method("finish_game"):
		# deferred avoids ending inside input event stack
		main.call_deferred("finish_game")
