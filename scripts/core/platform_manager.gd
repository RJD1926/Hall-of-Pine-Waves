extends Node
## Detects runtime platform and provides platform-appropriate defaults.

enum PlatformType { DESKTOP_WINDOWS, MOBILE_ANDROID, OTHER }

var platform: PlatformType = PlatformType.OTHER
var is_mobile: bool = false
var is_desktop: bool = true

func _ready() -> void:
	if OS.has_feature("android"):
		platform = PlatformType.MOBILE_ANDROID
		is_mobile = true
		is_desktop = false
	elif OS.has_feature("windows"):
		platform = PlatformType.DESKTOP_WINDOWS
		is_mobile = false
		is_desktop = true
	else:
		platform = PlatformType.OTHER
		is_mobile = OS.has_feature("mobile")
		is_desktop = not is_mobile

func get_platform_name() -> String:
	match platform:
		PlatformType.DESKTOP_WINDOWS:
			return "Windows PC"
		PlatformType.MOBILE_ANDROID:
			return "Android"
		_:
			return OS.get_name()

func get_recommended_graphics_preset() -> String:
	if is_mobile:
		return "medium"
	return "high"

func trigger_haptic(duration_ms: int = 30) -> void:
	if is_mobile:
		Input.vibrate_handheld(duration_ms)
