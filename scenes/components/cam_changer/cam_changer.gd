class_name CamChanger
extends Area3D

signal cam_interacted(player)

@export var marker: Marker3D
@export var can_look := false  

func _ready() -> void:
	add_to_group("no_place")
	add_to_group("interactable")

func interact(player):
	print("interacted")
	player.focus_camera(marker , can_look)
	cam_interacted.emit(player)
