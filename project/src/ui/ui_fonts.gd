class_name UiFonts
extends RefCounted

## Shared Font instances. The game ships no font files: it asks the system
## for a CJK-capable sans-serif and falls back to Godot's default font.

static var _sans: Font = null
static var _mono: Font = null

static func sans() -> Font:
	if _sans == null:
		var sf := SystemFont.new()
		sf.font_names = PackedStringArray([
			"Microsoft YaHei", "PingFang SC", "Noto Sans CJK SC",
			"WenQuanYi Micro Hei", "SimHei", "sans-serif",
		])
		sf.allow_system_fallback = true
		_sans = sf
	return _sans

static func mono() -> Font:
	if _mono == null:
		var sf := SystemFont.new()
		sf.font_names = PackedStringArray(["Cascadia Mono", "Consolas", "DejaVu Sans Mono", "monospace"])
		sf.allow_system_fallback = true
		_mono = sf
	return _mono

static func reset_cache() -> void:
	## Tests call this after changing theme state.
	_sans = null
	_mono = null
