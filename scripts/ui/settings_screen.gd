extends Control

signal back_pressed

var bgm_val_lbl: Label
var sfx_val_lbl: Label
var bgm_mute_btn: Button
var sfx_mute_btn: Button
var full_btn: Button
var touch_btn: Button
var reset_btn: Button
var reset_confirm: bool = false

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var bg := ColorRect.new()
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    bg.color = Color(0.09, 0.15, 0.16)
    add_child(bg)

    var fx := CPUParticles2D.new()
    fx.position = Vector2(240, 140)
    fx.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
    fx.emission_rect_extents = Vector2(240, 130)
    fx.amount = 16
    fx.lifetime = 4.2
    fx.gravity = Vector2.ZERO
    fx.direction = Vector2(0, -1)
    fx.spread = 180.0
    fx.initial_velocity_min = 4.0
    fx.initial_velocity_max = 10.0
    fx.scale_amount_min = 1.5
    fx.scale_amount_max = 2.5
    fx.color = Color(0.55, 0.88, 0.72, 0.30)
    add_child(fx)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)

    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(336, 232)
    var pstyle := StyleBoxFlat.new()
    pstyle.bg_color = Color(0.13, 0.21, 0.21)
    pstyle.border_color = Color(0.36, 0.66, 0.54)
    pstyle.set_border_width_all(2)
    pstyle.set_corner_radius_all(8)
    pstyle.set_content_margin_all(12)
    panel.add_theme_stylebox_override("panel", pstyle)
    center.add_child(panel)

    var vbox := VBoxContainer.new()
    vbox.add_theme_constant_override("separation", 7)
    panel.add_child(vbox)

    var title := Label.new()
    title.text = "SETTINGS"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 13)
    title.add_theme_color_override("font_color", Color(0.76, 0.94, 0.84))
    vbox.add_child(title)

    var text_soft := Color(0.88, 0.94, 0.90)

    var bgm_row := HBoxContainer.new()
    bgm_row.add_theme_constant_override("separation", 6)
    var bgm_lbl := Label.new()
    bgm_lbl.text = "Musik"
    bgm_lbl.custom_minimum_size = Vector2(38, 0)
    bgm_lbl.add_theme_font_size_override("font_size", 10)
    bgm_lbl.add_theme_color_override("font_color", text_soft)
    bgm_row.add_child(bgm_lbl)

    var bgm_slider := HSlider.new()
    bgm_slider.min_value = 0.0
    bgm_slider.max_value = 1.0
    bgm_slider.step = 0.05
    bgm_slider.value = AudioManager.bgm_volume
    bgm_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    bgm_slider.value_changed.connect(_on_bgm_changed)
    bgm_row.add_child(bgm_slider)

    bgm_val_lbl = Label.new()
    bgm_val_lbl.custom_minimum_size = Vector2(32, 0)
    bgm_val_lbl.add_theme_font_size_override("font_size", 9)
    bgm_val_lbl.add_theme_color_override("font_color", text_soft)
    bgm_row.add_child(bgm_val_lbl)

    bgm_mute_btn = _styled_btn("ON", Color(0.18, 0.44, 0.34), Color(0.92, 0.98, 0.94), Color(0.38, 0.72, 0.56))
    bgm_mute_btn.custom_minimum_size = Vector2(54, 20)
    bgm_mute_btn.pressed.connect(_on_bgm_mute)
    bgm_row.add_child(bgm_mute_btn)
    vbox.add_child(bgm_row)

    var sfx_row := HBoxContainer.new()
    sfx_row.add_theme_constant_override("separation", 6)
    var sfx_lbl := Label.new()
    sfx_lbl.text = "Suara"
    sfx_lbl.custom_minimum_size = Vector2(38, 0)
    sfx_lbl.add_theme_font_size_override("font_size", 10)
    sfx_lbl.add_theme_color_override("font_color", text_soft)
    sfx_row.add_child(sfx_lbl)

    var sfx_slider := HSlider.new()
    sfx_slider.min_value = 0.0
    sfx_slider.max_value = 1.0
    sfx_slider.step = 0.05
    sfx_slider.value = AudioManager.sfx_volume
    sfx_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sfx_slider.value_changed.connect(_on_sfx_changed)
    sfx_row.add_child(sfx_slider)

    sfx_val_lbl = Label.new()
    sfx_val_lbl.custom_minimum_size = Vector2(32, 0)
    sfx_val_lbl.add_theme_font_size_override("font_size", 9)
    sfx_val_lbl.add_theme_color_override("font_color", text_soft)
    sfx_row.add_child(sfx_val_lbl)

    sfx_mute_btn = _styled_btn("ON", Color(0.18, 0.44, 0.34), Color(0.92, 0.98, 0.94), Color(0.38, 0.72, 0.56))
    sfx_mute_btn.custom_minimum_size = Vector2(54, 20)
    sfx_mute_btn.pressed.connect(_on_sfx_mute)
    sfx_row.add_child(sfx_mute_btn)
    vbox.add_child(sfx_row)

    var opt_row := HBoxContainer.new()
    opt_row.add_theme_constant_override("separation", 8)

    var test_btn := _styled_btn("Tes Suara", Color(0.18, 0.34, 0.46), Color(0.90, 0.96, 1.0), Color(0.36, 0.60, 0.78))
    test_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    test_btn.pressed.connect(_on_test_sfx)
    opt_row.add_child(test_btn)

    full_btn = _styled_btn("Layar: WINDOWED", Color(0.18, 0.34, 0.46), Color(0.90, 0.96, 1.0), Color(0.36, 0.60, 0.78))
    full_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    full_btn.pressed.connect(_on_toggle_full)
    opt_row.add_child(full_btn)
    vbox.add_child(opt_row)

    touch_btn = _styled_btn("📱 Tombol Sentuh Mobile: ON", Color(0.17, 0.40, 0.32), Color(0.90, 0.98, 0.93), Color(0.36, 0.68, 0.54))
    touch_btn.pressed.connect(_on_toggle_touch)
    vbox.add_child(touch_btn)

    reset_btn = _styled_btn("Reset Progres Save (0/300 ★)", Color(0.32, 0.16, 0.18), Color(0.96, 0.78, 0.78), Color(0.62, 0.32, 0.34))
    reset_btn.pressed.connect(_on_reset_save)
    vbox.add_child(reset_btn)

    var back_btn := _styled_btn("◀  KEMBALI", Color(0.20, 0.36, 0.30), Color(0.92, 0.98, 0.94), Color(0.42, 0.72, 0.58))
    back_btn.custom_minimum_size = Vector2(130, 24)
    back_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    back_btn.pressed.connect(_on_back)
    vbox.add_child(back_btn)

    _refresh_labels()

