class_name PixelArt
extends RefCounted

static func from_pattern(rows: Array, palette: Dictionary) -> ImageTexture:
    var h := rows.size()
    var w := String(rows[0]).length()
    var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
    for y in range(h):
        var line: String = rows[y]
        for x in range(w):
            var ch := line.substr(x, 1)
            if palette.has(ch):
                img.set_pixel(x, y, palette[ch])
    return ImageTexture.create_from_image(img)

static func get_player_idle() -> ImageTexture:
    var pal := {
        "d": Color("#2a2f4f"), # garis punggung gelap
        "g": Color("#b8c2d1"), # bulu abu-abu sugar glider
        "w": Color("#f4f7ff"), # perut putih
        "e": Color("#0b0c10"), # mata bulat besar
        "p": Color("#ff79c6"), # hidung & telinga pink
        "c": Color("#00f5ff")  # kalung/visor neon cyan
    }
    var rows := [
        "....p....p..",
        "...pgddddgp.",
        "...ggddddgg.",
        "..ggegddgegg",
        "..ggwwwwwwgg",
        "...gwwppwwg.",
        "..ddccccccdd",
        ".dggwwwwwwgd",
        ".dggwwwwwwgd",
        "..dgwwwwwwgd",
        "...dggggggd.",
        "..dd.dd.dd..",
    ]
    return from_pattern(rows, pal)

static func get_player_glide() -> ImageTexture:
    var pal := {
        "d": Color("#2a2f4f"),
        "g": Color("#b8c2d1"),
        "w": Color("#f4f7ff"),
        "e": Color("#0b0c10"),
        "p": Color("#ff79c6"),
        "c": Color("#00f5ff")
    }
    var rows := [
        ".....p..p.....",
        "....pgddgp....",
        "dd..geggeg..dd",
        "dcccgwwwwgcccd",
        "dgggwwwwwwgggd",
        ".dggwwwwwwggd.",
        "..ddggggggdd..",
        "....dd..dd....",
    ]
    return from_pattern(rows, pal)

static func get_bio_chip() -> ImageTexture:
    var pal := {
        "c": Color("#00f5ff"),
        "w": Color("#ffffff"),
        "b": Color("#0077ff")
    }
    var rows := [
        "..bbbb..",
        ".bccccb.",
        "bcwwwwcb",
        "bcwccwcb",
        "bcwwwwcb",
        ".bccccb.",
        "..bbbb.."
    ]
    return from_pattern(rows, pal)

static func get_portal() -> ImageTexture:
    var pal := {
        "m": Color("#ff2a85"),
        "c": Color("#00f5ff"),
        "w": Color("#ffffff")
    }
    var rows := [
        "..mmmm..",
        ".mccccm.",
        "mcwwwwcm",
        "mcwccwcm",
        "mcwccwcm",
        "mcwccwcm",
        "mcwccwcm",
        "mcwwwwcm",
        ".mccccm.",
        "..mmmm.."
    ]
    return from_pattern(rows, pal)
