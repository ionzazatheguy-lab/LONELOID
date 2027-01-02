extends CharacterBody3D

signal left_computer
signal entered_computer

@onready var head = $head
@onready var standin_collision = $standin_Collision


@onready var interactable_raycast: RayCast3D = $head/interactable_raycast
@onready var interact_label: Label = $UI/interact_label
@onready var place_label: Label = $UI/place_label
@onready var pickup_sfx: AudioStreamPlayer3D = $pickup_sfx


@onready var camera_3d = $head/Camera3D
#@onready var cooldown_timer: Timer = $timers/cooldown_timer

var focus = false
var focus_can_look = false
var cam_home: Transform3D
var cam_tween : Tween
@export var tween_duration = 0.5

@export var current_speed = 3.75
var can_sprint:bool = true


@export var direction = Vector3.ZERO
@export var current_jump_velocity = 6
@export var recoil_force = 20.0
@export var gravity = 15.0
@export var head_clamp = 70

@export var walking_speed = 3.75
#@export var sprinting_speed = 8.0
#@export var crouching_speed = 3.0
@export var mouse_sensi = 0.25
@export var lerp_a = 10.0
#@export var crouch_depth = -0.5
#@export var normal_jump = 7
#@export var sprint_jumping = 8.5

func _ready():
	place_label.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if interact_label.visible == true:
		interact_label.visible =  false
		
func _input(event):
	if not focus:
		camera_movement(event)
		return
	if cam_tween.is_running():
		return
	if event.is_action_pressed("interact"):
		exit_camera_focus()
	elif focus_can_look and event is InputEventMouseMotion:
		camera_3d.rotation.y -= deg_to_rad(event.relative.x * mouse_sensi)
		camera_3d.rotation.x -= deg_to_rad(event.relative.y * mouse_sensi)
		camera_3d.rotation.x = clamp(camera_3d.rotation.x ,  deg_to_rad(-head_clamp) , deg_to_rad(head_clamp))
	


func _physics_process(delta):
	
	if focus:
		return
	
	apply_gravity(delta)
	walking(delta)
	#crouchingANDsprinting(delta)
	interaction()
	#Jumping()
	

	move_and_slide()

	
func apply_gravity(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta
		
		
func walking(delta):
	var input_dir = Input.get_vector("left", "right", "forward", "backward")
	direction = lerp(direction , transform.basis * Vector3(input_dir.x, 0, input_dir.y).normalized(),delta*lerp_a)
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

#func Jumping():
	#if Input.is_action_just_pressed("jump") and is_on_floor():
		#velocity.y = current_jump_velocity
		##if current_jump_velocity == sprint_jumping:
			##print("sprint jumped")

#func crouching_and_sprinting(delta):
#	if Input.is_action_pressed("crouch"):
#		crouching_collision.disabled = false
#		standin_collision.disabled = true
#		current_speed = crouching_speed
#		head.position.y = lerp(head.position.y , 1.8+crouch_depth , delta *lerp_a)
#	elif not crouch_raycast.is_colliding():
#		crouching_collision.disabled = true
#		standin_collision.disabled = false
#		head.position.y = lerp(head.position.y , 1.8 , delta*lerp_a)
#		if Input.is_action_pressed("sprint") and can_sprint == true:
#			current_speed = sprinting_speed
#			if sprint_timer.is_stopped():
#				sprint_timer.start()
#				print("timer started")
#			#if Input.is_action_just_pressed("jump"):
#				#current_jump_velocity = sprint_jumping
#			#else:
#				#current_jump_velocity = normal_jump
#		else:
#			current_speed = walking_speed
	
func camera_movement(event):
	if event.is_action_pressed("ui_cancel"):  # Escape
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE 
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion:
		rotate_y(deg_to_rad(-event.relative.x * mouse_sensi))
		head.rotate_x(deg_to_rad(-event.relative.y * mouse_sensi))
		head.rotation.x = clamp(head.rotation.x ,deg_to_rad(-head_clamp),deg_to_rad(head_clamp))


func focus_camera(marker:Marker3D , can_look = true):
	focus = true
	focus_can_look = can_look
	interact_label.visible = false
	
	if has_meta("held"):
		get_meta("held").visible = false

	
	cam_home = camera_3d.transform   
	camera_3d.top_level = true        
	cam_tween = create_tween()
	cam_tween.tween_property(camera_3d, "global_transform", marker.global_transform, tween_duration)
	await cam_tween.finished
	entered_computer.emit()
	
func exit_camera_focus():
	left_computer.emit()
	cam_tween = create_tween()
	cam_tween.tween_property(camera_3d , "global_transform" , head.global_transform * cam_home , tween_duration)
	await cam_tween.finished
	
	camera_3d.top_level = false      
	camera_3d.transform = cam_home
	focus = false
	if has_meta("held"):
		get_meta("held").visible = true
	
	
	
func interaction():
	#if Input.is_action_just_pressed("interact"):
	#	print("looking at: ", interactable_raycast.get_collider(), " | holding: ", get_meta("held", null))
	
	var obj = interactable_raycast.get_collider()
	var can_interact = obj != null and obj.is_in_group("interactable")
	
	interact_label.visible = can_interact
	if can_interact and Input.is_action_just_pressed("interact") and obj.has_method("interact"):
		obj.interact(self)
	
	
		#if interact_label.visible == true:
		#	interact_label.visible = false
