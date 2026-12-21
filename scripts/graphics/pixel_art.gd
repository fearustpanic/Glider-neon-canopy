class_name PixelArt
extends RefCounted

const BASE_PALETTE := {
    ".": Color(0, 0, 0, 0),
    "k": Color(0.11, 0.10, 0.15, 1),
    "e": Color(0.05, 0.04, 0.08, 1),
    "h": Color(1.0, 1.0, 1.0, 1),
    "r": Color(0.95, 0.24, 0.28, 1),
    "y": Color(1.0, 0.88, 0.26, 1),
    "l": Color(0.28, 0.84, 0.36, 1),
    "L": Color(0.14, 0.56, 0.22, 1),
    "o": Color(1.0, 0.54, 0.18, 1),
    "b": Color(0.25, 0.62, 0.95, 1),
    "m": Color(0.96, 0.42, 0.72, 1),
    "a": Color(0.86, 0.82, 0.72, 1),
    "n": Color(0.32, 0.22, 0.16, 1)
}

static func from_ascii_image(rows: Array, custom_palette: Dictionary = {}) -> Image:
    var h: int = rows.size()
    var w: int = 1
    for r in rows:
        w = maxi(w, str(r).length())
    var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
    for y in range(h):
        var line: String = str(rows[y])
        for x in range(line.length()):
            var ch: String = line.substr(x, 1)
            if ch == ".":
                continue
            var col: Color = custom_palette.get(ch, BASE_PALETTE.get(ch, Color(0, 0, 0, 0)))
            img.set_pixel(x, y, col)
    return img

static func from_ascii(rows: Array, custom_palette: Dictionary = {}) -> ImageTexture:
    return ImageTexture.create_from_image(from_ascii_image(rows, custom_palette))

static func _build_glider_palette(cfg: Dictionary) -> Dictionary:
    var fur: Color = Color.from_string(str(cfg.get("fur", "#9aa1b2")), Color(0.60, 0.63, 0.70))
    var belly: Color = Color.from_string(str(cfg.get("belly", "#f4efe6")), Color(0.96, 0.94, 0.90))
    var stripe: Color = Color.from_string(str(cfg.get("stripe", "#25232e")), Color(0.15, 0.14, 0.18))
    var ear: Color = Color.from_string(str(cfg.get("ear", "#e89fb0")), Color(0.91, 0.62, 0.69))
    var glow: Color = Color.from_string(str(cfg.get("glow", "#7ef9ff")), Color(0.5, 0.97, 1.0))
    return {
        "g": fur,
        "G": fur.darkened(0.22),
        "w": belly,
        "d": stripe,
        "p": ear,
        "c": glow
    }

static func _stamp_accessory(img: Image, acc_id: String, head_x: int, head_y: int, neck_y: int) -> void:
    var overlay: Array = []
    var ox: int = head_x
    var oy: int = head_y

    match acc_id:
        "leaf_hat":
            oy = head_y - 3
            overlay = [
                "...kLk..",
                "..kllLk.",
                ".kllllk.",
                "..kkkk.."
            ]
        "flower_crown":
            oy = head_y - 2
            overlay = [
                ".m.y.m..",
                "klmlmlk.",
                ".kkkkk.."
            ]
        "mushroom_hat":
            oy = head_y - 4
            overlay = [
                "..krrk..",
                ".krhrrk.",
                "krrhrrrk",
                "kaaaaaak"
            ]
        "crown":
            oy = head_y - 3
            overlay = [
                ".k.k.k..",
                ".kykyk..",
                ".kyryyk.",
                ".kkkkk.."
            ]
        "ribbon":
            ox = head_x + 4
            oy = head_y - 2
            overlay = [
                "kmkmk",
                ".kmk."
            ]
        "goggles":
            oy = head_y + 1
            overlay = [
                "kbbkbbk",
                "kbhkbhk",
                ".kk.kk."
            ]
        "red_scarf":
            oy = neck_y
            overlay = [
                ".krrrrrk",
                "krrkkrrk",
                "krk....."
            ]
        _:
            return

    for ry in range(overlay.size()):
        var line: String = str(overlay[ry])
        for rx in range(line.length()):
            var ch: String = line.substr(rx, 1)
            if ch == ".":
                continue
            var px: int = ox + rx
            var py: int = oy + ry
            if px >= 0 and px < img.get_width() and py >= 0 and py < img.get_height():
                var col: Color = BASE_PALETTE.get(ch, Color.WHITE)
                img.set_pixel(px, py, col)

