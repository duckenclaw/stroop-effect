class_name AchievementToast
extends PanelContainer
## Announces new achievements one after another: in the bottom corner during a run, away from the
## color word, and in the top corner everywhere else, away from the buttons.

const FADE_TIME := 0.2
const SHOW_TIME := 3.0

@onready var _name_label: Label = $Rows/Name
@onready var _text_label: Label = $Rows/Text
@onready var _sound: AudioStreamPlayer = $Sound

func _ready() -> void:
	visible = false
	Achievements.unlocked.connect(_on_unlocked)
	_show_next()

## A small screen has no room to explain it during a run; the menu lists what each one was for.
func place(in_run: bool, compact: bool) -> void:
	size_flags_vertical = Control.SIZE_SHRINK_END if in_run else Control.SIZE_SHRINK_BEGIN
	_text_label.visible = not (in_run and compact)

func _on_unlocked(_id: String) -> void:
	if not visible:
		_show_next()

func _show_next() -> void:
	var id := Achievements.take_news()
	visible = id != ""
	if not visible:
		return
	_name_label.text = Achievements.LIST[id].name
	_text_label.text = Achievements.LIST[id].text
	_sound.play()
	modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, FADE_TIME)
	tween.tween_interval(SHOW_TIME)
	tween.tween_property(self, "modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(_show_next)
