extends CharacterBody3D

@export var acceleration := 12.0
@export var max_speed := 17.0
@export var steering_speed := 1.8
var speed := 0.0
var controllable := true

func _physics_process(delta: float) -> void:
    if not controllable:
        velocity = Vector3.ZERO
        return
    var throttle := Input.get_action_strength("accelerate") - Input.get_action_strength("reverse")
    speed = move_toward(speed, throttle * max_speed, acceleration * delta)
    if abs(speed) < 0.15:
        speed = 0.0
    var steer := Input.get_action_strength("steer_left") - Input.get_action_strength("steer_right")
    if abs(speed) > 0.2:
        rotate_y(steer * steering_speed * delta * sign(speed))
    var forward := -global_transform.basis.z
    velocity.x = forward.x * speed
    velocity.z = forward.z * speed
    velocity.y -= 24.0 * delta
    move_and_slide()
