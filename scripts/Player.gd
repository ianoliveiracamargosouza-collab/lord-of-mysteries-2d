extends CharacterBody2D

signal stats_changed
const SPEED := 235.0
var max_health := 100
var health := 100
var attack_damage := 2
var attack_cooldown := 0.0
var invulnerability := 0.0
var potion_count := 3
var facing := Vector2.RIGHT
var level := 1
var xp := 0
var xp_to_next := 5
var inventory := {"Moeda": 0, "Pétala Sombria": 0, "Fragmento Espiritual": 0}

func _ready() -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(22, 30)
	collision.shape = shape
	add_child(collision)
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	add_child(camera)
	camera.make_current()

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	invulnerability = maxf(0.0, invulnerability - delta)
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if direction.length() > 0.1:
		facing = direction.normalized()
	velocity = direction * SPEED
	move_and_slide()
	if Input.is_action_just_pressed("ui_accept"):
		_attack()
	if Input.is_action_just_pressed("potion"):
		_use_potion()
	queue_redraw()

func _attack() -> void:
	if attack_cooldown > 0.0:
		return
	attack_cooldown = 0.38
	var hit_position := global_position + facing * 42.0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and hit_position.distance_to(enemy.global_position) < 48.0:
			enemy.take_damage(attack_damage)

func _use_potion() -> void:
	if potion_count <= 0 or health >= max_health:
		return
	potion_count -= 1
	health = mini(max_health, health + 45)
	stats_changed.emit()

func take_damage(amount: int) -> void:
	if invulnerability > 0.0:
		return
	health = maxi(0, health - amount)
	invulnerability = 0.7
	stats_changed.emit()

func add_xp(amount: int) -> bool:
	xp += amount
	var gained_level := false
	while xp >= xp_to_next:
		xp -= xp_to_next
		level += 1
		xp_to_next = 5 + level * 3
		max_health += 8
		health = max_health
		attack_damage += 1
		gained_level = true
	stats_changed.emit()
	return gained_level

func add_item(item_name: String, amount: int) -> void:
	inventory[item_name] = maxi(0, int(inventory.get(item_name, 0)) + amount)
	stats_changed.emit()

func get_health() -> int:
	return health

func get_save_data() -> Dictionary:
	return {
		"position_x": global_position.x,
		"position_y": global_position.y,
		"max_health": max_health,
		"health": health,
		"attack_damage": attack_damage,
		"potion_count": potion_count,
		"level": level,
		"xp": xp,
		"xp_to_next": xp_to_next,
		"inventory": inventory.duplicate(true)
	}

func load_save_data(data: Dictionary) -> void:
	global_position = Vector2(float(data.get("position_x", 180.0)), float(data.get("position_y", 390.0)))
	max_health = maxi(1, int(data.get("max_health", 100)))
	health = clampi(int(data.get("health", max_health)), 0, max_health)
	attack_damage = maxi(1, int(data.get("attack_damage", 2)))
	potion_count = maxi(0, int(data.get("potion_count", 3)))
	level = maxi(1, int(data.get("level", 1)))
	xp = maxi(0, int(data.get("xp", 0)))
	xp_to_next = maxi(1, int(data.get("xp_to_next", 5 + level * 3)))
	var saved_inventory: Variant = data.get("inventory", {})
	if saved_inventory is Dictionary:
		for key in saved_inventory:
			inventory[str(key)] = maxi(0, int(saved_inventory[key]))
	stats_changed.emit()

func _draw() -> void:
	var tint := Color(0.28, 0.75, 0.78) if invulnerability <= 0.0 else Color(1, 0.35, 0.35)
	draw_rect(Rect2(-10, -14, 20, 25), tint)
	draw_rect(Rect2(-8, -22, 16, 10), Color(0.86, 0.75, 0.58))
	draw_rect(Rect2(-11, -24, 22, 5), Color(0.16, 0.12, 0.2))
	draw_rect(Rect2(2, -19, 3, 3), Color(0.08, 0.08, 0.1))
	draw_rect(Rect2(-8, 10, 6, 7), Color(0.18, 0.2, 0.3))
	draw_rect(Rect2(2, 10, 6, 7), Color(0.18, 0.2, 0.3))
	if attack_cooldown > 0.25:
		draw_set_transform(Vector2.ZERO, facing.angle())
		draw_rect(Rect2(10, -3, 25, 6), Color(0.8, 0.82, 0.9))
		draw_set_transform(Vector2.ZERO, 0.0)