static func _make_glider_tex(rows: Array, pal: Dictionary, acc_id: String, hx: int, hy: int, ny: int) -> ImageTexture:
    var img: Image = from_ascii_image(rows, pal)
    _stamp_accessory(img, acc_id, hx, hy, ny)
    return ImageTexture.create_from_image(img)

static func create_player_frames(cfg: Dictionary = {}) -> SpriteFrames:
    var pal: Dictionary = _build_glider_palette(cfg)
    var acc: String = str(cfg.get("accessory", "none"))
    var sf := SpriteFrames.new()
    if sf.has_animation("default"):
        sf.remove_animation("default")

    # 20x18 Pixel Sugar Glider: mata bulat besar berkilau (e+h), garis dahi (d), telinga pink (p), ekor lebat
    var idle := _make_glider_tex([
        "....................",
        "....................",
        "....................",
        "......pk....kp......",
        ".....kpgkddkgpk.....",
        ".....kggddddggk.....",
        "....kggheggheggk....",
        "....kggeewwgeegk....",
        "...kggwwwppwwwggk...",
        "..kddgwwwwwwwwggk...",
        ".kddGgwwwwwwwwgGk...",
        "kddG..kggwwwwwgk....",
        "kdd...kggwwwwwgk....",
        "kd....kGgwwwwgGk....",
        "......kGg....gGk....",
        "......kpk....kpk....",
        "....................",
        "...................."
    ], pal, acc, 6, 4, 9)

    var run1 := _make_glider_tex([
        "....................",
        "....................",
        "....................",
        ".......pk....kp.....",
        "......kpgkddkgpk....",
        "......kggddddggk....",
        ".....kggheggheggk...",
        ".....kggeewwgeegk...",
        "....kggwwwppwwwggk..",
        ".kdkdgwwwwwwwwggk...",
        "kddGggwwwwwwwwgGk...",
        "kdd...kggwwwwwgk....",
        ".....kggwwwwwwgk....",
        "....kGgk....kgGk....",
        "...kpk........kpk...",
        "....................",
        "....................",
        "...................."
    ], pal, acc, 7, 4, 9)

    var run2 := _make_glider_tex([
        "....................",
        "....................",
        "....................",
        "......pk....kp......",
        ".....kpgkddkgpk.....",
        ".....kggddddggk.....",
        "....kggheggheggk....",
        "....kggeewwgeegk....",
        "...kggwwwppwwwggk...",
        "kddkdgwwwwwwwwggk...",
        "kdd.ggwwwwwwwwgGk...",
        ".....kggwwwwwwgk....",
        "......kggwwwwgk.....",
        "......kGg..kgGk.....",
        ".......kpk..kpk.....",
        "....................",
        "....................",
        "...................."
    ], pal, acc, 6, 4, 9)

    var jump := _make_glider_tex([
        "....................",
        "....................",
        "......pk....kp......",
        ".....kpgkddkgpk.....",
        ".....kggddddggk.....",
        "....kggheggheggk....",
        "....kggeewwgeegk....",
        "...kcgwwwppwwwgck...",
        "..kccgwwwwwwwwgcck..",
        "..kdd.kggwwwwggk....",
        ".kddG..kggwwggk.....",
        ".kdd..kGgk..kgGk....",
        ".....kpk......kpk...",
        "....................",
        "....................",
        "....................",
        "....................",
        "...................."
    ], pal, acc, 6, 3, 8)

    # Pose Meluncur khas Sugar Glider: selaput sayap (patagium) lebar dengan tepian berkilau
    var glide := _make_glider_tex([
        "....................",
        "....................",
        "....................",
        ".......pk....kp.....",
        "......kpgkddkgpk....",
        "..cccckggddddggkcc..",
        ".cggggggheggheggggc.",
        "cgggggggeewwgeeggggc",
        "cggwwwwwwwppwwwwgggc",
        ".ccwwwwwwwwwwwwwwcc.",
        "kddccggggggggggcc...",
        "kddG..cccccccccc....",
        ".kdd................",
        "....................",
        "....................",
        "....................",
        "....................",
        "...................."
    ], pal, acc, 7, 4, 9)

    _add_anim(sf, "idle", [idle], 4.0)
    _add_anim(sf, "run", [run1, run2], 10.0)
    _add_anim(sf, "jump", [jump], 6.0)
    _add_anim(sf, "glide", [glide], 8.0)
    _add_anim(sf, "wall", [jump], 4.0)
    return sf

