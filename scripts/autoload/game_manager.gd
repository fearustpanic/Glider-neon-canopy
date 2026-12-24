extends Node

const TOTAL_CHAPTERS := 5
const LEVELS_PER_CHAPTER := 20
const SAVE_PATH := "user://glider_save_data.json"
const CUSTOM_PATH := "user://glider_custom.json"

const CHAPTER_THEMES := {
    1: {
        "name": "Taman Botani Malam",
        "season": "Malam Musim Semi",
        "sky_top": Color(0.06, 0.11, 0.22),
        "sky_mid": Color(0.11, 0.21, 0.32),
        "sky_bot": Color(0.18, 0.32, 0.36),
        "moon_col": Color(0.95, 0.94, 0.80),
        "neon": Color(0.45, 0.88, 0.64),
        "accent": Color(0.88, 0.56, 0.70),
        "accent2": Color(0.92, 0.84, 0.46),
        "tile_base": Color(0.24, 0.19, 0.17),
        "tile_edge": Color(0.26, 0.58, 0.36),
        "hill_far": Color(0.10, 0.20, 0.26),
        "hill_mid": Color(0.11, 0.27, 0.23),
        "ui_bg": Color(0.08, 0.14, 0.15),
        "ui_header": Color(0.13, 0.24, 0.22),
        "ui_card": Color(0.13, 0.22, 0.21),
        "ui_card_locked": Color(0.09, 0.14, 0.15),
        "ui_border": Color(0.36, 0.66, 0.52),
        "ui_text": Color(0.90, 0.95, 0.91),
        "ui_sub": Color(0.68, 0.90, 0.76),
        "weather": "petals",
        "crosswind": 0.0
    },
    2: {
        "name": "Rimba Bambu Hujan Malam",
        "season": "Malam Musim Hujan",
        "sky_top": Color(0.04, 0.10, 0.16),
        "sky_mid": Color(0.08, 0.18, 0.25),
        "sky_bot": Color(0.13, 0.28, 0.30),
        "moon_col": Color(0.80, 0.92, 0.96),
        "neon": Color(0.38, 0.88, 0.74),
        "accent": Color(0.68, 0.52, 0.82),
        "accent2": Color(0.48, 0.82, 0.90),
        "tile_base": Color(0.16, 0.22, 0.20),
        "tile_edge": Color(0.22, 0.54, 0.40),
        "hill_far": Color(0.07, 0.18, 0.22),
        "hill_mid": Color(0.08, 0.24, 0.22),
        "ui_bg": Color(0.07, 0.13, 0.17),
        "ui_header": Color(0.11, 0.22, 0.27),
        "ui_card": Color(0.11, 0.20, 0.25),
        "ui_card_locked": Color(0.08, 0.12, 0.16),
        "ui_border": Color(0.32, 0.64, 0.68),
        "ui_text": Color(0.88, 0.95, 0.96),
        "ui_sub": Color(0.60, 0.86, 0.90),
        "weather": "rain",
        "crosswind": -32.0
    },
    3: {
        "name": "Lembah Prasejarah Malam",
        "season": "Malam Jaman Purba",
        "sky_top": Color(0.11, 0.08, 0.18),
        "sky_mid": Color(0.24, 0.14, 0.22),
        "sky_bot": Color(0.42, 0.25, 0.22),
        "moon_col": Color(0.98, 0.82, 0.54),
        "neon": Color(0.96, 0.68, 0.28),
        "accent": Color(0.92, 0.46, 0.24),
        "accent2": Color(0.60, 0.80, 0.34),
        "tile_base": Color(0.34, 0.23, 0.16),
        "tile_edge": Color(0.40, 0.64, 0.26),
        "hill_far": Color(0.22, 0.15, 0.22),
        "hill_mid": Color(0.24, 0.22, 0.16),
        "ui_bg": Color(0.14, 0.10, 0.09),
        "ui_header": Color(0.25, 0.17, 0.13),
        "ui_card": Color(0.22, 0.16, 0.13),
        "ui_card_locked": Color(0.13, 0.10, 0.09),
        "ui_border": Color(0.82, 0.54, 0.28),
        "ui_text": Color(0.96, 0.92, 0.85),
        "ui_sub": Color(0.96, 0.78, 0.46),
        "weather": "embers",
        "crosswind": 0.0
    },
    4: {
        "name": "Hutan Jamur & Maple Malam",
        "season": "Malam Musim Gugur",
        "sky_top": Color(0.10, 0.06, 0.18),
        "sky_mid": Color(0.20, 0.11, 0.22),
        "sky_bot": Color(0.32, 0.18, 0.20),
        "moon_col": Color(0.98, 0.72, 0.44),
        "neon": Color(0.44, 0.86, 0.82),
        "accent": Color(0.86, 0.46, 0.32),
        "accent2": Color(0.94, 0.76, 0.38),
        "tile_base": Color(0.24, 0.15, 0.16),
        "tile_edge": Color(0.66, 0.38, 0.24),
        "hill_far": Color(0.18, 0.10, 0.19),
        "hill_mid": Color(0.22, 0.13, 0.15),
        "ui_bg": Color(0.13, 0.09, 0.14),
        "ui_header": Color(0.24, 0.14, 0.20),
        "ui_card": Color(0.21, 0.13, 0.18),
        "ui_card_locked": Color(0.12, 0.08, 0.12),
        "ui_border": Color(0.74, 0.42, 0.46),
        "ui_text": Color(0.95, 0.90, 0.92),
        "ui_sub": Color(0.94, 0.70, 0.68),
        "weather": "leaves",
        "crosswind": 20.0
    },
    5: {
        "name": "Puncak Pinus Salju Malam",
        "season": "Malam Musim Dingin",
        "sky_top": Color(0.04, 0.08, 0.18),
        "sky_mid": Color(0.08, 0.16, 0.30),
        "sky_bot": Color(0.15, 0.26, 0.40),
        "moon_col": Color(0.86, 0.95, 1.00),
        "neon": Color(0.42, 0.90, 0.82),
        "accent": Color(0.74, 0.56, 0.88),
        "accent2": Color(0.62, 0.84, 0.96),
        "tile_base": Color(0.16, 0.22, 0.34),
        "tile_edge": Color(0.76, 0.88, 0.96),
        "hill_far": Color(0.09, 0.16, 0.28),
        "hill_mid": Color(0.10, 0.24, 0.32),
        "ui_bg": Color(0.07, 0.11, 0.18),
        "ui_header": Color(0.12, 0.19, 0.30),
        "ui_card": Color(0.12, 0.18, 0.28),
        "ui_card_locked": Color(0.08, 0.11, 0.17),
        "ui_border": Color(0.40, 0.64, 0.84),
        "ui_text": Color(0.90, 0.94, 0.98),
        "ui_sub": Color(0.68, 0.86, 0.98),
        "weather": "snow",
        "crosswind": -38.0
    }
}

