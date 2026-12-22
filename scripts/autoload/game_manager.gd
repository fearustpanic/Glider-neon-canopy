extends Node

const TOTAL_CHAPTERS := 5
const LEVELS_PER_CHAPTER := 20
const SAVE_PATH := "user://glider_save_data.json"
const CUSTOM_PATH := "user://glider_custom.json"

const CHAPTER_THEMES := {
    1: {
        "name": "Taman Botani Kota",
        "season": "Musim Semi",
        "sky_top": Color(0.18, 0.36, 0.50),
        "sky_mid": Color(0.30, 0.52, 0.60),
        "sky_bot": Color(0.62, 0.66, 0.64),
        "neon": Color(0.45, 0.85, 0.62),
        "accent": Color(0.90, 0.56, 0.68),
        "accent2": Color(0.92, 0.78, 0.42),
        "tile_base": Color(0.36, 0.27, 0.21),
        "tile_edge": Color(0.34, 0.68, 0.40),
        "hill_far": Color(0.24, 0.44, 0.48),
        "hill_mid": Color(0.18, 0.40, 0.30),
        "ui_bg": Color(0.11, 0.19, 0.17),
        "ui_header": Color(0.16, 0.29, 0.25),
        "ui_card": Color(0.16, 0.26, 0.23),
        "ui_card_locked": Color(0.12, 0.17, 0.16),
        "ui_border": Color(0.36, 0.64, 0.50),
        "ui_text": Color(0.90, 0.95, 0.90),
        "ui_sub": Color(0.66, 0.88, 0.74),
        "weather": "petals",
        "crosswind": 0.0
    },
    2: {
        "name": "Hutan Hujan Bambu",
        "season": "Musim Hujan",
        "sky_top": Color(0.13, 0.28, 0.36),
        "sky_mid": Color(0.22, 0.42, 0.46),
        "sky_bot": Color(0.42, 0.60, 0.58),
        "neon": Color(0.42, 0.84, 0.72),
        "accent": Color(0.84, 0.56, 0.70),
        "accent2": Color(0.48, 0.78, 0.86),
        "tile_base": Color(0.24, 0.31, 0.25),
        "tile_edge": Color(0.28, 0.66, 0.46),
        "hill_far": Color(0.16, 0.35, 0.38),
        "hill_mid": Color(0.14, 0.36, 0.28),
        "ui_bg": Color(0.09, 0.17, 0.20),
        "ui_header": Color(0.13, 0.26, 0.31),
        "ui_card": Color(0.13, 0.24, 0.28),
        "ui_card_locked": Color(0.10, 0.15, 0.18),
        "ui_border": Color(0.32, 0.64, 0.68),
        "ui_text": Color(0.88, 0.95, 0.96),
        "ui_sub": Color(0.60, 0.86, 0.88),
        "weather": "rain",
        "crosswind": -32.0
    },
    3: {
        "name": "Lembah Pohon Raksasa",
        "season": "Musim Panas",
        "sky_top": Color(0.26, 0.20, 0.38),
        "sky_mid": Color(0.56, 0.34, 0.34),
        "sky_bot": Color(0.76, 0.58, 0.38),
        "neon": Color(0.92, 0.76, 0.38),
        "accent": Color(0.86, 0.50, 0.34),
        "accent2": Color(0.56, 0.76, 0.40),
        "tile_base": Color(0.38, 0.25, 0.17),
        "tile_edge": Color(0.46, 0.68, 0.30),
        "hill_far": Color(0.42, 0.27, 0.32),
        "hill_mid": Color(0.26, 0.36, 0.21),
        "ui_bg": Color(0.18, 0.13, 0.11),
        "ui_header": Color(0.29, 0.20, 0.15),
        "ui_card": Color(0.26, 0.19, 0.15),
        "ui_card_locked": Color(0.16, 0.12, 0.11),
        "ui_border": Color(0.74, 0.52, 0.30),
        "ui_text": Color(0.95, 0.91, 0.85),
        "ui_sub": Color(0.94, 0.78, 0.54),
        "weather": "sunmotes",
        "crosswind": 0.0
    },
    4: {
        "name": "Hutan Jamur & Maple",
        "season": "Musim Gugur",
        "sky_top": Color(0.22, 0.14, 0.28),
        "sky_mid": Color(0.48, 0.25, 0.30),
        "sky_bot": Color(0.70, 0.46, 0.32),
        "neon": Color(0.44, 0.80, 0.78),
        "accent": Color(0.84, 0.46, 0.34),
        "accent2": Color(0.90, 0.74, 0.38),
        "tile_base": Color(0.32, 0.19, 0.18),
        "tile_edge": Color(0.76, 0.44, 0.26),
        "hill_far": Color(0.36, 0.19, 0.26),
        "hill_mid": Color(0.34, 0.19, 0.16),
        "ui_bg": Color(0.17, 0.11, 0.15),
        "ui_header": Color(0.28, 0.17, 0.22),
        "ui_card": Color(0.25, 0.16, 0.20),
        "ui_card_locked": Color(0.15, 0.11, 0.14),
        "ui_border": Color(0.70, 0.40, 0.46),
        "ui_text": Color(0.95, 0.90, 0.92),
        "ui_sub": Color(0.92, 0.68, 0.70),
        "weather": "leaves",
        "crosswind": 20.0
    },
    5: {
        "name": "Puncak Pinus Aurora",
        "season": "Musim Dingin",
        "sky_top": Color(0.10, 0.17, 0.32),
        "sky_mid": Color(0.18, 0.31, 0.46),
        "sky_bot": Color(0.36, 0.52, 0.64),
        "neon": Color(0.42, 0.84, 0.78),
        "accent": Color(0.72, 0.54, 0.82),
        "accent2": Color(0.58, 0.78, 0.90),
        "tile_base": Color(0.22, 0.31, 0.44),
        "tile_edge": Color(0.78, 0.88, 0.94),
        "hill_far": Color(0.20, 0.32, 0.46),
        "hill_mid": Color(0.15, 0.34, 0.40),
        "ui_bg": Color(0.10, 0.15, 0.22),
        "ui_header": Color(0.15, 0.23, 0.34),
        "ui_card": Color(0.15, 0.22, 0.31),
        "ui_card_locked": Color(0.10, 0.13, 0.19),
        "ui_border": Color(0.38, 0.60, 0.80),
        "ui_text": Color(0.89, 0.93, 0.97),
        "ui_sub": Color(0.64, 0.84, 0.96),
        "weather": "snow",
        "crosswind": -38.0
    }
}

