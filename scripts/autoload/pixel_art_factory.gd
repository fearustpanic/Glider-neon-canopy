extends Node

const PIP_PALETTE := {
    ".": Color(0, 0, 0, 0),
    "d": Color(0.14, 0.15, 0.22), # garis gelap/punggung
    "g": Color(0.62, 0.66, 0.74), # bulu abu sugar glider
    "l": Color(0.94, 0.95, 0.98), # perut & pipi putih
    "k": Color(0.05, 0.05, 0.08), # mata hitam besar
    "p": Color(1.0, 0.58, 0.72),  # telinga & hidung pink
    "c": Color(0.15, 1.0, 0.95),  # kalung/trim neon cyan
    "m": Color(1.0, 0.25, 0.80)   # aksen sayap magenta
}

func make_tex_from_grid(grid: Array, palette: Dictionary) -> ImageTexture:
    var h := grid.size()
    var w := String(grid[0]).length()
    var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
    for y in range(h):
        var row: String = grid[y]
        for x in range(w):
            var ch := row.substr(x, 1)
            img.set_pixel(x, y, palette.get(ch, Color(0, 0, 0, 0)))
    return ImageTexture.create_from_image(img)

func make_pip_sprite_frames() -> SpriteFrames:
    var sf := SpriteFrames.new()
    if sf.has_animation("default"):
        sf.remove_animation("default")

    var idle_tex := make_tex_from_grid([
        "................",
        "...dd......dd...",
        "..dppd....dppd..",
        "..dggddddddggd..",
        "..dgllgggglldg..",
        "..dglkggggkldg..",
        "..dgllgppglldg..",
        "...dggggggggd...",
        "...dccccccccd...",
        "..dggllllllggd..",
        ".ddggllllllggd..",
        "dd.dgllllllgd...",
        "d..dggllllggd...",
        "....dd....dd....",
        "....pp....pp....",
        "................"
    ], PIP_PALETTE)

    var run1_tex := make_tex_from_grid([
        "................",
        "....dd....dd....",
        "...dppd..dppd...",
        "...dggddddggd...",
        "...dgllgglldg...",
        "...dglkggkldg...",
        "...dgllpplldg...",
        "....dggggggd....",
        "...dccccccccd...",
        "dd.dggllllggd...",
        ".dddggllllggd...",
        "...dgllllllgd...",
        "...dggllllggd...",
        "..dd........dd..",
        "..pp........pp..",
        "................"
    ], PIP_PALETTE)

    var run2_tex := make_tex_from_grid([
        "................",
        "....dd....dd....",
        "...dppd..dppd...",
        "...dggddddggd...",
        "...dgllgglldg...",
        "...dglkggkldg...",
        "...dgllpplldg...",
        "....dggggggd....",
        "...dccccccccd...",
        ".dddggllllggd...",
        "dd.dggllllggd...",
        "...dgllllllgd...",
        "....dggllggd....",
        ".....dd..dd.....",
        ".....pp..pp.....",
        "................"
    ], PIP_PALETTE)

    var jump_tex := make_tex_from_grid([
        "...dd......dd...",
        "..dppd....dppd..",
        "..dggddddddggd..",
        "..dgllgggglldg..",
        "..dglkggggkldg..",
        "..dgllgppglldg..",
        "...dggggggggd...",
        "..dccccccccccd..",
        ".dgggllllllgggd.",
        ".d.dgllllllgd.d.",
        "...dgllllllgd...",
        "..ddggllllggd...",
        ".dd.dd....dd....",
        "d...pp....pp....",
        "................",
        "................"
    ], PIP_PALETTE)

    var glide1_tex := make_tex_from_grid([
        "..................".substr(0, 18),
        "....dd......dd....",
        "...dppd....dppd...",
        "...dggddddddggd...",
        "...dgllgggglldg...",
        "..cdglkggggkldgc..",
        ".ccmdgllpplldgmcc.",
        "ccmmddccccccddmmcc",
        "cmmmggggggggggmmmc",
        ".ccddllllllllldcc.",
        "...ddggggggggdd...",
        "..dd..pp..pp..dd..",
        ".dd............dd.",
        ".................."
    ], PIP_PALETTE)

    var glide2_tex := make_tex_from_grid([
        "..................",
        "....dd......dd....",
        "...dppd....dppd...",
        "...dggddddddggd...",
        "..cdgllgggglldg...",
        ".ccmdglkggkldgmc..",
        "ccmmddgllpplddmmcc",
        "cmmmddccccccddmmmc",
        ".ccmmggggggggmmcc.",
        "..ccddllllllddcc..",
        "...ddggggggggdd...",
        "...d..pp..pp..d...",
        "..................",
        ".................."
    ], PIP_PALETTE)

    var wall_tex := make_tex_from_grid([
        "................",
        ".....dd..dd.....",
        "....dppddppd....",
        "....dggggggd....",
        "...dgllgglldg...",
        "...dglkggkldg...",
        "...dggggggggd...",
        "...dccccccccd...",
        "...dggllllggdd..",
        "...dgllllllgdd..",
        "...dgllllllgd...",
        "..ddggllllggd...",
        ".dd.dggggggd....",
        "d....pp..pp.....",
        "................",
        "................"
    ], PIP_PALETTE)

    _add_anim(sf, "idle", [idle_tex], 4.0)
    _add_anim(sf, "run", [run1_tex, run2_tex], 10.0)
    _add_anim(sf, "jump", [jump_tex], 6.0)
    _add_anim(sf, "glide", [glide1_tex, glide2_tex], 8.0)
    _add_anim(sf, "wall", [wall_tex], 4.0)
    return sf