# 25 Hewan & Rintangan Nokturnal Berbeda di Setiap Chapter (Lv 1, 4, 8, 12, 16)
const CHAPTER_ENEMIES := {
    1: [
        {"id": "c1_bee", "name": "Kumbang Tanduk Malam", "kind": "patrol", "unlock": 1, "tip": "Injak punggungnya dari atas!"},
        {"id": "c1_rose", "name": "Mawar Duri Malam", "kind": "hazard", "unlock": 4, "tip": "Lompati / meluncur di atasnya!"},
        {"id": "c1_frog", "name": "Katak Pohon Malam", "kind": "hopper", "unlock": 8, "tip": "Waspada lompatannya di malam hari!"},
        {"id": "c1_beetle", "name": "Ngengat Bulan", "kind": "air", "unlock": 12, "tip": "Meluncur & injak di udara!"},
        {"id": "c1_flower", "name": "Bunga Malam Merah", "kind": "shooter", "unlock": 16, "tip": "Hindari tembakan serbuk malam!", "proj_col": "#e0629e"}
    ],
    2: [
        {"id": "c2_crab", "name": "Kepiting Sungai Malam", "kind": "patrol", "unlock": 1, "tip": "Aktif merayap di tanah basah!"},
        {"id": "c2_spike", "name": "Bambu Runcing Basah", "kind": "hazard", "unlock": 4, "tip": "Tajam! Jangan diinjak!"},
        {"id": "c2_spider", "name": "Laba-Laba Malam", "kind": "hopper", "unlock": 8, "tip": "Menyergap naik-turun di gelap!"},
        {"id": "c2_dragonfly", "name": "Kunang-Kunang Raksasa", "kind": "air", "unlock": 12, "tip": "Terbang berpendar di atas sungai!"},
        {"id": "c2_dartfrog", "name": "Katak Panah Malam", "kind": "shooter", "unlock": 16, "tip": "Menembak gelembung malam!", "proj_col": "#38c97a"}
    ],
    3: [
        {"id": "c3_ant", "name": "Mammoth Purba", "kind": "patrol", "unlock": 1, "tip": "Injak punggung mammoth atau dash melewatinya!"},
        {"id": "c3_cactus", "name": "Batu & Tulang Duri", "kind": "hazard", "unlock": 4, "tip": "Fosil berduri tajam, lompati!"},
        {"id": "c3_chameleon", "name": "Velociraptor Malam", "kind": "hopper", "unlock": 8, "tip": "Pemburu purba yang lincah melompat!"},
        {"id": "c3_crow", "name": "Pterodactyl Malam", "kind": "air", "unlock": 12, "tip": "Terbang menyapu langit malam purba!"},
        {"id": "c3_sunflower", "name": "Dilophosaurus Malam", "kind": "shooter", "unlock": 16, "tip": "Menyemburkan getah bercahaya!", "proj_col": "#ff8822"}
    ],
    4: [
        {"id": "c4_snail", "name": "Siput Jamur Malam", "kind": "patrol", "unlock": 1, "tip": "Injak cangkang jamurnya!"},
        {"id": "c4_thornshroom", "name": "Jamur Duri Berpendar", "kind": "hazard", "unlock": 4, "tip": "Berpendar tajam, lompati saja!"},
        {"id": "c4_spore", "name": "Tarsius Malam", "kind": "hopper", "unlock": 8, "tip": "Primata malam bermata besar yang lompat jauh!"},
        {"id": "c4_bat", "name": "Kelelawar Maple", "kind": "air", "unlock": 12, "tip": "Terbang cepat di bawah bulan!"},
        {"id": "c4_cannon", "name": "Bunga Spora Ungu", "kind": "shooter", "unlock": 16, "tip": "Hindari bola spora ungu!", "proj_col": "#b85ee0"}
    ],
    5: [
        {"id": "c5_icebug", "name": "Kumbang Salju Malam", "kind": "patrol", "unlock": 1, "tip": "Meluncur cepat di malam salju!"},
        {"id": "c5_icicle", "name": "Kristal Es Tajam", "kind": "hazard", "unlock": 4, "tip": "Kristal es tajam, lompati!"},
        {"id": "c5_snowslime", "name": "Rubah Arktik Malam", "kind": "hopper", "unlock": 8, "tip": "Rubah salju lincah di bawah aurora!"},
        {"id": "c5_hawk", "name": "Burung Hantu Salju", "kind": "air", "unlock": 12, "tip": "Mengincar dari langit malam salju!"},
        {"id": "c5_totem", "name": "Serigala Es Malam", "kind": "shooter", "unlock": 16, "tip": "Melolong menembakkan gelombang es!", "proj_col": "#58d4f0"}
    ]
}

