extends Node3D
## Chapter runner: builds a themed 3D world (terrain, grass, trees, water, sky), spawns the player,
## and plays the beats from story.json (narration -> goals -> next chapter).
## Per-chapter behaviour lives in scripts/chapters/<id>.gd (instance with build(ch) / on_beat(ch, i, beat)).

const VoicePacks := preload("res://scripts/voicepacks.gd")
const Lang := preload("res://scripts/lang.gd")
const Terrain := preload("res://scripts/terrain.gd")
const TERRAIN3D := preload("res://scripts/terrain3d_bridge.gd")
const Fauna := preload("res://scripts/fauna.gd")
const Sfx := preload("res://scripts/sfx.gd")
const HUD := preload("res://scripts/hud.gd")
const PLAYER := preload("res://scripts/player.gd")
const Trees := preload("res://scripts/trees.gd")
const MapView := preload("res://scripts/mapview.gd")

# Which tree species grow in each chapter, and which animals live there (overrides the theme's fauna list).
const YOUTH := "res://assets/characters/youth.fbx"      # names resolve to assets/characters_real (see Rig.resolve)
const MOSES_MODEL := "res://assets/characters/moses.fbx"
const JACOB_MODEL := "res://assets/characters/jacob.fbx"
const JUDAH_MODEL := "res://assets/characters/judah.fbx"
const ISRAELITE_MODEL := "res://assets/characters/israelite.fbx"
const ELDER := "res://assets/characters/elder.fbx"
## Who you play in each chapter (model + clothing recolour). Chapters not listed (Creation, Eden, Babel) use Adam.
const PLAYER_ROLE := {
	"hagar": ["res://assets/characters/kate.fbx", {}],                    # Hagar the Egyptian
	"sodom": [ELDER, {}],                                                 # Lot
	"rebekah": [ELDER, {}],                                               # Abraham's eldest servant
	"esau": JACOB, "laban": JACOB, "peniel": [ELDER, {}],                 # Jacob, young and old
	"joseph": [YOUTH, {"shirt": Color("e0822a"), "shorts": Color("7a2f8a"), "sneakers": Color("5a3a1a")}],   # the coat of many colours
	"potiphar": JOSEPH_LINEN, "cupbearer": JOSEPH_LINEN, "pharaoh": JOSEPH_LINEN, "israel": JOSEPH_ROYAL,   # Joseph in Egypt
	"bondage": MOSES, "bush": MOSES, "plagues": MOSES, "redsea": MOSES, "wilderness": MOSES, "sinai": MOSES, "calf": MOSES, "passover": ISRAELITE, "tabernacle": ISRAELITE,
	"famine": JUDAH, "cup": JUDAH,                                      # the brothers' journeys
	"cainabel": ["res://assets/characters/cain.fbx", {"shirt": Color("b79a62"), "shorts": Color("5a4630"), "sneakers": Color("3a2a1a")}],       # Cain: a young tiller in a linen tunic
	"noah": [ELDER, {}],
	"abram": [ELDER, {}],
	"moriah": [ELDER, {}],
	"bethel": [JACOB_MODEL, {"shirt": Color("6f7a92"), "shorts": Color("3c3a46"), "sneakers": Color("3a2a1a")}],         # Jacob: a young traveller, cooler colours than Cain
}
const JOSEPH_LINEN := [YOUTH, {"shirt": Color("eee6d2"), "shorts": Color("eee6d2"), "sneakers": Color("8a6a3a")}]
const JOSEPH_ROYAL := [YOUTH, {"shirt": Color("f4efe0"), "shorts": Color("d9aa3a"), "sneakers": Color("7a5a2a")}]
const MOSES := [MOSES_MODEL, {"shirt": Color("d8cdb0"), "shorts": Color("8a6a46"), "sneakers": Color("4a3a2a")}]
const ISRAELITE := [ISRAELITE_MODEL, {"shirt": Color("c9b27a"), "shorts": Color("6a4a2a"), "sneakers": Color("3a2a1a")}]
const JUDAH := [JUDAH_MODEL, {"shirt": Color("a65a3a"), "shorts": Color("4a3a2a"), "sneakers": Color("3a2a1a")}]
const JACOB := [JACOB_MODEL, {"shirt": Color("6f7a92"), "shorts": Color("3c3a46"), "sneakers": Color("3a2a1a")}]
const TREE_MIX := {
	"hagar": ["acacia", "palm", "acacia"], "sodom": ["palm", "acacia", "olive"], "rebekah": ["olive", "palm", "fig", "acacia"],
	"esau": ["oak", "olive", "acacia", "fig"], "laban": ["olive", "oak", "fig", "acacia", "palm"], "peniel": ["willow", "acacia", "oak"],
	"joseph": ["olive", "oak", "fig", "cedar", "acacia"],
	"potiphar": ["palm", "palm", "acacia", "fig"], "cupbearer": ["palm", "acacia"], "pharaoh": ["palm", "palm", "fig", "acacia"],
	"bush": ["acacia", "acacia", "palm"], "plagues": ["palm", "palm", "acacia"], "passover": ["palm", "acacia"], "redsea": ["palm", "acacia"], "wilderness": ["acacia", "acacia"], "sinai": ["acacia"], "calf": ["acacia"], "tabernacle": ["acacia", "palm"],
	"bondage": ["palm", "palm", "acacia", "fig"],
	"famine": ["acacia", "olive", "palm"], "cup": ["palm", "acacia", "fig"], "israel": ["palm", "olive", "acacia", "fig"],
	"creation": ["oak", "apple", "fig", "pomegranate", "olive", "palm", "cedar", "cypress", "acacia", "willow"],
	"eden": ["oak", "apple", "fig", "pomegranate", "olive", "palm", "cedar", "cypress", "acacia", "willow", "apple", "fig", "oak"],
	"cainabel": ["acacia", "olive", "fig", "acacia"],
	"noah": ["cedar", "oak", "cypress", "willow", "cedar", "olive"],
	"babel": ["palm", "acacia", "palm", "olive"],
	"abram": ["olive", "acacia", "cedar", "oak", "fig"],
	"moriah": ["cedar", "cypress", "olive", "cedar"],
	"bethel": ["acacia", "olive", "oak", "cedar"],
}
const FAUNA_MIX := {
	"esau": ["goat", "goat", "goat", "sheep", "sheep", "camel"], "laban": ["sheep", "sheep", "sheep", "sheep", "sheep", "sheep", "sheep", "sheep", "goat", "goat"],
	"joseph": ["sheep", "sheep", "sheep", "sheep", "sheep", "goat", "goat"],
	"bondage": ["goat", "sheep", "donkey"], "bush": ["goat"], "plagues": ["goat"], "passover": ["sheep", "goat"], "redsea": ["camel"], "wilderness": ["camel", "goat"], "sinai": ["goat"], "calf": ["goat"], "tabernacle": ["sheep", "goat"], "potiphar": ["goat", "sheep", "goat"], "pharaoh": ["cow", "cow", "goat"], "famine": ["camel", "goat"], "cup": ["camel", "goat"], "israel": ["camel", "sheep", "cow"],
	"creation": Fauna.GARDEN, "eden": Fauna.GARDEN,
	"cainabel": ["sheep", "sheep", "sheep", "sheep", "sheep", "sheep", "sheep", "sheep", "goat", "goat", "goat"],
	"abram": Fauna.FLOCK, "bethel": ["sheep", "sheep", "sheep", "goat", "camel", "rabbit"],
}

const DRY := {"fog": 0.0045, "sun_e": 1.45, "sun_col": "fff0d2", "amb_col": "d2c8b0", "amb_e": 0.8, "flowers": 0, "stars": 0.0, "moon": 0.0, "water": false, "wind": -14.0, "fauna": []}
const GROUND_SHADER := preload("res://shaders/ground.gdshader")
const GRASS_SHADER := preload("res://shaders/grass.gdshader")
const SKY_SHADER := preload("res://shaders/sky.gdshader")
const WATER_SHADER := preload("res://shaders/water.gdshader")