func _add_anim(sf: SpriteFrames, anim_name: String, frames: Array, fps: float) -> void:
    sf.add_animation(anim_name)
    sf.set_animation_speed(anim_name, fps)
    sf.set_animation_loop(anim_name, true)
    for tex in frames:
        sf.add_frame(anim_name, tex)

func make_tile_texture(top_col: Color, body_col: Color, detail_col: Color, is_ice: bool = false) -> ImageTexture:
    var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
    for y in range(16):
        for x in range(16):
            var c := body_col
            if y <= 2:
                c = top_col
            elif y == 3:
                c = top_col.darkened(0.45)
            elif x == 0 or y == 15:
                c = body_col.darkened(0.3)
            elif (x + y) % 5 == 0 and y > 4:
                c = detail_col
            if is_ice and ((x - y) == 2 or (x - y) == -6):
                c = Color(0.85, 0.98, 1.0)
            img.set_pixel(x, y, c)
    return ImageTexture.create_from_image(img)

func make_bio_chip_texture(accent: Color) -> ImageTexture:
    var pal := {
        ".": Color(0, 0, 0, 0),
        "d": Color(0.08, 0.12, 0.18),
        "a": accent,
        "w": Color(1.0, 1.0, 0.95)
    }
    return make_tex_from_grid([
        "..a....a..",
        ".dddddddd.",
        "adwaaaawda",
        ".dawwwwad.",
        "adawddwada",
        "adawddwada",
        ".dawwwwad.",
        "adwaaaawda",
        ".dddddddd.",
        "..a....a.."
    ], pal)

func make_drone_texture() -> ImageTexture:
    var pal := {
        ".": Color(0, 0, 0, 0),
        "d": Color(0.12, 0.12, 0.18),
        "s": Color(0.45, 0.50, 0.60),
        "r": Color(1.0, 0.18, 0.28),
        "y": Color(1.0, 0.85, 0.25)
    }
    return make_tex_from_grid([
        "..yyyy..yyyy..",
        "....dd..dd....",
        "..dddddddddd..",
        ".dssssssssssd.",
        "dsddrrrrrrddsd",
        "dsdrryyyyrddsd",
        ".dssssssssssd.",
        "..dddddddddd..",
        "...d......d...",
        "..r........r.."
    ], pal)

