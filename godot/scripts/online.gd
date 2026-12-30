extends RefCounted
## The only network code in the game: the worldwide trivia leaderboard (see CLAUDE.md). It talks to one address, ours,
## and sends only a player's nickname, a random id and trivia scores. Nothing is sent until a nickname has been chosen.

const Ages := preload("res://scripts/ages.gd")
const Scores := preload("res://scripts/scores.gd")

static var url := "https://br-winter-flower-bh8d6y22-leaderboard.compute.c-10.eu-central-1.aws.neon.tech"    # "" = offline (tests)

## The parsed reply, or null if it could not be reached or was refused.
static func _send(tree: SceneTree, path: String, method: HTTPClient.Method, body: String) -> Variant:
	if url == "":
		return null
	var req := HTTPRequest.new()
	req.timeout = 10.0
	tree.root.add_child(req)          # on the root, so a change of scene does not cancel it
	if req.request(url + path, ["Content-Type: application/json"], method, body) != OK:
		req.queue_free()
		return null
	var res: Array = await req.request_completed
	req.queue_free()
	if res[0] != HTTPRequest.RESULT_SUCCESS or res[1] != 200:
		return null
	return JSON.parse_string((res[3] as PackedByteArray).get_string_from_utf8())

## Send this player's best scores. Safe to repeat: the server keeps the highest, so anything missed offline goes next time.
static func sync(tree: SceneTree) -> void:
	var name := Scores.player_name()
	var mine := Scores.mine()
	if url == "" or name == "" or mine.is_empty() or not Ages.online_allowed():
		return
	await _send(tree, "/scores", HTTPClient.METHOD_POST, JSON.stringify({"id": Scores.player_id(), "name": name, "scores": mine}))

## [{name, total, chapters}] from the whole world, or null when offline.
static func top(tree: SceneTree) -> Variant:
	if not Ages.online_allowed():          # under-13s neither send nor fetch (see ages.gd)
		return null
	return await _send(tree, "/top", HTTPClient.METHOD_GET, "")
