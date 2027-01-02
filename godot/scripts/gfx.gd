extends RefCounted
## Graphics quality 1 (lightest) to 5 (sharpest); 3 in the middle unless the family chooses otherwise.

const Scores := preload("res://scripts/scores.gd")
const DEFAULT := 3
# render scale, MSAA, shadow splits (0 = no shadows), shadow distance, contact shading, glow, share of the grass
const LEVELS := [
	[0.6, Viewport.MSAA_DISABLED, 0, 0.0, false, false, 0.25],
	[0.68, Viewport.MSAA_DISABLED, 2, 30.0, false, false, 0.45],
	[0.77, Viewport.MSAA_DISABLED, 2, 45.0, false, true, 0.7],
	[1.0, Viewport.MSAA_2X, 4, 100.0, true, true, 1.0],
	[1.0, Viewport.MSAA_4X, 4, 150.0, true, true, 1.0],
]

static func level() -> int:
	return clampi(Scores.setting("graphics", DEFAULT), 1, 5)

static func change(by: int) -> int:
	var next := clampi(level() + by, 1, 5)
	Scores.set_setting("graphics", next)
	return next

static func label() -> String:
	return String(TranslationServer.translate("GRAPHICS %d / 5")) % level()

## Apply the chosen level to a chapter scene (safe to call again whenever it changes).
static func apply(ch: Node) -> void:
	var q: Array = LEVELS[level() - 1]
	var view := ch.get_viewport()
	var scale := float(q[0])
	var smooth := int(q[1])
	if OS.has_feature("mobile") and level() >= DEFAULT:          # small sharp screens show a soft, jagged picture at once
		scale = maxf(scale, 0.9)
		smooth = maxi(smooth, Viewport.MSAA_2X)
	view.scaling_3d_scale = scale
	view.msaa_3d = smooth as Viewport.MSAA
	var sun: DirectionalLight3D = ch.get("sun")
	if sun != null:
		sun.shadow_enabled = int(q[2]) > 0
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if int(q[2]) == 4 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		sun.directional_shadow_max_distance = maxf(float(q[3]), 1.0)
	var env: Environment = ch.get("env")
	if env != null:
		env.ssao_enabled = bool(q[4])
		env.glow_enabled = bool(q[5])
	for part: String in ["grass_mi", "flowers_mi"]:
		var mi: MultiMeshInstance3D = ch.get(part)
		if mi != null:
			if not mi.has_meta("full"):
				mi.set_meta("full", mi.multimesh.instance_count if mi.multimesh.visible_instance_count < 0 else mi.multimesh.visible_instance_count)
			mi.multimesh.visible_instance_count = int(int(mi.get_meta("full")) * float(q[6]))
