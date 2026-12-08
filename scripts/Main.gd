extends Node2D
const PlayerScript = preload("res://scripts/Player.gd")
const EnemyScript = preload("res://scripts/Enemy.gd")
var player: CharacterBody2D
var xp := 0
var level := 1
var message := "A névoa esconde algo..."
var message_time := 4.0
var hud: Label

func _ready() -> void:
	_build_world()
	player = CharacterBody2D.new()
	player.set_script(PlayerScript)
	player.position = Vector2(180, 390)
	player.add_to_group("player")
	add_child(player)
	_spawn_enemy(Vector2(600, 350))
	_spawn_enemy(Vector2(760, 270))
	_spawn_enemy(Vector2(820, 420))
	_build_hud()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color(0.055, 0.075, 0.12))
	for i in range(42):
		var x := float((i * 137) % 960)
		var y := float((i * 71) % 330)
		draw_rect(Rect2(x, y, 2, 2), Color(0.72, 0.77, 0.86, 0.55))
	draw_rect(Rect2(0, 430, 960, 110), Color(0.12, 0.16, 0.18))
	draw_rect(Rect2(0, 430, 960, 8), Color(0.28, 0.34, 0.29))
	for i in range(24):
		var x := float(i * 43)
		draw_rect(Rect2(x, 445 + (i % 3) * 8, 24, 3), Color(0.19, 0.24, 0.22))

func _build_world() -> void:
	var ground := StaticBody2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(1800, 180)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = Vector2(480, 500)
	ground.add_child(collision)
	add_child(ground)

func _spawn_enemy(pos: Vector2) -> void:
	var enemy := CharacterBody2D.new()
	enemy.set_script(EnemyScript)
	enemy.position = pos
	enemy.add_to_group("enemies")
	enemy.died.connect(_on_enemy_died)
	add_child(enemy)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(18, 14)
	hud.add_theme_font_size_override("font_size", 20)
	hud.add_theme_color_override("font_color", Color(0.92, 0.88, 0.72))
	layer.add_child(hud)
	var help := Label.new()
	help.position = Vector2(18, 490)
	help.add_theme_font_size_override("font_size", 15)
	help.text = "PC: WASD/setas para mover | Espaço para atacar"
	layer.add_child(help)
	_add_touch_button(layer, "↑", "ui_up", Vector2(112, 350))
	_add_touch_button(layer, "↓", "ui_down", Vector2(112, 444))
	_add_touch_button(layer, "←", "ui_left", Vector2(58, 397))
	_add_touch_button(layer, "→", "ui_right", Vector2(166, 397))
	_add_touch_button(layer, "ATACAR", "ui_accept", Vector2(790, 400), Vector2(130, 76))
	_update_hud()

func _add_touch_button(layer: CanvasLayer, caption: String, action: String, pos: Vector2, button_size: Vector2 = Vector2(66, 66)) -> void:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.custom_minimum_size = button_size
	button.size = button_size
	button.add_theme_font_size_override("font_size", 20)
	button.modulate = Color(1, 1, 1, 0.78)
	button.visible = OS.has_feature("mobile")
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	layer.add_child(button)

func _process(delta: float) -> void:
	message_time = maxf(0.0, message_time - delta)
	_update_hud()
	if is_instance_valid(player) and player.get_health() <= 0:
		message = "Você foi derrotado. Reinicie para tentar novamente."
		message_time = 1.0

func _update_hud() -> void:
	if is_instance_valid(hud):
		hud.text = "SEQUÊNCIA 9 — VIDENTE     Nível %d     EXP %d/3     Vida %d" % [level, xp, player.get_health() if is_instance_valid(player) else 0]
		if message_time > 0:
			hud.text += "\n" + message

func _on_enemy_died(_enemy: Node2D) -> void:
	xp += 1
	if xp >= 3:
		xp = 0
		level += 1
		message = "Nível aumentado! A digestão exige atuação."
	else:
		message = "Criatura derrotada. Você absorveu experiência."
	message_time = 3.0
