extends Node3D
## Runtime-built prototype scene. All scenery uses primitive meshes so the project opens without external assets.

const CarScript = preload("res://Scripts/Vehicle.gd")
const BallScript = preload("res://Scripts/MatchBall.gd")
const HUDScript = preload("res://Scripts/HUD.gd")

var car: CharacterBody3D
var ball: RigidBody3D
var hud: CanvasLayer
var score_blue := 0
var score_orange := 0
var match_time := 180.0
var match_active := true
var tuning := {"power": 1.0, "grip": 1.0, "boost": 1.0}
var world_root: Node3D

func _ready() -> void:
    _setup_environment()
    _build_world()
    _spawn_car()
    _spawn_ball()
    _build_goals()
    _build_hud()

func _process(delta: float) -> void:
    if match_active:
        match_time = maxf(0.0, match_time - delta)
        if match_time <= 0.0:
            match_active = false
    if hud:
        hud.update_match(score_blue, score_orange, match_time, match_active)

func _setup_environment() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    e.sky = Sky.new()
    e.sky.sky_material = ProceduralSkyMaterial.new()
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.63, 0.72, 0.84)
    e.ambient_light_energy = 0.8
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    e.glow_enabled = true
    e.glow_intensity = 0.25
    e.reflected_light_source = Environment.REFLECTION_SOURCE_BG
    env.environment = e
    add_child(env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 120.0
    add_child(sun)

func _build_world() -> void:
    world_root = Node3D.new()
    world_root.name = "BrazilInspiredOpenWorld"
    add_child(world_root)

    _add_box(world_root, "Ground_Cerrado", Vector3(0, -1.0, 0), Vector3(420, 2, 420), Color(0.24, 0.36, 0.20))
    _add_box(world_root, "ArenaFloor", Vector3(0, 0.02, 0), Vector3(70, 0.3, 110), Color(0.10, 0.13, 0.16))
    _add_box(world_root, "ArenaSideWest", Vector3(-36, 3, 0), Vector3(2, 6, 112), Color(0.20, 0.54, 0.62), true)
    _add_box(world_root, "ArenaSideEast", Vector3(36, 3, 0), Vector3(2, 6, 112), Color(0.91, 0.44, 0.18), true)
    _add_box(world_root, "ArenaBackNorth", Vector3(0, 3, -56), Vector3(74, 6, 2), Color(0.24, 0.43, 0.52), true)
    _add_box(world_root, "ArenaBackSouth", Vector3(0, 3, 56), Vector3(74, 6, 2), Color(0.52, 0.30, 0.22), true)

    # Stylized escarpments and mesas on the horizon.
    for i in range(16):
        var x := -180.0 + float(i) * 24.0
        var h := 18.0 + float((i * 17) % 29)
        _add_box(world_root, "ChapadaMesa_%02d" % i, Vector3(x, h * 0.5 - 1.0, -145.0 - float(i % 3) * 12.0),
            Vector3(22.0, h, 18.0 + float(i % 4) * 4.0), Color(0.43, 0.31, 0.22))

    # Crystal-blue river and a simple reflective water surface.
    var water_mat := StandardMaterial3D.new()
    water_mat.albedo_color = Color(0.08, 0.60, 0.76, 0.78)
    water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    water_mat.metallic = 0.28
    water_mat.roughness = 0.12
    water_mat.refraction_enabled = true
    var water := MeshInstance3D.new()
    water.name = "CrystalWater_River"
    var water_mesh := PlaneMesh.new()
    water_mesh.size = Vector2(86, 22)
    water.mesh = water_mesh
    water.material_override = water_mat
    water.position = Vector3(105, -0.15, -70)
    world_root.add_child(water)

    # Low-poly trees and rocks as placeholders for future authored assets.
    for i in range(75):
        var px := float(((i * 37) % 360) - 180)
        var pz := float(((i * 53) % 340) - 170)
        if absf(px) < 43.0 and absf(pz) < 64.0:
            continue
        _add_tree(Vector3(px, 0, pz), i)

    for i in range(26):
        var rock := _add_box(world_root, "Rock_%02d" % i,
            Vector3(-160 + i * 12, 1.2, 100 + sin(float(i)) * 16),
            Vector3(4 + (i % 3), 2.5 + (i % 4), 5), Color(0.42, 0.40, 0.36))
        rock.rotation.y = float(i) * 0.37

func _spawn_car() -> void:
    car = CharacterBody3D.new()
    car.name = "PlayerCar"
    car.set_script(CarScript)
    car.position = Vector3(0, 1.3, 24)
    add_child(car)
    car.setup_camera(self)
    car.power_multiplier = tuning.power
    car.grip_multiplier = tuning.grip
    car.boost_multiplier = tuning.boost

func _spawn_ball() -> void:
    ball = RigidBody3D.new()
    ball.name = "MatchBall"
    ball.set_script(BallScript)
    ball.position = Vector3(0, 2.0, 0)
    ball.mass = 1.8
    ball.linear_damp = 0.12
    ball.angular_damp = 0.08
    var mesh := SphereMesh.new()
    mesh.radius = 2.0
    mesh.height = 4.0
    var visual := MeshInstance3D.new()
    visual.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.94, 0.95, 0.92)
    mat.metallic = 0.22
    mat.roughness = 0.24
    visual.material_override = mat
    ball.add_child(visual)
    var shape := CollisionShape3D.new()
    var sphere := SphereShape3D.new()
    sphere.radius = 2.0
    shape.shape = sphere
    ball.add_child(shape)
    add_child(ball)
    ball.scored.connect(_on_goal_scored)

