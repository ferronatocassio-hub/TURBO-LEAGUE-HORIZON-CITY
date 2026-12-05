extends CharacterBody3D
## Arcade car controller. Keyboard on PC; HUD touch controls on Android.
class_name TLHVehicle

var power_multiplier := 1.0
var grip_multiplier := 1.0
var boost_multiplier := 1.0
var speed := 0.0
var boost_energy := 100.0
var jump_velocity := 10.0
var gravity := 24.0
var steer_value := 0.0
var throttle_value := 0.0
var brake_value := 0.0
var boost_value := false
var jump_requested := false
var camera: Camera3D
var body_visual: Node3D
var hud_ref: Node

func _ready() -> void:
    floor_snap_length = 0.4
    safe_margin = 0.08
    _build_car_visual()

func setup_camera(owner_node: Node) -> void:
    var cam_pivot := Node3D.new()
    cam_pivot.name = "FollowCameraPivot"
    owner_node.add_child(cam_pivot)
    cam_pivot.top_level = true
    camera = Camera3D.new()
    camera.name = "ChaseCamera"
    camera.current = true
    camera.fov = 78.0
    cam_pivot.add_child(camera)
    cam_pivot.position = Vector3(0, 5.2, 12.5)
    cam_pivot.rotation_degrees = Vector3(-15, 180, 0)
    # A small helper updates the camera transform from the car each frame.
    set_meta("camera_pivot", cam_pivot)

func _build_car_visual() -> void:
    body_visual = Node3D.new()
    body_visual.name = "CarVisual"
    add_child(body_visual)
    var shell := MeshInstance3D.new()
    var shell_mesh := BoxMesh.new()
    shell_mesh.size = Vector3(2.5, 0.72, 4.1)
    shell.mesh = shell_mesh
    var shell_mat := StandardMaterial3D.new()
    shell_mat.albedo_color = Color(0.85, 0.12, 0.07)
    shell_mat.metallic = 0.72
    shell_mat.roughness = 0.22
    shell.material_override = shell_mat
    shell.position.y = 0.45
    body_visual.add_child(shell)

    var cabin := MeshInstance3D.new()
    var cabin_mesh := BoxMesh.new()
    cabin_mesh.size = Vector3(1.65, 0.65, 1.65)
    cabin.mesh = cabin_mesh
    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color(0.035, 0.11, 0.16)
    glass.metallic = 0.5
    glass.roughness = 0.12
    cabin.material_override = glass
    cabin.position = Vector3(0, 1.05, -0.15)
    body_visual.add_child(cabin)

    for x in [-1.25, 1.25]:
        for z in [-1.25, 1.25]:
            var wheel := MeshInstance3D.new()
            var wheel_mesh := CylinderMesh.new()
            wheel_mesh.top_radius = 0.48
            wheel_mesh.bottom_radius = 0.48
            wheel_mesh.height = 0.28
            wheel.mesh = wheel_mesh
            wheel.rotation_degrees.z = 90
            var wm := StandardMaterial3D.new()
            wm.albedo_color = Color(0.035, 0.035, 0.04)
            wm.roughness = 0.86
            wheel.material_override = wm
            wheel.position = Vector3(x, 0.05, z)
            body_visual.add_child(wheel)

    var shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = Vector3(2.4, 1.3, 4.0)
    shape.shape = box
    shape.position.y = 0.55
    add_child(shape)

func _physics_process(delta: float) -> void:
    _read_input()
    var grounded := is_on_floor()
    var forward := -global_transform.basis.z
    var accel := 34.0 * power_multiplier
    if throttle_value > 0.0:
        speed = move_toward(speed, 42.0 * power_multiplier, accel * throttle_value * delta)
    elif brake_value > 0.0:
        speed = move_toward(speed, -7.0, 48.0 * brake_value * delta)
    else:
        speed = move_toward(speed, 0.0, 7.5 * delta)

    if boost_value and boost_energy > 0.0 and throttle_value > 0.0:
        speed = move_toward(speed, 62.0 * boost_multiplier, 75.0 * delta)
        boost_energy = maxf(0.0, boost_energy - 28.0 * delta)
    else:
        boost_energy = minf(100.0, boost_energy + 12.0 * delta)

    if grounded:
        velocity.y = -0.2
        if jump_requested:
            velocity.y = jump_velocity
    else:
        velocity.y -= gravity * delta
    jump_requested = false

    var steer_strength := clampf(absf(speed) / 12.0, 0.15, 1.0)
    rotate_y(-steer_value * 1.8 * steer_strength * grip_multiplier * delta)
    var horizontal := -global_transform.basis.z * speed
    velocity.x = horizontal.x
    velocity.z = horizontal.z
    move_and_slide()

    if body_visual:
        body_visual.rotation.z = lerpf(body_visual.rotation.z, -steer_value * 0.10, delta * 5.0)
    var pivot = get_meta("camera_pivot", null)
    if pivot is Node3D:
        pivot.global_position = global_position
        pivot.global_rotation.y = global_rotation.y

func _read_input() -> void:
    var keyboard_steer := Input.get_axis("steer_left", "steer_right")
    var keyboard_throttle := Input.get_action_strength("accelerate")
    var keyboard_brake := Input.get_action_strength("brake")
    steer_value = keyboard_steer
    throttle_value = keyboard_throttle
    brake_value = keyboard_brake
    boost_value = Input.is_action_pressed("boost")
    if Input.is_action_just_pressed("jump"):
        jump_requested = true
    if Input.is_action_just_pressed("reset_car"):
        global_position = Vector3(0, 1.5, 24)
        velocity = Vector3.ZERO

func set_touch_controls(steer: float, throttle: float, brake: float, boost_on: bool, jump_on: bool) -> void:
    steer_value = clampf(steer, -1.0, 1.0)
    throttle_value = clampf(throttle, 0.0, 1.0)
    brake_value = clampf(brake, 0.0, 1.0)
    boost_value = boost_on
    if jump_on:
        jump_requested = true
