extends Node
## Day/night cycle + weather. Computes the full atmosphere (sky, sun/moon, fog, ambient) from the chapter theme,
## the time of day and the current weather, and drives rain, lightning, thunder, wetness and wind.

const Sfx := preload("res://scripts/sfx.gd")

const BibleCal := preload("res://scripts/biblecal.gd")
const SEASONLESS := ["creation", "eden", "noah"]   # these keep their own weather; every other chapter follows the Bible's seasons

const WEATHERS := {
	"clear": {"cloud": 0.0, "dark": 0.0, "fog": 0.0, "rain": 0.0, "wind": 1.0, "storm": 0.0},
	"cloudy": {"cloud": 0.85, "dark": 0.28, "fog": 0.0006, "rain": 0.0, "wind": 1.5, "storm": 0.0},
	"rain": {"cloud": 1.0, "dark": 0.5, "fog": 0.002, "rain": 0.65, "wind": 2.0, "storm": 0.0},
	"storm": {"cloud": 1.0, "dark": 0.74, "fog": 0.0035, "rain": 1.0, "wind": 3.4, "storm": 1.0},
	"mist": {"cloud": 0.35, "dark": 0.12, "fog": 0.011, "rain": 0.0, "wind": 0.6, "storm": 0.0},
}
const AUTO_POOL := {
	"creation": ["clear", "clear", "cloudy", "rain"],
	"eden": ["clear", "clear", "clear", "cloudy", "mist", "rain"],
	"cainabel": ["clear", "cloudy", "cloudy", "rain"],
	"noah": ["cloudy", "rain"],
	"babel": ["clear", "clear", "cloudy"],
	"abram": ["clear", "clear", "mist"],
	"moriah": ["clear", "cloudy", "mist"],
	"bethel": ["clear", "clear", "mist"],
	"hagar": ["clear", "clear", "cloudy"], "sodom": ["clear", "cloudy"], "rebekah": ["clear", "clear", "cloudy"], "esau": ["clear", "cloudy"],
	"laban": ["clear", "clear", "cloudy", "mist"], "peniel": ["clear", "mist"], "joseph": ["clear", "clear", "cloudy"],
}
const TIME_CHOICES := [["Auto", -1.0], ["Morning", 8.0], ["Noon", 12.5], ["Evening", 18.0], ["Night", 23.0]]
const WEATHER_CHOICES := ["Auto", "clear", "cloudy", "rain", "storm", "mist"]

var ch                      # chapter
var enabled := false
var hour := 9.0
var time_mode := 0          # index into TIME_CHOICES
var weather_mode := 0       # index into WEATHER_CHOICES
var weather_name := "clear"
var w := {"cloud": 0.0, "dark": 0.0, "fog": 0.0, "rain": 0.0, "wind": 1.0, "storm": 0.0}
var wet := 0.0
var flash := 0.0
var night_theme := false
var rain: GPUParticles3D
var rain_audio: AudioStreamPlayer
var moon_light: DirectionalLight3D
var _weather_timer := 40.0
var _lightning_timer := 6.0
var _rng := RandomNumberGenerator.new()
var _last_hour := 9.0
var _banner_due := false

func setup(chapter, start_hour: float) -> void:
	ch = chapter
	hour = start_hour
	_rng.randomize()
	night_theme = ch.theme["stars"] > 0.5
	if night_theme:
		hour = 23.0
	moon_light = DirectionalLight3D.new()
	moon_light.light_color = Color("9fb4ff")
	moon_light.light_energy = 0.0
	moon_light.shadow_enabled = false
	ch.add_child(moon_light)
	_build_rain()
	rain_audio = AudioStreamPlayer.new()
	rain_audio.stream = Sfx.rain_stream()
	rain_audio.volume_db = -60.0
	ch.add_child(rain_audio)
	rain_audio.play()
	_weather_timer = _rng.randf_range(50.0, 110.0)
	_last_hour = hour

func _build_rain() -> void:
	rain = GPUParticles3D.new()
	rain.amount = 4500
	rain.lifetime = 0.9
	rain.emitting = false
	rain.local_coords = false
	rain.visibility_aabb = AABB(Vector3(-40, -40, -40), Vector3(80, 80, 80))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(24, 0.5, 24)
	pm.direction = Vector3(0.12, -1, 0.05)
	pm.spread = 2.0
	pm.initial_velocity_min = 26.0
	pm.initial_velocity_max = 32.0
	pm.gravity = Vector3(0, -6, 0)
	pm.particle_flag_align_y = true
	rain.process_material = pm
	var bm := BoxMesh.new()
	bm.size = Vector3(0.012, 0.6, 0.012)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.75, 0.85, 1.0, 0.42)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.material = mat
	rain.draw_pass_1 = bm
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ch.add_child(rain)

# ------------------------------------------------------------ public controls

func cycle_time_mode() -> String:
	time_mode = (time_mode + 1) % TIME_CHOICES.size()
	return TIME_CHOICES[time_mode][0]

