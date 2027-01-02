extends Node
## Swipe (or drag with the mouse) anywhere on a list to scroll it, even when the finger starts on a button or a card.
## Once the finger has moved more than a little, the touch counts as a swipe: the button under it is not pressed.
## Anything that reacts to a tap by itself should act on release and only when `dragged` is false.

const SLOP := 14.0

static var dragged := false

var _scroll: ScrollContainer = null
var _down := false
var _from := Vector2.ZERO
var _last := Vector2.ZERO
var _speed := Vector2.ZERO          # what carries the list on after a flick

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var click := event as InputEventMouseButton
		if click.pressed:
			dragged = false
			_speed = Vector2.ZERO
			_from = click.position
			_last = click.position
			_scroll = _under(click.position)
		_down = click.pressed
	elif event is InputEventMouseMotion and _down and is_instance_valid(_scroll):
		var at := (event as InputEventMouseMotion).position
		if not dragged and _from.distance_to(at) > SLOP and _along(_scroll, at - _from):
			dragged = true
			_cancel_presses(_scroll)
		if dragged:
			var step := at - _last
			_move(step)
			_speed = step / maxf(get_process_delta_time(), 0.001)
			get_viewport().set_input_as_handled()
		_last = at
	elif event is InputEventScreenDrag and dragged:
		get_viewport().set_input_as_handled()          # or the list would move twice

func _process(delta: float) -> void:
	if _down or _speed.length() < 40.0 or not is_instance_valid(_scroll):
		return
	_move(_speed * delta)
	_speed = _speed.lerp(Vector2.ZERO, minf(delta * 5.0, 1.0))

func _move(step: Vector2) -> void:
	if _scroll.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		_scroll.scroll_vertical -= roundi(step.y)
	if _scroll.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		_scroll.scroll_horizontal -= roundi(step.x)

## Whether a swipe in this direction is one the list can follow.
func _along(list: ScrollContainer, way: Vector2) -> bool:
	return _can(list.get_v_scroll_bar()) if absf(way.y) >= absf(way.x) else _can(list.get_h_scroll_bar())

static func _can(bar: ScrollBar) -> bool:
	return bar.max_value > bar.page + 1.0

## The front-most list under a point that has something to scroll.
func _under(at: Vector2) -> ScrollContainer:
	var best: ScrollContainer = null
	var best_layer := -1000
	var waiting: Array = [[get_tree().root, 0]]
	while not waiting.is_empty():
		var entry: Array = waiting.pop_front()
		var node: Node = entry[0]
		var layer := int(entry[1])
		if node is CanvasLayer:
			if not (node as CanvasLayer).visible:
				continue
			layer = (node as CanvasLayer).layer
		if node is ScrollContainer:
			var list := node as ScrollContainer
			if layer >= best_layer and list.is_visible_in_tree() and list.get_global_rect().has_point(at) and (_can(list.get_v_scroll_bar()) or _can(list.get_h_scroll_bar())):
				best = list
				best_layer = layer
		for child in node.get_children():
			waiting.append([child, layer])
	return best

## A button that is switched off and on again forgets it was being pressed.
func _cancel_presses(list: ScrollContainer) -> void:
	for node in list.find_children("*", "BaseButton", true, false):
		var button := node as BaseButton
		if not button.disabled and button.get_global_rect().has_point(_from):
			button.disabled = true
			button.disabled = false
