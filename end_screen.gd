extends Control

@onready var title: Label = $VBox/Title
@onready var subtitle: Label = $VBox/Subtitle

func _ready() -> void:
	visible = false
	set_process_unhandled_input(true)

func show_end(title_text: String = "YOU GAVE EVERYTHING",
			  subtitle_text: String = "Press R to restart") -> void:
	if title:    title.text = title_text
	if subtitle: subtitle.text = subtitle_text
	visible = true

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("RESTART"):
		get_tree().reload_current_scene()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		get_tree().reload_current_scene()
