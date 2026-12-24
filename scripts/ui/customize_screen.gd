extends Control

const PixelArtLib = preload("res://scripts/graphics/pixel_art.gd")

signal back_pressed

var preview_sprite: AnimatedSprite2D
var preview_anim: String = "idle"
var pickers: Dictionary = {}
var acc_buttons: Dictionary = {}
var t: float = 0.0

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var bg := ColorRect.new()
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    bg.color = Color(0.10, 0.16, 0.16)
    add_child(bg)

    var fx := CPUParticles2D.new()
    fx.position = Vector2(240, 140)
    fx.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
    fx.emission_rect_extents = Vector2(240, 130)
    fx.amount = 14
    fx.lifetime = 4.0
    fx.gravity = Vector2.ZERO
    fx.direction = Vector2(0, -1)
    fx.spread = 180.0
    fx.initial_velocity_min = 4.0
    fx.initial_velocity_max = 10.0
    fx.color = Color(0.92, 0.84, 0.45, 0.28)
    add_child(fx)

    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 12)
    margin.add_theme_constant_override("margin_right", 12)
    margin.add_theme_constant_override("margin_top", 8)
    margin.add_theme_constant_override("margin_bottom", 8)
    add_child(margin)

    var root_v := VBoxContainer.new()
    root_v.add_theme_constant_override("separation", 6)
    margin.add_child(root_v)

    var header := HBoxContainer.new()
    var title := Label.new()
    title.text = "🎨 WARNAI & HIAS MOCHI (MOMO)"
    title.add_theme_font_size_override("font_size", 13)
    title.add_theme_color_override("font_color", Color(0.76, 0.94, 0.84))
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(title)

    var done_btn := _flat_btn("✔ SIMPAN & KEMBALI", Color(0.18, 0.46, 0.34), Color(0.94, 0.98, 0.95), Color(0.42, 0.78, 0.60))
    done_btn.pressed.connect(_on_done)
    header.add_child(done_btn)
    root_v.add_child(header)

    var body := HBoxContainer.new()
    body.size_flags_vertical = Control.SIZE_EXPAND_FILL
    body.add_theme_constant_override("separation", 10)
    root_v.add_child(body)

    # --- KOLOM KIRI ---
    var left_v := VBoxContainer.new()
    left_v.custom_minimum_size = Vector2(156, 0)
    left_v.add_theme_constant_override("separation", 5)
    body.add_child(left_v)

    var stage_panel := PanelContainer.new()
    stage_panel.custom_minimum_size = Vector2(152, 108)
    var st := StyleBoxFlat.new()
    st.bg_color = Color(0.14, 0.25, 0.30)
    st.border_color = Color(0.38, 0.68, 0.56)
    st.set_border_width_all(2)
    st.set_corner_radius_all(8)
    stage_panel.add_theme_stylebox_override("panel", st)
    left_v.add_child(stage_panel)

    var stage_holder := Control.new()
    stage_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    stage_panel.add_child(stage_holder)

    preview_sprite = AnimatedSprite2D.new()
    preview_sprite.position = Vector2(74, 54)
    preview_sprite.scale = Vector2(3.0, 3.0)
    stage_holder.add_child(preview_sprite)

    var pose_grid := GridContainer.new()
    pose_grid.columns = 4
    pose_grid.add_theme_constant_override("h_separation", 3)
    pose_grid.add_theme_constant_override("v_separation", 3)
    var pose_list := [
        {"id": "idle", "txt": "Diam"},
        {"id": "run", "txt": "Lari"},
        {"id": "jump", "txt": "Lompat"},
        {"id": "glide", "txt": "Luncur"},
        {"id": "wall", "txt": "Panjat"},
        {"id": "dive", "txt": "Tukik"},
        {"id": "dash", "txt": "Dash"},
        {"id": "victory", "txt": "Menang"}
    ]
    for pitem in pose_list:
        var pb := _flat_btn(str(pitem["txt"]), Color(0.16, 0.25, 0.25), Color(0.90, 0.96, 0.92), Color(0.34, 0.54, 0.48))
        pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        pb.add_theme_font_size_override("font_size", 7)
        pb.pressed.connect(_on_pose_pressed.bind(str(pitem["id"])))
        pose_grid.add_child(pb)
    left_v.add_child(pose_grid)

    var preset_lbl := Label.new()
    preset_lbl.text = "Preset Warna Alami:"
    preset_lbl.add_theme_font_size_override("font_size", 9)
    preset_lbl.add_theme_color_override("font_color", Color(0.92, 0.82, 0.48))
    left_v.add_child(preset_lbl)

    var preset_grid := GridContainer.new()
    preset_grid.columns = 2
    preset_grid.add_theme_constant_override("h_separation", 4)
    preset_grid.add_theme_constant_override("v_separation", 4)
    left_v.add_child(preset_grid)

    for p in GameManager.MORPH_PRESETS:
        var pbtn := _flat_btn(str(p["name"]), Color(0.16, 0.24, 0.24), Color(0.90, 0.94, 0.92), Color(0.32, 0.48, 0.44))
        pbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        pbtn.add_theme_font_size_override("font_size", 7)
        pbtn.pressed.connect(_on_preset_pressed.bind(p))
        preset_grid.add_child(pbtn)

    # --- KOLOM KANAN ---
    var right_panel := PanelContainer.new()
    right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var rst := StyleBoxFlat.new()
    rst.bg_color = Color(0.14, 0.21, 0.21)
    rst.border_color = Color(0.36, 0.64, 0.52)
    rst.set_border_width_all(2)
    rst.set_corner_radius_all(8)
    rst.set_content_margin_all(8)
    right_panel.add_theme_stylebox_override("panel", rst)
    body.add_child(right_panel)

    var right_v := VBoxContainer.new()
    right_v.add_theme_constant_override("separation", 6)
    right_panel.add_child(right_v)

    var col_lbl := Label.new()
    col_lbl.text = "Warnai Sendiri (Ketuk Kotak Warna):"
    col_lbl.add_theme_font_size_override("font_size", 9)
    col_lbl.add_theme_color_override("font_color", Color(0.92, 0.82, 0.48))
    right_v.add_child(col_lbl)

    var col_grid := GridContainer.new()
    col_grid.columns = 2
    col_grid.add_theme_constant_override("h_separation", 8)
    col_grid.add_theme_constant_override("v_separation", 4)
    right_v.add_child(col_grid)

    var parts := [
        {"key": "fur", "label": "Bulu Utama"},
        {"key": "belly", "label": "Perut & Pipi"},
        {"key": "stripe", "label": "Garis & Ekor"},
        {"key": "ear", "label": "Telinga/Hidung"},
        {"key": "glow", "label": "Kilau Sayap"}
    ]
    for item in parts:
        var row := HBoxContainer.new()
        row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        var l := Label.new()
        l.text = str(item["label"])
        l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        l.add_theme_font_size_override("font_size", 8)
        l.add_theme_color_override("font_color", Color(0.88, 0.94, 0.90))
        row.add_child(l)

        var picker := ColorPickerButton.new()
        picker.custom_minimum_size = Vector2(36, 18)
        picker.edit_alpha = false
        var key_name: String = str(item["key"])
        picker.color_changed.connect(_on_color_picked.bind(key_name))
        pickers[key_name] = picker
        row.add_child(picker)
        col_grid.add_child(row)

    var acc_lbl := Label.new()
    acc_lbl.text = "Pilih Aksesoris MOMO:"
    acc_lbl.add_theme_font_size_override("font_size", 9)
    acc_lbl.add_theme_color_override("font_color", Color(0.92, 0.82, 0.48))
    right_v.add_child(acc_lbl)

    var acc_grid := GridContainer.new()
    acc_grid.columns = 2
    acc_grid.add_theme_constant_override("h_separation", 4)
    acc_grid.add_theme_constant_override("v_separation", 4)
    right_v.add_child(acc_grid)

    for a in GameManager.ACCESSORY_LIST:
        var aid: String = str(a["id"])
        var abtn := Button.new()
        abtn.text = str(a["name"])
        abtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        abtn.add_theme_font_size_override("font_size", 8)
        abtn.pressed.connect(_on_acc_pressed.bind(aid))
        acc_buttons[aid] = abtn
        acc_grid.add_child(abtn)

    _sync_ui_from_config()

