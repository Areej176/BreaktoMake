extends Node2D

# ---- core state ----
var lockpicks: int = 0
var max_health: float = 100.0
var health: float = 100.0
var game_over: bool = false

# ---- sacrifice flags ----
var sac_left_hand: bool = false
var sac_right_hand: bool = false
var sac_left_leg: bool = false
var sac_right_leg: bool = false
var sac_left_eye: bool = false
var sac_right_eye: bool = false

# ---- HUD & END ----
@onready var hud: Control = $HUD/HUDRoot
@onready var end: Control = get_node_or_null("END")

# ---- buttons (update paths if yours differ) ----
@onready var btn_left_hand: Button  = $"HUD/HUDRoot/SideGutters/MainRow/BodyPanel/BodyVBox/Row_LeftHand/Btn_LeftHand"
@onready var btn_right_hand: Button = $"HUD/HUDRoot/SideGutters/MainRow/BodyPanel/BodyVBox/Row_RightHand/Btn_RightHand"
@onready var btn_left_leg: Button   = $"HUD/HUDRoot/SideGutters/MainRow/BodyPanel/BodyVBox/Row_LeftLeg/Btn_LeftLeg"
@onready var btn_right_leg: Button  = $"HUD/HUDRoot/SideGutters/MainRow/BodyPanel/BodyVBox/Row_RightLeg/Btn_RightLeg"
@onready var btn_left_eye: Button   = $"HUD/HUDRoot/SideGutters/MainRow/BodyPanel/BodyVBox/Row_LeftEye/Btn_LeftEye"
@onready var btn_right_eye: Button  = $"HUD/HUDRoot/SideGutters/MainRow/BodyPanel/BodyVBox/Row_RightEye/Btn_RightEye"

const SAC_COST: float = 16.6

func _ready() -> void:
	$PLAYER.add_to_group("player")
	_update_health_ui()
	_update_lockpicks_ui()
	btn_left_hand.pressed.connect(_on_left_hand)
	btn_right_hand.pressed.connect(_on_right_hand)
	btn_left_leg.pressed.connect(_on_left_leg)
	btn_right_leg.pressed.connect(_on_right_leg)
	btn_left_eye.pressed.connect(_on_left_eye)
	btn_right_eye.pressed.connect(_on_right_eye)
	if end != null:
		end.z_index = 100
	set_process_unhandled_input(true)

func _unhandled_input(event: InputEvent) -> void:
	var restart_pressed: bool = event.is_action_pressed("RESTART") \
		or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R)
	if restart_pressed:
		get_tree().reload_current_scene()

# ---- sacrifices ----
func _on_left_hand() -> void:
	if _spend(SAC_COST):
		sac_left_hand = true
		lockpicks += 1
		_update_lockpicks_ui()
		hud.call("show_hint", "Left hand sacrificed. +1 key", 1.6)
		btn_left_hand.disabled = true

func _on_right_hand() -> void:
	if _spend(SAC_COST):
		sac_right_hand = true
		lockpicks += 1
		_update_lockpicks_ui()
		hud.call("show_hint", "Right hand sacrificed. +1 key", 1.6)
		btn_right_hand.disabled = true

func _on_left_leg() -> void:
	if _spend(SAC_COST):
		sac_left_leg = true
		hud.call("show_hint", "Left leg sacrificed.", 1.4)
		btn_left_leg.disabled = true

func _on_right_leg() -> void:
	if _spend(SAC_COST):
		sac_right_leg = true
		hud.call("show_hint", "Right leg sacrificed.", 1.4)
		btn_right_leg.disabled = true

func _on_left_eye() -> void:
	if _spend(SAC_COST):
		sac_left_eye = true
		hud.call("show_hint", "Left eye sacrificed.", 1.4)
		btn_left_eye.disabled = true

func _on_right_eye() -> void:
	if _spend(SAC_COST):
		sac_right_eye = true
		hud.call("show_hint", "Right eye sacrificed.", 1.4)
		btn_right_eye.disabled = true

# ---- health helpers (ends game at 0) ----
func _spend(amount: float) -> bool:
	if game_over:
		return false
	health = max(0.0, health - amount)
	_update_health_ui()
	if health <= 0.0:
		hud.call("show_hint", "You died.", 0)  # persistent until END shows
		finish_game()
		return false
	return true

func _update_health_ui() -> void:
	var pct: float = clampf((health / max_health) * 100.0, 0.0, 100.0)
	hud.call("set_health", pct)

func _update_lockpicks_ui() -> void:
	hud.call("set_lockpicks", lockpicks)

# ---- queried by barriers/door ----
func has_requirement(req: String) -> bool:
	match req:
		"LEFT_HAND":  return sac_left_hand
		"RIGHT_HAND": return sac_right_hand
		"ANY_HAND":   return sac_left_hand or sac_right_hand
		"LEFT_LEG":   return sac_left_leg
		"RIGHT_LEG":  return sac_right_leg
		"ANY_LEG":    return sac_left_leg or sac_right_leg
		"LEFT_EYE":   return sac_left_eye
		"RIGHT_EYE":  return sac_right_eye
		"ANY_EYE":    return sac_left_eye or sac_right_eye
		"KEY":        return lockpicks > 0
		_:            return false

# ---- ending ----
func finish_game() -> void:
	if game_over:
		return
	game_over = true
	health = 0.0
	_update_health_ui()
	if end != null:
		end.call("show_end", "YOU GAVE EVERYTHING", "Press R to restart")
