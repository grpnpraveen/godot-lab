extends CharacterBody3D

@onready var camera_mount = $camera_mount

const SPEED = 0.8
const JUMP_VELOCITY = 4.5
@onready var animation_player: AnimationPlayer = $visuals/dummyplayer/AnimationPlayer
@export var mouse_horizontal_factor = 0.5; 
@export var mouse_vertical_factor = 0.3; 

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(deg_to_rad(-event.relative.x * mouse_horizontal_factor))
		camera_mount.rotate_x(deg_to_rad(-event.relative.y * mouse_vertical_factor))
		
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		if animation_player.current_animation != "locomotion/walking":
			animation_player.play("locomotion/walking")
			#animation_player.play("locomotion/crawling")
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		if animation_player.current_animation != "idle":
			animation_player.play("idle")
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
