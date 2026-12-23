extends Node3D

const SAVE_PATH := "user://shahr_farsh_save.cfg"
var phase := "home"
var seen := [false, false, false]
var dialog_text := ""
var paused := false
var player: CharacterBody3D
var camera: Camera3D
var dialog_label: Label
var hint_label: Label
var status_label: Label
var dialog_panel: Panel
var pause_panel: Panel
var control_state := Vector2.ZERO
var home_spawn := Vector3(0, 0.1, 0)
var store_spawn := Vector3(0, 0.1, 16)
var basement_spawn := Vector3(0, 0.1, 34)
var carpet_positions := [Vector3(-4, 0, 12), Vector3(0, 0, 9), Vector3(4, 0, 12)]
var npc: Node3D
var elevator_pos := Vector3(0, 0, 4)

func _ready() -> void:
    _build_world()
    _build_player()
    _build_ui()
    _show_dialog("تلویزیون روشن است... تبلیغ شهر فرش شروع شد!\nبرای حرکت از دکمه‌های پایین صفحه استفاده کن.")
    _refresh_hint()

func _build_world() -> void:
    _add_light(Vector3(0, 8, 8), 2.0)
    _make_room(Vector3(0, 0, 0), Vector3(12, 4, 12), Color(0.55, 0.43, 0.31))
    _make_box("TV", Vector3(0, 1.6, -4.7), Vector3(2.8, 1.6, 0.25), Color(0.04, 0.06, 0.08))
    _make_box("TV Ad", Vector3(0, 1.65, -4.53), Vector3(2.35, 1.2, 0.04), Color(0.12, 0.32, 0.22))
    _make_box("Sofa", Vector3(0, 0.55, 2.0), Vector3(3.2, 0.8, 1.2), Color(0.34, 0.12, 0.09))
    _make_box("Home rug", Vector3(0, 0.03, 0.4), Vector3(4.5, 0.08, 3.2), Color(0.55, 0.12, 0.1))
    _make_room(Vector3(0, 0, 16), Vector3(18, 5, 22), Color(0.83, 0.8, 0.72))
    _make_box("Store sign", Vector3(0, 4.1, 5.3), Vector3(8, 0.8, 0.2), Color(0.08, 0.22, 0.16))
    for i in range(3):
        var p: Vector3 = carpet_positions[i]
        _make_box("Carpet %d" % (i + 1), p + Vector3(0, 0.07, 0), Vector3(2.4, 0.12, 3.1), [Color(0.65,0.12,0.12), Color(0.12,0.22,0.62), Color(0.7,0.48,0.08)][i])
        _make_box("Carpet display %d" % i, p + Vector3(0, 0.14, 0), Vector3(1.7, 0.02, 2.4), [Color(0.82,0.35,0.25), Color(0.25,0.4,0.8), Color(0.9,0.68,0.2)][i])
    _make_box("Elevator door", elevator_pos + Vector3(0, 1.4, -1.2), Vector3(2.3, 2.8, 0.12), Color(0.42, 0.45, 0.48))
    _make_room(Vector3(0, 0, 36), Vector3(18, 5, 18), Color(0.38, 0.35, 0.31))
    _make_box("Basement sign", Vector3(0, 3.8, 28), Vector3(8, 0.7, 0.2), Color(0.12, 0.28, 0.2))
    for i in range(5):
        _make_box("Basement carpet %d" % i, Vector3(-6 + i * 3, 0.1, 36), Vector3(2.1, 0.14, 4.0), Color(0.48 + i * 0.04, 0.18, 0.12))
    _make_box("Basement shelves", Vector3(-7, 1.3, 41), Vector3(1, 2.5, 8), Color(0.25,0.2,0.16))

func _make_room(center: Vector3, size: Vector3, floor_color: Color) -> void:
    _make_box("Floor", center + Vector3(0, -0.15, 0), Vector3(size.x, 0.3, size.z), floor_color)
    _make_box("Back wall", center + Vector3(0, size.y / 2, -size.z / 2), Vector3(size.x, size.y, 0.25), Color(0.76,0.72,0.64))
    _make_box("Left wall", center + Vector3(-size.x / 2, size.y / 2, 0), Vector3(0.25, size.y, size.z), Color(0.7,0.66,0.59))
    _make_box("Right wall", center + Vector3(size.x / 2, size.y / 2, 0), Vector3(0.25, size.y, size.z), Color(0.7,0.66,0.59))

func _make_box(label: String, pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.name = label
    body.position = pos
    var mesh := MeshInstance3D.new()
    var shape_mesh := BoxMesh.new()
    shape_mesh.size = size
    mesh.mesh = shape_mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.9
    mesh.material_override = material
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)
    return body

