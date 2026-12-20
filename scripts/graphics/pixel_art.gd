class_name PixelArt
extends RefCounted

const PALETTE := {
    ".": Color(0, 0, 0, 0),
    "k": Color(0.08, 0.06, 0.16, 1),
    "g": Color(0.55, 0.62, 0.80, 1),
    "d": Color(0.18, 0.17, 0.32, 1),
    "w": Color(0.95, 0.97, 1.0, 1),
    "e": Color(0.04, 0.04, 0.10, 1),
    "p": Color(1.0, 0.45, 0.68, 1),
    "c": Color(0.1, 1.0, 1.0, 1),
    "m": Color(1.0, 0.2, 0.55, 1),
    "y": Color(1.0, 0.9, 0.25, 1),
    "r": Color(1.0, 0.18, 0.25, 1),
    "b": Color(0.15, 0.20, 0.35, 1),
    "s": Color(0.75, 0.85, 0.95, 1)
}

static func from_ascii(rows: Array, custom_palette: Dictionary = {}) -> ImageTexture:
    var h := rows.size()
    var w := 1
    for r in rows:
        w = maxi(w, str(r).length())
    var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
    for y in range(h):
        var line: String = rows[y]
        for x in range(line.length()):
            var ch := line.substr(x, 1)
            var col: Color = custom_palette.get(ch, PALETTE.get(ch, Color(0, 0, 0, 0)))
            img.set_pixel(x, y, col)
    return ImageTexture.create_from_image(img)

static func create_player_frames() -> SpriteFrames:
    var sf := SpriteFrames.new()
    if sf.has_animation("default"):
        sf.remove_animation("default")

    var idle := from_ascii([
        "................",
        "......pk..kp....",
        ".....kggddggk...",
        ".....kgwggwgk...",
        ".....kgeggegk...",
        "....kggwppwggk..",
        "...kdgwwwwwwgk..",
        "..kddgwwwwwggk..",
        ".kdd.kggggggk...",
        "kdd..kggwwggk...",
        "kd...kggwwggk...",
        ".....kgg..ggk...",
        ".....kpk..kpk...",
        "................"
    ])

    var run1 := from_ascii([
        "................",
        ".......pk..kp...",
        "......kggddggk..",
        "......kgwggwgk..",
        "......kgeggegk..",
        ".....kggwppwggk.",
        "..kdkdgwwwwwwgk.",
        ".kddggwwwwwggk..",
        "kdd..kggggggk...",
        "....kggwwwggk...",
        "...kggk...kggk..",
        "..kpk......kpk..",
        "................",
        "................"
    ])

    var run2 := from_ascii([
        "................",
        "......pk..kp....",
        ".....kggddggk...",
        ".....kgwggwgk...",
        ".....kgeggegk...",
        "....kggwppwggk..",
        ".kdkdgwwwwwwgk..",
        "kdd.ggwwwwwggk..",
        "....kgggggggk...",
        ".....kggwwggk...",
        ".....kgg..ggk...",
        "......kpk.kpk...",
        "................",
        "................"
    ])

    var jump := from_ascii([
        "......pk..kp....",
        ".....kggddggk...",
        ".....kgwggwgk...",
        ".....kgeggegk...",
        "....kggwppwggk..",
        "...kcgwwwwwwgck.",
        "..kccgwwwwwggck.",
        "..kd.kggggggk...",
        ".kdd..kggwwggk..",
        ".kd..kgg...ggk..",
        "....kpk.....kpk.",
        "................",
        "................",
        "................"
    ])

    # Pose khas Sugar Glider meluncur (sayap patagium neon cyan terbentang)
    var glide := from_ascii([
        "................",
        "................",
        "......pk..kp....",
        "..cccckggddggkcc",
        ".cgggggwwggwwggc",
        "cggggggegggegggc",
        "cggwwwwppwwwwggc",
        ".ccwwwwwwwwwwcc.",
        "kddccggggggcc...",
        "kddd.cccccc.....",
        ".kdd............",
        "................",
        "................",
        "................"
    ])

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

static func create_bio_chip(neon_col: Color) -> ImageTexture:
    return from_ascii([
        "....cc....",
        "...cwwc...",
        "..cwmmwc..",
        ".cwmwwmwc.",
        "cwmwwwwmwc",
        "cwmwwwwmwc",
        ".cwmwwmwc.",
        "..cwmmwc..",
        "...cwwc...",
        "....cc...."
    ], {"c": neon_col, "m": neon_col.lightened(0.45)})

static func create_drone() -> ImageTexture:
    return from_ascii([
        "....kkkk....",
        "..kkbbbbkk..",
        ".kbbssssbbk.",
        "kbbsrrrrsbbk",
        "kbbsryyrsbbk",
        ".kbbssssbbk.",
        "..kkmmmmkk..",
        "...m....m..."
    ])

static func create_mech_owl() -> ImageTexture:
    return from_ascii([
        "..kk................kk..",
        ".kmmk..kkkkkkkkkk..kmmk.",
        ".kbbkkksssssssssskkkbbk.",
        "kbbbssskkrrrrkksssbbbk..",
        "kbbbskrrryykrrrykssbbbk.",
        "kbbbskrrryykrrrykssbbbk.",
        "kbbbbssskkyykksssbbbbbk.",
        ".kbbbbbbbbssbbbbbbbbbk..",
        "kkccbbbbbbssbbbbbbcckk..",
        "kcccbbbbbbbbbbbbbbccck..",
        ".kcckbbbbbbbbbbbbkcck...",
        "..kk.kbbk....kbbk.kk....",
        ".....kmmk....kmmk......."
    ])

static func create_portal(neon_col: Color, accent_col: Color) -> ImageTexture:
    return from_ascii([
        "....cccccc....",
        "..ccmmmmmmcc..",
        ".cmmwwwwwwmmc.",
        ".cmwwccccwwmc.",
        "cmwwcwwwwcwwmc",
        "cmwwcwmmwcwwmc",
        "cmwwcwmmwcwwmc",
        "cmwwcwwwwcwwmc",
        ".cmwwccccwwmc.",
        ".cmmwwwwwwmmc.",
        "..ccmmmmmmcc..",
        "....cccccc...."
    ], {"c": neon_col, "m": accent_col})

static func create_tile_texture(base_col: Color, edge_col: Color) -> ImageTexture:
    var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
    var dark := base_col.darkened(0.35)
    var mid := base_col.lightened(0.12)
    for y in range(16):
        for x in range(16):
            var col := base_col
            if y == 0 or y == 1:
                col = edge_col if (x % 4 != 0) else edge_col.lightened(0.4)
            elif y == 2:
                col = dark
            elif x == 0 or y == 15:
                col = dark
            elif (x == 7 and y > 4 and y < 13) or (y == 8 and x > 2 and x < 14):
                col = mid
            elif (x == 11 and y == 5) or (x == 4 and y == 11):
                col = edge_col * 0.55
            img.set_pixel(x, y, col)
    return ImageTexture.create_from_image(img)