# Atmosphere/world per chapter (colours from the web version's scenes, expanded for the richer renderer).
const THEMES := {
	"creation": {"top": "3f78c8", "horizon": "b4cde2", "ga": "3d7a2a", "gb": "5b9a38", "dirt": "6b5a3a", "fog": 0.0035, "sun_e": 1.5, "sun_col": "fff0d2",
		"amb_col": "9fb6d6", "amb_e": 0.75, "relief": 1.0, "trees": 70, "tree": "broad", "grass": 60000, "gbase": "0b2a07", "gtip": "7fbf34", "flowers": 900,
		"stars": 0.0, "moon": 0.0, "clouds": 0.5, "water": true, "wind": -17.0,
		"fauna": ["lion", "sheep", "cow", "deer", "dove", "sheep", "dove", "deer", "cow", "dove"]},
	"eden": {"top": "3b82d4", "horizon": "cfe3ef", "ga": "3f8a2c", "gb": "63a83e", "dirt": "6b5a3a", "fog": 0.0028, "sun_e": 1.4, "sun_col": "fff0d2",
		"amb_col": "a6c0de", "amb_e": 0.8, "relief": 1.0, "trees": 85, "tree": "broad", "grass": 75000, "gbase": "0b2a07", "gtip": "86c43a", "flowers": 1800,
		"stars": 0.0, "moon": 0.0, "clouds": 0.4, "water": true, "wind": -17.0,
		"fauna": ["lion", "sheep", "cow", "deer", "dove", "deer", "sheep", "dove", "cow", "sheep", "dove", "lion"]},
	"cainabel": {"top": "6a8bb0", "horizon": "dbe3d5", "ga": "8f8248", "gb": "a8975a", "dirt": "7d6a42", "fog": 0.005, "sun_e": 1.15, "sun_col": "ffe9cc",
		"amb_col": "c4c0b4", "amb_e": 0.8, "relief": 0.9, "trees": 7, "tree": "broad", "grass": 16000, "gbase": "3b3410", "gtip": "b8a455", "flowers": 0,
		"stars": 0.0, "moon": 0.0, "clouds": 0.65, "water": true, "wind": -15.0,
		"fauna": ["sheep"]},
	"noah": {"top": "7390b0", "horizon": "dce5ed", "ga": "5c7a45", "gb": "7c9855", "dirt": "6e6048", "fog": 0.003, "sun_e": 1.0, "sun_col": "f4f1ea",
		"amb_col": "b9c6d3", "amb_e": 0.85, "relief": 1.0, "trees": 30, "tree": "broad", "grass": 45000, "gbase": "102a0b", "gtip": "86a94a", "flowers": 200,
		"stars": 0.0, "moon": 0.0, "clouds": 0.85, "water": true, "wind": -14.0, "fauna": []},
	"babel": {"top": "7ea6c9", "horizon": "e2d4bd", "ga": "c2a878", "gb": "b09566", "dirt": "8a7650", "fog": 0.0045, "sun_e": 1.55, "sun_col": "fff0cc",
		"amb_col": "d6c6a8", "amb_e": 0.8, "relief": 0.35, "trees": 4, "tree": "cone", "grass": 12000, "gbase": "4a3d1a", "gtip": "c4a85a", "flowers": 0,
		"stars": 0.0, "moon": 0.0, "clouds": 0.2, "water": false, "wind": -14.0, "fauna": []},
	"abram": {"top": "08153a", "horizon": "2a3f78", "ga": "5c5a44", "gb": "6e6a50", "dirt": "5a5038", "fog": 0.0045, "sun_e": 1.5, "sun_col": "c4d2ff",
		"amb_col": "8aa2dc", "amb_e": 2.0, "relief": 1.0, "trees": 18, "tree": "broad", "grass": 35000, "gbase": "2a2a16", "gtip": "8a8a52", "flowers": 0,
		"stars": 1.0, "moon": 0.95, "clouds": 0.0, "water": true, "wind": -22.0, "fauna": ["sheep", "sheep", "sheep", "sheep", "sheep"]},
	"moriah": {"top": "5f89bb", "horizon": "b8c9da", "ga": "7e7360", "gb": "978b72", "dirt": "625a4a", "fog": 0.004, "sun_e": 1.25, "sun_col": "ffeccd",
		"amb_col": "b4bfcd", "amb_e": 0.8, "relief": 1.7, "trees": 14, "tree": "cone", "grass": 14000, "gbase": "2f3a16", "gtip": "9aa65a", "flowers": 0,
		"stars": 0.0, "moon": 0.0, "clouds": 0.55, "water": false, "wind": -13.0, "fauna": []},
	"bethel": {"top": "06112e", "horizon": "26386e", "ga": "5a584a", "gb": "6c6856", "dirt": "55503e", "fog": 0.0045, "sun_e": 1.5, "sun_col": "c4d2ff",
		"amb_col": "8aa2dc", "amb_e": 2.0, "relief": 1.2, "trees": 6, "tree": "cone", "grass": 9000, "gbase": "2a2a1a", "gtip": "86865a", "flowers": 0,
		"stars": 1.0, "moon": 1.0, "clouds": 0.0, "water": false, "wind": -22.0, "fauna": []},
}

const EGYPT := {"top": "6ba5dc", "horizon": "f1e0b8", "ga": "c9b47a", "gb": "bda468", "dirt": "8a7650", "fog": 0.0038, "sun_e": 1.6, "sun_col": "fff1cf",
	"amb_col": "dccdaa", "amb_e": 0.85, "relief": 0.45, "trees": 12, "tree": "broad", "grass": 8000, "gbase": "4a3d1a", "gtip": "c8ad60", "flowers": 0,
	"stars": 0.0, "moon": 0.0, "clouds": 0.2, "water": true, "wind": -14.0, "fauna": []}

