extends RefCounted
## The tabernacle (Exodus 25-40). You are one of the builders under Bezaleel: bring gold, silver, linen and wood, assemble the ark, the table, the lampstand
## and the altar in the court, and see the cloud cover the tent and the glory of the Lord fill it.

const Props := preload("res://scripts/props.gd")
const Multitude := preload("res://scripts/multitude.gd")
const Kit := preload("res://scripts/kit.gd")
const Exodus := preload("res://scripts/exodus.gd")

const OFFER := [Color("e0b43a"), Color("d8dce4"), Color("e8e2d0"), Color("8a6a3a")]

var court: Vector3
var gifts: Array = []
var _taken: Array = []
var _done := {}
var _built := 0

func build(ch) -> void:
	court = Props.flat(_taken, 0.0, 70.0, 40.0, 40.0)
	Exodus.fence(ch, court, 22.0, 14.0)
	var tent := Props.tent(ch, Kit.ground(court + Vector3(0, 0, -3.5)), 0.0, Color("e9e2d0"))
	tent.scale = Vector3.ONE * 2.2
	for i in 4:
		var a := i * 0.8 + 0.3
		var p := Kit.person(ch, ["builder", "cain", "abel", "isaac"][i], court + Vector3(-14.0 + cos(a) * 3.0, 0, 6.0 + sin(a) * 3.0), 1.0, {"shirt": Color("c9b27a"), "shorts": Color("6a5a40")})
		p.target = ch.player
	ch.player.global_position = Kit.ground(court + Vector3(0, 0, 26.0)) + Vector3(0, 0.4, 0)
	ch.player.yaw = Kit.yaw_to(court + Vector3(0, 0, 26.0), court)
	ch.goal_override = {"pos": court + Vector3(0, 0, 14.0), "kind": "none"}
	_crowds(ch)

func map_pins(_ch) -> Array:
	return [{"pos": court, "col": Color("e0b43a"), "kind": "place", "label": "The tabernacle"}]

func _gift_points() -> Array:
	var pts: Array = []
	for i in 3:
		pts.append(Kit.ground(court + Vector3(-12.0 + i * 12.0, 0, 28.0 + (i % 2) * 5.0)))
	return pts

func _furnish_points() -> Array:
	var pts: Array = []
	for i in 4:
		pts.append(Kit.ground(court + Vector3(-7.5 + i * 5.0, 0, 11.5)))
	return pts

func on_marker(ch, idx: int) -> void:
	if _done.has("gifts") and not _done.has("furnish") and idx < gifts.size():
		(gifts[idx] as Node3D).queue_free()
	elif _done.has("furnish"):
		var spots := [court + Vector3(0, 0, -6.0), court + Vector3(4.5, 0, -2.0), court + Vector3(-4.5, 0, -2.0), court + Vector3(0, 0, 3.0)]
		var at := Kit.ground(spots[_built % 4])
		match _built % 4:
			0: Exodus.ark(ch, at)
			1: Exodus.table(ch, at)
			2: Exodus.lampstand(ch, at)
			_: Exodus.altar(ch, at)
		_built += 1
		Kit.act(ch, "pray", 1.5)

func on_beat(ch, _i: int, b: Dictionary) -> void:
	if b["type"] == "interactive":
		var ins := String(b["instruction"])
		if ins.contains("offerings"):
			_done["gifts"] = true
			var pts := _gift_points()
			for i in pts.size():
				var g := Node3D.new()
				g.position = pts[i]
				ch.add_child(g)
				for k in 3:
					var bx := Props.box(g, Vector3(0.7, 0.5, 0.5), Vector3(k * 0.8 - 0.8, 0.25, 0), OFFER[(i + k) % 4])
					bx.material_override = Props.mat(OFFER[(i + k) % 4], 0.4, 0.2)
				gifts.append(g)
			ch.goal_override = {"points": pts, "kind": "none"}
		elif ins.contains("furnishings"):
			_done["furnish"] = true
			ch.goal_override = {"points": _furnish_points(), "kind": "none"}
		return
	var t: String = b["text"]
	if t.contains("a cloud covered the tent") and not _done.has("cloud"):
		_done["cloud"] = true
		var cl := Exodus.pillar(ch, court + Vector3(0, 0, -3.5), false)
		cl.scale = Vector3(2.4, 0.5, 2.4)
		var li := OmniLight3D.new()
		li.light_color = Color(1.0, 0.85, 0.5)
		li.light_energy = 4.0
		li.omni_range = 30.0
		li.position = court + Vector3(0, 6.0, -3.5)
		ch.add_child(li)
	elif t.contains("when the cloud was taken up") and not _done.has("night"):
		_done["night"] = true
		ch.sky.hour = 21.0
		Exodus.pillar(ch, court + Vector3(0, 0, -3.5), true)

## The multitude: far more people than the few who step forward to speak.
func _crowds(ch) -> void:
	Multitude.spawn(ch, court + Vector3(0, 0, 34.0), 260, 24.0, 3.0, 41)
