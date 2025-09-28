extends Node2D

@export var locked: bool = true

@onready var wall_shape: CollisionShape2D = $"WALL/CollisionShape2D"
@onready var sprite: Sprite2D             = $Sprite2D
@onready var trigger: Area2D              = $"TRIGGER"

var player_inside: bool = false
var INTERACT_ACTION: String = "interact"  # will fallback to "INTERACT" if needed

func _ready() -> void:
	# Hide any old in-world label
	if has_node("PROMPT"):
		$"PROMPT".visible = false

	# Pick the action name that exists
	if not InputMap.has_action(INTERACT_ACTION) and InputMap.has_action("INTERACT"):
		INTERACT_ACTION = "INTERACT"

	# Ensure we receive input and process
	set_process(true)
	set_process_unhandled_input(true)

	# Trigger signals
	trigger.body_entered.connect(_on_trigger_body_entered)
	trigger.body_exited.connect(_on_trigger_body_exited)

	_update_visual()

func _process(_delta: float) -> void:
	# Polling path (works regardless of UI focus)
	if player_inside and Input.is_action_just_pressed(INTERACT_ACTION):
		_try_open()

func _unhandled_input(event: InputEvent) -> void:
	# Event path (works if UI didn't consume it)
	if player_inside and event.is_action_pressed(INTERACT_ACTION):
		_try_open()

func _try_open() -> void:
	var main: Node = get_tree().current_scene
	if main == null:
		return

	var hud: Node = null
	if main != null:
		hud = main.get("hud") as Node

	# Already unlocked
	if not locked:
		if hud != null:
			hud.call("show_hint", "Opened", 1.5)
		return

	# Read/modify lockpicks safely
	var lp_val: Variant = main.get("lockpicks")
	var lp: int = 0
	if typeof(lp_val) == TYPE_INT:
		lp = int(lp_val)

	if lp > 0:
		lp -= 1
		main.set("lockpicks", lp)
		if hud != null:
			hud.call("set_lockpicks", lp)
		locked = false
		_update_visual()
		if hud != null:
			hud.call("show_hint", "Unlocked", 1.5)
	else:
		if hud != null:
			hud.call("show_hint", "Locked. Need lockpick", 2.0)

func _update_visual() -> void:
	wall_shape.disabled = not locked
	sprite.modulate = Color(0.4, 0.25, 0.15) if locked else Color(0.2, 0.55, 0.25)

func _on_trigger_body_entered(body: Node) -> void:
	if body.name == "PLAYER" or body.is_in_group("player"):
		player_inside = true
		var main: Node = get_tree().current_scene
		var hud: Node = null
		if main != null:
			hud = main.get("hud") as Node
		if hud != null:
			var msg: String = "Locked. Press E" if locked else "Open. Press E"
			hud.call("show_hint", msg, 1.5)

func _on_trigger_body_exited(body: Node) -> void:
	if body.name == "PLAYER" or body.is_in_group("player"):
		player_inside = false
		var main: Node = get_tree().current_scene
		var hud: Node = null
		if main != null:
			hud = main.get("hud") as Node
		if hud != null:
			hud.call("hide_hint")