const EXTRA_THEMES := {
	"bondage": EGYPT, "bush": EGYPT, "plagues": EGYPT, "passover": EGYPT, "redsea": EGYPT, "wilderness": EGYPT, "sinai": EGYPT, "calf": EGYPT, "tabernacle": EGYPT, "potiphar": EGYPT, "cupbearer": EGYPT, "pharaoh": EGYPT, "famine": EGYPT, "cup": EGYPT, "israel": EGYPT,
	"hagar": {"top": "73a0cf", "horizon": "ecd9b0", "ga": "bba466", "gb": "a98f55", "dirt": "8a7650", "fog": 0.004, "sun_e": 1.6, "sun_col": "fff1cf",
		"amb_col": "d6c8a8", "amb_e": 0.8, "relief": 0.8, "trees": 6, "tree": "cone", "grass": 12000, "gbase": "4a3d1a", "gtip": "c8ad60", "flowers": 0,
		"stars": 0.0, "moon": 0.0, "clouds": 0.15, "water": false, "wind": -14.0, "fauna": []},
	"sodom": {"top": "3d4f86", "horizon": "e8a56c", "ga": "857551", "gb": "93845a", "dirt": "6a5a3c", "fog": 0.005, "sun_e": 1.1, "sun_col": "ffc58a",
		"amb_col": "c4a98c", "amb_e": 0.85, "relief": 0.4, "trees": 6, "tree": "broad", "grass": 9000, "gbase": "3a3216", "gtip": "b0985a", "flowers": 0,
		"stars": 0.0, "moon": 0.0, "clouds": 0.3, "water": false, "wind": -15.0, "fauna": []},
	"rebekah": {"top": "6f9acb", "horizon": "f1dcb4", "ga": "86924e", "gb": "9aa75d", "dirt": "7a6a46", "fog": 0.004, "sun_e": 1.2, "sun_col": "ffe2b0",
		"amb_col": "cbbfa6", "amb_e": 0.85, "relief": 0.7, "trees": 16, "tree": "broad", "grass": 30000, "gbase": "1c2a0c", "gtip": "a7b85a", "flowers": 300,
		"stars": 0.0, "moon": 0.0, "clouds": 0.3, "water": true, "wind": -15.0, "fauna": []},
	"esau": {"top": "6c92c2", "horizon": "dde5d6", "ga": "8c8c4e", "gb": "a09d5c", "dirt": "7a6a44", "fog": 0.0042, "sun_e": 1.3, "sun_col": "fff0d2",
		"amb_col": "c8c4b0", "amb_e": 0.85, "relief": 0.9, "trees": 14, "tree": "broad", "grass": 28000, "gbase": "2a2a10", "gtip": "b4a95a", "flowers": 80,
		"stars": 0.0, "moon": 0.0, "clouds": 0.4, "water": true, "wind": -15.0, "fauna": ["goat"]},
	"laban": {"top": "6aa0d4", "horizon": "e2ead6", "ga": "5f8c3e", "gb": "7aa44a", "dirt": "756846", "fog": 0.0035, "sun_e": 1.35, "sun_col": "fff0d2",
		"amb_col": "b9cbb0", "amb_e": 0.9, "relief": 0.8, "trees": 20, "tree": "broad", "grass": 50000, "gbase": "0e2a09", "gtip": "86b24a", "flowers": 600,
		"stars": 0.0, "moon": 0.0, "clouds": 0.4, "water": true, "wind": -16.0, "fauna": ["sheep"]},
	"peniel": {"top": "4a679a", "horizon": "9ab0cc", "ga": "62684a", "gb": "757a56", "dirt": "5a5038", "fog": 0.0055, "sun_e": 1.2, "sun_col": "ffd9a8",
		"amb_col": "8fa2c4", "amb_e": 1.0, "relief": 1.0, "trees": 18, "tree": "broad", "grass": 35000, "gbase": "1c2210", "gtip": "86a05a", "flowers": 100,
		"stars": 0.0, "moon": 0.0, "clouds": 0.25, "water": true, "wind": -17.0, "fauna": []},
	"joseph": {"top": "6b9bd2", "horizon": "e8e6d0", "ga": "7c9a4a", "gb": "93b058", "dirt": "786a46", "fog": 0.0035, "sun_e": 1.35, "sun_col": "fff0d2",
		"amb_col": "bfcbb4", "amb_e": 0.9, "relief": 1.0, "trees": 20, "tree": "broad", "grass": 45000, "gbase": "102a0b", "gtip": "93b848", "flowers": 400,
		"stars": 0.0, "moon": 0.0, "clouds": 0.4, "water": true, "wind": -16.0, "fauna": ["sheep"]},
}
const SkyCycle := preload("res://scripts/skycycle.gd")
const Lake := preload("res://scripts/fish.gd")
const Waters := preload("res://scripts/waters.gd")
const START_HOUR := {"hagar": 9.5, "sodom": 17.6, "rebekah": 17.2, "esau": 10.0, "laban": 8.0, "peniel": 22.4, "joseph": 9.0, "bondage": 9.0, "bush": 9.0, "plagues": 10.0, "passover": 17.0, "redsea": 5.5, "wilderness": 7.0, "sinai": 8.0, "calf": 11.0, "tabernacle": 10.0, "potiphar": 10.0, "cupbearer": 15.0, "pharaoh": 6.0, "famine": 9.0, "cup": 11.0, "israel": 10.0, "creation": 9.0, "eden": 8.0, "cainabel": 10.0, "noah": 11.0, "babel": 13.0, "moriah": 6.8}

var theme: Dictionary
var theme_id := ""
var hud
var player
var extras
var sky                     # SkyCycle node (day/night + weather)
var lake                    # fish
var lives := 3
var last_marker_pos := Vector3.ZERO   # where the goal marker just collected stood
var goal_override := {}     # chapter extras may pin an interactive goal to a built place: {"pos": Vector3, "kind": String}
var underwater := false
var voice: AudioStreamPlayer
var _pitch_fx: AudioEffectPitchShift
var _awaiting_auto := false
var _auto_wait := 0.0
var _auto_need := 1.0
var _beat_age := 0.0

var env: Environment
var sky_mat: ShaderMaterial
var sun: DirectionalLight3D
var ground_mat: ShaderMaterial
var ground_mi: MeshInstance3D
var water: MeshInstance3D
var grass_mi: MultiMeshInstance3D
var grass_mat: ShaderMaterial
var flowers_mi: MultiMeshInstance3D
var trees_root: Node3D
var fauna_root: Node3D

var beats: Array = []
var beat_index := -1
var _rng := RandomNumberGenerator.new()
var atmo := {}
var _atmo_tween: Tween

# goals
var goal_markers: Array = []
var goal_needed := 0
var goal_found := 0
var _cal_gap := 0             # days since the previous chapter (shown as a counter when the chapter opens)
var _marks_done := {}
var _skipping := false
var goal_text := ""
var quest_animals: Array = []
var ask_names := false          # a "name the animals" quest: the player types each name
var _naming: Node3D             # the creature the name box is open for
var _later: Array = []          # creatures the player put off; asked again only after walking away
var _ending := false

func _ready() -> void:
	var id := GameState.current_chapter
	if id == "":
		id = GameState.order[0]
		GameState.current_chapter = id
	theme_id = id
	beats = GameState.chapters[id]
	var look: Dictionary = GameState.looks.get(id, {})          # later books name the look they borrow
	var like := String(look.get("theme", id))
	theme = THEMES.get(like, EXTRA_THEMES.get(like, THEMES["eden"])).duplicate()
	theme.merge(look.get("set", {}), true)
	_rng.seed = hash(id)
	Terrain.relief = theme["relief"]
	Terrain.load_waters(id)

	_build_environment()
	_build_terrain()
	_build_water()
	_build_grass()
	if not bool(theme.get("heaven", false)):          # the holy city has no wild rocks or scrub: it sets out its own gardens
		preload("res://scripts/scenery.gd").clutter(self, theme, hash(id))
		_build_trees()
	_build_fauna()
	Sfx.add_wind(self, theme["wind"])
	_build_voice()

	lake = Lake.new()
	add_child(lake)
	lake.setup(water, 16, hash(id))
	lake.visible = theme["water"]
	Waters.populate(self)

	player = CharacterBody3D.new()
	player.set_script(PLAYER)
	if PLAYER_ROLE.has(id):          # you play the chapter's hero (Cain, Noah, Abram, Abraham, Jacob), not always Adam
		player.model_path = PLAYER_ROLE[id][0]
		player.dress = PLAYER_ROLE[id][1]
	elif look.has("player"):
		player.model_path = "res://assets/characters/%s.fbx" % String(look["player"])
		var cloth := Color(String(look.get("shirt", "d8cdb0")))
		player.dress = preload("res://scripts/kit.gd").period_dress(cloth) if look.has("woman") else {"shirt": cloth, "shorts": cloth.darkened(0.35)}
	player.position = Vector3(0, Terrain.height(0, 0) + 0.4, 0)
	add_child(player)
	preload("res://scripts/scenery.gd").air(player, theme)

	hud = CanvasLayer.new()
	hud.set_script(HUD)
	add_child(hud)
	var TouchControls := preload("res://scripts/touch_controls.gd")
	if TouchControls.wanted():
		var tc := CanvasLayer.new()
		tc.set_script(TouchControls)
		tc.player = player
		add_child(tc)
	hud.set_title(GameState.shown_title(id))
	hud.advance_requested.connect(_next_beat)
	hud.skip_requested.connect(_skip_intro)
	hud.action_requested.connect(player.do_action)
	hud.name_entered.connect(_on_name_entered)
	hud.name_cancelled.connect(_on_name_cancelled)
	hud.zoom_requested.connect(func(d): player.set_zoom(player.cam_distance + d * 0.9))
	hud.zoom_reset.connect(func(): player.set_zoom(6.5))
	hud.speed_changed.connect(_on_speed)
	hud.weather_pressed.connect(func(): hud.set_weather_text(sky.cycle_weather_mode()))
	hud.time_pressed.connect(func(): hud.set_time_text(sky.cycle_time_mode()))
	hud.skipday_pressed.connect(_skip_day)
	hud.auto_toggled.connect(func(on): if not on: _awaiting_auto = false)
	hud.set_auto(_has_voice())

	# water: wade / swim / dive, breath, lives
	player.water = water if theme["water"] else null
	player.splashed.connect(_on_splash)
	player.ripple.connect(func(p): _ring(p, 1.6, 0.5))
	player.underwater_changed.connect(_on_underwater)
	player.drowned.connect(_on_drowned)
	hud.set_lives(lives)
	hud.setup_map(MapView.make_texture(Color(theme["ga"]), Color(theme["gb"]), theme["water"]), Terrain.SIZE * 0.5)

	_cal_gap = GameState.cal_enter(id)
	sky = SkyCycle.new()
	add_child(sky)
	sky.setup(self, START_HOUR.get(id, float(look.get("hour", 9.0))))
	sky.enabled = true
	if bool(theme.get("heaven", false)):
		sky.set_weather("clear")          # "and there shall be no night there"

	var path := "res://scripts/chapters/%s.gd" % id
	if ResourceLoader.exists(path):
		extras = load(path).new()
		if extras.has_method("build"):
			extras.build(self)
	preload("res://scripts/roads.gd").clear_grass([grass_mi, flowers_mi])
	Gfx.apply(self)
	_intro()