const CHAPTER_ENEMIES := {
    1: [
        {"id": "c1_bee", "name": "Tawon Taman", "kind": "patrol", "unlock": 1, "tip": "Injak dari atas!"},
        {"id": "c1_rose", "name": "Semak Mawar Berduri", "kind": "hazard", "unlock": 4, "tip": "Lompati / meluncur!"},
        {"id": "c1_frog", "name": "Katak Taman", "kind": "hopper", "unlock": 8, "tip": "Waspada lompatannya!"},
        {"id": "c1_beetle", "name": "Kumbang Koksi Terbang", "kind": "air", "unlock": 12, "tip": "Meluncur & injak di udara!"},
        {"id": "c1_flower", "name": "Bunga Pemakan Merah", "kind": "shooter", "unlock": 16, "tip": "Hindari tembakan serbuk!", "proj_col": "#e0629e"}
    ],
    2: [
        {"id": "c2_crab", "name": "Kepiting Bambu", "kind": "patrol", "unlock": 1, "tip": "Cepat di tanah basah!"},
        {"id": "c2_spike", "name": "Bambu Runcing", "kind": "hazard", "unlock": 4, "tip": "Tajam! Jangan diinjak!"},
        {"id": "c2_spider", "name": "Laba-Laba Gantung", "kind": "hopper", "unlock": 8, "tip": "Naik-turun di jalur!"},
        {"id": "c2_dragonfly", "name": "Capung Kilat", "kind": "air", "unlock": 12, "tip": "Terbang cepat di jurang!"},
        {"id": "c2_dartfrog", "name": "Katak Panah Biru", "kind": "shooter", "unlock": 16, "tip": "Menembak gelembung!", "proj_col": "#38c97a"}
    ],
    3: [
        {"id": "c3_ant", "name": "Semut Api Raksasa", "kind": "patrol", "unlock": 1, "tip": "Patroli di dahan!"},
        {"id": "c3_cactus", "name": "Kaktus Emas", "kind": "hazard", "unlock": 4, "tip": "Berduri tajam, lompati!"},
        {"id": "c3_chameleon", "name": "Bunglon Lompat", "kind": "hopper", "unlock": 8, "tip": "Melompat tinggi!"},
        {"id": "c3_crow", "name": "Gagak Senja", "kind": "air", "unlock": 12, "tip": "Menyapu udara senja!"},
        {"id": "c3_sunflower", "name": "Bunga Surya", "kind": "shooter", "unlock": 16, "tip": "Menembak biji panas!", "proj_col": "#f09c2b"}
    ],
    4: [
        {"id": "c4_snail", "name": "Siput Jamur Ungu", "kind": "patrol", "unlock": 1, "tip": "Injak cangkang jamurnya!"},
        {"id": "c4_thornshroom", "name": "Jamur Berduri", "kind": "hazard", "unlock": 4, "tip": "Lompati saja!"},
        {"id": "c4_spore", "name": "Roh Spora Lompat", "kind": "hopper", "unlock": 8, "tip": "Memantul berirama!"},
        {"id": "c4_bat", "name": "Kelelawar Maple", "kind": "air", "unlock": 12, "tip": "Terbang bergelombang!"},
        {"id": "c4_cannon", "name": "Bunga Spora Ungu", "kind": "shooter", "unlock": 16, "tip": "Hindari bola spora!", "proj_col": "#b85ee0"}
    ],
    5: [
        {"id": "c5_icebug", "name": "Kumbang Kristal Es", "kind": "patrol", "unlock": 1, "tip": "Meluncur di atas es!"},
        {"id": "c5_icicle", "name": "Es Runcing Tajam", "kind": "hazard", "unlock": 4, "tip": "Kristal tajam, lompati!"},
        {"id": "c5_snowslime", "name": "Bola Salju Lompat", "kind": "hopper", "unlock": 8, "tip": "Memantul di salju!"},
        {"id": "c5_hawk", "name": "Elang Salju", "kind": "air", "unlock": 12, "tip": "Mengincar dari langit!"},
        {"id": "c5_totem", "name": "Totem Kristal Es", "kind": "shooter", "unlock": 16, "tip": "Menembak serpihan es!", "proj_col": "#58d4f0"}
    ]
}

