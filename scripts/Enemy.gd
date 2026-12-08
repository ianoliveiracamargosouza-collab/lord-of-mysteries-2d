extends CharacterBody2D
signal died(enemy: Node2D)
var health := 2
var attack_timer := 0.0
var hit_flash := 0.0
var speed := 72.0
func _ready() -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(26, 26)
	collision.shape = shape
	add_child(collision)
func _physics_process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	var player := get_tree().get_first_node_in_group("player")
	if player and player.get_health() > 0:
		var offset: Vector2 = player.global_position - global_position
		if offset.length() > 34.0:
			velocity = offset.normalized() * speed
			move_and_slide()
		elif attack_timer <= 0.0:
			player.take_damage(8)
			attack_timer = 1.1
	queue_redraw()
func take_damage(amount: int) -> void:
	health -= amount
	hit_flash = 0.12
	if health <= 0:
		died.emit(self)
		queue_free()
func _draw() -> void:
	var c := Color(1.0, 0.45, 0.28) if hit_flash > 0.0 else Color(0.47, 0.24, 0.37)
	draw_rect(Rect2(-12, -12, 24, 24), c)
	draw_rect(Rect2(-8, -17, 5, 7), Color(0.85, 0.22, 0.18))
	draw_rect(Rect2(4, -17, 5, 7), Color(0.85, 0.22, 0.18))
	draw_rect(Rect2(-6, -4, 4, 4), Color(1, 0.82, 0.45))
	draw_rect(Rect2(3, -4, 4, 4), Color(1, 0.82, 0.45))
