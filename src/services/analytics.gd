extends Node
## Autoload: counts new players and plays by sending events to PostHog over
## HTTP, the same way on iOS, Android and the web. Each device gets a random
## anonymous ID, saved in its own file; nothing else about the player is sent.
## Sending is off in debug builds and when no PostHog key is set, so test and
## editor runs don't show up in the numbers. A failed send (offline, say) is
## dropped and never affects the game.
## Spec: features/analytics.feature

const DEFAULT_PATH := "user://analytics.cfg"
## Project settings (Project → Project Settings, with Advanced Settings on).
## The key is PostHog's public project key, the one meant for apps and
## websites, so it's safe to ship inside the game.
const KEY_SETTING := "pearl_hunter/analytics/posthog_api_key"
const HOST_SETTING := "pearl_hunter/analytics/posthog_host"
const DEFAULT_HOST := "https://us.i.posthog.com"
const TIMEOUT_SECONDS := 10.0

## Off without a key or in debug builds. Tests turn it on.
var enabled := false
## Where the anonymous ID is saved. Tests use their own file.
var path := DEFAULT_PATH
## The device's anonymous ID; empty until the game opens.
var player_id := ""
## Every event sent, as PostHog payloads, in order (tests read this).
var sent: Array[Dictionary] = []

var _api_key := ""
var _host := DEFAULT_HOST


func _init() -> void:
	_api_key = str(ProjectSettings.get_setting(KEY_SETTING, "")).strip_edges()
	_host = str(ProjectSettings.get_setting(HOST_SETTING, DEFAULT_HOST)).strip_edges().trim_suffix("/")
	enabled = _api_key != "" and not OS.is_debug_build()


## The game opened: loads this device's ID, or makes and saves one the first
## time (sending "first_open"), then sends "app_opened".
func app_opened() -> void:
	if not enabled:
		return
	var file := ConfigFile.new()
	var is_new := file.load(path) != OK or str(file.get_value("player", "id", "")) == ""
	if is_new:
		player_id = _new_id()
		file.set_value("player", "id", player_id)
		file.save(path)
	else:
		player_id = file.get_value("player", "id")
	if is_new:
		track("first_open")
	track("app_opened")


## Sends `event` with the given details (numbers and short strings only).
func track(event: String, details: Dictionary = {}) -> void:
	if not enabled or player_id == "":
		return
	var properties := {
		"platform": OS.get_name(),
		"app_version": str(ProjectSettings.get_setting("application/config/version", "")),
		"$lib": "pearl-hunter-godot",
	}
	properties.merge(details, true)
	var payload := {
		"api_key": _api_key,
		"event": event,
		"distinct_id": player_id,
		"properties": properties,
	}
	sent.append(payload)
	if _api_key != "" and is_inside_tree():
		_post(payload)


## Names of the events sent so far, in order (handy for tests).
func sent_events() -> Array[String]:
	var names: Array[String] = []
	for payload in sent:
		names.append(payload["event"])
	return names


func _post(payload: Dictionary) -> void:
	var request := HTTPRequest.new()
	request.timeout = TIMEOUT_SECONDS
	add_child(request)
	request.request_completed.connect(func(_r: int, _c: int, _h: PackedStringArray, _b: PackedByteArray) -> void:
		request.queue_free())
	var error := request.request(_host + "/i/v0/e/", ["Content-Type: application/json"],
		HTTPClient.METHOD_POST, JSON.stringify(payload))
	if error != OK:
		request.queue_free()


## A random version 4 UUID, e.g. "3f2b8c1e-9a4d-4e6f-8b1a-2c3d4e5f6a7b".
static func _new_id() -> String:
	var bytes := Crypto.new().generate_random_bytes(16)
	bytes[6] = (bytes[6] & 0x0f) | 0x40
	bytes[8] = (bytes[8] & 0x3f) | 0x80
	var hex := bytes.hex_encode()
	return "%s-%s-%s-%s-%s" % [hex.substr(0, 8), hex.substr(8, 4), hex.substr(12, 4),
		hex.substr(16, 4), hex.substr(20, 12)]