func _styled_btn(txt: String, bg_col: Color, fg_col: Color, bd_col: Color) -> Button:
    var b := Button.new()
    b.text = txt
    b.custom_minimum_size = Vector2(0, 22)
    b.add_theme_font_size_override("font_size", 9)
    b.add_theme_color_override("font_color", fg_col)
    b.add_theme_color_override("font_hover_color", Color.WHITE)
    var st := StyleBoxFlat.new()
    st.bg_color = bg_col
    st.border_color = bd_col
    st.set_border_width_all(1)
    st.set_corner_radius_all(5)
    var hv := st.duplicate()
    hv.bg_color = bg_col.lightened(0.12)
    b.add_theme_stylebox_override("normal", st)
    b.add_theme_stylebox_override("hover", hv)
    b.add_theme_stylebox_override("pressed", hv)
    return b

func _on_bgm_changed(v: float) -> void:
    AudioManager.bgm_volume = v
    AudioManager.bgm_muted = false
    AudioManager.apply_settings()
    AudioManager.save_settings()
    _refresh_labels()

func _on_sfx_changed(v: float) -> void:
    AudioManager.sfx_volume = v
    AudioManager.sfx_muted = false
    AudioManager.apply_settings()
    AudioManager.save_settings()
    _refresh_labels()

func _on_bgm_mute() -> void:
    AudioManager.bgm_muted = not AudioManager.bgm_muted
    AudioManager.apply_settings()
    AudioManager.save_settings()
    AudioManager.play_sfx("click")
    _refresh_labels()

func _on_sfx_mute() -> void:
    AudioManager.sfx_muted = not AudioManager.sfx_muted
    AudioManager.apply_settings()
    AudioManager.save_settings()
    AudioManager.play_sfx("click")
    _refresh_labels()

func _on_test_sfx() -> void:
    AudioManager.play_sfx("chip")

func _on_toggle_full() -> void:
    AudioManager.fullscreen = not AudioManager.fullscreen
    AudioManager.apply_settings()
    AudioManager.save_settings()
    AudioManager.play_sfx("click")
    _refresh_labels()

func _on_toggle_touch() -> void:
    if AudioManager.touch_mode == "auto":
        AudioManager.touch_mode = "on"
    elif AudioManager.touch_mode == "on":
        AudioManager.touch_mode = "off"
    else:
        AudioManager.touch_mode = "auto"
    AudioManager.save_settings()
    AudioManager.play_sfx("click")
    _refresh_labels()

func _on_reset_save() -> void:
    AudioManager.play_sfx("click")
    if not reset_confirm:
        reset_confirm = true
        reset_btn.text = "Klik Sekali Lagi Untuk Yakin Reset!"
    else:
        GameManager.reset_progress()
        reset_confirm = false
        reset_btn.text = "Progres Berhasil Direset!"
        AudioManager.play_sfx("lose")

func _on_back() -> void:
    AudioManager.play_sfx("click")
    emit_signal("back_pressed")

func _refresh_labels() -> void:
    bgm_val_lbl.text = "%d%%" % int(round(AudioManager.bgm_volume * 100.0))
    sfx_val_lbl.text = "%d%%" % int(round(AudioManager.sfx_volume * 100.0))
    bgm_mute_btn.text = "MUTED" if AudioManager.bgm_muted else "ON"
    sfx_mute_btn.text = "MUTED" if AudioManager.sfx_muted else "ON"
    full_btn.text = "Layar: FULLSCREEN" if AudioManager.fullscreen else "Layar: WINDOWED"
    touch_btn.text = "Tombol Mobile: " + ("AUTO (HP Saja)" if AudioManager.touch_mode == "auto" else AudioManager.touch_mode.to_upper())