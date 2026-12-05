extends RigidBody3D
signal scored(team: String)

func _physics_process(_delta: float) -> void:
    if global_position.z < -55.0 and absf(global_position.x) < 8.5 and global_position.y < 7.5:
        scored.emit("orange")
    elif global_position.z > 55.0 and absf(global_position.x) < 8.5 and global_position.y < 7.5:
        scored.emit("blue")
    elif absf(global_position.x) > 180.0 or absf(global_position.z) > 180.0 or global_position.y < -8.0:
        global_position = Vector3.ZERO
        linear_velocity = Vector3.ZERO
        angular_velocity = Vector3.ZERO