const CHAPTER_STORIES := {
    1: {
        "intro_title": "CHAPTER 1: MALAM MUSIM SEMI DI TAMAN BOTANI",
        "intro": [
            "Saat bulan purnama terbit di atas Taman Botani, MOMO si sugar glider terbangun dari tidur siangnya di dahan Pohon Beringin Tua.",
            "Malam ini, bunga-bunga malam di taman mendadak meredup. Burung Hantu tua berbisik bahwa Kristal Empat Musim di puncak gunung bersalju sedang tertutup kabut beku.",
            "Sebagai penjelajah malam, MOMO merentangkan sayapnya! Ayo bantu MOMO melintasi lima malam penuh keajaiban dan mengumpulkan Nektar Bulan!"
        ],
        "outro_title": "AKHIR CHAPTER 1: GERBANG RIMBA MALAM TERBUKA",
        "outro": [
            "Berhasil! Nektar Bulan Musim Semi membuat Taman Botani kembali berpendar lembut di bawah sinar rembulan.",
            "Gerbang kayu di ujung taman terbuka perlahan. Dari kejauhan terdengar suara rintik hujan malam dan nyanyian katak dari Rimba Bambu.",
            "MOMO meluncur menembus angin malam menuju Rimba Bambu Hujan Malam!"
        ]
    },
    2: {
        "intro_title": "CHAPTER 2: RIMBA BAMBU HUJAN MALAM",
        "intro": [
            "Bulan sabit mengintip di balik awan hujan. Kunang-kunang raksasa berpendar menerangi batang bambu yang basah oleh gerimis malam.",
            "Waspadai Kepiting Sungai, Laba-Laba Malam, dan Katak Panah yang aktif berburu di bawah hujan!"
        ],
        "outro_title": "AKHIR CHAPTER 2: LORONG MENUJU LEMBAH PURBA",
        "outro": [
            "Hujan malam akhirnya reda, membuka gua batu kuno di balik air terjun bambu yang bercahaya obor hangat.",
            "Dari dalam gua terdengar suara lenguhan Mammoth Purba dan kepakan Pterodactyl. MOMO meluncur masuk menuju Lembah Prasejarah Malam!"
        ]
    },
    3: {
        "intro_title": "CHAPTER 3: LEMBAH PRASEJARAH MALAM",
        "intro": [
            "Di balik gua tersembunyi, dunia jaman purba masih hidup di bawah cahaya bulan keemasan dan obor pondok batu!",
            "Mammoth Purba berpatroli di tebing tanah, sementara Velociraptor, Pterodactyl, dan Dilophosaurus aktif berburu di malam hari. Gunakan tangga kayu tali dan sayapmu untuk melintasinya!"
        ],
        "outro_title": "AKHIR CHAPTER 3: KELUAR DARI JAMAN PURBA",
        "outro": [
            "Cahaya Nektar Purba kini bersinar hangat di kantong kecil MOMO!",
            "Di ujung tebing batu, angin malam membawa aroma jamur bercahaya dan daun maple gugur—tanda Hutan Jamur sudah di depan mata!"
        ]
    },
    4: {
        "intro_title": "CHAPTER 4: MALAM GUGUR HUTAN JAMUR & MAPLE",
        "intro": [
            "Di bawah Bulan Panen yang hangat, jamur-jamur malam berpendar cyan dan ungu menerangi jalur rahasia di antara akar maple.",
            "Siput Jamur, Tarsius Malam, Kelelawar Maple, dan Bunga Spora Ungu aktif di malam gugur ini. Satu langkah lagi menuju puncak salju!"
        ],
        "outro_title": "AKHIR CHAPTER 4: PANGGILAN AURORA MALAM",
        "outro": [
            "Empat cahaya Nektar Bulan kini menyatu memancarkan sinar hangat yang menembus kegelapan!",
            "Di utara, langit malam musim dingin menari dengan cahaya hijau dan ungu Aurora. Di sanalah Puncak Pinus Salju Malam menanti!"
        ]
    },
    5: {
        "intro_title": "CHAPTER 5: PUNCAK PINUS SALJU MALAM",
        "intro": [
            "Salju turun lembut di tengah malam yang hening di bawah tarian Aurora dan bulan purnama es. Dinding es di sini licin dan tidak bisa dipanjat.",
            "Lewati Kumbang Salju, Rubah Arktik, Burung Hantu Salju, dan Serigala Es hingga Level 20, lalu tenangkan Raja Burung Hantu Badai!"
        ],
        "outro_title": "TAMAT: CAHAYA MALAM LIMA ALAM",
        "outro": [
            "Kabut beku akhirnya sirna! Raja Burung Hantu Badai kembali tenang dan membungkuk hormat pada keberanian MOMO.",
            "Kristal Empat Musim kembali bersinar di bawah bintang-bintang, menghidupkan seluruh malam dari Puncak Pinus Salju hingga Lembah Prasejarah dan Taman Botani.",
            "MOMO meluncur pulang di bawah sinar bulan yang teduh, disambut sorak kunang-kunang dan seluruh penghuni malam!"
        ]
    }
}

