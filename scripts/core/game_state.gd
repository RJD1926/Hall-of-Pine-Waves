extends Node
## Shared runtime game state across scenes.

enum GameMode {
	NONE,
	STORY,
	QUICK_FIGHT,
	TRAINING,
	TOURNAMENT,
	LOCAL_MULTIPLAYER,
	ONLINE_MULTIPLAYER,
	KATA_ACADEMY,
	CONTROLLER_MODE
}

const BELT_RANKS: Array[String] = [
	"White Belt",
	"Yellow Belt",
	"Orange Belt",
	"Green Belt",
	"Blue Belt",
	"Purple Belt",
	"Brown Belt",
	"Black Belt"
]

# Locked hex colors from docs/CHARACTER_ANATOMY_AND_RIG_SPEC.md
const BELT_COLORS: Array[Color] = [
	Color(0.95, 0.94, 0.92), # White Belt  #F2F0EB
	Color(0.91, 0.77, 0.23), # Yellow Belt #E8C53A
	Color(0.87, 0.48, 0.13), # Orange Belt #DE7A22
	Color(0.18, 0.49, 0.28), # Green Belt  #2E7D47
	Color(0.13, 0.32, 0.66), # Blue Belt   #2152A8
	Color(0.42, 0.25, 0.63), # Purple Belt #6B3FA0
	Color(0.36, 0.22, 0.13), # Brown Belt  #5C3820
	Color(0.08, 0.08, 0.09)  # Black Belt  #141418
]

const BELT_XP_THRESHOLDS: Array[int] = [
	0, 100, 250, 450, 700, 1000, 1350, 1800
]

static func get_belt_index_for_xp(xp_val: int) -> int:
	var idx := 0
	for i in range(BELT_XP_THRESHOLDS.size()):
		if xp_val >= BELT_XP_THRESHOLDS[i]:
			idx = i
	return idx

static func get_belt_color_by_index(idx: int) -> Color:
	return BELT_COLORS[clampi(idx, 0, BELT_COLORS.size() - 1)]

static func get_belt_index_for_difficulty(diff_name: String) -> int:
	match diff_name.to_upper():
		"EASY": return 1   # Yellow Belt
		"NORMAL": return 3 # Green Belt
		"HARD": return 6   # Brown Belt
		"EXPERT": return 7 # Black Belt
		_: return 3

func get_player_belt_index() -> int:
	return get_belt_index_for_xp(int(SaveManager.data.get("xp", 0)))

func get_player_belt_color() -> Color:
	return get_belt_color_by_index(get_player_belt_index())

func get_player_level() -> int:
	return 1 + int(int(SaveManager.data.get("xp", 0)) / 100)

func get_next_belt_xp() -> int:
	var idx := get_player_belt_index()
	if idx + 1 < BELT_XP_THRESHOLDS.size():
		return BELT_XP_THRESHOLDS[idx + 1]
	return BELT_XP_THRESHOLDS[BELT_XP_THRESHOLDS.size() - 1]

const CHARACTER_ROSTER: Array[Dictionary] = [
	{
		"id": "kenji_kuroda",
		"name": "Kenji Kuroda",
		"style": "Shotokan — Balance",
		"bio": "A disciplined dojo student striving to honor his late sensei through pure technique.",
		"belt_color": Color(0.10, 0.10, 0.12),
		"gi_color": Color(0.95, 0.94, 0.91),
		"accent_color": Color(0.82, 0.14, 0.14),
		"hair_color": Color(0.08, 0.08, 0.11),
		"speed": 8,
		"strength": 8,
		"defense": 7,
		"stamina": 8
	},
	{
		"id": "ren_takahashi",
		"name": "Ren Takahashi",
		"style": "Shotokan — Speed",
		"bio": "Known across Tokyo for lightning-fast Kizami-zuki counters and agile footwork.",
		"belt_color": Color(0.45, 0.25, 0.12),
		"gi_color": Color(0.93, 0.93, 0.96),
		"accent_color": Color(0.12, 0.26, 0.56),
		"hair_color": Color(0.16, 0.14, 0.22),
		"speed": 9,
		"strength": 6,
		"defense": 7,
		"stamina": 9
	},
	{
		"id": "hana_sato",
		"name": "Hana Sato",
		"style": "Shotokan — Precision",
		"bio": "A kata prodigy whose crisp form and timing turn defense into decisive strikes.",
		"belt_color": Color(0.10, 0.10, 0.12),
		"gi_color": Color(0.96, 0.95, 0.92),
		"accent_color": Color(0.85, 0.65, 0.18),
		"hair_color": Color(0.14, 0.09, 0.09),
		"speed": 8,
		"strength": 7,
		"defense": 9,
		"stamina": 8
	}
]

var current_mode: GameMode = GameMode.NONE
var selected_arena_path: String = "res://scenes/arenas/traditional_dojo.tscn"
var selected_character_id: String = "kenji_kuroda"
var selected_ai_difficulty: String = "NORMAL" # EASY, NORMAL, HARD, EXPERT
var local_p1_char_id: String = "kenji_kuroda"
var local_p2_char_id: String = "ren_takahashi"
var local_host: Node = null
var pending_hub_title: String = ""

func get_or_create_local_host() -> ControllerHost:
	if local_host == null or not is_instance_valid(local_host):
		local_host = ControllerHost.new()
		local_host.name = "PersistentControllerHost"
		add_child(local_host)
	return local_host as ControllerHost

func get_character_by_id(char_id: String) -> Dictionary:
	for c in CHARACTER_ROSTER:
		if c["id"] == char_id:
			return c.duplicate()
	return CHARACTER_ROSTER[0].duplicate()
var pending_hub_subtitle: String = ""
var pending_hub_phase: String = ""
var pending_hub_bullets: Array[String] = []

func get_selected_character() -> Dictionary:
	for c in CHARACTER_ROSTER:
		if c["id"] == selected_character_id:
			var copy := c.duplicate()
			# Player ALWAYS wears their current earned belt rank color on their waist!
			copy["belt_color"] = get_player_belt_color()
			return copy
	var fallback := CHARACTER_ROSTER[0].duplicate()
	fallback["belt_color"] = get_player_belt_color()
	return fallback

func set_hub_info(title: String, subtitle: String, phase: String, bullets: Array[String]) -> void:
	pending_hub_title = title
	pending_hub_subtitle = subtitle
	pending_hub_phase = phase
	pending_hub_bullets = bullets
