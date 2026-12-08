extends Node2D

var npc_name := "Aurora"
var subtitle := "Bibliotecária"
var tint := Color(0.72, 0.62, 0.86)

func _draw() -> void:
	draw_rect(Rect2(-12, -15, 24, 30), tint)
	draw_rect(Rect2(-9, -25, 18, 13), Color(0.88, 0.76, 0.64))
	draw_rect(Rect2(-12, -28, 24, 6), Color(0.2, 0.14, 0.25))
	draw_rect(Rect2(-7, -19, 3, 3), Color(0.08, 0.08, 0.1))
	draw_rect(Rect2(4, -19, 3, 3), Color(0.08, 0.08, 0.1))
