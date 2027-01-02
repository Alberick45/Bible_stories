extends Node
## Narration in other languages, downloaded only when a grown-up asks for it and kept in user://voices/.
## A pack is a zip of .ogg recordings and nothing else: it is read as data and never loaded as game resources, so it
## cannot run code. It is fetched only from our own GitHub release, nothing about the player is sent, and it is kept only
## if it matches the SHA-256 written in data/voicepacks.json (made by tools/voice_packs.py).

const BASE := "https://github.com/Alberick45/Bible_stories/releases/download/voices-v1/"
const MANIFEST := "res://data/voicepacks.json"

signal finished(ok: bool)

static var folder := "user://voices"          # the tests point this somewhere else
static var _readers: Dictionary = {}
static var _busy: Dictionary = {}              # language -> the node downloading it

var _lang := ""
var _http: HTTPRequest = null

## {"size": bytes, "sha256": text} for a language that has a published pack, otherwise {}.
static func info(lang: String) -> Dictionary:
	var all: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	if all is Dictionary:
		return (all as Dictionary).get(lang, {})
	return {}

static func path(lang: String) -> String:
	return "%s/%s.zip" % [folder, lang]

static func installed(lang: String) -> bool:
	return FileAccess.file_exists(path(lang))

## The node fetching this language right now, or null.
static func busy(lang: String) -> Node:
	var n: Variant = _busy.get(lang)
	return n if is_instance_valid(n) else null

## The recording of one line, or null when the language has no pack or the pack lacks the line.
static func stream(lang: String, file: String) -> AudioStream:
	if file == "" or not installed(lang):
		return null
	var zip: ZIPReader = _readers.get(lang)
	if zip == null:
		zip = ZIPReader.new()
		if zip.open(path(lang)) != OK:
			return null
		_readers[lang] = zip
	var name := file.get_basename() + ".ogg"
	if not zip.file_exists(name):
		return null
	return AudioStreamOggVorbis.load_from_buffer(zip.read_file(name))

static func remove(lang: String) -> void:
	var zip: ZIPReader = _readers.get(lang)
	if zip != null:
		zip.close()
		_readers.erase(lang)
	DirAccess.remove_absolute(path(lang))

## Keeps a finished download only if it is exactly the file we published.
static func accept(lang: String, part: String, sha256: String) -> bool:
	if sha256 == "" or FileAccess.get_sha256(part) != sha256:
		DirAccess.remove_absolute(part)
		return false
	remove(lang)
	return DirAccess.rename_absolute(part, path(lang)) == OK

## Starts fetching a pack; the node lives under the tree's root so that closing a screen does not stop it.
static func download(tree: SceneTree, lang: String) -> Node:
	if busy(lang) != null:
		return busy(lang)
	var n: Node = (load("res://scripts/voicepacks.gd") as GDScript).new()
	n.set("_lang", lang)
	_busy[lang] = n
	tree.root.add_child(n)
	return n

## 0 to 100.
func percent() -> int:
	var size := int(info(_lang).get("size", 0))
	if _http == null or size <= 0:
		return 0
	return clampi(int(100.0 * _http.get_downloaded_bytes() / size), 0, 100)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_recursive_absolute(folder)
	_http = HTTPRequest.new()
	_http.download_file = path(_lang) + ".part"
	_http.use_threads = true
	_http.request_completed.connect(_done)
	add_child(_http)
	if _http.request(BASE + "voices-%s.zip" % _lang) != OK:
		_end(false)

func _done(result: int, code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	var part := path(_lang) + ".part"
	var ok := result == HTTPRequest.RESULT_SUCCESS and code == 200
	if ok:
		ok = accept(_lang, part, String(info(_lang).get("sha256", "")))
	elif FileAccess.file_exists(part):
		DirAccess.remove_absolute(part)
	_end(ok)

func _end(ok: bool) -> void:
	_busy.erase(_lang)
	finished.emit(ok)
	queue_free()
