extends Node3D

const CarScript = preload("res://scripts/car.gd")
const PlayerScript = preload("res://scripts/player.gd")
const MobileButtonScript = preload("res://scripts/mobile_button.gd")

var car: CharacterBody3D
var player: CharacterBody3D
var camera: Camera3D
var mission_label: Label
var hint_label: Label
var mission_stage := 0
var in_car := true
var inside_house := false
var house_door := Vector3(-17.0, 0.0, -20.0)
var interior_spawn := Vector3(80.0, 0.0, 80.0)
var drive_buttons: Array[Control] = []
var walk_buttons: Array[Control] = []

func _ready() -> void:
    _build_world()
    _build_car()
    _build_player()
    _build_camera()
    _build_hud()
    _update_hud()

func _mat(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, node_name: String) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    var node := MeshInstance3D.new()
    node.name = node_name
    node.mesh = mesh
    node.material_override = _mat(color)
    node.position = pos
    parent.add_child(node)
    return node

func _static_box(size: Vector3, pos: Vector3, color: Color, node_name: String) -> void:
    var body := StaticBody3D.new()
    body.name = node_name
    body.position = pos
    add_child(body)
    var shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = size
    shape.shape = box
    body.add_child(shape)
    _box(body, size, Vector3.ZERO, color, "Visual")

func _build_world() -> void:
    _static_box(Vector3(150, 0.3, 150), Vector3(0, -0.15, 0), Color(0.25, 0.42, 0.22), "Ground")
    _static_box(Vector3(12, 0.15, 130), Vector3(0, 0, 0), Color(0.13, 0.13, 0.14), "MainRoad")
    for z in range(-55, 60, 12):
        _box(self, Vector3(0.18, 0.03, 4), Vector3(0, 0.1, z), Color(0.92, 0.85, 0.58), "RoadMark")
    for i in range(5):
        var x := -17.0 if i % 2 == 0 else 17.0
        var z := -24.0 + float(i) * 12.0
        if i == 0:
            _build_mission_house(Vector3(x, 0, z))
        else:
            _static_box(Vector3(8, 5, 8), Vector3(x, 2.5, z), Color(0.78, 0.62, 0.43), "IndianHouse_%d" % i)
            _box(self, Vector3(8.8, 0.7, 8.8), Vector3(x, 5.35, z), Color(0.48, 0.16, 0.12), "Roof_%d" % i)
    for i in range(12):
        var x := -28.0 if i % 2 == 0 else 28.0
        var z := -50.0 + float(i) * 9.0
        _box(self, Vector3(0.8, 4, 0.8), Vector3(x, 2, z), Color(0.30, 0.19, 0.09), "TreeTrunk")
        _box(self, Vector3(3, 3, 3), Vector3(x, 5, z), Color(0.10, 0.35, 0.14), "TreeCanopy")
    _build_interior()
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -30, 0)
    sun.light_energy = 1.0
    add_child(sun)
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_COLOR
    e.background_color = Color(0.43, 0.66, 0.82)
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.65, 0.7, 0.78)
    e.ambient_light_energy = 0.65
    env.environment = e
    add_child(env)

func _build_mission_house(origin: Vector3) -> void:
    var wall := Color(0.78, 0.62, 0.43)
    _static_box(Vector3(8, 5, 0.35), origin + Vector3(0, 2.5, -4), wall, "MissionHouse_Back")
    _static_box(Vector3(0.35, 5, 8), origin + Vector3(-4, 2.5, 0), wall, "MissionHouse_Left")
    _static_box(Vector3(0.35, 5, 8), origin + Vector3(4, 2.5, 0), wall, "MissionHouse_Right")
    _static_box(Vector3(2.7, 2.5, 0.35), origin + Vector3(-2.65, 3.75, 4), wall, "MissionHouse_FrontL")
    _static_box(Vector3(2.7, 2.5, 0.35), origin + Vector3(2.65, 3.75, 4), wall, "MissionHouse_FrontR")
    _static_box(Vector3(8, 0.35, 8), origin + Vector3(0, 5, 0), Color(0.48, 0.16, 0.12), "MissionHouse_Roof")
    _box(self, Vector3(1.5, 2.5, 0.08), origin + Vector3(0, 1.25, 4.05), Color(0.25, 0.12, 0.06), "MissionHouse_DoorVisual")

