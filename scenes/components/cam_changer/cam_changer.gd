class_name CamChanger
extends Area3D

@export var marker: Marker3D
@export var can_look := false  


func interact(player):
	print("interacted")
	player.focus_camera(marker , can_look)
	
