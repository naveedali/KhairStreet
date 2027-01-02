class_name SafeArea
extends MarginContainer
## Keeps controls clear of camera cut-outs and rounded corners.

@export var padding := 16


func _ready() -> void:
	get_viewport().size_changed.connect(_fit)
	_fit()


func _fit() -> void:
	var insets := Vector4(padding, padding, padding, padding)
	if OS.has_feature("mobile"):
		var window := Vector2(DisplayServer.window_get_size())
		var safe := Rect2(DisplayServer.get_display_safe_area())
		var to_view := get_viewport_rect().size / window
		insets.x = maxf(insets.x, safe.position.x * to_view.x)
		insets.y = maxf(insets.y, safe.position.y * to_view.y)
		insets.z = maxf(insets.z, (window.x - safe.end.x) * to_view.x)
		insets.w = maxf(insets.w, (window.y - safe.end.y) * to_view.y)
	add_theme_constant_override("margin_left", int(insets.x))
	add_theme_constant_override("margin_top", int(insets.y))
	add_theme_constant_override("margin_right", int(insets.z))
	add_theme_constant_override("margin_bottom", int(insets.w))
