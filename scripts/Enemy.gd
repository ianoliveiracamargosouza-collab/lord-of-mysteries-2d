extends CharacterBody2D
signal died(enemy: Node2D, loot: Dictionary)

var health := 3
var max_health := 3
var attack_timer := 0.0
var hit_flash := 0.0
var speed := 72.0
var damage := 8
var xp_reward := 2
var loot_item := "Pétala Sombria"
var loot_amount := 1
var elite := false

func setup(kind: String = "shade") -> void:
	match kind:
		"crawler":
			health = 2
			speed = 105.0
			damage = 6
			xp_reward = 1
			loot_item = "Moeda"
			loot_amount = 2
		"wraith":
			health = 4
			speed = 62.0
			damage = 11
			xp_reward = 3
			loot_item = "Fragmento Espiritual"
			loot_amount = 1
		"elite":
			health = 12
			speed = 58.0
			damage = 16
			xp_reward = 8
			loot_item = "Fragmento Espiritual"
			loot_amount = 3
			elite = true
	max_health = health

func _ready() -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(26, 26) if not elite else Vector2(34, 34)
	collision.shape = shape
	add_child(collision)

func _physics_process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	var player := get_tree().get_first_node_in_group("player")
	if player and player.get_health() > 0:
		var offset: Vector2 = player.global_position - global_position
		if offset.length() > 38.0:
			velocity = offset.normalized() * speed
			move_and_slide()
		elif attack_timer <= 0.0:
			player.take_damage(damage)
			attack_timer = 1.15
	queue_redraw()

func take_damage(amount: int) -> void:
	health -= amount
	hit_flash = 0.14
	if health <= 0:
		died.emit(self, {"xp": xp_reward, "item": loot_item, "amount": loot_amount})
		queue_free()

func _draw() -> void:
	var c := Color(1.0, 0.72, 0.25) if hit_flash > 0.0 else (Color(0.65, 0.2, 0.18) if elite else Color(0.47, 0.24, 0.37))
	var extent := 16.0 if elite else 12.0
	draw_rect(Rect2(-extent, -extent, extent * 2.0, extent * 2.0), c)
	draw_rect(Rect2(-8, -17, 5, 7), Color(0.95, 0.25, 0.18))
	draw_rect(Rect2(4, -17, 5, 7), Color(0.95, 0.25, 0.18))
	draw_rect(Rect2(-6, -4, 4, 4), Color(1, 0.82, 0.45))
	draw_rect(Rect2(3, -4, 4, 4), Color(1, 0.82, 0.45))
	draw_rect(Rect2(-14, -extent - 9, 28, 4), Color(0.12, 0.08, 0.1))
	draw_rect(Rect2(-14, -extent - 9, 28.0 * float(health) / float(max_health), 4), Color(0.82, 0.22, 0.22))
