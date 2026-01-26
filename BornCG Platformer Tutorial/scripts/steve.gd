extends CharacterBody3D

@onready var animation_player = $AnimationPlayer
@onready var camera_controller = $Camera_Controller
@onready var armature = $Armature
@onready var ray_cast_3d = $RayCast3D

const SPEED = 7
const JUMP_VELOCITY = 12

var xform : Transform3D


func _physics_process(delta: float) -> void:
	
	# Get the input direction and handle the movement/deceleration.
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	# Play Robot Animations:
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		animation_player.play("jump")
	elif is_on_floor() and input_dir != Vector2.ZERO:
		animation_player.play("run")
	elif is_on_floor() and input_dir == Vector2.ZERO:
		animation_player.play("idle")
	
	# Rotate the camera left and right
	if Input.is_action_just_pressed("cam_left"):
		camera_controller.rotate_y(deg_to_rad(-30))
	if Input.is_action_just_pressed("cam_right"):
		camera_controller.rotate_y(deg_to_rad(30))
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	# New Vector3 direction, taking into account the user arrow inputs and the camera rotation
	var direction = (camera_controller.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	# Rotate the character mesh so oriented towards the direction moving in relation to the camera
	if input_dir != Vector2(0,0):
		armature.rotation_degrees.y = camera_controller.rotation_degrees.y - rad_to_deg(input_dir.angle()) + 90
	
	# Rotate the character to align with the floor
	if is_on_floor():
		align_with_floor(ray_cast_3d.get_collision_normal())
		global_transform = global_transform.interpolate_with(xform, 0.3)
	elif not is_on_floor():
		align_with_floor(Vector3.UP)
		global_transform = global_transform.interpolate_with(xform, 0.3)
		
	# Update the velocity and move the character
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	
	move_and_slide()
	
	# Make Camera Controller match the position of player
	camera_controller.position = lerp(camera_controller.position, position, 0.08)
	


func align_with_floor(floor_normal):
	xform = global_transform
	xform.basis.y = floor_normal
	xform.basis.x = -xform.basis.z.cross(floor_normal)
	xform.basis = xform.basis.orthonormalized()
	


func _on_fall_zone_body_entered(body: Node3D) -> void:
	get_tree().change_scene_to_file("res://levels/level_1.tscn")
	


func bounce():
	velocity.y = JUMP_VELOCITY * 0.7
