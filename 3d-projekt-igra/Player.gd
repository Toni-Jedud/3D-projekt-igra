extends CharacterBody3D

@export var walk_speed := 6.0
@export var sprint_speed := 9.0
@export var crouch_speed := 3.0
@export var jump_velocity := 6.0
@export var mouse_sensitivity := 0.003
@export var rotation_speed := 12.0

const STAND_HEIGHT := 2.0
const CROUCH_HEIGHT := 1.0
const STAND_SIGHT := 1.6
const CROUCH_SIGHT := 0.9
const STAND_PIVOT := 1.5
const CROUCH_PIVOT := 0.95
const STAND_LAMP := 1.4
const CROUCH_LAMP := 0.85
const CROUCH_LERP := 12.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var body: Node3D = $Body
@onready var mesh: MeshInstance3D = $Body/Mesh
@onready var flashlight: SpotLight3D = $Body/Flashlight
@onready var sight: Node3D = $SightPoint
@onready var collision: CollisionShape3D = $CollisionShape3D

var _capsule: CapsuleShape3D
var _capmesh: CapsuleMesh
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _cur_height := STAND_HEIGHT


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE   
	up_direction = Vector3.UP
	motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_capsule = collision.shape
	_capmesh = mesh.mesh
	flashlight.rotation_degrees.x = -10.0
	flashlight.visible = false                 
	camera_pivot.rotation.y = PI                
	_apply_height(STAND_HEIGHT)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		camera_pivot.rotate_y(-event.relative.x * mouse_sensitivity)
		camera_pivot.rotation.x -= event.relative.y * mouse_sensitivity
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-60), deg_to_rad(50))
	if event.is_action_pressed("toggle_flashlight"):
		flashlight.visible = not flashlight.visible


func _physics_process(delta: float) -> void:
	var crouching := Input.is_action_pressed("crouch")
	var target_h := CROUCH_HEIGHT if crouching else STAND_HEIGHT
	_cur_height = lerp(_cur_height, target_h, CROUCH_LERP * delta)
	_apply_height(_cur_height)

	if not is_on_floor():
		velocity.y -= gravity * delta
	if Input.is_action_just_pressed("jump") and is_on_floor() and not crouching:
		velocity.y = jump_velocity

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3.ZERO
	if input_dir != Vector2.ZERO:
		var cam_basis := camera_pivot.global_transform.basis
		var forward := -cam_basis.z
		forward.y = 0.0
		forward = forward.normalized()
		var right := cam_basis.x
		right.y = 0.0
		right = right.normalized()
		direction = (right * input_dir.x - forward * input_dir.y).normalized()

	var spd := crouch_speed if crouching else (sprint_speed if Input.is_action_pressed("sprint") else walk_speed)

	if direction != Vector3.ZERO:
		velocity.x = direction.x * spd
		velocity.z = direction.z * spd
		var target_angle := atan2(-direction.x, -direction.z)
		body.rotation.y = lerp_angle(body.rotation.y, target_angle, rotation_speed * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, spd)
		velocity.z = move_toward(velocity.z, 0.0, spd)

	move_and_slide()


func _apply_height(h: float) -> void:
	_capsule.height = h
	collision.position.y = h / 2.0
	_capmesh.height = h
	mesh.position.y = h / 2.0
	var t := (h - CROUCH_HEIGHT) / (STAND_HEIGHT - CROUCH_HEIGHT)
	sight.position.y = lerp(CROUCH_SIGHT, STAND_SIGHT, t)
	camera_pivot.position.y = lerp(CROUCH_PIVOT, STAND_PIVOT, t)
	flashlight.position.y = lerp(CROUCH_LAMP, STAND_LAMP, t)
