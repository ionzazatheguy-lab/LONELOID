extends StaticBody3D

@export var shader_layer:CanvasLayer
@export var computer_layer:CanvasLayer
@export var player:CharacterBody3D



func _ready() -> void:

	player.left_computer.connect(_on_left_computer)
	player.entered_computer.connect(_on_entered_computer)
	


func _on_left_computer() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	shader_layer.visible = true
	computer_layer.visible = false

func _on_entered_computer():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	shader_layer.visible = false
	computer_layer.visible = true