func make_mech_owl_texture() -> ImageTexture:
    var pal := {
        ".": Color(0, 0, 0, 0),
        "d": Color(0.10, 0.12, 0.20),
        "s": Color(0.55, 0.62, 0.74),
        "c": Color(0.25, 0.95, 1.0),
        "r": Color(1.0, 0.15, 0.25),
        "y": Color(1.0, 0.85, 0.20)
    }
    return make_tex_from_grid([
        "..dd................dd..",
        ".dssd....cccccc....dssd.",
        ".dssssddddddddddddssssd.",
        "dssssssddddddddddssssssd",
        "dssssddddssssssssddddssd",
        "dssddssrrrrrrrrrrssddssd",
        "dsddssrrddyyyyddrrssddsd",
        ".ddsssrryyddddyyrsssd.d.",
        "..dsssssddyyyyddssssd...",
        "..dssssssddddddsssssd...",
        ".dsssddssssssssssddssd..",
        "dsssddssccccccccssddssd.",
        "dssddsssccccccccsssddsd.",
        "dsddsssssccccccsssssdds.",
        ".dd..dssssssssssssd..dd.",
        ".....dsssddssddsssd.....",
        "......dddd....dddd......",
        ".....yy..yy..yy..yy.....",
        "....y......yy......y....",
        "........................"
    ], pal)

func make_spike_texture(accent: Color) -> ImageTexture:
    var pal := {
        ".": Color(0, 0, 0, 0),
        "d": Color(0.16, 0.08, 0.14),
        "r": Color(1.0, 0.20, 0.35),
        "a": accent
    }
    return make_tex_from_grid([
        "...r........r...",
        "...r........r...",
        "..rar......rar..",
        "..rrr......rrr..",
        ".drard....drard.",
        ".drrrd....drrrd.",
        "ddrrrdd..ddrrrdd",
        "drrrrrd..drrrrrd",
        "dddddddddddddddd",
        "dddddddddddddddd"
    ], pal)

func make_bounce_texture(accent: Color) -> ImageTexture:
    var pal := {
        ".": Color(0, 0, 0, 0),
        "d": Color(0.14, 0.10, 0.20),
        "a": accent,
        "w": Color(1.0, 1.0, 1.0)
    }
    return make_tex_from_grid([
        "..aaaaaaaaaaaaaaaa..",
        ".awwwwwwwwwwwwwwwwa.",
        "aaaaaaaaaaaaaaaaaaaa",
        ".dddddddddddddddddd.",
        "...aa..........aa...",
        ".....aa......aa.....",
        "...aa..........aa...",
        ".dddddddddddddddddd.",
        "dddddddddddddddddddd",
        "dddddddddddddddddddd"
    ], pal)

func make_portal_texture(accent: Color) -> ImageTexture:
    var img := Image.create_empty(16, 26, false, Image.FORMAT_RGBA8)
    var center := Vector2(7.5, 12.5)
    for y in range(26):
        for x in range(16):
            var dx := (x - center.x) / 7.5
            var dy := (y - center.y) / 12.5
            var dist := sqrt(dx * dx + dy * dy)
            if dist > 1.0:
                img.set_pixel(x, y, Color(0, 0, 0, 0))
            elif dist > 0.78:
                img.set_pixel(x, y, accent)
            elif dist > 0.45:
                img.set_pixel(x, y, accent.lerp(Color.WHITE, 0.45))
            else:
                img.set_pixel(x, y, Color(1.0, 1.0, 1.0, 0.95))
    return ImageTexture.create_from_image(img)

func make_pixel_dot(col: Color, sz: int = 2) -> ImageTexture:
    var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
    img.fill(col)
    return ImageTexture.create_from_image(img)

func make_radial_light(sz: int = 96) -> GradientTexture2D:
    var g := Gradient.new()
    g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
    g.offsets = PackedFloat32Array([0.0, 1.0])
    var tex := GradientTexture2D.new()
    tex.gradient = g
    tex.width = sz
    tex.height = sz
    tex.fill = GradientTexture2D.FILL_RADIAL
    tex.fill_from = Vector2(0.5, 0.5)
    tex.fill_to = Vector2(0.5, 0.0)
    return tex