func _process(delta: float) -> void:
    t += delta
    if preview_sprite:
        preview_sprite.position.y = 54.0 + sin(t * 2.8) * 3.0

func _flat_btn(txt: String, bg_col: Color, fg_col: Color, bd_col: Color) -> Button:
    var b := Button.new()
    b.text = txt
    b.add_theme_font_size_override("font_size", 8)
    b.add_theme_color_override("font_color", fg_col)
    b.add_theme_color_override("font_hover_color", Color.WHITE)
    var st := StyleBoxFlat.new()
    st.bg_color = bg_col
    st.border_color = bd_col
    st.set_border_width_all(1)
    st.set_corner_radius_all(5)
    st.set_content_margin_all(4)
    var hv := st.duplicate()
    hv.bg_color = bg_col.lightened(0.12)
    b.add_theme_stylebox_override("normal", st)
    b.add_theme_stylebox_override("hover", hv)
    b.add_theme_stylebox_override("pressed", hv)
    return b

func _on_done() -> void:
    AudioManager.play_sfx("click")
    GameManager.save_custom()
    emit_signal("back_pressed")

func _on_pose_pressed(anim_name: String) -> void:
    AudioManager.play_sfx("click")
    preview_anim = anim_name
    preview_sprite.play(preview_anim)

func _on_preset_pressed(p: Dictionary) -> void:
    AudioManager.play_sfx("chip")
    GameManager.custom_glider["fur"] = str(p["fur"])
    GameManager.custom_glider["belly"] = str(p["belly"])
    GameManager.custom_glider["stripe"] = str(p["stripe"])
    GameManager.custom_glider["ear"] = str(p["ear"])
    GameManager.custom_glider["glow"] = str(p["glow"])
    GameManager.save_custom()
    _sync_ui_from_config()

