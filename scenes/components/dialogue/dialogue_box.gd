extends CanvasLayer

signal started
signal finished


@onready var _name: Label = $Panel/VBoxContainer/name_label
@onready var _text: Label = $Panel/VBoxContainer/text_label
@onready var _voice: AudioStreamPlayer = $voice

var _lines: Array[DialogueLine] = []
var _index := 0
var _tween: Tween

func _ready() -> void:
	#layer = 10
	#add_child(_voice)
#
	#var panel := PanelContainer.new()
	#add_child(panel)
	#panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	#panel.offset_left = 20
	#panel.offset_right = -20
	#panel.offset_top = -160
	#panel.offset_bottom = -20
#
	#var box := VBoxContainer.new()
	#panel.add_child(box)
	#_name = Label.new()
	#box.add_child(_name)
	#_text = Label.new()
	#_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	#box.add_child(_text)

	hide()

func is_active() -> bool:
	return visible

func start(lines: Array[DialogueLine]) -> void:
	if is_active() or lines.is_empty():
		return
	_lines = lines
	_index = 0
	show()
	started.emit()
	_show_line()

func _show_line() -> void:
	var line := _lines[_index]
	_name.text = line.speaker
	_text.text = line.text
	_text.visible_ratio = 0.0
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_text, "visible_ratio", 1.0, line.text.length() / line.chars_per_second)
	if line.voice:
		
		_voice.say(line.voice)

func _unhandled_input(event: InputEvent) -> void:
	if not is_active() or not event.is_action_pressed("interact"):
		return
	get_viewport().set_input_as_handled()

	if _tween.is_running():
		_tween.kill()
		_text.visible_ratio = 1.0
		return

	_index += 1
	if _index < _lines.size():
		_show_line()
	else:
		_voice.stop()
		hide()
		finished.emit()