func cycle_weather_mode() -> String:
	weather_mode = (weather_mode + 1) % WEATHER_CHOICES.size()
	if weather_mode > 0:
		weather_name = WEATHER_CHOICES[weather_mode]
	else:
		_weather_timer = 1.0
	return WEATHER_CHOICES[weather_mode].capitalize()

func set_weather(name: String) -> void:
	weather_name = name
	weather_mode = WEATHER_CHOICES.find(name)
	if weather_mode < 0:
		weather_mode = 0

func clock_text() -> String:
	var h := int(hour) % 24
	var part := "Night"
	if h >= 5 and h < 8: part = "Dawn"
	elif h >= 8 and h < 11: part = "Morning"
	elif h >= 11 and h < 15: part = "Midday"
	elif h >= 15 and h < 18: part = "Afternoon"
	elif h >= 18 and h < 21: part = "Dusk"
	var date_line := "Day %d  -  %s" % [GameState.cal_chapter_days, BibleCal.short_date(GameState.cal_y, GameState.cal_m, GameState.cal_d)]
	if GameState.cal_y == 1 and GameState.cal_m == 7 and GameState.cal_d <= 7:
		date_line = BibleCal.short_date(1, 7, GameState.cal_d)
	return "%s
%s  %02d:%02d  |  %s" % [date_line, part, h, int((hour - floor(hour)) * 60.0), weather_name.capitalize()]

# ------------------------------------------------------------ simulation

func _process(delta: float) -> void:
	if ch == null:
		return
	if enabled:
		_advance_time(delta)
		_update_weather(delta)
		ch.apply_atmo(compute())
	_update_rain(delta)
	ch.hud.set_info(clock_text() if enabled else "")
	_check_new_day()

func _advance_time(delta: float) -> void:
	if night_theme:
		return
	var fixed: float = TIME_CHOICES[time_mode][1]
	if fixed < 0.0:
		hour = fmod(hour + delta * 24.0 / (GameState.day_minutes * 60.0), 24.0)
	else:
		var diff := fposmod(fixed - hour, 24.0)
		if diff > 12.0:
			diff -= 24.0
		hour = fposmod(hour + clamp(diff, -delta * 6.0, delta * 6.0), 24.0)

## Midnight turns the date; the new day is announced at dawn and brings new weather.
func _check_new_day() -> void:
	if hour < _last_hour - 12.0 and enabled and not night_theme:
		GameState.cal_advance(1)
		_banner_due = true
		_weather_timer = 0.5
	_last_hour = hour
	if _banner_due and hour >= 6.0 and hour < 14.0:
		_banner_due = false
		announce_day()

func announce_day() -> void:
	var sub := BibleCal.long_date(GameState.cal_y, GameState.cal_m, GameState.cal_d)
	var title := "Day %d" % GameState.cal_chapter_days
	if GameState.cal_y == 1 and GameState.cal_m == 7 and GameState.cal_d <= 7:
		title = BibleCal.short_date(1, 7, GameState.cal_d)
		sub = "The evening and the morning"
	ch.hud.show_day(title, "%s   -   %s" % [sub, BibleCal.moon_name(GameState.cal_d)])

func _roll_weather() -> String:
	var pool: Array = AUTO_POOL.get(ch.theme_id, ["clear"]) if SEASONLESS.has(ch.theme_id) else BibleCal.weather_pool(GameState.cal_m)
	return pool[_rng.randi() % pool.size()]

## Sleep until morning: on to the next day (or just to dawn if it is already past midnight).
func skip_to_morning() -> void:
	if hour >= 6.0:
		GameState.cal_advance(1)
	hour = 6.3
	_last_hour = hour
	_banner_due = false
	if weather_mode == 0:
		weather_name = _roll_weather()
		_weather_timer = _rng.randf_range(60.0, 130.0)
	announce_day()

func _update_weather(delta: float) -> void:
	if weather_mode == 0:
		_weather_timer -= delta
		if _weather_timer <= 0.0:
			weather_name = _roll_weather()
			_weather_timer = _rng.randf_range(60.0, 130.0)
	var target: Dictionary = WEATHERS[weather_name]
	for k in w:
		w[k] = move_toward(w[k], target[k], delta * (0.12 if k != "wind" else 0.4))
	# lightning
	if w["storm"] > 0.5:
		_lightning_timer -= delta
		if _lightning_timer <= 0.0:
			_lightning_timer = _rng.randf_range(4.0, 11.0)
			flash = 1.0
			_thunder(_rng.randf_range(0.4, 2.2))
	flash = max(0.0, flash - delta * 5.0)

func _thunder(delay: float) -> void:
	await get_tree().create_timer(delay).timeout
	if is_instance_valid(ch):
		Sfx.play_thunder(ch)

