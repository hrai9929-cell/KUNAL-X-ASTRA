extends CharacterBody3D

@export var move_speed := 4.0
@export var gravity := 20.0

func _physics_process(delta: float) -> void:
    var input_dir := Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    )
    if input_dir.length() > 1.0:
        input_dir = input_dir.normalized()
    velocity.x = input_dir.x * move_speed
    velocity.z = input_dir.y * move_speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    move_and_slide()
