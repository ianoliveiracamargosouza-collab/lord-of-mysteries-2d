extends CharacterBody2D
const SPEED := 230.0
var health := 100
var attack_cooldown := 0.0
var invulnerability := 0.0
func _ready() -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(22, 30)
	collision.shape = shape
	add_child(collision)
func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	invulnerability = maxf(0.0, invulnerability - delta)
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * SPEED
	move_and_slide()
	if Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("attack"):
		_attack()
	queue_redraw()
func _attack() -> void:
	if attack_cooldown > 0.0: return
	attack_cooldown = 0.42
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and global_position.distance_to(enemy.global_position) < 68.0:
			enemy.take_damage(1)
func take_damage(amount: int) -> void:
	if invulnerability > 0.0: return
	health = maxi(0, health - amount)
	invulnerability = 0.65
func get_health() -> int:
	return health
func _draw() -> void:
	var tint := Color(0.28, 0.75, 0.78) if invulnerability <= 0.0 else Color(1, 0.35, 0.35)
	draw_rect(Rect2(-10, -14, 20, 25), tint)
	draw_rect(Rect2(-8, -22, 16, 10), Color(0.86, 0.75, 0.58))
	draw_rect(Rect2(-11, -24, 22, 5), Color(0.16, 0.12, 0.2))
	draw_rect(Rect2(2, -19, 3, 3), Color(0.08, 0.08, 0.1))
	draw_rect(Rect2(-8, 10, 6, 7), Color(0.18, 0.2, 0.3))
	draw_rect(Rect2(2, 10, 6, 7), Color(0.18, 0.2, 0.3))
