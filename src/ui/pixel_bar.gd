class_name PixelBar
extends Control
## A bar made of square blocks, to match the pixel font.

@export var blocks := 16
@export var gap := 3.0
@export var color := Color.WHITE:
	set(value):
		color = value
		queue_redraw()
@export var empty_color := Color(1.0, 1.0, 1.0, 0.2)

var _filled := 0

## `ratio` is how full the bar is, from 0 to 1.
func set_ratio(ratio: float) -> void:
	# Rounded up, so the last block stays until the time really is up.
	var filled := clampi(ceili(ratio * blocks), 0, blocks)
	if filled != _filled:
		_filled = filled
		queue_redraw()

func _draw() -> void:
	var width := (size.x - gap * (blocks - 1)) / blocks
	for i in blocks:
		draw_rect(Rect2(i * (width + gap), 0.0, width, size.y), color if i < _filled else empty_color)