const CHAPTER_STORIES := {
    1: {
        "intro_title": "CHAPTER 1: AWAL PETUALANGAN DI TAMAN BOTANI",
        "intro": [
            "Di sudut tenang Taman Botani Kota, Pip tinggal di dahan Pohon Beringin Tua di antara bunga sakura dan kupu-kupu.",
            "Sore ini, daun-daun Pohon Beringin mendadak kehilangan kilaunya. Burung Pelatuk bercerita bahwa Kristal Empat Musim di puncak alam sedang tertutup kabut beku.",
            "Pip merentangkan sayapnya! Ayo bantu Pip mengumpulkan Nektar Cahaya melintasi lima alam indah untuk memulihkan pohon beringin!"
        ],
        "outro_title": "AKHIR CHAPTER 1: GERBANG ALAM TERBUKA",
        "outro": [
            "Berhasil! Cahaya Nektar Musim Semi membuat seluruh Taman Botani kembali mekar penuh warna.",
            "Gerbang kayu di ujung taman terbuka perlahan. Dari kejauhan terdengar gemuruh air terjun dan semilir kabut hijau Hutan Hujan Bambu.",
            "Dengan penuh semangat, Pip meluncur meninggalkan taman menuju rimba bambu!"
        ]
    },
    2: {
        "intro_title": "CHAPTER 2: MELINTASI HUTAN HUJAN BAMBU",
        "intro": [
            "Hujan segar dan air terjun berkilau menyambut Pip di Hutan Hujan Bambu. Angin lembah bertiup kencang dari tebing.",
            "Kepiting Bambu, Bambu Runcing, Laba-Laba Gantung, Capung Kilat, hingga Katak Panah menjaga jalur rimba ini. Tetap waspada!"
        ],
        "outro_title": "AKHIR CHAPTER 2: PELANGI DI ATAS AIR TERJUN",
        "outro": [
            "Hujan lebat akhirnya mereda dan pelangi warna-warni melengkung di atas lembah bambu.",
            "Sinar matahari senja menembus awan, memperlihatkan siluet pohon-pohon purba raksasa yang menjulang di ufuk timur.",
            "Perjalanan berlanjut menuju Lembah Pohon Raksasa!"
        ]
    },
    3: {
        "intro_title": "CHAPTER 3: TAJUK LEMBAH POHON RAKSASA",
        "intro": [
            "Langit senja keemasan menyelimuti Lembah Pohon Raksasa. Dahan-dahan tua membentang tinggi di atas lautan awan hangat.",
            "Manfaatkan bunga pantul dan angin hangat untuk melewati Semut Api, Kaktus Emas, Bunglon, Gagak Senja, dan Bunga Surya!"
        ],
        "outro_title": "AKHIR CHAPTER 3: EMBUSAN ANGIN GUGUR",
        "outro": [
            "Dari puncak dahan tertinggi, cahaya hangat musim panas telah terkumpul di kantong kecil Pip.",
            "Angin musim gugur berembus membawa ratusan daun maple merah-emas dari barat—tanda Hutan Jamur sudah di depan mata!"
        ]
    },
    4: {
        "intro_title": "CHAPTER 4: RAHASIA HUTAN JAMUR & MAPLE",
        "intro": [
            "Daun maple gugur perlahan di Hutan Jamur yang berpendar lembut. Jalur rahasia membentang di antara akar tua.",
            "Siput Jamur, Jamur Berduri, Roh Spora, Kelelawar Maple, dan Jamur Meriam menanti di sepanjang perjalanan menuju puncak bersalju!"
        ],
        "outro_title": "AKHIR CHAPTER 4: PANGGILAN AURORA",
        "outro": [
            "Empat energi nektar musim kini berdenyut serempak memancarkan cahaya pelangi yang hangat!",
            "Di utara, langit malam menari dengan warna hijau dan ungu Aurora. Di sanalah Puncak Pinus berada—tempat Burung Hantu Badai menjaga Kristal Musim."
        ]
    },
    5: {
        "intro_title": "CHAPTER 5: PUNCAK PINUS AURORA",
        "intro": [
            "Salju turun lembut di bawah tarian Aurora. Tebing-tebing es licin tidak bisa dipanjat.",
            "Lewati 5 penjaga es Puncak Pinus hingga Level 20, tenangkan Burung Hantu Badai, dan pulihkan keseimbangan seluruh alam!"
        ],
        "outro_title": "TAMAT: HARMONI LIMA ALAM",
        "outro": [
            "Kutukan kabut dingin akhirnya pecah! Burung Hantu Badai kembali tenang dan membungkuk hormat pada keberanian Pip.",
            "Kristal Empat Musim kembali bersinar terang, memancarkan warna kehidupan dari Puncak Aurora hingga Taman Botani Kota.",
            "Pip meluncur pulang di bawah sinar fajar yang hangat. Seluruh penghuni lima alam merayakan kepulangan sang Penjelajah Sayap!"
        ]
    }
}

const MORPH_PRESETS := [
    {"name": "Classic Grey (Foto)", "fur": "#a69eb4", "belly": "#f7f3ed", "stripe": "#544a63", "ear": "#f69ec4", "glow": "#7ef9ff"},
    {"name": "Leucistic Putih", "fur": "#eef2f8", "belly": "#ffffff", "stripe": "#cbd4e2", "ear": "#f5b0c0", "glow": "#fff08a"},
    {"name": "Creamino Emas", "fur": "#ead3a8", "belly": "#fff9ec", "stripe": "#b5854b", "ear": "#f2a6b3", "glow": "#ffd26a"},
    {"name": "Mosaic Salju", "fur": "#d8dce6", "belly": "#ffffff", "stripe": "#383b4a", "ear": "#f69ec4", "glow": "#9ef7d0"},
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
    "belly": "#f4efe6",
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