## Opening a chapter: how many days have passed since the last one, then today's date.
func _show_date() -> void:
	if _cal_gap >= 2:
		hud.show_days_pass(_cal_gap, sky.BibleCal.long_date(GameState.cal_y, GameState.cal_m, GameState.cal_d))
	else:
		sky.announce_day()

## Scripture dates the story (the flood, the Passover, the tabernacle): move the calendar when the text says so.
func _apply_marks(b: Dictionary) -> void:
	if b["type"] != "narrative":
		return
	for m in sky.BibleCal.marks(theme_id):
		var key := String(m["contains"])
		if _marks_done.has(key) or not String(b["text"]).contains(key):
			continue
		_marks_done[key] = true
		var n := 0
		if m.has("add"):
			n = int(m["add"])
		else:
			var dt: Array = m["date"]
			n = sky.BibleCal.to_abs(int(dt[0]), int(dt[1]), int(dt[2])) - GameState.cal_abs()
		if n > 0:
			GameState.cal_advance(n)
			if m.has("hour"):
				sky.hour = float(m["hour"])
				sky._last_hour = sky.hour
			sky.announce_day()

## Between tasks the day ends: night falls, you rest, and the next morning begins (days did pass between these events).
func _rest() -> void:
	player.movement_enabled = false
	await hud.fade_out(0.9).finished
	if not is_instance_valid(self):
		return
	sky.skip_to_morning()
	hud.set_weather_text(sky.weather_name.capitalize() if sky.weather_mode > 0 else "Auto")
	await get_tree().create_timer(0.5).timeout
	hud.fade_in(1.2)
	await get_tree().create_timer(2.4).timeout

var no_rest := false          # set by action.gd: the story carries straight on from a sling shot or a shove

func _after_goal(wait: float) -> void:
	var carry_on: bool = no_rest or (beat_index + 1 < beats.size() and beats[beat_index + 1]["type"] == "interactive")          # one moment, no night between
	if no_rest:
		wait = 3.8          # time to see it happen: the pillars fall, the stone rolls, before any quiz or next verse
	no_rest = false
	await get_tree().create_timer(wait).timeout
	if not carry_on and not bool(theme.get("heaven", false)) and sky.BibleCal.rests(theme_id) and GameState.cal_set and beat_index + 1 < beats.size() and not _ending:
		await _rest()
	_next_beat()

func _skip_day() -> void:
	if _skipping or hud._card_active or _ending:
		return
	_skipping = true
	await hud.fade_out(0.7).finished
	if is_instance_valid(self):
		sky.skip_to_morning()
		await get_tree().create_timer(0.3).timeout
		hud.fade_in(1.0)
	_skipping = false

func _has_voice() -> bool:
	for b in beats:
		if b["type"] == "narrative":
			return ResourceLoader.exists("res://assets/voice/" + b["file"])
	return false

func _build_voice() -> void:
	var bi := AudioServer.get_bus_index("Voice")
	if bi == -1:
		AudioServer.add_bus()
		bi = AudioServer.bus_count - 1
		AudioServer.set_bus_name(bi, "Voice")
		AudioServer.add_bus_effect(bi, AudioEffectPitchShift.new())
	_pitch_fx = AudioServer.get_bus_effect(bi, 0) as AudioEffectPitchShift
	voice = AudioStreamPlayer.new()
	voice.bus = "Voice"
	voice.volume_db = 2.0
	add_child(voice)

func _on_speed(mult: float) -> void:
	# Faster speech without chipmunk pitch: raise playback rate, pitch-shift back down.
	voice.pitch_scale = mult
	if _pitch_fx:
		_pitch_fx.pitch_scale = 1.0 / mult

func _play_voice_file(file: String) -> float:
	voice.stop()
	var path := "res://assets/voice/" + file
	if file == "" or not ResourceLoader.exists(path):
		return 0.0
	return _play_stream(load(path) as AudioStream)

func _play_stream(st: AudioStream) -> float:
	voice.stop()
	if st == null:
		return 0.0
	voice.stream = st
	voice.play()
	return st.get_length()

## Chapter opening: title card over black with a short narrated bridge, then a slow camera glide into the world.
func _intro() -> void:
	player.movement_enabled = false
	var il: Dictionary = GameState.interludes.get(theme_id, {})
	if il.is_empty():
		hud.fade_in(2.0)
		_show_date()
		_next_beat()
		return
	hud.show_card(il["ref"], il["title"], il["lines"][0])
	await get_tree().create_timer(1.2).timeout
	var vlen := _play_voice_file(il["files"][0])
	var wait: float = max(vlen + 1.6, 5.0)
	var flag := {"done": false}
	hud.card_finished.connect(func(): flag["done"] = true, CONNECT_ONE_SHOT)
	var t := 0.0
	while t < wait and not flag["done"]:
		await get_tree().process_frame
		t += get_process_delta_time()
	voice.stop()
	hud.hide_card(1.0)
	_camera_glide()
	hud.fade_in(2.6)
	_show_date()
	await get_tree().create_timer(2.2).timeout
	_next_beat()

