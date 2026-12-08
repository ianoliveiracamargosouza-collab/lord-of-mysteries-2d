extends Node2D
const PlayerScript = preload("res://scripts/Player.gd")
const EnemyScript = preload("res://scripts/Enemy.gd")

var player
var message := "A névoa esconde algo..."
var message_time := 5.0
var hud: Label
var inventory_label: Label
var inventory_open := false
var inventory_key_was_down := false
var spawn_timer := 0.0
var enemies_defeated := 0

func _ready() -> void:
	InputMap.add_action("potion")
	var potion_key := InputEventKey.new()
	potion_key.physical_keycode = KEY_Q
	InputMap.action_add_event("potion", potion_key)
	_build_world()
	player = CharacterBody2D.new()
	player.set_script(PlayerScript)
	player.position = Vector2(180, 390)
	player.add_to_group("player")
	player.stats_changed.connect(_update_hud)
	add_child(player)
	_spawn_enemy(Vector2(600, 350), "crawler")
	_spawn_enemy(Vector2(760, 270), "shade")
	_spawn_enemy(Vector2(820, 420), "wraith")
	_spawn_enemy(Vector2(1120, 360), "elite")
	_build_hud()
	_update_hud()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 2200, 540), Color(0.055, 0.075, 0.12))
	for i in range(90):
		var x := float((i * 137) % 2200)
		var y := float((i * 71) % 330)
		draw_rect(Rect2(x, y, 2, 2), Color(0.72, 0.77, 0.86, 0.55))
	draw_rect(Rect2(0, 430, 2200, 110), Color(0.12, 0.16, 0.18))
	draw_rect(Rect2(0, 430, 2200, 8), Color(0.28, 0.34, 0.29))
	for i in range(55):
		var x := float(i * 43)
		draw_rect(Rect2(x, 445 + (i % 3) * 8, 24, 3), Color(0.19, 0.24, 0.22))

func _build_world() -> void:
	var ground := StaticBody2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(2400, 180)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = Vector2(1100, 500)
	ground.add_child(collision)
	add_child(ground)

func _spawn_enemy(pos: Vector2, kind: String = "shade") -> void:
	var enemy = CharacterBody2D.new()
	enemy.set_script(EnemyScript)
	enemy.setup(kind)
	enemy.position = pos
	enemy.add_to_group("enemies")
	enemy.died.connect(_on_enemy_died)
	add_child(enemy)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(18, 12)
	hud.add_theme_font_size_override("font_size", 17)
	hud.add_theme_color_override("font_color", Color(0.94, 0.9, 0.76))
	layer.add_child(hud)
	inventory_label = Label.new()
	inventory_label.position = Vector2(18, 105)
	inventory_label.add_theme_font_size_override("font_size", 16)
	inventory_label.add_theme_color_override("font_color", Color(0.8, 0.88, 0.92))
	inventory_label.visible = false
	layer.add_child(inventory_label)
	var help := Label.new()
	help.position = Vector2(18, 500)
	help.add_theme_font_size_override("font_size", 14)
	help.text = "PC: WASD/setas mover | Espaço atacar | Q poção | I inventário"
	layer.add_child(help)
	_add_touch_button(layer, "↑", "ui_up", Vector2(112, 350))
	_add_touch_button(layer, "↓", "ui_down", Vector2(112, 444))
	_add_touch_button(layer, "←", "ui_left", Vector2(58, 397))
	_add_touch_button(layer, "→", "ui_right", Vector2(166, 397))
	_add_touch_button(layer, "ATACAR", "ui_accept", Vector2(790, 400), Vector2(130, 76))
	_add_touch_button(layer, "POÇÃO", "potion", Vector2(790, 315), Vector2(110, 62))

func _add_touch_button(layer: CanvasLayer, caption: String, action: String, pos: Vector2, button_size: Vector2 = Vector2(66, 66)) -> void:
	var button := Button.new()
	button.text = caption
	button.position = pos
	button.custom_minimum_size = button_size
	button.size = button_size
	button.add_theme_font_size_override("font_size", 18)
	button.modulate = Color(1, 1, 1, 0.8)
	button.visible = OS.has_feature("mobile")
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	layer.add_child(button)

func _process(delta: float) -> void:
	message_time = maxf(0.0, message_time - delta)
	var inventory_down := Input.is_key_pressed(KEY_I)
	if inventory_down and not inventory_key_was_down:
		inventory_open = not inventory_open
		inventory_label.visible = inventory_open
	inventory_key_was_down = inventory_down
	spawn_timer += delta
	if spawn_timer >= 18.0 and get_tree().get_nodes_in_group("enemies").size() < 3 and is_instance_valid(player) and player.get_health() > 0:
		spawn_timer = 0.0
		var spawn_pos: Vector2 = player.global_position + Vector2(520, 0)
		_spawn_enemy(spawn_pos, "crawler" if enemies_defeated % 3 != 0 else "wraith")
	_update_hud()
	spawn_timer += delta
	if spawn_timer >= 18.0 and get_tree().get_nodes_in_group("enemies").size() < 3 and is_instance_valid(player) and player.get_health() > 0:
		spawn_timer = 0.0
		_spawn_enemy(player.global_position + Vector2(500, 0), "shade" if enemies_defeated % 2 == 0 else "wraith")
	if is_instance_valid(player) and player.get_health() <= 0 and message != "Você foi derrotado. Feche e abra o jogo para recomeçar.":
		message = "Você foi derrotado. Feche e abra o jogo para recomeçar."
		message_time = 999.0

func _update_hud() -> void:
	if not is_instance_valid(hud) or not is_instance_valid(player):
		return
	hud.text = "SEQUÊNCIA 9 — VIDENTE | Nível %d | EXP %d/%d | Vida %d/%d | Poções %d" % [player.level, player.xp, player.xp_to_next, player.health, player.max_health, player.potion_count]
	if message_time > 0.0:
		hud.text += "\n" + message
	if is_instance_valid(inventory_label):
		var items: Dictionary = player.inventory
		inventory_label.text = "INVENTÁRIO\nMoedas: %d\nPétalas Sombrias: %d\nFragmentos Espirituais: %d\n\nPoções: %d" % [items.get("Moeda", 0), items.get("Pétala Sombria", 0), items.get("Fragmento Espiritual", 0), player.potion_count]

func _on_enemy_died(_enemy: Node2D, loot: Dictionary) -> void:
	enemies_defeated += 1
	var leveled: bool = player.add_xp(int(loot.get("xp", 1)))
	player.add_item(str(loot.get("item", "Moeda")), int(loot.get("amount", 1)))
	if leveled:
		message = "Você subiu de nível! Vida máxima e dano aumentaram."
	else:
		message = "Criatura derrotada! +%d EXP e %d %s." % [loot.get("xp", 1), loot.get("amount", 1), loot.get("item", "item")]
	message_time = 3.5
	_update_hud()
