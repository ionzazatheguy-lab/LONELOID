class_name Pickable
extends StaticBody3D

@export var bottom_offset = 0.25
@onready var shape: CollisionShape3D = $CollisionShape3D

var holder: Node3D
var can_place := false

func _ready() -> void:
	add_to_group("interactable")
	set_physics_process(false)

func interact(player):
	if player.has_meta("held"):
		
		return
	holder = player
	player.set_meta("held", self)
	player.pickup_sfx.play()
	shape.disabled = true
	reparent(player.get_node("head/hold_point"))
	position = Vector3.ZERO
	rotation = Vector3.ZERO
	can_place = false
	set_physics_process(true)
	
func _physics_process(_delta: float) -> void:
	
	if holder == null:
		return
	if holder.focus:
		holder.place_label.visible = false
		return

	var ray: RayCast3D = holder.get_node("head/pickable_raycast")
	var valid = ray.is_colliding() and ray.get_collision_normal().y > 0.7
	holder.place_label.visible = valid
	
	if not can_place:
		can_place = not Input.is_action_pressed("interact")
		return
	
	if valid and Input.is_action_just_pressed("interact"):
		place(ray.get_collision_point())
		
		
func place(point:Vector3) -> void:
	
	set_physics_process(false)
	reparent(get_tree().current_scene)
	global_rotation = Vector3(0 , global_rotation.y , 0)
	global_position = point +Vector3.UP * bottom_offset
	shape.disabled = false
	holder.remove_meta("held")
	holder.place_label.visible = false
	holder = null
