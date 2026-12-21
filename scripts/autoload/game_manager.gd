extends Node

const TOTAL_CHAPTERS := 5
const LEVELS_PER_CHAPTER := 20
const SAVE_PATH := "user://glider_save_data.json"
const CUSTOM_PATH := "user://glider_custom.json"

const CHAPTER_THEMES := {
    1: {
        "name": "Taman Botani Kota",
        "season": "Musim Semi",
        "sky_top": Color(0.10, 0.20, 0.36),
        "sky_bot": Color(0.24, 0.45, 0.52),
        "neon": Color(0.55, 0.98, 0.65),
        "accent": Color(1.0, 0.62, 0.78),
        "tile_base": Color(0.26, 0.21, 0.16),
        "tile_edge": Color(0.32, 0.78, 0.38),
        "hill_far": Color(0.14, 0.28, 0.34),
        "hill_mid": Color(0.11, 0.30, 0.22),
        "weather": "petals",
        "crosswind": 0.0
    },
    2: {
        "name": "Hutan Hujan Bambu",
        "season": "Musim Hujan",
        "sky_top": Color(0.06, 0.14, 0.20),
        "sky_bot": Color(0.12, 0.30, 0.28),
        "neon": Color(0.40, 0.96, 0.72),
        "accent": Color(0.50, 0.85, 1.0),
        "tile_base": Color(0.18, 0.22, 0.17),
        "tile_edge": Color(0.24, 0.74, 0.45),
        "hill_far": Color(0.08, 0.20, 0.22),
        "hill_mid": Color(0.07, 0.24, 0.18),
        "weather": "rain",
        "crosswind": -34.0
    },
    3: {
        "name": "Lembah Pohon Raksasa",
        "season": "Musim Panas",
        "sky_top": Color(0.22, 0.16, 0.32),
        "sky_bot": Color(0.68, 0.38, 0.22),
        "neon": Color(1.0, 0.86, 0.35),
        "accent": Color(1.0, 0.55, 0.22),
        "tile_base": Color(0.30, 0.19, 0.12),
        "tile_edge": Color(0.52, 0.78, 0.24),
        "hill_far": Color(0.36, 0.22, 0.24),
        "hill_mid": Color(0.22, 0.24, 0.14),
        "weather": "sunmotes",
        "crosswind": 0.0
    },
    4: {
        "name": "Hutan Jamur & Maple",
        "season": "Musim Gugur",
        "sky_top": Color(0.18, 0.09, 0.14),
        "sky_bot": Color(0.45, 0.22, 0.14),
        "neon": Color(1.0, 0.78, 0.30),
        "accent": Color(0.95, 0.38, 0.22),
        "tile_base": Color(0.25, 0.14, 0.11),
        "tile_edge": Color(0.86, 0.40, 0.18),
        "hill_far": Color(0.28, 0.13, 0.15),
        "hill_mid": Color(0.22, 0.11, 0.09),
        "weather": "leaves",
        "crosswind": 22.0
    },
    5: {
        "name": "Puncak Pinus Aurora",
        "season": "Musim Dingin",
        "sky_top": Color(0.04, 0.09, 0.20),
        "sky_bot": Color(0.14, 0.30, 0.42),
        "neon": Color(0.45, 0.98, 0.88),
        "accent": Color(0.75, 0.65, 1.0),
        "tile_base": Color(0.18, 0.24, 0.34),
        "tile_edge": Color(0.88, 0.96, 1.0),
        "hill_far": Color(0.10, 0.18, 0.30),
        "hill_mid": Color(0.12, 0.24, 0.32),
        "weather": "snow",
        "crosswind": -42.0
    }
}

