extends Control

const PixelArtLib = preload("res://scripts/graphics/pixel_art.gd")

signal back_pressed

var preview_sprite: AnimatedSprite2D
var preview_anim: String = "idle"
var pickers: Dictionary = {}
var acc_buttons: Dictionary = {}
var status_lbl: Label

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var bg := ColorRect.new()
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    bg.color = Color(0.07, 0.14, 0.18)
    add_child(bg)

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

    # Header
    var header := HBoxContainer.new()
    var title := Label.new()
    title.text = "🎨 KUSTOMISASI SUGAR GLIDER (PIP)"
    title.add_theme_font_size_override("font_size", 12)
    title.add_theme_color_override("font_color", Color(0.55, 0.98, 0.72))
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(title)

    var done_btn := Button.new()
    done_btn.text = "✔ SIMPAN & KEMBALI"
    done_btn.add_theme_font_size_override("font_size", 9)
    done_btn.pressed.connect(func():
        AudioManager.play_sfx("click")
        GameManager.save_custom()
        emit_signal("back_pressed")
    )
    header.add_child(done_btn)
    root_v.add_child(header)

    # Isi 2 Kolom: Kiri (Preview + Preset), Kanan (Color Pickers + Aksesoris)
    var body := HBoxContainer.new()
    body.size_flags_vertical = Control.SIZE_EXPAND_FILL
    body.add_theme_constant_override("separation", 10)
    root_v.add_child(body)

    # --- KOLOM KIRI ---
    var left_v := VBoxContainer.new()
    left_v.custom_minimum_size = Vector2(155, 0)
    left_v.add_theme_constant_override("separation", 6)
    body.add_child(left_v)

    var stage_panel := PanelContainer.new()
    stage_panel.custom_minimum_size = Vector2(150, 108)
    var st := StyleBoxFlat.new()
    st.bg_color = Color(0.11, 0.24, 0.28)
    st.border_color = Color(0.55, 0.98, 0.72)
    st.set_border_width_all(2)
    st.set_corner_radius_all(6)
    stage_panel.add_theme_stylebox_override("panel", st)
    left_v.add_child(stage_panel)

    var stage_holder := Control.new()
    stage_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    stage_panel.add_child(stage_holder)

    preview_sprite = AnimatedSprite2D.new()
    preview_sprite.position = Vector2(74, 54)
    preview_sprite.scale = Vector2(4.0, 4.0)
    stage_holder.add_child(preview_sprite)

    # Tombol ganti pose preview
    var pose_row := HBoxContainer.new()
    pose_row.add_theme_constant_override("separation", 4)
    for anim_name in ["idle", "run", "glide"]:
        var pb := Button.new()
        pb.text = anim_name.capitalize()
        pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        pb.add_theme_font_size_override("font_size", 8)
        pb.pressed.connect(func():
            AudioManager.play_sfx("click")
            preview_anim = anim_name
            preview_sprite.play(preview_anim)
        )
        pose_row.add_child(pb)
    left_v.add_child(pose_row)

    var preset_lbl := Label.new()
    preset_lbl.text = "Preset Warna Alami:"
    preset_lbl.add_theme_font_size_override("font_size", 9)
    preset_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
    left_v.add_child(preset_lbl)

    var preset_grid := GridContainer.new()
    preset_grid.columns = 2
    preset_grid.add_theme_constant_override("h_separation", 4)
    preset_grid.add_theme_constant_override("v_separation", 4)
    left_v.add_child(preset_grid)

    for p in GameManager.MORPH_PRESETS:
        var pbtn := Button.new()
        pbtn.text = str(p["name"])
        pbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        pbtn.add_theme_font_size_override("font_size", 7)
        pbtn.pressed.connect(func():
            AudioManager.play_sfx("chip")
            GameManager.custom_glider["fur"] = str(p["fur"])
            GameManager.custom_glider["belly"] = str(p["belly"])
            GameManager.custom_glider["stripe"] = str(p["stripe"])
            GameManager.custom_glider["ear"] = str(p["ear"])
            GameManager.custom_glider["glow"] = str(p["glow"])
            GameManager.save_custom()
            _sync_ui_from_config()
        )
        preset_grid.add_child(pbtn)

    # --- KOLOM KANAN ---
    var right_v := VBoxContainer.new()
    right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    right_v.add_theme_constant_override("separation", 6)
    body.add_child(right_v)

    var col_lbl := Label.new()
    col_lbl.text = "Warnai Sendiri (Klik Kotak Warna):"
    col_lbl.add_theme_font_size_override("font_size", 9)
    col_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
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
        row.add_child(l)

        var picker := ColorPickerButton.new()
        picker.custom_minimum_size = Vector2(36, 18)
        picker.edit_alpha = false
        var key_name: String = str(item["key"])
        picker.color_changed.connect(func(c: Color):
            GameManager.custom_glider[key_name] = "#" + c.to_html(false)
            GameManager.save_custom()
            _refresh_preview()
        )
        pickers[key_name] = picker
        row.add_child(picker)
        col_grid.add_child(row)

    var acc_lbl := Label.new()
    acc_lbl.text = "Pilih Aksesoris Pip:"
    acc_lbl.add_theme_font_size_override("font_size", 9)
    acc_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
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
        abtn.pressed.connect(func():
            AudioManager.play_sfx("click")
            GameManager.custom_glider["accessory"] = aid
            GameManager.save_custom()
            _sync_ui_from_config()
        )
        acc_buttons[aid] = abtn
        acc_grid.add_child(abtn)

    status_lbl = Label.new()
    status_lbl.text = "Tips: Semua warna & aksesoris otomatis tersimpan dan tampil di cerita & gameplay!"
    status_lbl.add_theme_font_size_override("font_size", 8)
    status_lbl.add_theme_color_override("font_color", Color(0.75, 0.92, 0.85))
    root_v.add_child(status_lbl)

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
        st.bg_color = Color(0.18, 0.44, 0.34) if active else Color(0.10, 0.14, 0.20)
        st.border_color = Color(0.55, 0.98, 0.72) if active else Color(0.28, 0.34, 0.42)
        st.set_border_width_all(1)
        st.set_corner_radius_all(4)
        b.add_theme_stylebox_override("normal", st)

    _refresh_preview()

func _refresh_preview() -> void:
    preview_sprite.sprite_frames = PixelArtLib.create_player_frames(GameManager.custom_glider)
    preview_sprite.play(preview_anim)