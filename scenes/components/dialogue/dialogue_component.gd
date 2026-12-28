class_name DialogueComponent
extends Node

enum Trigger { ON_ENTER, ON_BUTTON, MANUAL }

@export var trigger: Trigger = Trigger.ON_BUTTON
@export var area: Node  
@export var lines: Array[DialogueLine]

var player_inside := false

func _ready() -> void:
	if area:
		
		area.body_entered.connect(_on_enter)
		area.body_exited.connect(_on_exit)

func start() -> void:
	
	DialogueBox.start(lines)




func _on_enter(body:Node) -> void:
	
	if body.is_in_group("player"):
		player_inside = true
		
		if trigger == Trigger.ON_ENTER:
			start()

func _on_exit(body: Node) -> void:
	if body.is_in_group("player"):
		player_inside = false

func _unhandled_input(event: InputEvent) -> void:
	if trigger != Trigger.ON_BUTTON or DialogueBox.is_active():
		
		return
		
		
	if event.is_action_pressed("interact" ) and (player_inside or not area ):
		
		
		get_viewport().set_input_as_handled()
		start()