func _add_light(pos: Vector3, energy: float) -> void:
    var light := OmniLight3D.new()
    light.position = pos
    light.light_energy = energy
    light.omni_range = 30
    add_child(light)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = home_spawn
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.38
    capsule.height = 1.7
    collision.shape = capsule
    collision.position.y = 0.85
    player.add_child(collision)
    var body_mesh := MeshInstance3D.new()
    var capsule_mesh := CapsuleMesh.new()
    capsule_mesh.radius = 0.35
    capsule_mesh.height = 1.65
    body_mesh.mesh = capsule_mesh
    body_mesh.position.y = 0.85
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12, 0.28, 0.65)
    body_mesh.material_override = mat
    player.add_child(body_mesh)
    camera = Camera3D.new()
    camera.position = Vector3(0, 1.55, 0)
    camera.current = true
    player.add_child(camera)
    add_child(player)

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    layer.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(layer)
    var top := Label.new()
    top.text = "شهر فرش"
    top.position = Vector2(18, 12)
    top.add_theme_font_size_override("font_size", 22)
    layer.add_child(top)
    status_label = Label.new()
    status_label.position = Vector2(18, 44)
    layer.add_child(status_label)
    dialog_panel = Panel.new()
    dialog_panel.anchor_left = 0.08
    dialog_panel.anchor_right = 0.92
    dialog_panel.anchor_top = 0.76
    dialog_panel.anchor_bottom = 0.96
    layer.add_child(dialog_panel)
    dialog_label = Label.new()
    dialog_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    dialog_label.add_theme_font_size_override("font_size", 18)
    dialog_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    dialog_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    dialog_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    dialog_panel.add_child(dialog_label)
    hint_label = Label.new()
    hint_label.anchor_left = 0.25
    hint_label.anchor_right = 0.75
    hint_label.anchor_top = 0.66
    hint_label.anchor_bottom = 0.73
    hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    layer.add_child(hint_label)
    _make_button(layer, "▲", Vector2(90, -190), Vector2(64, 58), func(): control_state.y = -1)
    _make_button(layer, "▼", Vector2(90, -120), Vector2(64, 58), func(): control_state.y = 1)
    _make_button(layer, "◀", Vector2(20, -120), Vector2(64, 58), func(): control_state.x = -1)
    _make_button(layer, "▶", Vector2(160, -120), Vector2(64, 58), func(): control_state.x = 1)
    _make_button(layer, "تعامل", Vector2(-110, -130), Vector2(100, 64), _interact, true)
    _make_button(layer, "منو", Vector2(-110, -55), Vector2(100, 52), _toggle_pause, true)
    pause_panel = Panel.new()
    pause_panel.anchor_left = 0.28
    pause_panel.anchor_right = 0.72
    pause_panel.anchor_top = 0.2
    pause_panel.anchor_bottom = 0.7
    pause_panel.visible = false
    layer.add_child(pause_panel)
    var vb := VBoxContainer.new()
    vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    pause_panel.add_child(vb)
    var title := Label.new()
    title.text = "بازی متوقف شد"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    vb.add_child(title)
    _add_menu_button(vb, "ادامه بازی", _toggle_pause)
    _add_menu_button(vb, "ذخیره بازی", _save_game)
    _add_menu_button(vb, "بارگذاری ذخیره", _load_game)
    _add_menu_button(vb, "شروع دوباره", _restart_game)
    _add_menu_button(vb, "خروج", func(): get_tree().quit())

func _make_button(parent: Control, text_value: String, offset: Vector2, size_value: Vector2, action: Callable, right_side := false) -> void:
    var b := Button.new()
    b.text = text_value
    b.size = size_value
    if right_side:
        b.anchor_left = 1
        b.anchor_right = 1
        b.anchor_top = 1
        b.anchor_bottom = 1
        b.position = offset
    else:
        b.anchor_top = 1
        b.anchor_bottom = 1
        b.position = Vector2(offset.x, offset.y)
    if text_value == "▲":
        b.button_down.connect(func(): control_state.y = -1)
        b.button_up.connect(func(): control_state.y = 0)
    elif text_value == "▼":
        b.button_down.connect(func(): control_state.y = 1)
        b.button_up.connect(func(): control_state.y = 0)
    elif text_value == "◀":
        b.button_down.connect(func(): control_state.x = -1)
        b.button_up.connect(func(): control_state.x = 0)
    elif text_value == "▶":
        b.button_down.connect(func(): control_state.x = 1)
        b.button_up.connect(func(): control_state.x = 0)
    else:
        b.pressed.connect(action)
    parent.add_child(b)

func _add_menu_button(parent: VBoxContainer, text_value: String, action: Callable) -> void:
    var b := Button.new()
    b.text = text_value
    b.custom_minimum_size.y = 42
    b.pressed.connect(action)
    parent.add_child(b)

func _process(_delta: float) -> void:
    if paused:
        return
    var dir := Vector2.ZERO
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): dir.y -= 1
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): dir.y += 1
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): dir.x -= 1
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): dir.x += 1
    dir += control_state
    if dir.length() > 1: dir = dir.normalized()
    var forward := Vector3(dir.x, 0, dir.y)
    player.velocity.x = forward.x * 4.0
    player.velocity.z = forward.z * 4.0
    if not player.is_on_floor():
        player.velocity.y -= 18.0 * _delta
    else:
        player.velocity.y = -0.2
    player.move_and_slide()
    control_state = Vector2.ZERO
    _refresh_hint()

