extends Control

@export var min_size := Vector2(200, 150)

@onready var close_button: NinePatchRect = $header2/close_button

@onready var header_2: NinePatchRect = $header2
@onready var resize_handle: Control = $resize_handle


var dragging := false
var resizing := false
var grab_offset := Vector2.ZERO

func _ready():
	header_2.gui_input.connect(_on_header_input)
	resize_handle.gui_input.connect(_on_resize_input)
	close_button.gui_input.connect(_on_close_input)
func _on_header_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = event.pressed

	elif event is InputEventMouseMotion and dragging:
		position += event.relative
		position = position.clamp(Vector2.ZERO , get_viewport_rect().size- size)   # NEW
func _on_resize_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		resizing = event.pressed
		grab_offset = size - get_local_mouse_position()
	elif event is InputEventMouseMotion and resizing:
		size = (get_local_mouse_position() + grab_offset).max(min_size)


func _on_close_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		queue_free()
	