const MORPH_PRESETS := [
    {"name": "Classic Grey (Foto)", "fur": "#a69eb4", "belly": "#f7f3ed", "stripe": "#544a63", "ear": "#f69ec4", "glow": "#7ef9ff"},
    {"name": "Leucistic Putih", "fur": "#eef2f8", "belly": "#ffffff", "stripe": "#cbd4e2", "ear": "#f5b0c0", "glow": "#fff08a"},
    {"name": "Creamino Emas", "fur": "#ead3a8", "belly": "#fff9ec", "stripe": "#b5854b", "ear": "#f2a6b3", "glow": "#ffd26a"},
    {"name": "Mosaic Salju", "fur": "#d8dce6", "belly": "#ffffff", "stripe": "#383b4a", "ear": "#e89fb0", "glow": "#9ef7d0"},
    {"name": "Caramel Hutan", "fur": "#b8825a", "belly": "#faeedb", "stripe": "#4a2c18", "ear": "#e6968a", "glow": "#ffae52"},
    {"name": "Berry Malam", "fur": "#7d6ba6", "belly": "#f5e8ff", "stripe": "#23193d", "ear": "#ff8ec2", "glow": "#ff78c8"}
]

const ACCESSORY_LIST := [
    {"id": "none", "name": "Tanpa Aksesoris"},
    {"id": "leaf_hat", "name": "Topi Daun"},
    {"id": "flower_crown", "name": "Mahkota Bunga"},
    {"id": "red_scarf", "name": "Syal Petualang"},
    {"id": "goggles", "name": "Kacamata Terbang"},
    {"id": "mushroom_hat", "name": "Topi Jamur"},
    {"id": "ribbon", "name": "Pita Lucu"},
    {"id": "crown", "name": "Mahkota Raja"}
]