func _camera_glide() -> void:
	player.cam_distance = 22.0
	player.pitch = 0.95
	var tw := create_tween().set_parallel(true)
	tw.tween_property(player, "cam_distance", 6.5, 7.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(player, "pitch", 0.28, 7.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func set_weather(name: String) -> void:
	sky.set_weather(name)
	hud.set_weather_text(name.capitalize())

func set_time_mode(idx: int) -> void:
	sky.time_mode = idx
	hud.set_time_text(sky.TIME_CHOICES[idx][0])

func _on_splash(pos: Vector3, strength: float) -> void:
	Sfx.play_splash(self, -10.0 + strength * 6.0)
	_ring(pos, 3.0 * strength + 1.5, 0.9)
	var p := CPUParticles3D.new()
	p.position = pos
	p.emitting = true
	p.one_shot = true
	p.amount = int(30 * strength) + 10
	p.lifetime = 0.9
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 40.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 4.5 * strength + 1.0
	p.gravity = Vector3(0, -9.0, 0)
	var sm := SphereMesh.new()
	sm.radius = 0.05
	sm.height = 0.1
	sm.radial_segments = 6
	sm.rings = 3
	sm.material = _glow_mat(Color(0.85, 0.95, 1.0), 0.6, 0.8)
	p.mesh = sm
	add_child(p)
	get_tree().create_timer(1.5).timeout.connect(p.queue_free)

## Expanding ring on the water surface (ripples and splashes).
func _ring(pos: Vector3, size: float, secs: float) -> void:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.46
	tm.outer_radius = 0.5
	tm.rings = 24
	tm.ring_segments = 4
	mi.mesh = tm
	mi.position = Vector3(pos.x, water.position.y + 0.05, pos.z)
	mi.scale = Vector3(0.2, 0.2, 0.2)
	var mat := _glow_mat(Color(0.9, 0.98, 1.0), 0.4, 0.7)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(mi, "scale", Vector3(size, size * 0.3, size), secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, secs)
	tw.chain().tween_callback(mi.queue_free)

func _on_underwater(on: bool) -> void:
	hud.set_underwater(on)
	if on != underwater:
		env.fog_density = max(0.0, env.fog_density + (0.08 if on else -0.08))
	underwater = on

func _on_drowned() -> void:
	lives -= 1
	hud.set_lives(maxi(lives, 0))
	Sfx.play_splash(self, 0.0)
	await hud.fade_out(0.9).finished
	if lives <= 0:
		lives = 3
		hud.set_lives(lives)
		hud.show_day("YOU WERE SWEPT AWAY", "Your lives are restored")
	else:
		hud.show_day("YOU DROWNED", "%d %s left - stay out of deep water" % [lives, "life" if lives == 1 else "lives"])
	player.respawn()
	await get_tree().create_timer(0.8).timeout
	hud.fade_in(1.2)

var _map_t := 0.0

## Everything worth a pin on the map: goals, creatures still to name, and whatever the chapter wants to show (people, places).
func _map_pins() -> Array:
	var out: Array = []
	for m in goal_markers:
		if is_instance_valid(m):
			out.append({"pos": (m as Node3D).global_position, "col": Color("ffd24a"), "kind": "goal", "label": "Goal"})
	for a in quest_animals:
		if is_instance_valid(a) and not a.discovered and not a.is_bird:
			out.append({"pos": (a as Node3D).global_position, "col": Color("f3f0e4"), "kind": "creature", "label": ""})
	if extras and extras.has_method("map_pins"):
		out.append_array(extras.map_pins(self))
	return out

func _update_guide() -> void:
	var target := Vector3.ZERO
	var best := 1e9
	var found := false
	for m in goal_markers:
		var mp: Vector3 = (m as Node3D).global_position
		var d: float = (mp - player.global_position).length()
		if d < best:
			best = d
			target = mp
			found = true
	for a in quest_animals:
		if is_instance_valid(a) and not a.discovered and not a.is_bird:
			var ap: Vector3 = (a as Node3D).global_position
			var d: float = (ap - player.global_position).length()
			if d < best:
				best = d
				target = ap
				found = true
	if not found or best < 4.0 or not player.movement_enabled:
		hud.set_guide(false)
		return
	var cam_t: Transform3D = player.cam.global_transform
	var fwd := -cam_t.basis.z
	fwd.y = 0
	fwd = fwd.normalized()
	var right := cam_t.basis.x
	right.y = 0
	right = right.normalized()
	var dir: Vector3 = target - player.global_position
	dir.y = 0
	hud.set_guide(true, atan2(dir.dot(right), dir.dot(fwd)), best)

func _process(delta: float) -> void:
	if hud:
		hud.set_zoom_text(player.zoom_percent())
		hud.set_breath(player.breath, player.breath < 0.995)
		_update_guide()
		if extras and extras.has_method("process"):
			extras.process(self, delta)
		_map_t -= delta
		if _map_t <= 0.0:
			_map_t = 0.1
			hud.update_map(player.global_position, player.yaw, _map_pins())
	if grass_mat:
		grass_mat.set_shader_parameter("player_pos", player.global_position)
	if _awaiting_auto and hud.auto_on and not _ending:
		_beat_age += delta
		if hud.typing_done and not voice.playing and _beat_age > 0.4:
			_auto_wait += delta
			if _auto_wait >= _auto_need:
				_awaiting_auto = false
				_next_beat()
	if not quest_animals.is_empty():
		for a in quest_animals.duplicate():
			if a.discovered:
				continue
			if a.is_bird:
				continue
			var d: Vector3 = a.global_position - player.global_position
			d.y = 0
			if d.length() >= 6.0:
				_later.erase(a)
			elif d.length() < 4.0 and not _later.has(a):
				_meet(a)

# ------------------------------------------------------------------ atmosphere

func _build_environment() -> void:
	sky_mat = ShaderMaterial.new()
	sky_mat.shader = SKY_SHADER
	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.fog_enabled = true
	env.fog_sky_affect = 0.0
	env.fog_aerial_perspective = 0.4          # distant hills take on the colour of the sky
	env.fog_sun_scatter = 0.15
	env.ambient_light_sky_contribution = 0.3  # the sky itself lights the shaded sides
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	env.ssao_enabled = true
	env.ssao_radius = 1.4
	env.ssao_intensity = 2.2
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.08
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.15
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 35, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 130.0
	sun.shadow_blur = 2.0
	add_child(sun)

	var t: Dictionary = theme
	atmo = {
		"top": Color(t["top"]), "horizon": Color(t["horizon"]), "brightness": 1.0,
		"amb_col": Color(t["amb_col"]), "amb_e": t["amb_e"],
		"sun_e": t["sun_e"], "sun_col": Color(t["sun_col"]),
		"fog_col": Color(t["horizon"]), "fog_d": t["fog"],
		"stars": t["stars"], "moon": t["moon"], "clouds": t["clouds"], "sun_vis": 1.0 if t["stars"] < 0.5 else 0.0,
	}
	sky_mat.set_shader_parameter("moon_dir", Vector3(-0.45, 0.5, -0.75))
	apply_atmo(atmo)
	if theme["stars"] > 0.5:  # moonlight comes from where the moon is
		sun.look_at_from_position(Vector3(-45, 50, -75), Vector3.ZERO)

func apply_atmo(a: Dictionary) -> void:
	atmo = a
	sky_mat.set_shader_parameter("top_color", a["top"])
	sky_mat.set_shader_parameter("horizon_color", a["horizon"])
	sky_mat.set_shader_parameter("ground_color", (a["horizon"] as Color).darkened(0.55))
	sky_mat.set_shader_parameter("brightness", a["brightness"])
	sky_mat.set_shader_parameter("star_strength", a["stars"])
	sky_mat.set_shader_parameter("moon_strength", a["moon"])
	sky_mat.set_shader_parameter("cloud_amount", a["clouds"])
	sky_mat.set_shader_parameter("sun_strength", a["sun_vis"])
	env.ambient_light_color = a["amb_col"]
	env.ambient_light_energy = a["amb_e"]
	env.fog_light_color = a["fog_col"]
	env.fog_density = a["fog_d"] + (0.08 if underwater else 0.0)
	sun.light_energy = a["sun_e"]
	sun.light_color = a["sun_col"]
	sun.visible = a["sun_e"] > 0.001

## Smoothly move the atmosphere toward `target` (any subset of the atmo keys).
func tween_atmo(target: Dictionary, secs: float) -> void:
	if _atmo_tween:
		_atmo_tween.kill()
	var from := atmo.duplicate()
	_atmo_tween = create_tween()
	_atmo_tween.tween_method(func(w: float):
		var cur := from.duplicate()
		for k in target:
			if from[k] is Color:
				cur[k] = (from[k] as Color).lerp(target[k], w)
			else:
				cur[k] = lerp(float(from[k]), float(target[k]), w)
		apply_atmo(cur), 0.0, 1.0, secs).set_trans(Tween.TRANS_SINE)

# ------------------------------------------------------------------ world

func _build_terrain() -> void:
	var t := Terrain.build()
	var body := StaticBody3D.new()
	var mi := MeshInstance3D.new()
	mi.mesh = t["mesh"]
	ground_mat = ShaderMaterial.new()
	ground_mat.shader = GROUND_SHADER
	ground_mat.set_shader_parameter("color_a", Color(theme["ga"]))
	ground_mat.set_shader_parameter("color_b", Color(theme["gb"]))
	ground_mat.set_shader_parameter("dirt", Color(theme["dirt"]))
	if not Terrain.mountain.is_empty():
		ground_mat.set_shader_parameter("mountain", Vector4(Terrain.mountain["x"], Terrain.mountain["z"], Terrain.mountain["r"], Terrain.mountain["h"]))
		_scatter_boulders()
	mi.material_override = ground_mat
	ground_mi = mi
	body.add_child(mi)
	var cs := CollisionShape3D.new()
	# Exact collision from the visible mesh (a heightmap shape triangulates differently and let feet clip into slopes).
	cs.shape = (t["mesh"] as ArrayMesh).create_trimesh_shape()
	body.add_child(cs)
	add_child(body)
	# Optional Terrain3D look (project setting game/use_terrain3d): same heights, the collider above stays.
	if TERRAIN3D.build(self, Color(theme["ga"]), Color(theme["gb"]), Color(theme["dirt"])) != null:
		mi.visible = false

## Loose rocks on the slopes (scenery only: no collision, so they never block the climb).
func _scatter_boulders() -> void:
	var rock := SphereMesh.new()
	rock.radius = 1.0
	rock.height = 1.5
	rock.radial_segments = 6
	rock.rings = 3
	var rock_mat := StandardMaterial3D.new()
	rock_mat.albedo_color = Color("5c4a39")
	rock_mat.roughness = 1.0
	rock.material = rock_mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = rock
	mm.instance_count = 220
	var r := float(Terrain.mountain["r"])
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	for i in mm.instance_count:
		var a := rng.randf() * TAU
		var d := rng.randf_range(r * 0.24, r * 0.92)
		var x := float(Terrain.mountain["x"]) + cos(a) * d
		var z := float(Terrain.mountain["z"]) + sin(a) * d
		var size := rng.randf_range(0.25, 1.0) * (1.8 if i % 17 == 0 else 1.0)
		var b := Basis.from_euler(Vector3(rng.randf(), rng.randf() * TAU, rng.randf())).scaled(Vector3(size, size * 0.7, size))
		mm.set_instance_transform(i, Transform3D(b, Vector3(x, Terrain.height(x, z), z)))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	add_child(mmi)

func _build_water() -> void:
	water = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(900, 900)
	pm.subdivide_width = 180          # enough points for the waves to roll
	pm.subdivide_depth = 180
	water.mesh = pm
	var m := ShaderMaterial.new()
	m.shader = WATER_SHADER
	water.material_override = m
	water.position.y = Terrain.WATER_LEVEL
	water.visible = theme["water"]
	add_child(water)

func _land_point(rmin: float, rmax: float, min_h := -1000.0) -> Vector3:
	for i in 12:
		var a := _rng.randf() * TAU
		var r := _rng.randf_range(rmin, rmax)
		var x := cos(a) * r
		var z := sin(a) * r
		var h := Terrain.height(x, z)
		if h > Terrain.WATER_LEVEL + 0.7 and h > min_h and not Terrain.in_pit(x, z):
			return Vector3(x, h, z)
	return Vector3(rmin, Terrain.height(rmin, 0), 0)

func _grass_blade() -> ArrayMesh:
	var segs := 4
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var norms := PackedVector3Array()
	var idx := PackedInt32Array()
	var w := 0.055
	for i in segs:
		var t := float(i) / segs
		var half := w * (1.0 - 0.8 * pow(t, 1.4)) * 0.5
		var z := pow(t, 1.8) * 0.2
		verts.append(Vector3(-half, t, z))
		verts.append(Vector3(half, t, z))
		uvs.append(Vector2(0, t))
		uvs.append(Vector2(1, t))
		norms.append(Vector3(0, 0, 1))
		norms.append(Vector3(0, 0, 1))
	verts.append(Vector3(0, 1.0, 0.2))
	uvs.append(Vector2(0.5, 1.0))
	norms.append(Vector3(0, 0, 1))
	for i in segs - 1:
		var a := i * 2
		idx.append_array([a, a + 1, a + 2, a + 1, a + 3, a + 2])
	var a := (segs - 1) * 2
	idx.append_array([a, a + 1, segs * 2])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m

func _build_grass() -> void:
	var n: int = theme["grass"]
	if n <= 0:
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _grass_blade()
	mm.instance_count = n
	var placed := 0
	var tries := 0
	while placed < n and tries < n * 3:
		tries += 1
		var a := _rng.randf() * TAU
		var r := sqrt(_rng.randf()) * 95.0
		var x := cos(a) * r
		var z := sin(a) * r
		var h := Terrain.height(x, z)
		if (h < Terrain.WATER_LEVEL + 0.35 and theme["water"]) or Terrain.in_pit(x, z):
			continue
		if Terrain.normal_at(x, z).y < 0.78:
			continue
		var s := _rng.randf_range(0.42, 1.0)  # knee-high at most so legs stay visible
		var b := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(_rng.randf_range(0.8, 1.4), s, 1.0))
		mm.set_instance_transform(placed, Transform3D(b, Vector3(x, h, z)))
		placed += 1
	mm.visible_instance_count = placed
	grass_mat = ShaderMaterial.new()
	grass_mat.shader = GRASS_SHADER
	grass_mat.set_shader_parameter("base_color", Color(theme["gbase"]))
	grass_mat.set_shader_parameter("tip_color", Color(theme["gtip"]))
	mm.mesh.surface_set_material(0, grass_mat)
	grass_mi = MultiMeshInstance3D.new()
	grass_mi.multimesh = mm
	grass_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(grass_mi)

	var fl: int = theme["flowers"]
	if fl > 0:
		var fm := MultiMesh.new()
		fm.transform_format = MultiMesh.TRANSFORM_3D
		fm.use_colors = true
		var sph := SphereMesh.new()
		sph.radius = 0.07
		sph.height = 0.12
		sph.radial_segments = 6
		sph.rings = 3
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.emission_enabled = true
		mat.emission = Color(1, 1, 1)
		mat.emission_energy_multiplier = 0.25
		mat.roughness = 0.7
		sph.material = mat
		fm.mesh = sph
		fm.instance_count = fl
		var pal := [Color("f7f2e4"), Color("f2d24b"), Color("e86a8a"), Color("a27be0"), Color("ff9a3c"), Color("ffffff")]
		for i in fl:
			var p := _land_point(5, 85)
			fm.set_instance_transform(i, Transform3D(Basis(), p + Vector3(0, _rng.randf_range(0.3, 0.55), 0)))
			fm.set_instance_color(i, pal[_rng.randi() % pal.size()])
		flowers_mi = MultiMeshInstance3D.new()
		flowers_mi.multimesh = fm
		flowers_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(flowers_mi)

func _build_trees() -> void:
	trees_root = Node3D.new()
	add_child(trees_root)
	var dark: bool = theme["stars"] > 0.5
	var mix: Array = GameState.looks.get(theme_id, {}).get("trees", TREE_MIX.get(theme_id, ["oak"]))
	var placed: Array = []
	var want := int(theme["trees"])
	var tries := 0
	while placed.size() < want and tries < want * 6:
		tries += 1
		var p := _land_point(11, 150, -1.0)
		if Terrain.normal_at(p.x, p.z).y < 0.82:
			continue
		var s := _rng.randf_range(1.0, 1.7)
		var ok := true
		for q in placed:  # big trees need elbow room
			if Vector2(p.x - q.x, p.z - q.z).length() < 7.0 * s:
				ok = false
				break
		if not ok:
			continue
		placed.append(p)
		var species: String = mix[_rng.randi() % mix.size()]
		var tree := Trees.make(species, s, _rng, dark)
		tree.position = p
		tree.rotation.y = _rng.randf() * TAU
		trees_root.add_child(tree)
	if GARDEN_WORLD.has(theme_id):
		preload("res://scripts/paradise.gd").eden(trees_root, hash(theme_id))

const WILD := ["lion", "bear", "wolf", "tiger", "fox", "rhino", "elephant", "giraffe", "zebra", "buffalo", "antelope", "deer", "ostrich"]
const TAME_WORLD := ["creation", "eden", "noah"]
const GARDEN_WORLD := ["creation", "eden"]          # planted as a paradise, beyond the ordinary trees

func _build_fauna() -> void:
	fauna_root = Node3D.new()
	add_child(fauna_root)
	var list: Array = FAUNA_MIX.get(theme_id, theme["fauna"])
	for sp: String in list:
		# After Eden the wild animals do not stroll about among people; many stories borrow the garden's scenery.
		if WILD.has(sp) and not TAME_WORLD.has(theme_id):
			continue
		var a := Fauna.create(sp)
		var p := _land_point(8, 60)
		if a.is_bird:  # birds wheel above the spawn point where the player can see them
			p = Vector3(_rng.randf_range(-14, 14), 0, _rng.randf_range(-14, 14))
			p.y = Terrain.height(p.x, p.z)
		a.position = p
		fauna_root.add_child(a)

# ------------------------------------------------------------------ story flow

# ------------------------------------------------------------------ game breaks (which games and how often: ages.gd)

const Gfx := preload("res://scripts/gfx.gd")
const Ages := preload("res://scripts/ages.gd")
const MiniGames := preload("res://scripts/minigames.gd")
var game: CanvasLayer = null      # the break being played, if any
var _since_game := 0              # narrated lines since the last one
var _games_played := 0

## Shows a game over the story and waits for it. The joystick is put away meanwhile so it cannot steal taps.
func _play_game(finale: bool) -> void:
	var band := Ages.current()
	if band == "":
		return
	var opened := MiniGames.open(self, GameState.current_chapter, band, finale, _games_played)
	if opened == null:
		return
	game = opened
	_games_played += 1
	var sticks := get_children().filter(func(c: Node) -> bool: return c.get_script() == preload("res://scripts/touch_controls.gd"))
	for c: Node in sticks:
		c.set("visible", false)
		c.process_mode = Node.PROCESS_MODE_DISABLED
	await opened.closed
	game = null
	for c: Node in sticks:
		if is_instance_valid(c):
			c.set("visible", true)
			c.process_mode = Node.PROCESS_MODE_INHERIT

func _break_then_go_on() -> void:
	_since_game = 0
	_awaiting_auto = false
	voice.stop()
	player.movement_enabled = false
	await _play_game(false)
	_next_beat()

func _next_beat() -> void:
	if _ending or game != null:
		return
	if get_tree().paused:          # a play-time break is on: timers that were already running must wait for it
		get_tree().create_timer(0.5).timeout.connect(_next_beat)
		return
	if Ages.every() > 0 and _since_game >= Ages.every() and beat_index + 1 < beats.size() and beats[beat_index + 1]["type"] == "narrative":
		_break_then_go_on()
		return
	beat_index += 1
	if beat_index >= beats.size():
		_end_chapter()
		return
	var b: Dictionary = beats[beat_index]
	_apply_marks(b)
	if extras and extras.has_method("on_beat"):
		extras.on_beat(self, beat_index, b)
	if b["type"] == "narrative":
		_since_game += 1
		player.movement_enabled = false
		hud.hide_goal()
		var vlen := 0.0
		if TranslationServer.get_locale().begins_with("en"):
			vlen = _play_voice_file(b.get("file", ""))
		else:
			# a downloaded voice pack if there is one; otherwise the system voice can read the text
			vlen = _play_stream(VoicePacks.stream(Lang.current(), b.get("file", "")))
		hud.show_narration(b["character"], b["text"], vlen)
		_awaiting_auto = true
		_beat_age = 0.0
		_auto_wait = 0.0
		_auto_need = 1.1 if vlen > 0.0 else 2.0 + b["text"].length() * 0.03
	else:
		_awaiting_auto = false
		voice.stop()
		_start_goal(b)

func _skip_intro() -> void:
	voice.stop()
	# Jump to the next interactive beat (or the end), still applying scene hooks in between so the world is consistent.
	while beat_index + 1 < beats.size() and beats[beat_index + 1]["type"] == "narrative":
		beat_index += 1
		_apply_marks(beats[beat_index])
		if extras and extras.has_method("on_beat"):
			extras.on_beat(self, beat_index, beats[beat_index])
	_next_beat()

func _end_chapter() -> void:
	_ending = true
	_awaiting_auto = false
	voice.stop()
	hud.hide_goal()
	hud.hide_narration()
	hud.show_day(tr("Chapter Complete"), GameState.shown_title(GameState.current_chapter))
	await get_tree().create_timer(2.8).timeout
	await hud.fade_out(1.2).finished
	for c in get_children():          # the on-screen joystick would steal taps meant for the quiz
		if c.get_script() == preload("res://scripts/touch_controls.gd"):
			c.queue_free()
	await _play_game(true)
	var quiz: CanvasLayer = null
	if Ages.quiz_wanted():
		quiz = preload("res://scripts/quiz.gd").open(self, GameState.current_chapter, true)
	if quiz != null:
		await quiz.closed
	GameState.finish_chapter()

func _start_goal(b: Dictionary) -> void:
	hud.hide_narration()
	player.movement_enabled = true
	goal_text = b["instruction"]
	goal_found = 0
	var multi: bool = b["action"] in ["find_animals", "name_animals"] or b["target"] == "animals"
	# The quest text says how many ("(0/3)"); the data's count field is sometimes 1, so trust the text.
	var need := int(b["count"])
	var rm := RegEx.create_from_string("\\(0/(\\d+)\\)").search(goal_text)
	if rm:
		need = maxi(need, int(rm.get_string(1)))
	if multi:
		goal_needed = need
		ask_names = RegEx.create_from_string("(?i)\\bname\\b").search(goal_text) != null
		_start_animal_quest(goal_needed)
	else:
		var kind: String = b["target"]
		var spots: Array = []
		if goal_override.has("points"):          # the chapter chose where each one is (builders, stars...)
			spots = goal_override["points"]
			kind = goal_override["kind"]
		elif goal_override.has("pos"):           # one built place (an altar, a ladder...)
			spots = [goal_override["pos"]]
			kind = goal_override["kind"]
		else:
			for i in need:
				spots.append(_land_point(18 + i * 6, 30 + i * 8, Terrain.WATER_LEVEL + 1.0))
		goal_needed = spots.size()
		var idx := 0
		for sp in spots:
			var mk := _make_marker(kind, sp)
			mk.set_meta("idx", idx)
			goal_markers.append(mk)
			idx += 1
	_refresh_goal_text()

## Repaint the map with the water at `level` (Noah's flood covers the land; the map must show it).
func refresh_map_water(level: float) -> void:
	var pk: Array = extras.map_peaks() if extras and extras.has_method("map_peaks") else []
	hud.setup_map(MapView.make_texture(Color(theme["ga"]), Color(theme["gb"]), true, 128, level, pk), Terrain.SIZE * 0.5)

func _refresh_goal_text() -> void:
	var t := goal_text
	var re := RegEx.create_from_string("\\d+/\\d+")
	var m := re.search(t)
	if m and goal_needed > 1:
		t = t.substr(0, m.get_start()) + "%d/%d" % [goal_found, goal_needed] + t.substr(m.get_end())
	hud.show_goal(t)

# ---- animal quest

func _start_animal_quest(n: int) -> void:
	# ANY animal counts, not one specific animal: every creature in the world can be named, each one once.
	quest_animals.clear()
	var have := 0
	for a in fauna_root.get_children():
		if not a.discovered:
			have += 1
	while have < n:  # chapters without resident fauna (Noah): bring some close by
		var sp: String = ["sheep", "cow", "deer", "goat", "horse", "lion"][have % 6] if TAME_WORLD.has(theme_id) else ["sheep", "cow", "goat", "horse"][have % 4]
		var a := Fauna.create(sp)
		a.position = _land_point(10, 30)
		fauna_root.add_child(a)
		have += 1
	for a in fauna_root.get_children():
		if not a.discovered:
			quest_animals.append(a)
			_attach_beacon(a)

## A small bobbing gold diamond over each creature still to be named (replaces the old tall golden beam).
func _attach_beacon(a: Node3D) -> void:
	var gem := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.16
	sm.height = 0.42
	sm.radial_segments = 4
	sm.rings = 2
	gem.mesh = sm
	gem.position.y = (3.0 if not a.is_bird else 1.2)
	gem.material_override = _glow_mat(Color(1.0, 0.82, 0.3), 3.0)
	gem.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	a.add_child(gem)
	a.beacon = gem
	var tw := gem.create_tween().set_loops()
	tw.tween_property(gem, "position:y", gem.position.y + 0.25, 0.9).set_trans(Tween.TRANS_SINE)
	tw.tween_property(gem, "position:y", gem.position.y, 0.9).set_trans(Tween.TRANS_SINE)

## The player has reached or clicked a creature: ask what to call it, or (other quests) just record it.
func _meet(a: Node3D) -> void:
	if not ask_names:
		_discover(a)
		return
	if _naming != null or a.discovered or not player.movement_enabled:
		return
	_naming = a
	player.movement_enabled = false
	hud.ask_name()

func _on_name_entered(given: String) -> void:
	var a := _naming
	_close_naming()
	if is_instance_valid(a):
		_discover(a, given)

func _on_name_cancelled() -> void:
	if is_instance_valid(_naming):
		_later.append(_naming)
	_close_naming()

func _close_naming() -> void:
	_naming = null
	player.movement_enabled = true

## Record a creature. `given` is the name the player typed; without one it keeps its ordinary name.
func _discover(a: Node3D, given: String = "") -> void:
	if a.discovered or goal_found >= goal_needed:
		return
	if given != "":
		a.display_name = given
	a.discovered = true
	if a.beacon:
		a.beacon.queue_free()
	var tag := Label3D.new()
	tag.text = a.display_name
	tag.font_size = 64
	tag.pixel_size = 0.011
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.no_depth_test = true
	tag.modulate = Color(1.0, 0.9, 0.5)
	tag.outline_modulate = Color(0.25, 0.15, 0.02)
	tag.outline_size = 14
	tag.position.y = 2.7 if not a.is_bird else 0.7
	tag.scale = Vector3.ZERO
	a.add_child(tag)
	create_tween().tween_property(tag, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sfx.play_chime(self)
	player.do_action("talk")
	goal_found += 1
	if extras and extras.has_method("on_discovered"):
		extras.on_discovered(self, a)
	_refresh_goal_text()
	if goal_found >= goal_needed:
		for q in quest_animals:  # tidy up the remaining markers
			if is_instance_valid(q) and q.beacon:
				q.beacon.queue_free()
				q.beacon = null
		quest_animals.clear()
		_after_goal(2.2)

func _unhandled_input(event: InputEvent) -> void:
	if _naming != null or quest_animals.is_empty() or not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var cam: Camera3D = player.cam
	var best: Node3D = null
	var best_d := 1e9
	for a in quest_animals:  # every undiscovered creature is clickable; take the one nearest the cursor
		if a.discovered:
			continue
		var wp: Vector3 = a.global_position + Vector3(0, 1.0 if not a.is_bird else 0.0, 0)
		if cam.is_position_behind(wp):
			continue
		var sp := cam.unproject_position(wp)
		var reach: float = clamp(60.0 / max(1.0, cam.global_position.distance_to(wp)) * 14.0, 50.0, 140.0)
		var d := sp.distance_to(event.position)
		if d < reach and d < best_d:
			best = a
			best_d = d
	if best:
		_later.erase(best)
		_meet(best)

# ---- marker goals

func _glow_mat(c: Color, e := 2.0, a := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c.r, c.g, c.b, a)
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = e
	if a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func _make_marker(kind: String, pos: Vector3) -> Node3D:
	var m := Area3D.new()
	m.position = pos
	# No tall golden beam any more: the compass arrow at the top of the screen points the way, and this soft ground ring
	# marks the spot once you are near.
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 1.4
	tm.outer_radius = 1.6
	ring.mesh = tm
	ring.position.y = 0.15
	ring.material_override = _glow_mat(Color(1.0, 0.82, 0.35), 2.0, 0.6)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.add_child(ring)

	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.8, 0.45)
	light.light_energy = 1.6
	light.omni_range = 14.0
	light.position.y = 2.5
	m.add_child(light)

	match kind:
		"altar":
			for i in 3:
				var st := MeshInstance3D.new()
				var bm := BoxMesh.new()
				bm.size = Vector3(2.6 - i * 0.7, 0.55, 2.2 - i * 0.6)
				st.mesh = bm
				st.position.y = 0.27 + i * 0.55
				st.rotation.y = i * 0.3
				var sm := StandardMaterial3D.new()
				sm.albedo_color = Color("8d877a").darkened(i * 0.06)
				sm.roughness = 1.0
				st.material_override = sm
				m.add_child(st)
			var flame := MeshInstance3D.new()
			var fc := CylinderMesh.new()
			fc.top_radius = 0.0
			fc.bottom_radius = 0.35
			fc.height = 1.2
			flame.mesh = fc
			flame.position.y = 2.2
			flame.material_override = _glow_mat(Color(1.0, 0.55, 0.15), 4.0)
			m.add_child(flame)
		"tree":
			var t := Trees.make("apple", 2.0, _rng, false, 1.8)  # the glowing-fruit tree
			m.add_child(t)
			m.set_meta("keep", t)     # the tree stays when the marker is collected
		"stars":
			# a star within reach: a bright orb with a glittering cross, hovering above the ground
			var orb := MeshInstance3D.new()
			var os := SphereMesh.new()
			os.radius = 0.45
			os.height = 0.9
			orb.mesh = os
			orb.position.y = 3.2
			orb.material_override = _glow_mat(Color(1.0, 0.95, 0.7), 6.0)
			m.add_child(orb)
			for rot in [0.0, PI / 2.0]:
				var spike := MeshInstance3D.new()
				var sb := BoxMesh.new()
				sb.size = Vector3(0.06, 2.4, 0.06)
				spike.mesh = sb
				spike.position.y = 3.2
				spike.rotation.z = rot
				spike.material_override = _glow_mat(Color(1.0, 0.95, 0.75), 5.0)
				m.add_child(spike)
			var tw := orb.create_tween().set_loops()
			tw.tween_property(orb, "position:y", 3.6, 1.1).set_trans(Tween.TRANS_SINE)
			tw.tween_property(orb, "position:y", 3.2, 1.1).set_trans(Tween.TRANS_SINE)
		"ladder":
			for s in [-1, 1]:
				var rail := MeshInstance3D.new()
				var bm := BoxMesh.new()
				bm.size = Vector3(0.12, 26.0, 0.12)
				rail.mesh = bm
				rail.position = Vector3(0.7 * s, 13.0, 0)
				rail.rotation.z = deg_to_rad(-6 * s)
				rail.material_override = _glow_mat(Color(1.0, 0.95, 0.8), 3.0)
				m.add_child(rail)
			for i in 20:
				var rung := MeshInstance3D.new()
				var bm := BoxMesh.new()
				bm.size = Vector3(1.5 - i * 0.03, 0.08, 0.08)
				rung.mesh = bm
				rung.position = Vector3(0, 1.0 + i * 1.25, 0)
				rung.material_override = _glow_mat(Color(1.0, 0.95, 0.8), 3.0)
				m.add_child(rung)
		"ruins":
			for i in 5:
				var pil := MeshInstance3D.new()
				var bm := BoxMesh.new()
				bm.size = Vector3(1.0, 2.0 + i * 0.6, 1.0)
				pil.mesh = bm
				pil.position = Vector3(cos(i * 1.3) * 3.0, bm.size.y / 2.0, sin(i * 1.3) * 3.0)
				pil.rotation.y = i
				var sm := StandardMaterial3D.new()
				sm.albedo_color = Color("a8916a")
				pil.material_override = sm
				m.add_child(pil)
	var col := CollisionShape3D.new()
	var sh := SphereShape3D.new()
	sh.radius = 3.0
	col.shape = sh
	col.position.y = 1.0
	m.add_child(col)
	m.body_entered.connect(_on_marker_entered.bind(m))
	add_child(m)
	return m

func _on_marker_entered(body: Node, marker: Node3D) -> void:
	if body != player or not goal_markers.has(marker):
		return
	goal_markers.erase(marker)
	Sfx.play_chime(self)
	last_marker_pos = marker.global_position
	var keep: Variant = marker.get_meta("keep") if marker.has_meta("keep") else null
	if keep is Node3D and is_instance_valid(keep):      # e.g. the Tree of Knowledge: collecting the goal must not remove it
		(keep as Node3D).reparent(self, true)
	if extras and extras.has_method("on_marker"):
		extras.on_marker(self, int(marker.get_meta("idx", 0)))
	marker.queue_free()
	goal_found += 1
	_refresh_goal_text()
	if goal_found >= goal_needed:
		_after_goal(0.8)