const CHAPTER_STORIES := {
    1: {
        "intro_title": "CHAPTER 1: AWAL PETUALANGAN DI TAMAN BOTANI",
        "intro": [
            "Di sudut tenang Taman Botani Kota, Pip tinggal di dahan Pohon Beringin Tua bersama kawanan kunang-kunang.",
            "Malam ini, daun-daun Pohon Beringin mendadak layu. Burung Pelatuk tua bercerita bahwa Kristal Empat Musim di puncak alam sedang tertutup kabut beku.",
            "Pip pun merentangkan selaput sayapnya! Misi pertama: kumpulkan Nektar Cahaya melintasi Taman Botani menuju gerbang hutan alam!"
        ],
        "outro_title": "AKHIR CHAPTER 1: GERBANG ALAM TERBUKA",
        "outro": [
            "Berhasil! Cahaya Nektar Musim Semi membuat bunga sakura di Taman Botani kembali mekar berkilau.",
            "Gerbang kayu di ujung taman terbuka perlahan. Dari kejauhan terdengar gemuruh air terjun dan semilir kabut hijau Hutan Hujan Bambu.",
            "Dengan penuh semangat, Pip meluncur meninggalkan taman kota menuju rimba bambu!"
        ]
    },
    2: {
        "intro_title": "CHAPTER 2: MELINTASI HUTAN HUJAN BAMBU",
        "intro": [
            "Rintik hujan menyambut Pip di Hutan Hujan Bambu. Daun-daun basah berkilau, sementara angin lembah bertiup dari arah tebing.",
            "Hati-hati terhadap kawanan Tawon Hutan yang menjaga sari nektar, dan manfaatkan arus angin lembah untuk meluncur jauh!"
        ],
        "outro_title": "AKHIR CHAPTER 2: PELANGI DI ATAS AIR TERJUN",
        "outro": [
            "Hujan lebat akhirnya mereda dan pelangi melengkung indah di atas lembah bambu.",
            "Sinar matahari keemasan menembus celah awan, memperlihatkan siluet pohon-pohon purba raksasa yang menjulang di ufuk timur.",
            "Perjalanan berlanjut menuju Lembah Pohon Raksasa!"
        ]
    },
    3: {
        "intro_title": "CHAPTER 3: TAJUK LEMBAH POHON RAKSASA",
        "intro": [
            "Udara hangat musim panas menyelimuti Lembah Pohon Raksasa. Dahan-dahan tua di sini membentang tinggi di atas lautan awan.",
            "Bunga pantul raksasa dan embusan angin hangat akan membantu Pip melesat melintasi jurang-jurang lebar di puncak kanopi!"
        ],
        "outro_title": "AKHIR CHAPTER 3: EMBUSSAN ANGIN GUGUR",
        "outro": [
            "Dari puncak dahan tertinggi, Pip merasakan cahaya hangat telah terkumpul di kantong kecilnya.",
            "Tiba-tiba angin musim gugur berembus membawa ratusan daun maple merah dan spora emas dari barat—tanda Hutan Jamur sudah di depan mata!"
        ]
    },
    4: {
        "intro_title": "CHAPTER 4: RAHASIA HUTAN JAMUR & MAPLE",
        "intro": [
            "Daun maple merah-oranye gugur perlahan di Hutan Jamur. Jamur-jamur hutan berpendar lembut menerangi jalur rahasia di antara akar tua.",
            "Angin gugur berembus ke depan membantu luncuran Pip. Satu tahap lagi sebelum mencapai puncak gunung bersalju!"
        ],
        "outro_title": "AKHIR CHAPTER 4: PANGGILAN AURORA",
        "outro": [
            "Empat energi nektar musim kini berdenyut serempak memancarkan cahaya hangat!",
            "Di utara, langit malam berubah hijau dan ungu oleh cahaya Aurora. Di sanalah Puncak Pinus berada—tempat sang Burung Hantu Badai menjaga Kristal Musim."
        ]
    },
    5: {
        "intro_title": "CHAPTER 5: PUNCAK PINUS AURORA",
        "intro": [
            "Salju turun lembut di bawah tarian Aurora. Tebing-tebing di Puncak Pinus tertutup es licin yang tidak bisa dipanjat.",
            "Gunakan seluruh keahlian meluncurmu untuk mencapai Level 20, tenangkan Burung Hantu Badai, dan pulihkan keseimbangan seluruh alam!"
        ],
        "outro_title": "TAMAT: HARMONI LIMA ALAM",
        "outro": [
            "Kutukan kabut dingin akhirnya pecah! Burung Hantu Badai kembali tenang dan membungkuk hormat pada keberanian Pip.",
            "Kristal Empat Musim kembali bersinar terang, memancarkan gelombang kehidupan dari Puncak Aurora, Hutan Jamur, Lembah Pohon Raksasa, Hutan Bambu, hingga Taman Botani Kota.",
            "Pip meluncur pulang di bawah sinar fajar yang hangat. Pohon Beringin Tua kembali mekar, dan seluruh penghuni alam merayakan kepulangan sang Penjelajah Sayap!"
        ]
    }
}

const MORPH_PRESETS := [
    {"name": "Classic Grey (Foto)", "fur": "#9aa1b2", "belly": "#f4efe6", "stripe": "#25232e", "ear": "#e89fb0", "glow": "#7ef9ff"},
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
    "fur": "#9aa1b2",
    "belly": "#f4efe6",
    "stripe": "#25232e",
    "ear": "#e89fb0",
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