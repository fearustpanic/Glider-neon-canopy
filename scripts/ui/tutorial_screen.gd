extends Control

const PixelArtLib = preload("res://scripts/graphics/pixel_art.gd")

signal tutorial_done

var pip_sprite: AnimatedSprite2D
var t: float = 0.0

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    var bg := ColorRect.new()
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    bg.color = Color(0.88, 0.96, 0.92)
    add_child(bg)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)

    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(436, 236)
    var st := StyleBoxFlat.new()
    st.bg_color = Color(0.99, 0.99, 0.96)
    st.border_color = Color(0.24, 0.58, 0.44)
    st.set_border_width_all(3)
    st.set_corner_radius_all(10)
    st.set_content_margin_all(12)
    panel.add_theme_stylebox_override("panel", st)
    center.add_child(panel)

    var vbox := VBoxContainer.new()
    vbox.add_theme_constant_override("separation", 7)
    panel.add_child(vbox)

    # Judul ramah anak
    var title := Label.new()
    title.text = "✨ CARA BERMAIN BERSAMA PIP ✨"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 13)
    title.add_theme_color_override("font_color", Color(0.14, 0.36, 0.26))
    vbox.add_child(title)

    var sub := Label.new()
    sub.text = "Bisa dimainkan pakai tombol layar sentuh (HP) atau keyboard (PC)"
    sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    sub.add_theme_font_size_override("font_size", 8)
    sub.add_theme_color_override("font_color", Color(0.32, 0.48, 0.42))
    vbox.add_child(sub)

    # Grid 4 Kartu Instruksi Bergambar
    var grid := GridContainer.new()
    grid.columns = 2
    grid.add_theme_constant_override("h_separation", 8)
    grid.add_theme_constant_override("v_separation", 6)
    grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
    vbox.add_child(grid)

    _add_card(grid, "◀ ▶  LARI & PANJAT", "Tekan Kiri/Kanan (A / D).\nMenempel di dinding pohon bisa lompat lagi!", Color(0.90, 0.96, 0.99), Color(0.24, 0.56, 0.78))
    _add_card(grid, "⬆  LOMPAT & TERBANG", "Tekan Lompat (Spasi).\nTAHAN di udara untuk meluncur pakai sayap Pip!", Color(0.90, 0.98, 0.93), Color(0.22, 0.64, 0.44))
    _add_card(grid, "⚡  DASH & ⬇ TUKIK", "Tekan ⚡ (Shift/X) untuk melesat serang musuh.\nTekan ⬇ (S) di udara untuk tukik tajam!", Color(0.99, 0.95, 0.88), Color(0.84, 0.52, 0.18))
    _add_card(grid, "★  MENANG & 3 BINTANG", "Capai Gerbang Bunga (★1), ambil 80% Nektar (★2),\ndan selesaikan cepat atau tanpa kena musuh (★3)!", Color(0.98, 0.92, 0.96), Color(0.76, 0.36, 0.56))

    # Footer dengan Pip + Tombol Mulai Besar
    var foot := HBoxContainer.new()
    foot.alignment = BoxContainer.ALIGNMENT_CENTER
    foot.add_theme_constant_override("separation", 12)
    vbox.add_child(foot)

    var holder := Control.new()
    holder.custom_minimum_size = Vector2(36, 28)
    pip_sprite = AnimatedSprite2D.new()
    pip_sprite.sprite_frames = PixelArtLib.create_player_frames(GameManager.custom_glider)
    pip_sprite.play("glide")
    pip_sprite.position = Vector2(18, 14)
    pip_sprite.scale = Vector2(1.7, 1.7)
    holder.add_child(pip_sprite)
    foot.add_child(holder)

    var go_btn := Button.new()
    go_btn.text = "▶  MENGERTI, AYO MULAI!"
    go_btn.custom_minimum_size = Vector2(195, 28)
    go_btn.add_theme_font_size_override("font_size", 11)
    go_btn.add_theme_color_override("font_color", Color.WHITE)
    var bst := StyleBoxFlat.new()
    bst.bg_color = Color(0.18, 0.56, 0.38)
    bst.border_color = Color(0.10, 0.38, 0.25)
    bst.set_border_width_all(2)
    bst.set_corner_radius_all(6)
    var bhov := bst.duplicate()
    bhov.bg_color = Color(0.24, 0.66, 0.46)
    go_btn.add_theme_stylebox_override("normal", bst)
    go_btn.add_theme_stylebox_override("hover", bhov)
    go_btn.add_theme_stylebox_override("pressed", bhov)
    go_btn.pressed.connect(_on_done)
    foot.add_child(go_btn)

func _add_card(parent: GridContainer, heading: String, desc: String, bg_col: Color, border_col: Color) -> void:
    var p := PanelContainer.new()
    p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    p.size_flags_vertical = Control.SIZE_EXPAND_FILL
    var st := StyleBoxFlat.new()
    st.bg_color = bg_col
    st.border_color = border_col
    st.set_border_width_all(2)
    st.set_corner_radius_all(6)
    st.set_content_margin_all(6)
    p.add_theme_stylebox_override("panel", st)

    var vb := VBoxContainer.new()
    vb.add_theme_constant_override("separation", 2)
    p.add_child(vb)

    var hl := Label.new()
    hl.text = heading
    hl.add_theme_font_size_override("font_size", 9)
    hl.add_theme_color_override("font_color", border_col.darkened(0.25))
    vb.add_child(hl)

    var dl := Label.new()
    dl.text = desc
    dl.autowrap_mode = TextServer.AUTOWRAP_WORD
    dl.add_theme_font_size_override("font_size", 8)
    dl.add_theme_color_override("font_color", Color(0.16, 0.22, 0.24))
    vb.add_child(dl)

    parent.add_child(p)

func _process(delta: float) -> void:
    t += delta
    if pip_sprite:
        pip_sprite.position.y = 14.0 + sin(t * 4.0) * 3.0
    if Input.is_action_just_pressed("jump"):
        _on_done()

func _on_done() -> void:
    AudioManager.play_sfx("click")
    emit_signal("tutorial_done")