func _update_rain(delta: float) -> void:
	var r: float = w["rain"] if enabled else 0.0
	if rain:
		rain.emitting = r > 0.03
		rain.amount_ratio = clamp(r, 0.05, 1.0)
		rain.global_position = ch.player.global_position + Vector3(0, 13, 0)
	if rain_audio:
		rain_audio.volume_db = lerp(-60.0, -9.0, clamp(r, 0.0, 1.0)) if r > 0.03 else -60.0
	wet = move_toward(wet, 1.0 if r > 0.15 else 0.0, delta * (0.08 if r > 0.15 else 0.02))
	if ch.ground_mat:
		ch.ground_mat.set_shader_parameter("wet", wet)
	if ch.grass_mat:
		ch.grass_mat.set_shader_parameter("wet", wet)
		ch.grass_mat.set_shader_parameter("wind_strength", 0.28 * w["wind"])
		ch.grass_mat.set_shader_parameter("wind_speed", 0.6 + 0.4 * w["wind"])

## Full atmosphere dictionary (same keys as chapter.apply_atmo expects).
func compute() -> Dictionary:
	var th: Dictionary = ch.theme
	var e := sin((hour - 6.0) / 12.0 * PI)  # sun elevation -1..1
	var day := smoothstep(-0.08, 0.22, e)
	var warm: float = clampf(1.0 - absf(e) / 0.38, 0.0, 1.0)
	var dark: float = w["dark"]
	var top: Color
	var hor: Color
	var amb_col: Color
	var amb_e: float
	var sun_e: float
	var sun_col: Color
	if night_theme:
		top = Color(th["top"])
		hor = Color(th["horizon"])
		amb_col = Color(th["amb_col"])
		amb_e = th["amb_e"]
		sun_e = th["sun_e"]
		sun_col = Color(th["sun_col"])
		day = 0.0
		warm = 0.0
	else:
		top = Color("020611").lerp(Color(th["top"]), day)
		hor = Color("1e2e5e").lerp(Color(th["horizon"]), day)
		hor = hor.lerp(Color("ff9d5c"), warm * 0.6 * (1.0 - dark))
		top = top.lerp(Color("6b4f7a"), warm * 0.28 * (1.0 - dark))
		amb_col = Color("86a0dc").lerp(Color(th["amb_col"]), day)
		amb_e = lerp(1.7, float(th["amb_e"]), day)
		sun_e = float(th["sun_e"]) * smoothstep(0.0, 0.35, e) * (1.0 - dark * 0.8)
		sun_col = Color(th["sun_col"]).lerp(Color("ffb066"), warm * 0.8)
	# Weather greying
	var grey: Color = Color(0.46, 0.49, 0.54) * (0.25 + 0.75 * maxf(day, 0.15))
	top = top.lerp(grey * 0.85, dark * 0.85)
	hor = hor.lerp(grey, dark * 0.9)
	amb_e *= 1.0 - dark * 0.25
	# Lightning flash
	amb_e += flash * 2.5
	top = top.lerp(Color(0.8, 0.85, 1.0), flash * 0.5)
	hor = hor.lerp(Color(0.9, 0.92, 1.0), flash * 0.6)

	# Sun / moon position
	var azim: float = lerpf(-70.0, 70.0, clamp((hour - 6.0) / 12.0, 0.0, 1.0)) + 35.0
	var elev := e * 68.0
	if not night_theme:
		ch.sun.rotation_degrees = Vector3(-max(elev, -4.0), azim, 0.0)
	var to_sun := -Basis.from_euler(Vector3(deg_to_rad(-elev), deg_to_rad(azim), 0.0)).z
	var moon_dir := -to_sun
	if night_theme:
		moon_dir = Vector3(-0.45, 0.5, -0.75)
	ch.sky_mat.set_shader_parameter("moon_dir", moon_dir)
	if not night_theme:
		moon_light.look_at_from_position(moon_dir * 100.0, Vector3.ZERO)
		moon_light.light_energy = (1.0 - day) * (0.2 + 0.8 * BibleCal.moon_light(GameState.cal_d)) * (1.0 - dark * 0.7)
		moon_light.visible = moon_light.light_energy > 0.01

	var clouds: float = clamp(float(th["clouds"]) * 0.7 + w["cloud"] * 0.75, 0.0, 1.0)
	return {
		"top": top, "horizon": hor, "brightness": 1.0 - dark * 0.15,
		"amb_col": amb_col, "amb_e": amb_e, "sun_e": sun_e, "sun_col": sun_col,
		"fog_col": hor, "fog_d": float(th["fog"]) + w["fog"] + (0.0012 if day < 0.5 else 0.0),
		"stars": (1.0 - day) * (1.0 - w["cloud"] * 0.85) if not night_theme else float(th["stars"]) * (1.0 - w["cloud"] * 0.8),
		"moon": ((1.0 - day) * (0.35 + 0.6 * BibleCal.moon_light(GameState.cal_d)) * (1.0 - w["cloud"] * 0.6)) if not night_theme else float(th["moon"]) * (1.0 - w["cloud"] * 0.6),
		"clouds": clouds, "sun_vis": day * (1.0 - dark),
	}

