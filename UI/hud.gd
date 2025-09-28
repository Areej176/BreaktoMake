extends Control

@onready var health_bar: ProgressBar = $"BottomBar/HealthBar"
@onready var lbl_health_pct: Label = $"BottomBar/TopRow/Lbl_HealthPct"
@onready var lbl_lockpicks: Label = $"SideGutters/MainRow/ResourcesPanel/ResVBox/Row_Lockpicks/Lbl_Lockpicks"
@onready var lbl_hint: Label = $"BottomBar/Lbl_InteractHint"

func set_health(pct: float) -> void:
	var v := clampf(pct, 0.0, 100.0)
	if health_bar: health_bar.value = v
	if lbl_health_pct: lbl_health_pct.text = str(int(round(v))) + "%"

func set_lockpicks(n: int) -> void:
	if lbl_lockpicks: lbl_lockpicks.text = str(n)

func show_hint(text: String, seconds: float = 1.5) -> void:
	if lbl_hint == null: return
	lbl_hint.text = text
	lbl_hint.visible = true
	if seconds > 0.0:
		var t: SceneTreeTimer = get_tree().create_timer(seconds)
		t.timeout.connect(func() -> void:
			if is_instance_valid(lbl_hint):
				lbl_hint.visible = false)

func hide_hint() -> void:
	if lbl_hint == null: return
	lbl_hint.visible = false