func _build_goals() -> void:
    _add_box(world_root, "GoalBlue_LeftPost", Vector3(-8, 3, -53), Vector3(0.8, 6, 1), Color(0.12, 0.7, 1))
    _add_box(world_root, "GoalBlue_RightPost", Vector3(8, 3, -53), Vector3(0.8, 6, 1), Color(0.12, 0.7, 1))
    _add_box(world_root, "GoalBlue_Crossbar", Vector3(0, 6, -53), Vector3(16, 0.8, 1), Color(0.12, 0.7, 1))
    _add_box(world_root, "GoalOrange_LeftPost", Vector3(-8, 3, 53), Vector3(0.8, 6, 1), Color(1, 0.45, 0.12))
    _add_box(world_root, "GoalOrange_RightPost", Vector3(8, 3, 53), Vector3(0.8, 6, 1), Color(1, 0.45, 0.12))
    _add_box(world_root, "GoalOrange_Crossbar", Vector3(0, 6, 53), Vector3(16, 0.8, 1), Color(1, 0.45, 0.12))

func _build_hud() -> void:
    hud = CanvasLayer.new()
    hud.set_script(HUDScript)
    add_child(hud)
    hud.tune_requested.connect(_on_tune_requested)
    hud.reset_requested.connect(_reset_match)

func _on_goal_scored(team: String) -> void:
    if team == "blue":
        score_blue += 1
    else:
        score_orange += 1
    ball.global_position = Vector3(0, 2, 0)
    ball.linear_velocity = Vector3.ZERO
    ball.angular_velocity = Vector3.ZERO
    if car:
        car.global_position = Vector3(0, 1.3, 24)
        car.velocity = Vector3.ZERO

func _on_tune_requested(power: float, grip: float, boost_power: float) -> void:
    tuning.power = power
    tuning.grip = grip
    tuning.boost = boost_power
    if car:
        car.power_multiplier = power
        car.grip_multiplier = grip
        car.boost_multiplier = boost_power

func _reset_match() -> void:
    score_blue = 0
    score_orange = 0
    match_time = 180.0
    match_active = true
    if ball:
        ball.global_position = Vector3(0, 2, 0)
        ball.linear_velocity = Vector3.ZERO
        ball.angular_velocity = Vector3.ZERO
    if car:
        car.global_position = Vector3(0, 1.3, 24)
        car.velocity = Vector3.ZERO

func _add_tree(pos: Vector3, seed: int) -> void:
    var trunk := _add_box(world_root, "TreeTrunk_%d" % seed, pos + Vector3(0, 1.6, 0),
        Vector3(0.65, 3.2, 0.65), Color(0.30, 0.19, 0.11))
    var crown := MeshInstance3D.new()
    crown.name = "TreeCanopy_%d" % seed
    var mesh := SphereMesh.new()
    mesh.radius = 2.1 + float(seed % 4) * 0.25
    mesh.height = mesh.radius * 1.8
    crown.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = [Color(0.12, 0.35, 0.16), Color(0.18, 0.42, 0.18), Color(0.24, 0.43, 0.19)][seed % 3]
    mat.roughness = 0.9
    crown.material_override = mat
    crown.position = pos + Vector3(0, 4.0, 0)
    world_root.add_child(crown)

func _add_box(parent: Node, node_name: String, pos: Vector3, size: Vector3, color: Color, no_collision := false) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    instance.name = node_name
    var mesh := BoxMesh.new()
    mesh.size = size
    instance.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.7
    instance.material_override = mat
    instance.position = pos
    parent.add_child(instance)
    if not no_collision:
        var body := StaticBody3D.new()
        body.name = node_name + "_Collision"
        body.position = pos
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        collision.shape = shape
        body.add_child(collision)
        parent.add_child(body)
    return instance
