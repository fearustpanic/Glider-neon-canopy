extends Control

signal back_pressed

var bgm_val_lbl: Label
var sfx_val_lbl: Label
var bgm_mute_btn: Button
var sfx_mute_btn: Button
var full_btn: Button
var reset_btn: Button
var reset_confirm: bool = false

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var bg := ColorRect.new()
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    bg.color = Color(0.03, 0.04, 0.11, 0.96)
    add_child(bg)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)

    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(310, 220)
    var pstyle := StyleBoxFlat.new()
    pstyle.bg_color = Color(0.06, 0.08, 0.18)
    pstyle.border_color = Color(0.0, 0.95, 1.0)
    pstyle.set_border_width_all(2)
    pstyle.set_corner_radius_all(6)
    pstyle.set_content_margin_all(12)
    panel.add_theme_stylebox_override("panel", pstyle)
    center.add_child(panel)

    var vbox := VBoxContainer.new()
    vbox.add_theme_constant_override("separation", 8)
    panel.add_child(vbox)

    var title := Label.new()
    title.text = "⚙  SETTINGS"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 14)
    title.add_theme_color_override("font_color", Color(0.0, 0.95, 1.0))
    vbox.add_child(title)

    # Baris BGM Volume
    var bgm_row := HBoxContainer.new()
    bgm_row.add_theme_constant_override("separation", 6)
    var bgm_lbl := Label.new()
    bgm_lbl.text = "BGM"
    bgm_lbl.custom_minimum_size = Vector2(34, 0)
    bgm_lbl.add_theme_font_size_override("font_size", 10)
    bgm_row.add_child(bgm_lbl)

    var bgm_slider := HSlider.new()
    bgm_slider.min_value = 0.0
    bgm_slider.max_value = 1.0
    bgm_slider.step = 0.05
    bgm_slider.value = AudioManager.bgm_volume
    bgm_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    bgm_slider.value_changed.connect(func(v: float):
        AudioManager.bgm_volume = v
        AudioManager.bgm_muted = false
        AudioManager.apply_settings()
        AudioManager.save_settings()
        _refresh_labels()
    )
    bgm_row.add_child(bgm_slider)

    bgm_val_lbl = Label.new()
    bgm_val_lbl.custom_minimum_size = Vector2(32, 0)
    bgm_val_lbl.add_theme_font_size_override("font_size", 9)
    bgm_row.add_child(bgm_val_lbl)

    bgm_mute_btn = Button.new()
    bgm_mute_btn.custom_minimum_size = Vector2(52, 20)
    bgm_mute_btn.add_theme_font_size_override("font_size", 9)
    bgm_mute_btn.pressed.connect(func():
        AudioManager.bgm_muted = not AudioManager.bgm_muted
        AudioManager.apply_settings()
        AudioManager.save_settings()
        AudioManager.play_sfx("click")
        _refresh_labels()
    )
    bgm_row.add_child(bgm_mute_btn)
    vbox.add_child(bgm_row)

    # Baris SFX Volume
    var sfx_row := HBoxContainer.new()
    sfx_row.add_theme_constant_override("separation", 6)
    var sfx_lbl := Label.new()
    sfx_lbl.text = "SFX"
    sfx_lbl.custom_minimum_size = Vector2(34, 0)
    sfx_lbl.add_theme_font_size_override("font_size", 10)
    sfx_row.add_child(sfx_lbl)

    var sfx_slider := HSlider.new()
    sfx_slider.min_value = 0.0
    sfx_slider.max_value = 1.0
    sfx_slider.step = 0.05
    sfx_slider.value = AudioManager.sfx_volume
    sfx_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sfx_slider.value_changed.connect(func(v: float):
        AudioManager.sfx_volume = v
        AudioManager.sfx_muted = false
        AudioManager.apply_settings()
        AudioManager.save_settings()
        _refresh_labels()
    )
    sfx_row.add_child(sfx_slider)

    sfx_val_lbl = Label.new()
    sfx_val_lbl.custom_minimum_size = Vector2(32, 0)
    sfx_val_lbl.add_theme_font_size_override("font_size", 9)
    sfx_row.add_child(sfx_val_lbl)

    sfx_mute_btn = Button.new()
    sfx_mute_btn.custom_minimum_size = Vector2(52, 20)
    sfx_mute_btn.add_theme_font_size_override("font_size", 9)
    sfx_mute_btn.pressed.connect(func():
        AudioManager.sfx_muted = not AudioManager.sfx_muted
        AudioManager.apply_settings()
        AudioManager.save_settings()
        AudioManager.play_sfx("click")
        _refresh_labels()
    )
    sfx_row.add_child(sfx_mute_btn)
    vbox.add_child(sfx_row)

    # Baris Test SFX & Fullscreen
    var opt_row := HBoxContainer.new()
    opt_row.add_theme_constant_override("separation", 8)

    var test_btn := Button.new()
    test_btn.text = "♪ Test SFX"
    test_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    test_btn.add_theme_font_size_override("font_size", 9)
    test_btn.pressed.connect(func(): AudioManager.play_sfx("chip"))
    opt_row.add_child(test_btn)

    full_btn = Button.new()
    full_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    full_btn.add_theme_font_size_override("font_size", 9)
    full_btn.pressed.connect(func():
        AudioManager.fullscreen = not AudioManager.fullscreen
        AudioManager.apply_settings()
        AudioManager.save_settings()
        AudioManager.play_sfx("click")
        _refresh_labels()
    )
    opt_row.add_child(full_btn)
    vbox.add_child(opt_row)

    # Tombol Reset Save (Konfirmasi 2 klik)
    reset_btn = Button.new()
    reset_btn.text = "Reset Progres Save (0/300 ★)"
    reset_btn.add_theme_font_size_override("font_size", 9)
    reset_btn.add_theme_color_override("font_color", Color(1.0, 0.45, 0.5))
    reset_btn.pressed.connect(func():
        AudioManager.play_sfx("click")
        if not reset_confirm:
            reset_confirm = true
            reset_btn.text = "Klik Sekali Lagi Untuk Yakin Reset!"
        else:
            GameManager.reset_progress()
            reset_confirm = false
            reset_btn.text = "Progres Berhasil Direset!"
            AudioManager.play_sfx("lose")
    )
    vbox.add_child(reset_btn)

    # Info Kontrol
    var ctrl_info := Label.new()
    ctrl_info.text = "Kontrol: A/D/Panah = Lari • Tahan Spasi/W = Lompat & Meluncur • R = Ulang"
    ctrl_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    ctrl_info.add_theme_font_size_override("font_size", 8)
    ctrl_info.add_theme_color_override("font_color", Color(0.75, 0.85, 1.0, 0.8))
    vbox.add_child(ctrl_info)

    # Tombol Kembali
    var back_btn := Button.new()
    back_btn.text = "◀  KEMBALI"
    back_btn.custom_minimum_size = Vector2(120, 24)
    back_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    back_btn.add_theme_font_size_override("font_size", 10)
    back_btn.pressed.connect(func():
        AudioManager.play_sfx("click")
        emit_signal("back_pressed")
    )
    vbox.add_child(back_btn)

    _refresh_labels()

func _refresh_labels() -> void:
    bgm_val_lbl.text = "%d%%" % int(round(AudioManager.bgm_volume * 100.0))
    sfx_val_lbl.text = "%d%%" % int(round(AudioManager.sfx_volume * 100.0))
    bgm_mute_btn.text = "MUTED" if AudioManager.bgm_muted else "ON"
    sfx_mute_btn.text = "MUTED" if AudioManager.sfx_muted else "ON"
    full_btn.text = "Layar: FULLSCREEN" if AudioManager.fullscreen else "Layar: WINDOWED"