func _refresh_hint() -> void:
    if not is_instance_valid(player): return
    var nearest := _nearest_target()
    if nearest == "carpet":
        hint_label.text = "برای دیدن قیمت، «تعامل» را بزن"
    elif nearest == "leave":
        hint_label.text = "برای رفتن به شهر فرش، «تعامل» را بزن"
    elif nearest == "elevator":
        hint_label.text = "برای رفتن به آسانسور، «تعامل» را بزن"
    elif nearest == "pejman":
        hint_label.text = "با پژمان صحبت کن"
    else:
        hint_label.text = ""
    status_label.text = ["خانه", "فروشگاه", "زیرزمین"].get(["home","store","basement"].find(phase), "شهر فرش")

func _nearest_target() -> String:
    if phase == "home":
        return "leave" if player.position.distance_to(Vector3(0,0,4)) < 3.0 else ""
    if phase == "store":
        if is_instance_valid(npc) and npc.visible and player.position.distance_to(npc.position) < 3.0: return "pejman"
        for i in range(3):
            if not seen[i] and player.position.distance_to(carpet_positions[i]) < 2.5: return "carpet"
        if player.position.distance_to(elevator_pos) < 3.0 and seen.count(true) == 3: return "elevator"
    return ""

func _interact() -> void:
    if paused: return
    var target := _nearest_target()
    if phase == "home" and target == "leave":
        phase = "store"
        player.position = store_spawn
        _show_dialog("به شهر فرش رسیدی. سه فرش را بررسی کن.")
    elif phase == "store" and target == "carpet":
        for i in range(3):
            if not seen[i] and player.position.distance_to(carpet_positions[i]) < 2.5:
                seen[i] = true
                var lines := ["وای! این چقدر گرونه!", "این یکی دیگه چرا این‌قدر گرونه؟!", "مگه نخ طلاش کردن؟!"]
                _show_dialog(lines[i])
                break
        if seen.count(true) == 3:
            _spawn_pejman()
            _show_dialog("مردی با کت‌وشلوار جلو می‌آید...")
    elif target == "pejman":
        _show_dialog("پژمان: آقا، با قیمت‌ها مشکل داری؟\nتو: این قیمت‌ها اندازه سه ماه حقوقمه!\nپژمان: فرش‌های ارزون‌تر تو زیرزمینه؛ با آسانسور بریم.")
    elif target == "elevator":
        _show_dialog("در آسانسور بسته می‌شود... صفحه تاریک می‌شود.")
        await get_tree().create_timer(1.5).timeout
        phase = "basement"
        player.position = basement_spawn
        if is_instance_valid(npc): npc.queue_free()
        _show_dialog("مشتری عزیز، به بخش فرش‌های اقتصادی خوش آمدید!\nوقتی چشم باز می‌کنی، در زیرزمین تنها هستی.")
    _refresh_hint()

func _spawn_pejman() -> void:
    if is_instance_valid(npc): return
    npc = Node3D.new()
    npc.position = Vector3(0,0,5)
    var torso := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.42
    mesh.height = 1.5
    torso.mesh = mesh
    torso.position.y = 0.8
    var m := StandardMaterial3D.new()
    m.albedo_color = Color(0.12,0.12,0.15)
    torso.material_override = m
    npc.add_child(torso)
    var head := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.28
    head.mesh = sphere
    head.position.y = 1.75
    var hm := StandardMaterial3D.new()
    hm.albedo_color = Color(0.75,0.57,0.43)
    head.material_override = hm
    npc.add_child(head)
    add_child(npc)

func _show_dialog(value: String) -> void:
    dialog_text = value
    dialog_label.text = value
    dialog_panel.visible = true

func _toggle_pause() -> void:
    paused = not paused
    pause_panel.visible = paused
    get_tree().paused = paused
    pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS

func _save_game() -> void:
    var cfg := ConfigFile.new()
    cfg.set_value("game", "phase", phase)
    cfg.set_value("game", "seen", seen)
    cfg.set_value("game", "player_position", player.position)
    cfg.save(SAVE_PATH)
    _show_dialog("بازی ذخیره شد.")

func _load_game() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(SAVE_PATH) == OK:
        phase = cfg.get_value("game", "phase", "home")
        seen = cfg.get_value("game", "seen", [false,false,false])
        player.position = cfg.get_value("game", "player_position", home_spawn)
        if seen.count(true) == 3 and phase == "store": _spawn_pejman()
        _show_dialog("ذخیره بازی بارگذاری شد.")
    else:
        _show_dialog("هنوز ذخیره‌ای وجود ندارد.")

func _restart_game() -> void:
    phase = "home"
    seen = [false,false,false]
    player.position = home_spawn
    if is_instance_valid(npc): npc.queue_free()
    _show_dialog("از اول شروع شد. تبلیغ شهر فرش روی تلویزیون پخش می‌شود.")
    _toggle_pause()