func _build_interior() -> void:
    var room := Node3D.new()
    room.name = "MissionHouseInterior"
    room.position = interior_spawn
    add_child(room)
    _static_box(Vector3(10, 0.25, 10), interior_spawn + Vector3(0, -0.15, 0), Color(0.55, 0.43, 0.31), "InteriorFloor")
    _static_box(Vector3(10, 3, 0.25), interior_spawn + Vector3(0, 1.5, -5), Color(0.83, 0.72, 0.56), "InteriorBackWall")
    _static_box(Vector3(0.25, 3, 10), interior_spawn + Vector3(-5, 1.5, 0), Color(0.83, 0.72, 0.56), "InteriorLeftWall")
    _static_box(Vector3(0.25, 3, 10), interior_spawn + Vector3(5, 1.5, 0), Color(0.83, 0.72, 0.56), "InteriorRightWall")
    _static_box(Vector3(10, 3, 0.25), interior_spawn + Vector3(0, 1.5, 5), Color(0.83, 0.72, 0.56), "InteriorFrontWall")
    _box(self, Vector3(2.8, 0.55, 1.2), interior_spawn + Vector3(-1.8, 0.3, -1.4), Color(0.35, 0.12, 0.08), "IndianCot")
    _box(self, Vector3(1.1, 0.8, 0.8), interior_spawn + Vector3(2.2, 0.4, -1.8), Color(0.28, 0.18, 0.1), "WoodTable")
    _box(self, Vector3(1.0, 1.5, 0.12), interior_spawn + Vector3(0, 0.8, -4.75), Color(0.3, 0.16, 0.08), "InteriorDoor")

func _build_car() -> void:
    car = CharacterBody3D.new()
    car.name = "PlayerCar"
    car.position = Vector3(0, 1.2, 18)
    car.set_script(CarScript)
    add_child(car)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(2.1, 1.1, 4.1)
    collision.shape = shape
    car.add_child(collision)
    _box(car, Vector3(2.1, 0.75, 4.1), Vector3(0, 0.1, 0), Color(0.72, 0.08, 0.06), "CarBody")
    _box(car, Vector3(1.65, 0.7, 1.8), Vector3(0, 0.78, -0.15), Color(0.15, 0.25, 0.31), "Windows")
    for x in [-1.05, 1.05]:
        for z in [-1.35, 1.35]:
            _box(car, Vector3(0.35, 0.65, 0.75), Vector3(x, -0.25, z), Color(0.035, 0.035, 0.04), "Wheel")

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(2.8, 1.0, 18)
    player.set_script(PlayerScript)
    add_child(player)
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.38
    capsule.height = 1.7
    collision.shape = capsule
    player.add_child(collision)
    _box(player, Vector3(0.65, 0.85, 0.38), Vector3(0, 0, 0), Color(0.12, 0.22, 0.55), "PlayerTorso")
    _box(player, Vector3(0.42, 0.42, 0.42), Vector3(0, 0.65, 0), Color(0.72, 0.49, 0.34), "PlayerHead")
    player.visible = false

