class_name PixelArt
extends RefCounted

const BASE_PALETTE := {
    ".": Color(0, 0, 0, 0),
    "k": Color(0.10, 0.09, 0.14, 1),
    "e": Color(0.04, 0.04, 0.08, 1),
    "h": Color(1.0, 1.0, 1.0, 1),
    "r": Color(0.96, 0.22, 0.30, 1),
    "y": Color(1.0, 0.90, 0.22, 1),
    "l": Color(0.28, 0.88, 0.38, 1),
    "L": Color(0.12, 0.56, 0.22, 1),
    "o": Color(1.0, 0.52, 0.16, 1),
    "b": Color(0.22, 0.64, 0.98, 1),
    "B": Color(0.10, 0.30, 0.68, 1),
    "c": Color(0.32, 0.98, 0.96, 1),
    "m": Color(0.98, 0.38, 0.74, 1),
    "v": Color(0.68, 0.32, 0.96, 1),
    "V": Color(0.38, 0.14, 0.60, 1),
    "a": Color(0.90, 0.86, 0.76, 1),
    "n": Color(0.46, 0.28, 0.16, 1),
    "i": Color(0.76, 0.96, 1.0, 1)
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

static func from_ascii_flipped(rows: Array, custom_palette: Dictionary = {}) -> ImageTexture:
    var img: Image = from_ascii_image(rows, custom_palette)
    img.flip_x()
    return ImageTexture.create_from_image(img)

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
            ox = head_x + 5
            oy = head_y - 2
            overlay = [
                "kmkmk",
                ".kmk."
            ]
        "goggles":
            ox = head_x - 1
            oy = head_y + 2
            overlay = [
                "kbbk..kbbk",
                "kbhk..kbhk",
                ".kk....kk."
            ]
        "red_scarf":
            oy = neck_y
            overlay = [
                ".krrrrrrk",
                "krrkkkrrk",
                "krk......"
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

    # 1. DIAM (IDLE) - 2 frame napas halus, duduk manis + ekor S lebat (26x22)
    var idle1 := _make_glider_tex([
        "..........................",
        "..........................",
        "..........................",
        "..........................",
        "..kkkk....................",
        ".kddddk...................",
        "kddggddk....kk......kk....",
        "kddggddk...kppkddddkppk...",
        ".kddddk....kgggddddgggk...",
        "..kkddk....kghegggghegk...",
        "....kddk...kgeewppweegk...",
        "....kddk...kwwwwkkwwwwk...",
        "...kddgk..kggwwwwwwwwgk...",
        "...kddgk.kggggwwwwwwggk...",
        "...kddgkkgggggwwwwwwggk...",
        "....kddgggggggwwwwwggk....",
        ".....kkggggGggwwwwwgk.....",
        ".......kggGgggwwwwggk.....",
        ".......kGgkggggkggkGk.....",
        ".......kppk.kppk.kppk.....",
        "........kk...kk...kk......",
        ".........................."
    ], pal, acc, 13, 7, 12)

    var idle2 := _make_glider_tex([
        "..........................",
        "..........................",
        "..........................",
        "...kkkk...................",
        "..kddddk..................",
        ".kddggddk.................",
        ".kddggddk...kk......kk....",
        "..kddddk...kppkddddkppk...",
        "...kkddk...kgggddddgggk...",
        "....kddk...kghegggghegk...",
        "....kddk...kgeewppweegk...",
        "...kddgk...kwwwwkkwwwwk...",
        "...kddgk..kggwwwwwwwwgk...",
        "...kddgk.kggggwwwwwwggk...",
        "...kddgkkgggggwwwwwwggk...",
        "....kddgggggggwwwwwggk....",
        ".....kkggggGggwwwwwgk.....",
        ".......kggGgggwwwwggk.....",
        ".......kGgkggggkggkGk.....",
        ".......kppk.kppk.kppk.....",
        "........kk...kk...kk......",
        ".........................."
    ], pal, acc, 13, 7, 12)

    # 2. LARI (RUN) - 2 frame lincah + ekor panjang membentang ke belakang
    var run1 := _make_glider_tex([
        "..........................",
        "..........................",
        "..........................",
        "..........................",
        "..........................",
        "..........................",
        "..............kk......kk..",
        ".............kppkddddkppk.",
        ".kkkkkk......kgggddddgggk.",
        "kddddddkk....kghegggghegk.",
        "kddggggddkkk.kgeewppweegk.",
        ".kkddddggggggkwwwwkkwwwwk.",
        "...kkggggggggggwwwwwwwwk..",
        ".....kggggggggggwwwwwwk...",
        ".....kggGggggggggwwwwk....",
        "....kggGk.kggggggkkggk....",
        "...kggk....kkkkkk..kggk...",
        "..kppk..............kppk..",
        "...kk................kk...",
        "..........................",
        "..........................",
        ".........................."
    ], pal, acc, 15, 7, 12)

    var run2 := _make_glider_tex([
        "..........................",
        "..........................",
        "..........................",
        "..........................",
        "..........................",
        "..............kk......kk..",
        ".............kppkddddkppk.",
        "..kkkkk......kgggddddgggk.",
        ".kdddddkk....kghegggghegk.",
        ".kddgggddkkk.kgeewppweegk.",
        "..kkdddggggggkwwwwkkwwwwk.",
        "....kggggggggggwwwwwwwwk..",
        ".....kggggggggggwwwwwwk...",
        ".....kggGggggggggwwwwk....",
        "......kggGgggggggkkggk....",
        ".......kggk..kggggk.......",
        "........kppk..kppk........",
        ".........kk....kk.........",
        "..........................",
        "..........................",
        "..........................",
        ".........................."
    ], pal, acc, 15, 6, 11)

    # 3. LOMPAT (JUMP) - Melompat ceria, perut krem terlihat, kedua tangan terangkat
    var jump := _make_glider_tex([
        "..........................",
        "..........................",
        "..........................",
        "..........................",
        "............kk......kk....",
        "...........kppkddddkppk...",
        "...........kgggddddgggk...",
        "...........kghegggghegk...",
        "...........kgeewppweegk...",
        "........kppkwwwwkkwwwwkppk",
        ".........kggkwwwwwwwwkggk.",
        "..........kgggwwwwwwgggk..",
        "...........kggwwwwwwggk...",
        ".....kkkk..kggwwwwwwggk...",
        "...kkddddkkgggwwwwwwgk....",
        "..kddggggddgggwwwwwggk....",
        ".kddggddddkggGggggkggk....",
        ".kddddkk..kggk....kppk....",
        "..kkkk....kppk.....kk.....",
        "...........kk.............",
        "..........................",
        ".........................."
    ], pal, acc, 13, 5, 10)

    # 4. MELUNCUR (GLIDE) - Persis referensi download(10): ekor lebat naik, sayap lebar & 4 cakar pink
    var glide := _make_glider_tex([
        "..........................",
        "..........................",
        ".......kkkk...............",
        ".....kkddddkk.............",
        "....kddggggddk............",
        "....kddggggddk............",
        "....kddggggddk..kpk.......",
        "....kddggggddk.kggk.......",
        ".....kddggddkkkggggk......",
        "....cckddddggggggggk......",
        "...cggggdddgkkggggggkk....",
        "..kggggggddkppkddddkppk...",
        ".kppkgggggdkgggddddgggk...",
        "..kkccgggggkghegggghegkpk.",
        "....ccgggggkgeewppweegkpk.",
        "......kggggkwwwwkkwwwwkk..",
        "......kggGggkwwwwwwwwk....",
        "......kggk...kkkkkkkk.....",
        ".....kppk.................",
        "......kk..................",
        "..........................",
        ".........................."
    ], pal, acc, 13, 11, 16)

    # 5. MEMANJAT (CLIMB / WALL) - Menempel vertikal di batang pohon/dinding
    var climb := _make_glider_tex([
        "..........................",
        "..........................",
        "..........................",
        "............kk.....kk.....",
        "...........kppkdddkppk....",
        "...........kggdddddggk....",
        "..........kghegggghegk....",
        "..........kgeewppweegk....",
        "..........kwwwwkkwwwwkppk.",
        ".........kgggwwwwwwwkggk..",
        "........kggggwwwwwwwggk...",
        "........kggGggwwwwwwgk....",
        ".......kgggGggwwwwwggk....",
        ".......kggGgggwwwwkppk....",
        ".....kkkggGggggggk.kk.....",
        "...kkddddkggggggk.........",
        "..kddggdddkggkppk.........",
        ".kddggddddkggk.kk.........",
        ".kddddkk...kk.............",
        "..kkkk....................",
        "..........................",
        ".........................."
    ], pal, acc, 13, 4, 9)

    # 6. TUKIK (DIVE) - Menukik tajam ke bawah-kanan, ekor ke atas-kiri + efek garis angin
    var dive := _make_glider_tex([
        "..........................",
        "..c.......................",
        "...ckkkk..................",
        "...kddddkk................",
        "..kddggggddk...c..........",
        "..kddggggddkk...c.........",
        "...kddggggdddkk...........",
        "....kkdddggggggkk.........",
        "......kggggggggggk........",
        ".......kgggggkkgggk.......",
        ".......kggkppkddddkppk....",
        "......kppkkgggddddgggk....",
        ".......kk.kghegggghegk....",
        "..........kgeewppweegk....",
        "..........kwwwwkkwwwwk....",
        "...........kwwwwwwwwk.....",
        "...........kppk..kppk.....",
        "............kk....kk......",
        "..........................",
        "..........................",
        "..........................",
        ".........................."
    ], pal, acc, 12, 10, 15)

    # 7. DASH (AIR DASH) - Melesat horizontal super cepat + garis angin berkilau
    var dash := _make_glider_tex([
        "..........................",
        "..........................",
        "..........................",
        "..........................",
        "..........................",
        "..cccc....................",
        "..............kk......kk..",
        ".............kppkddddkppk.",
        ".kkkkkkk.....kgggddddgggk.",
        "kdddddddcc...kghegggghegk.",
        "kddggggddkkkkkgeewppweegk.",
        ".kkddddggggggkwwwwkkwwwwk.",
        "c..kkggggggggggwwwwwwwwkk.",
        ".ccc.kggggggggggwwwwwwggpk",
        ".....kggk..kggggggggkkkpk.",
        "....kppk....kkkkkkkk...k..",
        ".....kk...................",
        "..........................",
        "..........................",
        "..........................",
        "..........................",
        ".........................."
    ], pal, acc, 15, 7, 12)

    # 8. MENANG / MENARI RIANG (VICTORY DANCE 4 FRAME)
    var victory1 := _make_glider_tex([
        "..........................",
        "..........................",
        "....y...............y.....",
        "....h......kk.....kk......",
        "..........kppkdddkppk.y...",
        "..kpk.....kggdddddggk.....",
        "..kggk....kgheggghegk.kpk.",
        "...kggk...kgeewpweegkkggk.",
        "....kggk..kwwwkpkwwwkggk..",
        ".....kggkkggwwwwwwwgggk...",
        "......kkgggwwwwwwwwwgk....",
        ".......kggwwwwwwwwwwgk.kk.",
        ".......kggwwwwwwwwwwgkddk.",
        ".......kgGwwwwwwwwwggkdddk",
        "........kgGwwwwwwwggkddk..",
        "........kggkggggggkkdk....",
        ".......kppk......kggk.....",
        "........kk........kppk....",
        "...................kk.....",
        "..........................",
        "..........................",
        ".........................."
    ], pal, acc, 11, 4, 9)

    var victory2 := _make_glider_tex([
        "..........................",
        "....h...............y.....",
        "...........kk.....kk......",
        "..........kppkdddkppk..h..",
        ".kpk......kggdddddggk..kpk",
        "..kggk....kgheggghegk.kggk",
        "...kggk...kgeewpweegkkggk.",
        "....kggk..kwwwkpkwwwkggk..",
        ".....kggkkggwwwwwwwgggk...",
        "......kkgggwwwwwwwwwgk....",
        ".......kggwwwwwwwwwwgk....",
        ".......kggwwwwwwwwwwgk.kk.",
        ".......kgGwwwwwwwwwggkddk.",
        "........kgGwwwwwwwggkdddk.",
        "........kggkggggggkkddk...",
        "........kggk......kggk....",
        ".......kppk........kppk...",
        "........kk..........kk....",
        "..........................",
        "..........................",
        "..........................",
        ".........................."
    ], pal, acc, 11, 3, 8)

    var victory3 := _make_glider_tex([
        "..........................",
        "..........................",
        ".....y.............h......",
        ".............kk.....kk....",
        "...y........kppkdddkppk...",
        ".....kpk....kggdddddggk...",
        "....kggk....kgheggghegk...",
        ".....kggk...kgeewpweegkkpk",
        "......kggk..kwwwkpkwwwkggk",
        ".......kggkkggwwwwwwwgggk.",
        "..kk....kgggwwwwwwwwwgk...",
        ".kddk...kggwwwwwwwwwwgk...",
        "kdddk...kggwwwwwwwwwwgk...",
        ".kddk...kgGwwwwwwwwwggk...",
        "..kdk....kgGwwwwwwwggk....",
        "..........kggkggggggk.....",
        ".........kggk.....kppk....",
        "........kppk.......kk.....",
        ".........kk...............",
        "..........................",
        "..........................",
        ".........................."
    ], pal, acc, 13, 4, 9)

    var victory4 := _make_glider_tex([
        "..........................",
        "..........................",
        "..........................",
        "....y...............h.....",
        "...........kk.....kk......",
        "..........kppkdddkppk.....",
        "..........kggdddddggk.....",
        "...kpk....kgheggghegk.kpk.",
        "..kggk....kgeewpweegkkggk.",
        "...kggk...kwwwkpkwwwkggk..",
        "....kggkkkggwwwwwwwgggk...",
        ".....kkggggwwwwwwwwwgk.kk.",
        "......kgggwwwwwwwwwwgkddk.",
        "......kggGwwwwwwwwwggkdddk",
        ".......kggGwwwwwwwggkddk..",
        ".......kggkgggggggkkdk....",
        ".......kppk......kppk.....",
        "........kk........kk......",
        "..........................",
        "..........................",
        "..........................",
        ".........................."
    ], pal, acc, 11, 5, 10)

    # 9. KESAKITAN / JATUH TENGKURAP DI RUMPUT (HURT)
    var hurt1 := _make_glider_tex([
        "..........................",
        "..........................",
        "..........................",
        "..........................",
        "..........................",
        "...........y......h.......",
        "..........h.y....y........",
        "..............kkrrkk......",
        ".............kppkrrkk.....",
        ".kkkkkk......kgggddggk....",
        "kddddddkk...kggkegkegk....",
        "kddggggddkkkgggkegkegk....",
        ".kkddddggggggggwwppwwgk...",
        "...kkggggggggggwwkkwwgk...",
        ".....kgggggggggwwwwwwk....",
        "....kppkggGgggggkkppk.....",
        ".....kk.kkkkkkkk..kk......",
        "..........................",
        "..........................",
        "..........................",
        "..........................",
        ".........................."
    ], pal, acc, 14, 8, 12)

    var hurt2 := _make_glider_tex([
        "..........................",
        "..........................",
        "..........................",
        "..........................",
        "..........................",
        ".........h........y.......",
        "..........y....r.y.h......",
        "..............kkrrkk......",
        ".............kppkrrkk.....",
        "..kkkkk......kgggddggk....",
        ".kdddddkk...kggkegkegk....",
        ".kddgggddkkkgggkegkegk....",
        "..kkdddggggggggwwppwwgk...",
        "...kkggggggggggwwkkwwgk...",
        ".....kgggggggggwwwwwwk....",
        "....kppkggGgggggkkppk.....",
        ".....kk.kkkkkkkk..kk......",
        "..........................",
        "..........................",
        "..........................",
        "..........................",
        ".........................."
    ], pal, acc, 14, 8, 12)

    # Daftarkan SEMUA 9 animasi Momo dengan lengkap!
    _add_anim(sf, "idle", [idle1, idle2], 3.0)
    _add_anim(sf, "run", [run1, run2], 10.0)
    _add_anim(sf, "jump", [jump], 6.0)
    _add_anim(sf, "glide", [glide], 8.0)
    _add_anim(sf, "wall", [climb], 6.0)
    _add_anim(sf, "dive", [dive], 8.0)
    _add_anim(sf, "dash", [dash], 10.0)
    _add_anim(sf, "hurt", [hurt1, hurt2], 6.0)
    _add_anim(sf, "victory", [victory1, victory2, victory3, victory4], 7.0)
    return sf
static func _add_anim(sf: SpriteFrames, anim_name: String, frames: Array, fps: float) -> void:
    sf.add_animation(anim_name)
    sf.set_animation_speed(anim_name, fps)
    sf.set_animation_loop(anim_name, true)
    for tex in frames:
        sf.add_frame(anim_name, tex)
# 25 Sprite Musuh & Rintangan Unik (5 Chapter x 5 Musuh)
static func _enemy_palette() -> Dictionary:
    return {
        ".": Color(0, 0, 0, 0),
        "k": Color(0.11, 0.08, 0.10, 1),
        "e": Color(0.05, 0.04, 0.06, 1),
        "h": Color(0.99, 0.99, 0.99, 1),
        "w": Color(0.75, 0.88, 0.95, 1),
        "W": Color(0.58, 0.74, 0.84, 1),
        "Q": Color(0.40, 0.48, 0.56, 1),
        "y": Color(0.99, 0.85, 0.24, 1),
        "Y": Color(0.92, 0.65, 0.14, 1),
        "s": Color(0.36, 0.18, 0.12, 1),
        "S": Color(0.56, 0.31, 0.18, 1),
        "r": Color(0.92, 0.22, 0.24, 1),
        "R": Color(0.68, 0.12, 0.16, 1),
        "o": Color(0.98, 0.54, 0.20, 1),
        "l": Color(0.30, 0.82, 0.26, 1),
        "L": Color(0.16, 0.56, 0.18, 1),
        "q": Color(0.84, 0.92, 0.58, 1),
        "p": Color(0.94, 0.44, 0.60, 1),
        "P": Color(0.76, 0.24, 0.42, 1),
        "v": Color(0.68, 0.26, 0.80, 1),
        "V": Color(0.46, 0.14, 0.58, 1),
        "u": Color(0.28, 0.30, 0.38, 1),
        "U": Color(0.18, 0.19, 0.26, 1),
        "t": Color(0.72, 0.40, 0.20, 1),
        "T": Color(0.48, 0.24, 0.12, 1),
        "a": Color(0.92, 0.89, 0.82, 1),
        "A": Color(0.72, 0.70, 0.66, 1),
        "b": Color(0.22, 0.68, 0.96, 1),
        "B": Color(0.10, 0.42, 0.74, 1),
        "c": Color(0.46, 0.90, 0.98, 1),
        "i": Color(0.82, 0.96, 1.00, 1),
        "n": Color(0.44, 0.28, 0.16, 1),
        "m": Color(0.96, 0.48, 0.78, 1),
        "f": Color(0.32, 0.34, 0.40, 1),
        "F": Color(0.19, 0.20, 0.25, 1)
    }

static func create_enemy_texture(enemy_id: String) -> ImageTexture:
    var ep: Dictionary = _enemy_palette()
    match enemy_id:
        # --- CHAPTER 1: TAMAN BOTANI MALAM (100% Nokturnal) ---
        "c1_bee":
            # Kumbang Tanduk Malam (Night Stag Beetle)
            return from_ascii_flipped([
                "..k....k....k...",
                ".ksk..ksk.......",
                "..kskksk..kkkk..",
                "...ksskkkVVVVkk.",
                "..ksshhkVVvvVVVk",
                ".kssesskVvvvvVVk",
                "..ksssskVVvvVVVk",
                "...kkkkkVVVVVVk.",
                "..k..k..kkkkkk..",
                ".k...k..k....k.."
            ], ep)
        "c1_rose":
            # Mawar Duri Malam
            return from_ascii([
                "......kkkk......",
                ".....kprrpk.....",
                "..kkkkpRRpkkkk..",
                ".kpprpkLLkprrpk.",
                ".kRrrpkkllkpRrk.",
                "..kkkkllLllkkk..",
                "..kLllkllkllLk..",
                "...kllLllLllk...",
                "..kLLkLllLkLLk..",
                "...kk.kLLk.kk...",
                "......kLLk......",
                "...kkkkkkkkkk...",
                "..kuuuuuuuuuuk..",
                "..kUUUUUUUUUUk..",
                "...kuuuuuuuuk...",
                "...kuUUUUUUuk...",
                "...kUUUUUUUUk...",
                "...kUUUUUUUUk...",
                "....kkkkkkkk...."
            ], ep)
        "c1_frog":
            # Katak Pohon Malam (dari referensi katak hijau)
            return from_ascii([
                "...kkkk....kkkk...",
                "..kyhhkk..kkhhyk..",
                "..kyeekk..kkeeyk..",
                "..kllllllllllllk..",
                ".kllllllllllllllk.",
                ".kllLllkllkllLllk.",
                "kllllllqqqqllllllk",
                "kLllqqqqppqqqqllLk",
                "kLllqqqppppqqqllLk",
                "kLLlqqqqppqqqqlLLk",
                ".kLLlkqqqqqqklLLk.",
                ".kLLlk.kkkk.kLLLk.",
                "..kkk........kkk.."
            ], ep)
        "c1_beetle":
            # Ngengat Bulan (Luna Moth)
            return from_ascii([
                ".kk..........kk.",
                "kqqk..k..k..kqqk",
                "kqqqk.kssk.kqqqk",
                "kqhqqkssskkqqhqk",
                ".kqqqcksskccqqk.",
                "..kqqqksskqqqk..",
                "...kccksskcck...",
                "...kqqk..kqqk...",
                "....kq....qk...."
            ], ep)
        "c1_flower":
            # Bunga Malam Merah (dari referensi tanaman karnivora merah)
            return from_ascii([
                "......kkkkkk......",
                "....kkrrrrrrkk....",
                "...kLrrrrrrRkk....",
                ".kkllrrrrrRhhhk...",
                "kllLrrrrrkhhkhhk..",
                ".kkllrrrrkkekhhk..",
                "..kLLrrrrkhkhhk...",
                "...kkllrrRkkhhk...",
                "....kLLlRRRkkkk...",
                ".....kkLLllkk.....",
                "........kllk......",
                "........kllk......",
                ".......kllk.......",
                ".......kLlk.......",
                "........kllk......",
                "....kkkkkkkkkk....",
                "...kkuuuuuuuukk...",
                "...kkUUUUUUUUkk...",
                "....kuuuuuuuuk....",
                "....kuUUUUUUuk....",
                ".....kkkkkkkk....."
            ], ep)

        # --- CHAPTER 2: RIMBA BAMBU HUJAN MALAM ---
        "c2_crab":
            # Kepiting Sungai Malam
            return from_ascii([
                "krk......krk",
                "krrk....krrk",
                ".krrkkkkrrk.",
                ".krhrrrrhrk.",
                "krrrrrrrrrrk",
                "krk.krrk.krk",
                "k...k..k...k"
            ], ep)
        "c2_spike":
            # Bambu Runcing Basah
            return from_ascii([
                "..k....k..k.",
                ".klk..klkklk",
                ".klk..klkklk",
                "kllk.kllkllk",
                "kLlk.kLlkLlk",
                "kLLkkkLLkLLk",
                "kkkkkkkkkkkk"
            ], ep)
        "c2_spider":
            # Laba-Laba Malam
            return from_ascii([
                ".....kk.....",
                "k..kkvvkk..k",
                ".kkvrkkrvkk.",
                "k.kvvvvvvk.k",
                ".kkvvvvvvkk.",
                "k..k.kk.k..k",
                "....k..k...."
            ], ep)
        "c2_dragonfly":
            # Kunang-Kunang Raksasa (Giant Firefly)
            return from_ascii([
                "...QQQQ..QQQQ...",
                "..QwWwWQQwWwWQ..",
                "...QWwWQQwWwQ...",
                ".kkkkkk..kkkk...",
                "khhhyyykkfufuk..",
                "kyyyhhkykfefuk..",
                ".kYYYYkkkfuufk..",
                "..kkkk....kkk..."
            ], ep)
        "c2_dartfrog":
            # Katak Panah Malam (dari referensi katak biru)
            return from_ascii([
                "...kkk....kkk...",
                "..kyyyk..kyyyk..",
                "..kyeekkkkeeyk..",
                "...kbbccccbbk...",
                "..kbbbbccbbbbk..",
                "..kbbkbbbbkbbk..",
                ".kaaaiiiiiiaaak.",
                ".kaaaaaaaaaaaak.",
                "..kBBbiiiibBBk..",
                "...kBbkbbkbBk...",
                "..kBBbkbbkbBBk..",
                "..kBBk.kk.kBBk..",
                "...kk......kk..."
            ], ep)

        # --- CHAPTER 3: LEMBAH PRASEJARAH MALAM (5 Hewan & Rintangan Purba Unik, Hadap Kanan) ---
        "c3_ant":
            # Mammoth Purba (Persis referensi 2d game platform.jpg: berbulu cokelat gelap + gading melengkung)
            return from_ascii([
                "......kkkkkk............",
                "....kksssssskk..........",
                "...kssSSsssssskk........",
                "..kssSSsssssSSssk...k...",
                ".knsSSsssssSSshek..khk..",
                "knnsSssssssSSsssk.khak..",
                "knkssssssssssssskkhhak..",
                ".k.kssssssssssskkhhak...",
                "...kssSSsssssskhhakk....",
                "...kssskkkkkssskkk......",
                "...ksssk...ksssk........",
                "...kTssk...kTssk........",
                "...khhkk...khhkk........",
                "....kkk.....kkk........."
            ], ep)
        "c3_cactus":
            # Batu & Tulang Duri Prasejarah
            return from_ascii([
                ".....k......k...",
                "....khk....khk..",
                ".k..khak..khak..",
                "khk.kffk.kffk.k.",
                "khakfFFfkfFFfkhk",
                ".kffFFFFkFFFFak.",
                "kfffFFhaahFFfffk",
                "kFFFFhaaehhFFFFk",
                "kFFFFFhhhhFFFFFk",
                "kkkkkkkkkkkkkkkk"
            ], ep)
        "c3_chameleon":
            # Velociraptor Malam (Pelompat Purba)
            return from_ascii([
                "..........kkkkk...",
                ".........klllylk..",
                "........kllllhllk.",
                "........kllllkkkk.",
                ".......kLLllkhhk..",
                ".kkkkkkLLlllk.....",
                "kLLLLLLllLllkpk...",
                ".kkLLLLllLllk.....",
                "...kkkkkLllk......",
                "......kLLllk......",
                ".....kLLk.kLk.....",
                ".....khhk.khhk...."
            ], ep)
        "c3_crow":
            # Pterodactyl Malam (Reptil Terbang Purba)
            return from_ascii([
                "k............k....",
                "kTk..kkkk...kTk...",
                "kTTkkttttk.kTTk...",
                ".kTTtttttTkTTk....",
                "..kttttttTkTkk....",
                "...kktttTykTTykk..",
                ".....kkttTyyhhhhk.",
                ".......kkTTkkkkk..",
                "........k..k......"
            ], ep)
        "c3_sunflower":
            # Dilophosaurus Malam (Penyembur Berjumbai)
            return from_ascii([
                "........krrk......",
                ".......kroyrk.....",
                "......kroyykkk....",
                "......krkllllyk...",
                ".......kklllhllk..",
                "......kLLllkkkkk..",
                ".....kLLlllkhhk...",
                "..kkkLLLlllk......",
                ".kLLLllLlllkpk....",
                "..kkLLllLllk......",
                "....kkLLkLLk......",
                ".....khhkhhk......"
            ], ep)

        # --- CHAPTER 4: HUTAN JAMUR & MAPLE MALAM ---
        "c4_snail":
            # Siput Jamur Malam
            return from_ascii_flipped([
                "....kvvvvk..",
                "...kvhvvvvk.",
                "..kvvmmmmvvk",
                ".kkyyvvvvvvk",
                "kyhyyyyyyyyk",
                ".kkkkkkkkkk."
            ], ep)
        "c4_thornshroom":
            # Jamur Duri Berpendar
            return from_ascii([
                "...krrrrk...",
                ".krrhrrhrrk.",
                "krryrryrrryk",
                "krrrrrrrrrrk",
                "..kaaaaaak..",
                "..kkaaakk...",
                ".kkkkkkkkkk."
            ], ep)
        "c4_spore":
            # Tarsius Malam (Primata Nokturnal Bermata Besar)
            return from_ascii([
                ".......kk..kk...",
                "......knknnknk..",
                ".....knnyhyynnk.",
                ".....knnyeyynnk.",
                "..k..knnaaaannk.",
                ".knk..knttttnk..",
                "knk...kntaatnk..",
                ".k....knttttnk..",
                "......kppkkppk..",
                ".......kk..kk..."
            ], ep)
        "c4_bat":
            # Kelelawar Maple
            return from_ascii([
                "k..........k",
                "kVk..kk..kVk",
                "kVVkVvvVkVVk",
                ".kVVryyrVVk.",
                "..kkvvvvkk..",
                "....k..k...."
            ], ep)
        "c4_cannon":
            # Bunga Spora Ungu (dari referensi tanaman ungu)
            return from_ascii([
                ".....kk...kkkk....",
                ".....klk.kvvvvkk..",
                "....kllkvvhvvvhvk.",
                "...kllkvvvvvhvvvvk",
                "...kllkvvhvvvvvhhk",
                "...kllkvvvvkkkkkkk",
                "...kLlkvvvvvhhhhhk",
                "....kLlkvvhvvVVVkk",
                "....kkLlkVVVVVVk..",
                "...kllk.kkVVVkk...",
                "...kLlk...kkkk....",
                "....kllk..........",
                ".....kllkk........",
                ".......kllk.......",
                "........kllk......",
                "....kkkkkkkkkk....",
                "...kkuuuuuuuukk...",
                "...kkUUUUUUUUkk...",
                "....kuuuuuuuuk....",
                "....kuUUUUUUuk....",
                ".....kkkkkkkk....."
            ], ep)

        # --- CHAPTER 5: PUNCAK PINUS SALJU MALAM ---
        "c5_icebug":
            # Kumbang Salju Malam (dari referensi kumbang biru)
            return from_ascii([
                ".....k....k.....",
                "...k..kkkk..k...",
                "....kkbccbkk....",
                "...kffccccffk...",
                "..k..kcccck..k..",
                ".k..kbciicbk..k.",
                "...kbcbkkbcbk...",
                "..kbbbBkkBbbbk..",
                ".k.kbbBkkBbbk.k.",
                "...kBBbkkbBBk...",
                "..k.kBBBBBBk.k..",
                ".k...kkBBkk...k.",
                ".....k.kk.k.....",
                "................"
            ], ep)
        "c5_icicle":
            # Kristal Es Tajam
            return from_ascii([
                "..k....k....",
                ".kik..kik.k.",
                ".kihk.kihkik",
                "kicik.kicick",
                "kbbikkkbbibk",
                "kBBbbbbBBbbk",
                "kkkkkkkkkkkk"
            ], ep)
        "c5_snowslime":
            # Rubah Arktik Malam (Arctic Fox Pelompat)
            return from_ascii([
                "..........k..k..",
                "..kkk....khkkhk.",
                ".khhik..khhhhhhk",
                "khhhiik.khhhhehk",
                "khhhhhikkhhhhhhk",
                ".kkhhhhhhhhhhhk.",
                "...khhhhhhhhhk..",
                "...khhikkkhhik..",
                "...kuuk...kuuk..",
                "....kk.....kk..."
            ], ep)
        "c5_hawk":
            # Burung Hantu Salju
            return from_ascii([
                "k..kk....kk..k",
                "kkhkkihhhkkhkk",
                ".khhkyekyekhhk",
                "..khhiyoiyihk.",
                "...khhiiihhk..",
                "....kii..iik..",
                ".....kk..kk..."
            ], ep)
        "c5_totem":
            # Serigala Es Malam (Ice Wolf Penembak Gelombang Es)
            return from_ascii([
                "...........k..k.",
                "..........kbkkbk",
                "..kkk....kbbccbk",
                ".kbiik..kbbchcbk",
                "kbbiiikkbbbbbbbk",
                ".kbbbbbbbbbbbhk.",
                "..kbbbbbbbbkkk..",
                "..kBBbkkkkBBbk..",
                "..kBBk....kBBk..",
                "...kk......kk..."
            ], ep)
        _:
            return create_drone()
static func create_projectile_texture(proj_col: Color) -> ImageTexture:
    return from_ascii([
        "..cccc..",
        ".cchhcc.",
        "cchhhhcc",
        "cchhhhcc",
        ".cchhcc.",
        "..cccc.."
    ], {"c": proj_col})

# Dekorasi Pot Tanaman & Flora Berwarna di Atas Platform
static func create_decor_texture(decor_type: String, col1: Color, col2: Color) -> ImageTexture:
    var ep: Dictionary = _enemy_palette()
    ep["a"] = col1
    ep["b"] = col2
    match decor_type:
        "flower":
            return from_ascii([
                "...kkkk...",
                "..kaaaak..",
                "..kabbak..",
                "..kaaaak..",
                "...kllk...",
                ".kLllllLk.",
                "..kLllLk..",
                ".kkkkkkkk.",
                ".kttttttk.",
                ".kTTTTTTk.",
                "..kttttk..",
                "..kkkkkk.."
            ], ep)
        "tulip":
            return from_ascii([
                "...k..k...",
                "..korkok..",
                "..korrok..",
                "..kRrrRk..",
                "...kkkk...",
                "....klk...",
                ".kL.klkLk.",
                "..kLllLk..",
                ".kkkkkkkk.",
                ".kttttttk.",
                ".kTTTTTTk.",
                "..kttttk..",
                "..kkkkkk.."
            ], ep)
        "daisy":
            return from_ascii([
                "...khhk...",
                ".khhkkhhk.",
                ".khhyyhhk.",
                ".khhkkhhk.",
                "...kllk...",
                ".kLllllLk.",
                "..kLllLk..",
                ".kkkkkkkk.",
                ".kttttttk.",
                ".kTTTTTTk.",
                "..kttttk..",
                "..kkkkkk.."
            ], ep)
        "monstera":
            return from_ascii([
                ".kkk....kkk.",
                "klLlk..klLlk",
                "kllLk..kLllk",
                "kl.lk..kl.lk",
                ".kllkkkkllk.",
                "..kLLllLLk..",
                "...kkllkk...",
                "..kkkkkkkk..",
                "..kttttttk..",
                "..kTTTTTTk..",
                "...kttttk...",
                "...kkkkkk..."
            ], ep)
        "mushroom":
            return from_ascii([
                ".aaaaa.",
                "aabaaab",
                "aaaaaaa",
                "..hhh..",
                "..hhh.."
            ], ep)
        "crystal":
            return from_ascii([
                "...a...",
                "..aba..",
                ".aabaa.",
                "aaabbaa",
                "aaaaaaa"
            ], ep)
        _:
            return from_ascii([
                ".a...a.",
                ".al.la.",
                "lllllll"
            ], ep)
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

static func create_drone() -> ImageTexture:
    return create_enemy_texture("c1_bee")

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

static func create_tile_texture(base_col: Color, edge_col: Color, accent_col: Color = Color(1, 0.85, 0.3)) -> ImageTexture:
    var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
    var dark := base_col.darkened(0.30)
    var mid := base_col.lightened(0.16)
    var edge_bright := edge_col.lightened(0.28)
    var edge_dark := edge_col.darkened(0.22)
    for y in range(16):
        for x in range(16):
            var col := base_col
            if y == 0:
                col = edge_bright if (x % 3 != 0) else edge_col
            elif y == 1:
                col = edge_col
            elif y == 2:
                col = edge_dark if (x % 2 == 0) else base_col
            elif y == 3 and (x % 4 == 0):
                col = edge_dark
            elif (x == 3 and y == 7) or (x == 11 and y == 11) or (x == 6 and y == 14):
                col = dark
            elif (x == 9 and y == 6) or (x == 2 and y == 12):
                col = mid
            elif (x == 13 and y == 8) or (x == 5 and y == 10):
                col = base_col.lerp(accent_col, 0.35)
            img.set_pixel(x, y, col)
    return ImageTexture.create_from_image(img)

static func create_key_texture() -> ImageTexture:
    return from_ascii([
        "...kkkk...",
        "..kyyyyk..",
        ".kyhkkhyk.",
        ".kyk..kyk.",
        "..kyyyyk..",
        "...kyyk...",
        "...kyykk..",
        "...kyyk...",
        "...kyykk..",
        "...kkkk..."
    ])

static func create_crumble_texture(base_col: Color) -> ImageTexture:
    var img := Image.create_empty(16, 12, false, Image.FORMAT_RGBA8)
    var wood := base_col.lerp(Color(0.55, 0.36, 0.20), 0.55)
    var dark := wood.darkened(0.45)
    var crack := Color(0.08, 0.06, 0.05, 1.0)
    for y in range(12):
        for x in range(16):
            var col := wood
            if y == 0 or y == 11:
                col = dark
            elif (x == 5 and y > 2 and y < 9) or (x == 6 and y > 4 and y < 10) or (x == 11 and y > 1 and y < 7):
                col = crack
            elif (x + y) % 5 == 0:
                col = wood.lightened(0.14)
            img.set_pixel(x, y, col)
    return ImageTexture.create_from_image(img)

static func create_spike_ball_texture(acc_col: Color) -> ImageTexture:
    return from_ascii([
        ".....kk.....",
        "..k..ka..k..",
        ".kakkaakak..",
        "..kaaaaaak..",
        "kkaaakkkaakk",
        "kaakahakaaak",
        "kkaaakkkaakk",
        "..kaaaaaak..",
        ".kakkaakak..",
        "..k..ka..k..",
        ".....kk....."
    ], {"a": acc_col})

static func create_wind_ring_texture(neon_col: Color) -> ImageTexture:
    return from_ascii([
        "....cccc....",
        "..cchhhhcc..",
        ".chh....hhc.",
        "ch........hc",
        "ch........hc",
        "ch........hc",
        "ch........hc",
        ".chh....hhc.",
        "..cchhhhcc..",
        "....cccc...."
    ], {"c": neon_col})

static func create_touch_button_texture(icon_name: String, bg_col: Color, pressed: bool = false) -> ImageTexture:
    var sz: int = 36
    var img := Image.create_empty(sz, sz, false, Image.FORMAT_RGBA8)
    var cx: float = float(sz - 1) * 0.5
    var cy: float = float(sz - 1) * 0.5
    var rad: float = 16.5
    var fill_col: Color = bg_col.darkened(0.18) if pressed else bg_col
    fill_col.a = 0.62 if pressed else 0.34
    var rim_col := Color(1.0, 1.0, 1.0, 0.72 if pressed else 0.42)
    var shadow_col := Color(0.0, 0.0, 0.0, 0.0)

    for y in range(sz):
        for x in range(sz):
            var dx: float = float(x) - cx
            var dy: float = float(y) - cy
            var dist: float = sqrt(dx * dx + dy * dy)
            if dist <= rad:
                if dist >= rad - 1.8:
                    img.set_pixel(x, y, rim_col)
                elif dy > 9.0:
                    img.set_pixel(x, y, fill_col.darkened(0.14))
                else:
                    img.set_pixel(x, y, fill_col)
            elif dist <= rad + 1.2 and dy > 0.0:
                img.set_pixel(x, y, shadow_col)

    var icon_rows: Array = []
    match icon_name:
        "left":
            icon_rows = [
                ".....hh...",
                "....hhh...",
                "...hhhh...",
                "..hhhhhhh.",
                ".hhhhhhhh.",
                "..hhhhhhh.",
                "...hhhh...",
                "....hhh...",
                ".....hh..."
            ]
        "right":
            icon_rows = [
                "...hh.....",
                "...hhh....",
                "...hhhh...",
                ".hhhhhhh..",
                ".hhhhhhhh.",
                ".hhhhhhh..",
                "...hhhh...",
                "...hhh....",
                "...hh....."
            ]
        "jump":
            icon_rows = [
                "....hh....",
                "...hhhh...",
                "..hhhhhh..",
                ".hhhhhhhh.",
                "hhh.hh.hhh",
                "....hh....",
                "....hh....",
                "....hh....",
                "...hhhh..."
            ]
        "dash":
            icon_rows = [
                "....hhhh..",
                "...hhhh...",
                "..hhhh....",
                ".hhhhhhhh.",
                "..hhhhhh..",
                "....hhhh..",
                "...hhhh...",
                "..hhh.....",
                ".hh......."
            ]
        "dive":
            icon_rows = [
                "...hhhh...",
                "....hh....",
                "....hh....",
                "....hh....",
                "hhh.hh.hhh",
                ".hhhhhhhh.",
                "..hhhhhh..",
                "...hhhh...",
                "....hh...."
            ]

    var ih: int = icon_rows.size()
    if ih > 0:
        var iw: int = str(icon_rows[0]).length()
        var ox: int = int((sz - iw * 2) / 2)
        var oy: int = int((sz - ih * 2) / 2) + (1 if pressed else 0)
        for ry in range(ih):
            var line: String = str(icon_rows[ry])
            for rx in range(line.length()):
                if line.substr(rx, 1) == "h":
                    for dy2 in range(2):
                        for dx2 in range(2):
                            var px: int = ox + rx * 2 + dx2
                            var py: int = oy + ry * 2 + dy2
                            if px >= 0 and px < sz and py >= 0 and py < sz:
                                img.set_pixel(px, py, Color(1.0, 1.0, 1.0, 0.78))

    return ImageTexture.create_from_image(img)

# === ASET LINGKUNGAN 2 LANTAI (Style Referensi Tanah Lumut, Papan Kayu, Jembatan, Lentera, Katak Penjaga) ===
static func create_lush_soil_tile(base_col: Color, edge_col: Color) -> ImageTexture:
    var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
    var deep: Color = base_col.darkened(0.28)
    var mid: Color = base_col.darkened(0.10)
    var speck: Color = base_col.lerp(edge_col, 0.22).darkened(0.18)
    for y in range(16):
        for x in range(16):
            var col: Color = mid
            if ((x + y * 2) % 7 == 0) or (x % 8 == 3 and y % 6 == 2):
                col = deep
            elif (x == 5 and y == 5) or (x == 12 and y == 11) or (x == 2 and y == 13):
                col = speck
            img.set_pixel(x, y, col)
    return ImageTexture.create_from_image(img)

static func create_grass_top_tile(grass_col: Color, soil_col: Color) -> ImageTexture:
    var img := Image.create_empty(16, 8, false, Image.FORMAT_RGBA8)
    var out_c := Color(0.08, 0.11, 0.11, 1.0)
    var hi: Color = grass_col.lightened(0.32)
    var mid: Color = grass_col
    var sh: Color = grass_col.darkened(0.26)
    var soil_d: Color = soil_col.darkened(0.20)
    var overhang: Array = [5, 6, 5, 4, 6, 7, 5, 4, 6, 5, 4, 6, 7, 5, 4, 5]
    for x in range(16):
        var h_lim: int = int(overhang[x])
        for y in range(8):
            if y == 0:
                img.set_pixel(x, y, out_c if (x % 3 != 1) else hi)
            elif y == 1:
                img.set_pixel(x, y, hi if (x % 2 == 0) else mid)
            elif y < h_lim - 1:
                img.set_pixel(x, y, mid if ((x + y) % 3 != 0) else sh)
            elif y == h_lim - 1:
                img.set_pixel(x, y, sh)
            elif y == h_lim:
                img.set_pixel(x, y, out_c)
            else:
                img.set_pixel(x, y, soil_d)
    return ImageTexture.create_from_image(img)

static func create_grass_bottom_tile(grass_col: Color) -> ImageTexture:
    var img := Image.create_empty(16, 6, false, Image.FORMAT_RGBA8)
    var out_c := Color(0.08, 0.11, 0.11, 1.0)
    var hi: Color = grass_col.lightened(0.18)
    var mid: Color = grass_col
    var sh: Color = grass_col.darkened(0.28)
    var rim: Array = [4, 5, 4, 3, 5, 5, 4, 3, 5, 4, 3, 5, 5, 4, 3, 4]
    for x in range(16):
        var lim: int = int(rim[x])
        for y in range(6):
            if y < lim - 2:
                img.set_pixel(x, y, sh)
            elif y == lim - 2:
                img.set_pixel(x, y, mid)
            elif y == lim - 1:
                img.set_pixel(x, y, hi if (x % 2 == 0) else mid)
            elif y == lim:
                img.set_pixel(x, y, out_c)
    return ImageTexture.create_from_image(img)

static func create_grass_side_tile(grass_col: Color, is_right: bool) -> ImageTexture:
    var img := Image.create_empty(5, 16, false, Image.FORMAT_RGBA8)
    var out_c := Color(0.08, 0.11, 0.11, 1.0)
    var hi: Color = grass_col.lightened(0.22)
    var mid: Color = grass_col
    var sh: Color = grass_col.darkened(0.25)
    for y in range(16):
        for x in range(5):
            var dx: int = (4 - x) if is_right else x
            if dx == 0:
                img.set_pixel(x, y, out_c)
            elif dx == 1:
                img.set_pixel(x, y, hi if (y % 3 == 0) else mid)
            elif dx == 2:
                img.set_pixel(x, y, mid if (y % 2 == 0) else sh)
            elif dx == 3 and (y % 3 != 1):
                img.set_pixel(x, y, sh)
            elif dx == 4 and (y % 4 == 0):
                img.set_pixel(x, y, out_c)
    return ImageTexture.create_from_image(img)

static func create_wood_plank_tile() -> ImageTexture:
    var img := Image.create_empty(16, 8, false, Image.FORMAT_RGBA8)
    var out_c := Color(0.11, 0.08, 0.09, 1.0)
    var hi := Color(0.84, 0.56, 0.34, 1.0)
    var mid := Color(0.68, 0.42, 0.24, 1.0)
    var sh := Color(0.46, 0.26, 0.15, 1.0)
    for y in range(8):
        for x in range(16):
            if y == 0 or y == 7:
                img.set_pixel(x, y, out_c)
            elif x == 0 or x == 8:
                img.set_pixel(x, y, sh)
            elif y == 1 or y == 2:
                img.set_pixel(x, y, hi)
            elif y == 3 or y == 4:
                img.set_pixel(x, y, mid if (x % 4 != 2) else hi)
            else:
                img.set_pixel(x, y, sh if (y == 6) else mid)
    return ImageTexture.create_from_image(img)

static func create_water_tile(water_col: Color) -> ImageTexture:
    var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
    var foam: Color = water_col.lightened(0.55)
    var hi: Color = water_col.lightened(0.22)
    var mid: Color = water_col
    var deep: Color = water_col.darkened(0.22)
    for y in range(16):
        for x in range(16):
            if y == 0 or y == 1:
                img.set_pixel(x, y, foam if ((x + y) % 3 != 0) else hi)
            elif y == 2:
                img.set_pixel(x, y, hi)
            elif (y == 5 and x >= 2 and x <= 6) or (y == 10 and x >= 9 and x <= 14):
                img.set_pixel(x, y, hi)
            elif (y == 8 and x >= 4 and x <= 8) or (y == 13 and x >= 1 and x <= 5):
                img.set_pixel(x, y, deep)
            else:
                img.set_pixel(x, y, mid)
    return ImageTexture.create_from_image(img)

static func create_vine_texture(leaf_col: Color) -> ImageTexture:
    var p: Dictionary = {
        ".": Color(0, 0, 0, 0),
        "k": Color(0.08, 0.12, 0.11, 1.0),
        "l": leaf_col,
        "L": leaf_col.darkened(0.26),
        "h": leaf_col.lightened(0.28)
    }
    return from_ascii([
        ".klk..k.",
        ".kLlkhlk",
        "..klkLlk",
        ".khL..lk",
        "..klk.k.",
        "..kLk...",
        "...lk...",
        "...k...."
    ], p)

static func create_bush_texture(leaf_col: Color, bloom_col: Color) -> ImageTexture:
    var p: Dictionary = {
        ".": Color(0, 0, 0, 0),
        "k": Color(0.07, 0.11, 0.11, 1.0),
        "h": leaf_col.lightened(0.30),
        "l": leaf_col,
        "L": leaf_col.darkened(0.28),
        "b": bloom_col
    }
    return from_ascii([
        ".....kkkk.......",
        "...kkhhhhkk.....",
        "..khhllllhhkk...",
        ".khlllbllhhllk..",
        "khlllllllLllblk.",
        "klLllLllllLllllk",
        "kLLllLLllLLllLLk",
        ".kkkkkkkkkkkkkk."
    ], p)

static func create_rock_texture() -> ImageTexture:
    var p: Dictionary = {
        ".": Color(0, 0, 0, 0),
        "k": Color(0.09, 0.10, 0.14, 1.0),
        "h": Color(0.68, 0.74, 0.80, 1.0),
        "m": Color(0.48, 0.54, 0.62, 1.0),
        "d": Color(0.30, 0.36, 0.44, 1.0)
    }
    return from_ascii([
        "....kkkk....",
        "..kkhhhhkk..",
        ".khhmmmmmmk.",
        "khmmdmmmmmkk",
        "kmmddmmddmmk",
        "kddddddddddk",
        ".kkkkkkkkkk."
    ], p)

static func create_lantern_shrine_texture(glow_col: Color) -> ImageTexture:
    var p: Dictionary = {
        ".": Color(0, 0, 0, 0),
        "k": Color(0.10, 0.08, 0.10, 1.0),
        "r": Color(0.84, 0.24, 0.28, 1.0),
        "R": Color(0.56, 0.14, 0.20, 1.0),
        "g": glow_col,
        "h": Color(0.96, 0.98, 1.0, 1.0),
        "l": Color(0.30, 0.78, 0.36, 1.0)
    }
    return from_ascii([
        ".....kk.....",
        "....krrk....",
        "..kkrrrrkk..",
        ".krrrrrrrrk.",
        "..kRRRRRRk..",
        "...krggrk...",
        "..kRgghgRk..",
        "..kRggggRk..",
        "...krggrk...",
        "..krrllrrk..",
        ".kRRRllRRRk.",
        ".kRRRRRRRRk.",
        "kkkkkkkkkkkk"
    ], p)

static func create_guide_frog_texture() -> ImageTexture:
    var p: Dictionary = {
        ".": Color(0, 0, 0, 0),
        "k": Color(0.10, 0.08, 0.10, 1.0),
        "b": Color(0.24, 0.62, 0.90, 1.0),
        "B": Color(0.14, 0.42, 0.70, 1.0),
        "l": Color(0.30, 0.76, 0.36, 1.0),
        "L": Color(0.16, 0.50, 0.24, 1.0),
        "a": Color(0.94, 0.88, 0.74, 1.0),
        "r": Color(0.86, 0.26, 0.26, 1.0),
        "y": Color(0.98, 0.80, 0.28, 1.0),
        "t": Color(0.68, 0.42, 0.24, 1.0),
        "T": Color(0.46, 0.26, 0.14, 1.0),
        "c": Color(0.42, 0.92, 0.98, 1.0)
    }
    return from_ascii([
        "..kkkkkkkkkk......kkk...",
        ".kbbbbbbbbbbk....ktlkt..",
        ".kBBBBBBBBBBk...kt..kt..",
        "...kkllllkk.....kt.krrk.",
        "..kllLllLllk....ktkryyrk",
        "..kLkaaaakLk...kt.kryyrk",
        "..krrrrrrrrk...kt..krrk.",
        ".krrryccyrrrk.kt....kk..",
        ".ktttttttttttkkt........",
        ".ktTttttttTttk..........",
        ".kttTttttTtttk..........",
        ".ktttTttTttttk..........",
        ".kTTTTTTTTTTTk..........",
        "..kkkkkkkkkkk..........."
    ], p)

static var _tree_cache: Dictionary = {}

static func _plot_px(img: Image, x: int, y: int, col: Color) -> void:
    if x >= 0 and x < img.get_width() and y >= 0 and y < img.get_height():
        img.set_pixel(x, y, col)

static func _fill_leaf_blob(img: Image, cx: float, cy: float, rx: float, ry: float, c_hi: Color, c_mid: Color, c_sh: Color) -> void:
    var x0: int = maxi(1, int(floor(cx - rx)))
    var x1: int = mini(img.get_width() - 2, int(ceil(cx + rx)))
    var y0: int = maxi(1, int(floor(cy - ry)))
    var y1: int = mini(img.get_height() - 2, int(ceil(cy + ry)))
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            var nx: float = (float(x) - cx) / maxf(1.0, rx)
            var ny: float = (float(y) - cy) / maxf(1.0, ry)
            var d: float = nx * nx + ny * ny
            if d <= 1.0:
                var col: Color = c_mid
                var shade: float = nx * 0.45 + ny * 0.75
                if shade < -0.22 and ((x + y) % 3 != 0 or shade < -0.48):
                    col = c_hi
                elif shade > 0.34 or (shade > 0.16 and (x + y) % 2 == 0):
                    col = c_sh
                img.set_pixel(x, y, col)

static func _draw_root_trunk(img: Image, cx: int, top_y: int, bot_y: int, half_w: int, bark: Color) -> void:
    var b_hi: Color = bark.lightened(0.24)
    var b_sh: Color = bark.darkened(0.30)
    for y in range(top_y, bot_y + 1):
        var frac: float = float(y - top_y) / maxf(1.0, float(bot_y - top_y))
        var flare: int = int(pow(frac, 2.2) * 4.0)
        var w_now: int = half_w + flare
        for x in range(cx - w_now, cx + w_now + 1):
            var col: Color = bark
            if x <= cx - w_now + 1:
                col = b_hi
            elif x >= cx + w_now - 1:
                col = b_sh
            elif (x + y * 2) % 5 == 0:
                col = b_sh
            elif (x == cx - 1 and y % 3 == 0):
                col = b_hi
            _plot_px(img, x, y, col)
    # Akar mencengkeram tanah (seperti pohon di referensi)
    _fill_leaf_blob(img, float(cx - half_w - 2), float(bot_y), 3.2, 2.0, b_hi, bark, b_sh)
    _fill_leaf_blob(img, float(cx + half_w + 2), float(bot_y), 3.2, 2.0, b_hi, bark, b_sh)
    _fill_leaf_blob(img, float(cx), float(bot_y + 1), 2.8, 1.8, b_hi, bark, b_sh)

static func _apply_pixel_outline(img: Image, outline_col: Color) -> void:
    var w: int = img.get_width()
    var h: int = img.get_height()
    var copy := img.duplicate() as Image
    for y in range(h):
        for x in range(w):
            if copy.get_pixel(x, y).a > 0.1:
                continue
            var near: bool = false
            for d in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
                var nx: int = x + d.x
                var ny: int = y + d.y
                if nx >= 0 and nx < w and ny >= 0 and ny < h:
                    if copy.get_pixel(nx, ny).a > 0.1:
                        near = true
                        break
            if near:
                img.set_pixel(x, y, outline_col)

# Generator 7 Gaya Pohon Pixel Art Detail (Referensi download (23).jpg)
static func create_tree_texture(style: String, leaf_main: Color, leaf_hi: Color, leaf_sh: Color, trunk_col: Color) -> ImageTexture:
    var key: String = "%s_%s_%s_%s_%s" % [style, leaf_main.to_html(false), leaf_hi.to_html(false), leaf_sh.to_html(false), trunk_col.to_html(false)]
    if _tree_cache.has(key):
        return _tree_cache[key]

    var w: int = 38
    var h: int = 44
    var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
    var cx: int = 19

    match style:
        "oak":
            _draw_root_trunk(img, cx, 24, 40, 3, trunk_col)
            var blobs: Array = [
                Vector4(19, 24, 13, 6),
                Vector4(10, 21, 7, 6),
                Vector4(28, 21, 7, 6),
                Vector4(19, 17, 13, 8),
                Vector4(11, 14, 7, 6),
                Vector4(27, 14, 7, 6),
                Vector4(19, 9, 9, 6),
                Vector4(14, 11, 6, 5),
                Vector4(24, 11, 6, 5)
            ]
            for b in blobs:
                _fill_leaf_blob(img, b.x, b.y, b.z, b.w, leaf_hi, leaf_main, leaf_sh)
        "autumn":
            _draw_root_trunk(img, cx, 25, 40, 3, trunk_col)
            var blobs2: Array = [
                Vector4(19, 25, 14, 6),
                Vector4(9, 20, 7, 6),
                Vector4(29, 20, 7, 6),
                Vector4(19, 17, 14, 8),
                Vector4(12, 12, 7, 6),
                Vector4(26, 12, 7, 6),
                Vector4(19, 8, 8, 5)
            ]
            for b in blobs2:
                _fill_leaf_blob(img, b.x, b.y, b.z, b.w, leaf_hi, leaf_main, leaf_sh)
            # Bintik daun emas berkilau di mahkota
            for p in [Vector2i(13, 12), Vector2i(22, 10), Vector2i(16, 17), Vector2i(26, 18), Vector2i(11, 20)]:
                _plot_px(img, p.x, p.y, leaf_hi.lightened(0.25))
        "tall_canopy":
            _draw_root_trunk(img, cx, 28, 40, 3, trunk_col)
            var blobs3: Array = [
                Vector4(19, 26, 11, 6),
                Vector4(19, 20, 10, 6),
                Vector4(19, 14, 9, 6),
                Vector4(19, 8, 7, 5),
                Vector4(14, 22, 6, 5),
                Vector4(24, 22, 6, 5),
                Vector4(15, 14, 5, 5),
                Vector4(23, 14, 5, 5)
            ]
            for b in blobs3:
                _fill_leaf_blob(img, b.x, b.y, b.z, b.w, leaf_hi, leaf_main, leaf_sh)
        "palm":
            _draw_root_trunk(img, cx, 17, 40, 2, trunk_col)
            # Garis ruas batang palem
            for ry in [21, 25, 29, 33, 37]:
                for rx in range(cx - 2, cx + 3):
                    _plot_px(img, rx, ry, trunk_col.darkened(0.35))
            # 7 Pelepah daun palem menyebar
            var fronds: Array = [
                Vector2(-13, 3), Vector2(-12, -5), Vector2(-6, -11),
                Vector2(0, -12),
                Vector2(6, -11), Vector2(12, -5), Vector2(13, 3)
            ]
            for f in fronds:
                var fv: Vector2 = f
                for step in range(1, 9):
                    var ft: float = float(step) / 8.0
                    var fx: float = float(cx) + fv.x * ft
                    var fy: float = 16.0 + fv.y * ft + ft * ft * 4.5
                    var rad: float = 3.2 - ft * 1.4
                    _fill_leaf_blob(img, fx, fy, rad, rad * 0.85, leaf_hi, leaf_main, leaf_sh)
        "pine":
            _draw_root_trunk(img, cx, 30, 40, 2, trunk_col)
            # 4 tingkat dahan pinus bertingkat
            var tiers: Array = [
                Vector3(31, 14, 7),
                Vector3(24, 12, 7),
                Vector3(17, 10, 7),
                Vector3(10, 7, 7)
            ]
            for tr in tiers:
                var ty: int = int(tr.x)
                var tw: int = int(tr.y)
                var th: int = int(tr.z)
                for row in range(th):
                    var frac: float = float(row) / maxf(1.0, float(th - 1))
                    var span: int = int(round(frac * float(tw)))
                    for dx in range(-span, span + 1):
                        var px: int = cx + dx
                        var py: int = ty - th + row
                        var col: Color = leaf_main
                        if row <= 2 and dx <= 1:
                            col = leaf_hi
                        elif row >= th - 2 or dx > span - 2:
                            col = leaf_sh
                        elif (px + py) % 4 == 0:
                            col = leaf_hi
                        _plot_px(img, px, py, col)
        "frost":
            # Pohon awan es mistis (referensi baris 3 kolom 5)
            _draw_root_trunk(img, cx, 26, 40, 3, trunk_col)
            var fblobs: Array = [
                Vector4(19, 24, 11, 6),
                Vector4(12, 20, 7, 6),
                Vector4(26, 20, 7, 6),
                Vector4(19, 15, 11, 7),
                Vector4(15, 9, 7, 6),
                Vector4(23, 10, 6, 5),
                Vector4(19, 5, 5, 4)
            ]
            for b in fblobs:
                _fill_leaf_blob(img, b.x, b.y, b.z, b.w, leaf_hi, leaf_main, leaf_sh)
        "gnarled":
            # Pohon mati bercabang tajam (referensi baris 1 kolom 1 — untuk rintangan & tabrakan)
            _draw_root_trunk(img, cx, 18, 40, 4, trunk_col)
            var b_hi: Color = trunk_col.lightened(0.22)
            var b_sh: Color = trunk_col.darkened(0.32)
            var branches: Array = [
                [Vector2(17, 20), Vector2(8, 12), Vector2(4, 7)],
                [Vector2(21, 20), Vector2(30, 12), Vector2(34, 7)],
                [Vector2(18, 19), Vector2(14, 9), Vector2(12, 4)],
                [Vector2(20, 19), Vector2(24, 9), Vector2(27, 4)],
                [Vector2(19, 18), Vector2(19, 10), Vector2(17, 5)]
            ]
            for br in branches:
                var p0: Vector2 = br[0]
                var p1: Vector2 = br[1]
                var p2: Vector2 = br[2]
                for s in range(12):
                    var t0: float = float(s) / 11.0
                    var pt: Vector2 = p0.lerp(p1, t0) if t0 < 0.55 else p1.lerp(p2, (t0 - 0.55) / 0.45)
                    var r: float = 2.4 - t0 * 1.4
                    _fill_leaf_blob(img, pt.x, pt.y, r, r, b_hi, trunk_col, b_sh)
        _:
            _draw_root_trunk(img, cx, 24, 40, 3, trunk_col)
            _fill_leaf_blob(img, 19, 16, 12, 10, leaf_hi, leaf_main, leaf_sh)

    _apply_pixel_outline(img, Color(0.08, 0.09, 0.12, 1.0))
    var tex := ImageTexture.create_from_image(img)
    _tree_cache[key] = tex
    return tex

# Kupu-Kupu Pixel Art Detail (2 frame kepak sayap — menggantikan bintik abstrak)
static func create_butterfly_frames(wing_col: Color, spot_col: Color) -> SpriteFrames:
    var pal: Dictionary = {
        ".": Color(0, 0, 0, 0),
        "k": Color(0.10, 0.08, 0.12, 1.0),
        "w": wing_col,
        "W": wing_col.darkened(0.24),
        "s": spot_col,
        "h": Color(0.98, 0.98, 0.96, 1.0)
    }
    var f_open := from_ascii([
        "..k........k..",
        ".kwwk.kk.kwwk.",
        "kwwswk..kwswwk",
        "kwshwwkkwwhswk",
        ".kWWwwkkwwWWk.",
        "..kkkWkkWkkk..",
        "..kWswkkwsWk..",
        "...kWWkkWWk...",
        "....kkkkkk...."
    ], pal)
    var f_mid := from_ascii([
        "....k....k....",
        "...kwk..kwk...",
        "..kwswkkwswk..",
        "..kwhwkkwhwk..",
        "...kWWkkWWk...",
        "...kWskksWk...",
        "....kWkkWk....",
        ".....kkkk.....",
        ".............."
    ], pal)
    var sf := SpriteFrames.new()
    if sf.has_animation("default"):
        sf.remove_animation("default")
    _add_anim(sf, "fly", [f_open, f_mid], 8.0)
    return sf

# === MAKHLUK NOKTURNAL LOBBY (Ngengat Bulan, Kunang-Kunang, Kelelawar Malam) ===
static func create_moth_frames(wing_col: Color, glow_col: Color) -> SpriteFrames:
    var pal: Dictionary = {
        ".": Color(0, 0, 0, 0),
        "k": Color(0.10, 0.09, 0.14, 1.0),
        "w": wing_col,
        "W": wing_col.darkened(0.24),
        "g": glow_col,
        "s": Color(0.55, 0.44, 0.36, 1.0)
    }
    var f1 := from_ascii([
        ".kk..........kk.",
        "kwwk..k..k..kwwk",
        "kwwwk.kssk.kwwwk",
        "kwgwwkssskkwwgwk",
        ".kwwwWksskWwwwk.",
        "..kWWwksskwWWk..",
        "...kggksskggk...",
        "...kwwk..kwwk...",
        "....kw....wk...."
    ], pal)
    var f2 := from_ascii([
        "....k......k....",
        "...kwk.kk.kwk...",
        "..kwwksssskwwk..",
        "..kwgksssskgwk..",
        "...kWWksskWWk...",
        "...kggk..kggk...",
        "....kw....wk....",
        "................",
        "................"
    ], pal)
    var sf := SpriteFrames.new()
    if sf.has_animation("default"):
        sf.remove_animation("default")
    _add_anim(sf, "fly", [f1, f2], 6.0)
    return sf

static func create_firefly_frames() -> SpriteFrames:
    var pal: Dictionary = {
        ".": Color(0, 0, 0, 0),
        "k": Color(0.10, 0.10, 0.14, 1.0),
        "w": Color(0.74, 0.88, 0.94, 0.9),
        "b": Color(0.24, 0.24, 0.32, 1.0),
        "y": Color(0.98, 0.92, 0.38, 1.0),
        "h": Color(1.0, 1.0, 0.86, 1.0),
        "g": Color(0.86, 0.94, 0.42, 0.45)
    }
    var f1 := from_ascii([
        "....kk..kk....",
        "...kwwkkwwk...",
        "....kkkkkk....",
        ".ggkkkkbbbbk..",
        "gyhhyykbhbbk..",
        "ghhhhykbbbbk..",
        ".ggkkkkbbbbk..",
        "....kk..kk...."
    ], pal)
    var f2 := from_ascii([
        "..............",
        "...kwwkkwwk...",
        "....kkkkkk....",
        "..kkkkkbbbbk..",
        ".kyyyykbbhbk..",
        ".khyyykbbbbk..",
        "..kkkkkbbbbk..",
        ".............."
    ], pal)
    var sf := SpriteFrames.new()
    if sf.has_animation("default"):
        sf.remove_animation("default")
    _add_anim(sf, "fly", [f1, f2], 7.0)
    return sf

static func create_bat_frames() -> SpriteFrames:
    var pal: Dictionary = {
        ".": Color(0, 0, 0, 0),
        "k": Color(0.08, 0.06, 0.12, 1.0),
        "v": Color(0.42, 0.30, 0.56, 1.0),
        "V": Color(0.26, 0.18, 0.38, 1.0),
        "y": Color(0.98, 0.82, 0.34, 1.0)
    }
    var f1 := from_ascii([
        "k............k",
        "kVk...kk...kVk",
        "kVVk.kVvk.kVVk",
        ".kVVkvyvykVVk.",
        "..kkVvvvvVkk..",
        "....kVvvVk....",
        ".....k..k....."
    ], pal)
    var f2 := from_ascii([
        "..............",
        ".....k..k.....",
        "...kkVvvVkk...",
        "..kVVvyvyVVk..",
        ".kVVkVvvVkVVk.",
        "kVk..kVvk..kVk",
        "k....k..k....k"
    ], pal)
    var sf := SpriteFrames.new()
    if sf.has_animation("default"):
        sf.remove_animation("default")
    _add_anim(sf, "fly", [f1, f2], 7.0)
    return sf

# === PROPERTI PRASEJARAH (Referensi 2d game platform.jpg) & JAMUR PANTUL ===
static func create_prehistoric_hut_texture() -> ImageTexture:
    var ep: Dictionary = _enemy_palette()
    return from_ascii([
        "................kk....",
        "...............kAAk...",
        "........kkkk...kffk...",
        "......kkyyyyk..kffk...",
        "....kkyyYYYYyk.kffk...",
        "...kyyYYyyYYYykfffk...",
        "..kyYYyyYYyyYYyfffk...",
        ".kyyYYyyYYyyYYyyYYyk..",
        "kYYYYYYYYYYYYYYYYYYYk.",
        ".kttkkkkkkkkkkkkkkttk.",
        ".kttkUUUuuuuuuUUUkttk.",
        ".kttkUUUuuuuuuUUUkttk.",
        ".kttkUUUUUUUUUUUUkttk.",
        ".kttkkkkkkkkkkkkkkttk.",
        ".kTTkttttttttttttkTTk.",
        ".kTTkTTTTTTTTTTTTkTTk.",
        "kkkkkkkkkkkkkkkkkkkkkk"
    ], ep)

static func create_torch_texture() -> ImageTexture:
    var ep: Dictionary = _enemy_palette()
    return from_ascii([
        "...k....",
        "..kyk...",
        ".koyyk..",
        ".kohyk..",
        "..kork..",
        "..kTTk..",
        "..kttk..",
        "..kTTk..",
        "..kttk..",
        "..kTTk..",
        "..kkkk.."
    ], ep)

static func create_log_stack_texture() -> ImageTexture:
    var ep: Dictionary = _enemy_palette()
    return from_ascii([
        "....kkkkkk......",
        "...kttttttk.....",
        "..ktkaaaaktk....",
        "..ktkaTTaktk....",
        ".kkkkaaaakkkk...",
        "kttttkttkttttk..",
        "tkaaaatttaaaakt.",
        "tkaTTatttaTTakt.",
        "tkaaaatttaaaakt.",
        ".kkkkkkkkkkkkkk."
    ], ep)

static func create_fossil_skull_texture() -> ImageTexture:
    var ep: Dictionary = _enemy_palette()
    return from_ascii([
        "..kkkkkk..",
        ".khhhhhhk.",
        "khhahhahhk",
        "khkhhhkhhk",
        "khhhhhhhhk",
        ".khhkhhhk.",
        "..kkkkkk.."
    ], ep)

static func create_bounce_mushroom_texture(cap_col: Color) -> ImageTexture:
    var p: Dictionary = {
        ".": Color(0, 0, 0, 0),
        "k": Color(0.10, 0.08, 0.12, 1.0),
        "c": cap_col,
        "C": cap_col.darkened(0.26),
        "h": Color(0.98, 0.96, 0.90, 1.0),
        "s": Color(0.88, 0.82, 0.70, 1.0),
        "S": Color(0.68, 0.60, 0.48, 1.0)
    }
    return from_ascii([
        "....kkkkkkkk....",
        "..kkcccccccckk..",
        ".kcchhcccchhcck.",
        "kccchhcccchhccck",
        "kCCCCCCCCCCCCCCk",
        ".kkkkksssskkkkk.",
        ".....ksssSk.....",
        ".....kssSSk.....",
        "....kkkkkkkk...."
    ], p)