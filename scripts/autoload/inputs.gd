class_name Inputs
extends Node
## Unified input: keyboard/mouse, gamepad and on-screen touch. Edge-triggered actions are buffered per frame.
var pressed = {}
var touch_held = {}
var mouse_delta = Vector2.ZERO
var wheel = 0.0
var touch_move = Vector2.ZERO
var touch_look = Vector2.ZERO
var enabled = true
var text_focus = false
var is_touch = false
var build_click = false
var build_right = false
var pointer = Vector2.ZERO

const ACTIONS := {
	"move_up": [KEY_W, KEY_UP], "move_down": [KEY_S, KEY_DOWN], "move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
	"jump": [KEY_SPACE], "dodge": [KEY_SHIFT], "skill": [KEY_E], "ult": [KEY_Q], "interact": [KEY_F], "rotate": [KEY_R],
	"swap1": [KEY_1], "swap2": [KEY_2], "swap3": [KEY_3], "swap4": [KEY_4], "build": [KEY_B], "map": [KEY_M], "menu": [KEY_ESCAPE],
	"character": [KEY_C], "quests": [KEY_J], "lock": [KEY_T, KEY_TAB], "demolish": [KEY_X], "chat": [KEY_G], "inventory": [KEY_I],
}
const PAD := {"jump": JOY_BUTTON_A, "dodge": JOY_BUTTON_B, "attack": JOY_BUTTON_X, "skill": JOY_BUTTON_Y, "ult": JOY_BUTTON_RIGHT_SHOULDER, "interact": JOY_BUTTON_LEFT_SHOULDER, "menu": JOY_BUTTON_START, "map": JOY_BUTTON_BACK, "lock": JOY_BUTTON_RIGHT_STICK}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	is_touch = DisplayServer.is_touchscreen_available() and OS.has_feature("mobile") or OS.get_name() in ["Android", "iOS"]
	for a in ACTIONS:
		if not InputMap.has_action(a): InputMap.add_action(a)
		for k in ACTIONS[a]:
			var e = InputEventKey.new(); e.physical_keycode = k; InputMap.action_add_event(a, e)
	if not InputMap.has_action("attack"): InputMap.add_action("attack")
	var mb = InputEventMouseButton.new(); mb.button_index = MOUSE_BUTTON_LEFT; InputMap.action_add_event("attack", mb)
	var mr = InputEventMouseButton.new(); mr.button_index = MOUSE_BUTTON_RIGHT; InputMap.action_add_event("dodge", mr)
	var mm = InputEventMouseButton.new(); mm.button_index = MOUSE_BUTTON_MIDDLE; InputMap.action_add_event("lock", mm)
	for a in PAD:
		var j = InputEventJoypadButton.new(); j.button_index = PAD[a]; InputMap.action_add_event(a, j)
	for sw in 4:
		pass

func _unhandled_input(e: InputEvent) -> void:
	if text_focus: return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: mouse_delta += e.relative
	if e is InputEventMouseMotion: pointer = e.position
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: wheel -= 1
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: wheel += 1
	for a in InputMap.get_actions():
		if String(a).begins_with("ui_"): continue
		if e.is_action_pressed(a, false): pressed[a] = true

func consume(a: String) -> bool:
	if pressed.has(a): pressed.erase(a); return true
	return false

func held(a: String) -> bool:
	if touch_held.get(a, false): return true
	if a == "sprint": return Input.is_action_pressed("dodge") or touch_held.get("sprint", false)
	return InputMap.has_action(a) and Input.is_action_pressed(a)

func move_vector() -> Vector2:
	if not enabled: return Vector2.ZERO
	var v = Input.get_vector("move_left", "move_right", "move_down", "move_up")
	var j = Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), -Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
	if j.length() > 0.2: v += j
	v += touch_move
	return v.limit_length(1.0)

func look_vector() -> Vector2:
	var j = Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	var out = mouse_delta + touch_look
	if j.length() > 0.15: out += j * 14.0
	return out

func end_frame() -> void:
	pressed.clear(); mouse_delta = Vector2.ZERO; touch_look = Vector2.ZERO; wheel = 0.0; build_click = false; build_right = false