var progress: Dictionary = {}
var current_chapter: int = 1
var current_level: int = 1

var custom_glider: Dictionary = {
    "fur": "#a69eb4",
    "belly": "#f7f3ed",
    "stripe": "#544a63",
    "ear": "#f69ec4",
    "glow": "#7ef9ff",
    "accessory": "leaf_hat"
}

func _ready() -> void:
    _setup_inputs()
    init_default_progress()
    load_game()
    load_custom()

func _setup_inputs() -> void:
    _add_key_action("move_left", [KEY_LEFT, KEY_A])
    _add_key_action("move_right", [KEY_RIGHT, KEY_D])
    _add_key_action("jump", [KEY_SPACE, KEY_W, KEY_UP, KEY_Z])
    _add_key_action("restart_level", [KEY_R])
    _add_key_action("back_menu", [KEY_ESCAPE])
    _add_key_action("dash", [KEY_SHIFT, KEY_X, KEY_J, KEY_K])
    _add_key_action("dive", [KEY_DOWN, KEY_S])

func _add_key_action(action_name: String, keys: Array) -> void:
    if InputMap.has_action(action_name):
        return
    InputMap.add_action(action_name)
    for k in keys:
        var ev := InputEventKey.new()
        ev.physical_keycode = int(k)
        InputMap.action_add_event(action_name, ev)