func _build_camera() -> void:
    camera = Camera3D.new()
    camera.name = "FollowCamera"
    camera.current = true
    camera.fov = 72
    add_child(camera)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(14, 12)
    panel.custom_minimum_size = Vector2(350, 86)
    layer.add_child(panel)
    var v := VBoxContainer.new()
    panel.add_child(v)
    var title := Label.new()
    title.text = "KUNAL X ASTRA  |  UP OPEN WORLD"
    v.add_child(title)
    mission_label = Label.new()
    v.add_child(mission_label)
    hint_label = Label.new()
    v.add_child(hint_label)
    var controls := HBoxContainer.new()
    controls.position = Vector2(12, 420)
    controls.add_theme_constant_override("separation", 6)
    layer.add_child(controls)
    _add_button(controls, "LEFT", "steer_left", drive_buttons)
    _add_button(controls, "RIGHT", "steer_right", drive_buttons)
    _add_button(controls, "BRAKE", "reverse", drive_buttons)
    _add_button(controls, "DRIVE", "accelerate", drive_buttons)
    _add_button(controls, "EXIT", "interact", drive_buttons)
    _add_button(controls, "←", "move_left", walk_buttons)
    _add_button(controls, "↑", "move_forward", walk_buttons)
    _add_button(controls, "↓", "move_back", walk_buttons)
    _add_button(controls, "→", "move_right", walk_buttons)
    _add_button(controls, "USE / EXIT", "interact", walk_buttons)
    for b in drive_buttons: b.visible = true
    for b in walk_buttons: b.visible = false
    var target := Area3D.new()
    target.position = Vector3(0, 1, -48)
    add_child(target)
    var target_shape := CollisionShape3D.new()
    var sphere := SphereShape3D.new()
    sphere.radius = 5
    target_shape.shape = sphere
    target.add_child(target_shape)
    target.body_entered.connect(_on_checkpoint)

func _add_button(parent: Control, label_text: String, action: String, group: Array[Control]) -> void:
    var b := Button.new()
    b.text = label_text
    b.custom_minimum_size = Vector2(78, 56)
    b.set_script(MobileButtonScript)
    b.action_name = action
    parent.add_child(b)
    group.append(b)

func _process(_delta: float) -> void:
    var focus: Node3D = car if in_car else player
    var offset := Vector3(0, 3.2, 7.5) if in_car else Vector3(0, 2.5, 5.5)
    camera.global_position = focus.global_position + offset
    camera.look_at(focus.global_position + Vector3(0, 1.0, 0), Vector3.UP)
    if Input.is_action_just_pressed("interact"):
        _interact()
    _update_hud()

func _interact() -> void:
    if inside_house:
        inside_house = false
        player.global_position = Vector3(-17, 1, -20)
        return
    if in_car:
        if car.global_position.distance_to(player.global_position) < 4.5:
            in_car = false
            car.controllable = false
            player.global_position = car.global_position + car.global_transform.basis.x * 2.0
            player.visible = true
            for b in drive_buttons: b.visible = false
            for b in walk_buttons: b.visible = true
        return
    if player.global_position.distance_to(car.global_position) < 4.5:
        in_car = true
        car.controllable = true
        player.visible = false
        for b in drive_buttons: b.visible = true
        for b in walk_buttons: b.visible = false
        return
    if player.global_position.distance_to(house_door) < 3.5:
        inside_house = true
        player.global_position = interior_spawn + Vector3(0, 1, 2.5)
        if mission_stage == 1:
            mission_stage = 2
        return

func _on_checkpoint(body: Node3D) -> void:
    if body == car and mission_stage == 0:
        mission_stage = 1
        car.speed = 0.0
        car.controllable = false
        in_car = false
        player.visible = true
        player.global_position = car.global_position + car.global_transform.basis.x * 2.0
        for b in drive_buttons: b.visible = false
        for b in walk_buttons: b.visible = true
        _update_hud()

func _update_hud() -> void:
    if mission_label == null:
        return
    match mission_stage:
        0: mission_label.text = "MISSION 01: Drive to the marked village stop"
        1: mission_label.text = "MISSION 01: Get out and enter the house"
        2: mission_label.text = "MISSION COMPLETE: Medicine delivered to the family"
    if inside_house:
        hint_label.text = "Inside the home • USE / EXIT to leave"
    elif in_car:
        hint_label.text = "Drive: W/S + A/D • E: exit car"
    elif player.global_position.distance_to(car.global_position) < 4.5:
        hint_label.text = "E / USE: enter car • Walk with WASD"
    elif player.global_position.distance_to(house_door) < 4.0:
        hint_label.text = "E / USE: enter the home"
    else:
        hint_label.text = "Walk: WASD • E / USE near car or house"