static func _add_anim(sf: SpriteFrames, anim_name: String, frames: Array, fps: float) -> void:
    sf.add_animation(anim_name)
    sf.set_animation_speed(anim_name, fps)
    sf.set_animation_loop(anim_name, true)
    for tex in frames:
        sf.add_frame(anim_name, tex)

# Koleksi Alam: Nektar / Buah Cahaya
static func create_bio_chip(glow_col: Color) -> ImageTexture:
    return from_ascii([
        "....klk...",
        "...kllk...",
        "..kcccck..",
        ".kchhhcck.",
        "kchhmmmcck",
        "kchmmmmcck",
        ".kcmmmmck.",
        "..kcccck..",
        "...kkkk...",
        ".........."
    ], {"c": glow_col, "m": glow_col.lightened(0.45)})

# Musuh Alam: Tawon Hutan
static func create_drone() -> ImageTexture:
    return from_ascii([
        "...khk.khk..",
        "..khhhkhk...",
        ".kkykykykk..",
        "kkykykykykk.",
        "kkykykykykk.",
        ".kkkykykyk..",
        "....k..k....",
        "............"
    ])

# Boss Alam: Burung Hantu Badai (Chapter 5 Level 20)
static func create_mech_owl() -> ImageTexture:
    return from_ascii([
        "..kk................kk..",
        ".kaak..kkkkkkkkkk..kaak.",
        ".kbbkkkaaaaaaaaaakkkaak.",
        "kbbbaaaakkyyyykkaaaabbk.",
        "kbbbaakyyekyyekyykaabbk.",
        "kbbbaakyyhkyyhkyykaabbk.",
        "kbbbbaaaakkoookaaaabbbk.",
        ".kbbbbbbbbaaaabbbbbbbk..",
        "kkhhbbbbbbaaaabbbbbbhhkk",
        "khhhbbbbbbbbbbbbbbbbhhhk",
        ".khhkbbbbbbbbbbbbbbkhhk.",
        "..kk.kbbk......kbbk.kk..",
        ".....kook......kook....."
    ])

# Gerbang Alam: Bunga Portal Cahaya
static func create_portal(neon_col: Color, accent_col: Color) -> ImageTexture:
    return from_ascii([
        "....cccccc....",
        "..ccmmmmmmcc..",
        ".cmmhhhhhhmmc.",
        ".cmhhcccchhmc.",
        "cmhhchhhhchhmc",
        "cmhhchmmhchhmc",
        "cmhhchmmhchhmc",
        "cmhhchhhhchhmc",
        ".cmhhcccchhmc.",
        ".cmmhhhhhhmmc.",
        "..ccmmmmmmcc..",
        "....cccccc...."
    ], {"c": neon_col, "m": accent_col})

# Tile Alam: Tanah/Kayu dengan Lumut/Rumput/Salju di atas
static func create_tile_texture(base_col: Color, edge_col: Color) -> ImageTexture:
    var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
    var dark := base_col.darkened(0.32)
    var mid := base_col.lightened(0.14)
    var edge_dark := edge_col.darkened(0.25)
    for y in range(16):
        for x in range(16):
            var col := base_col
            if y == 0 or y == 1:
                col = edge_col if ((x + y) % 3 != 0) else edge_col.lightened(0.25)
            elif y == 2:
                col = edge_dark if (x % 2 == 0) else base_col
            elif y == 3 and (x % 5 == 0):
                col = edge_dark
            elif (x == 3 and y == 7) or (x == 11 and y == 11) or (x == 6 and y == 13):
                col = dark
            elif (x == 9 and y == 6) or (x == 2 and y == 12):
                col = mid
            img.set_pixel(x, y, col)
    return ImageTexture.create_from_image(img)