func _on_color_picked(c: Color, key_name: String) -> void:
    GameManager.custom_glider[key_name] = "#" + c.to_html(false)
    GameManager.save_custom()
    _refresh_preview()

func _on_acc_pressed(aid: String) -> void:
    AudioManager.play_sfx("click")
    GameManager.custom_glider["accessory"] = aid
    GameManager.save_custom()
    _sync_ui_from_config()

func _sync_ui_from_config() -> void:
    for k in pickers.keys():
        var p: ColorPickerButton = pickers[k]
        p.color = Color.from_string(str(GameManager.custom_glider.get(k, "#ffffff")), Color.WHITE)

    var cur_acc: String = str(GameManager.custom_glider.get("accessory", "none"))
    for aid in acc_buttons.keys():
        var b: Button = acc_buttons[aid]
        var active: bool = (aid == cur_acc)
        var st := StyleBoxFlat.new()
        st.bg_color = Color(0.20, 0.48, 0.36) if active else Color(0.18, 0.26, 0.26)
        st.border_color = Color(0.50, 0.86, 0.66) if active else Color(0.32, 0.44, 0.44)
        st.set_border_width_all(1)
        st.set_corner_radius_all(4)
        b.add_theme_stylebox_override("normal", st)
        b.add_theme_stylebox_override("hover", st)
        b.add_theme_color_override("font_color", Color(0.98, 1.0, 0.96) if active else Color(0.84, 0.90, 0.88))
        b.add_theme_color_override("font_hover_color", Color.WHITE)

    _refresh_preview()

func _refresh_preview() -> void:
    preview_sprite.sprite_frames = PixelArtLib.create_player_frames(GameManager.custom_glider)
    preview_sprite.play(preview_anim)