func init_default_progress() -> void:
    progress.clear()
    for ch in range(1, TOTAL_CHAPTERS + 1):
        var ck: String = str(ch)
        progress[ck] = {}
        for lv in range(1, LEVELS_PER_CHAPTER + 1):
            progress[ck][str(lv)] = {
                "unlocked": (ch == 1 and lv == 1),
                "stars": 0
            }

func reset_progress() -> void:
    init_default_progress()
    save_game()

func complete_level(chapter: int, level: int, stars_earned: int) -> bool:
    if stars_earned < 1:
        return false
    var ck: String = str(chapter)
    var lk: String = str(level)
    var old_stars: int = int(progress[ck][lk]["stars"])
    progress[ck][lk]["stars"] = clampi(maxi(old_stars, stars_earned), 1, 3)

    if level < LEVELS_PER_CHAPTER:
        progress[ck][str(level + 1)]["unlocked"] = true
    elif chapter < TOTAL_CHAPTERS:
        progress[str(chapter + 1)]["1"]["unlocked"] = true

    save_game()
    return true

func get_level_data(chapter: int, level: int) -> Dictionary:
    return progress[str(chapter)][str(level)]

func get_chapter_stars(chapter: int) -> int:
    var total: int = 0
    for lv in range(1, LEVELS_PER_CHAPTER + 1):
        total += int(progress[str(chapter)][str(lv)]["stars"])
    return total

func get_total_stars() -> int:
    var total: int = 0
    for ch in range(1, TOTAL_CHAPTERS + 1):
        total += get_chapter_stars(ch)
    return total

func get_unlocked_enemies(chapter: int, level: int) -> Array:
    var res: Array = []
    var list: Array = CHAPTER_ENEMIES[chapter]
    for e in list:
        if level >= int(e["unlock"]):
            res.append(e)
    return res

func get_debut_enemy(chapter: int, level: int) -> Dictionary:
    var list: Array = CHAPTER_ENEMIES[chapter]
    for e in list:
        if level == int(e["unlock"]):
            return e
    return {}

func save_game() -> void:
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(progress, "\t"))

func load_game() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if not file:
        return
    var parsed = JSON.parse_string(file.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        return
    for ch in range(1, TOTAL_CHAPTERS + 1):
        var ck: String = str(ch)
        if parsed.has(ck) and typeof(parsed[ck]) == TYPE_DICTIONARY:
            for lv in range(1, LEVELS_PER_CHAPTER + 1):
                var lk: String = str(lv)
                if parsed[ck].has(lk) and typeof(parsed[ck][lk]) == TYPE_DICTIONARY:
                    progress[ck][lk]["unlocked"] = bool(parsed[ck][lk].get("unlocked", ch == 1 and lv == 1))
                    progress[ck][lk]["stars"] = int(parsed[ck][lk].get("stars", 0))

func save_custom() -> void:
    var f := FileAccess.open(CUSTOM_PATH, FileAccess.WRITE)
    if f:
        f.store_string(JSON.stringify(custom_glider, "\t"))

func load_custom() -> void:
    if not FileAccess.file_exists(CUSTOM_PATH):
        return
    var f := FileAccess.open(CUSTOM_PATH, FileAccess.READ)
    if not f:
        return
    var parsed = JSON.parse_string(f.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        return
    for k in ["fur", "belly", "stripe", "ear", "glow", "accessory"]:
        if parsed.has(k):
            custom_glider[k] = str(parsed[k])