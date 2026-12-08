extends Node2D

const TILE := 32
const MAP_W := 44
const MAP_H := 30
const WORLD_W := MAP_W * TILE
const WORLD_H := MAP_H * TILE

var camera_pos := Vector2(704, 480)
var zoom_level := 1.0
var wood := 18
var food := 12
var stone := 5
var day := 1
var hour := 8.0
var build_mode := ""
var controlled_id := 0
var control_mode := false
var move_vector := Vector2.ZERO
var joystick_touch := -1
var joystick_origin := Vector2(112, 438)
var joystick_value := Vector2.ZERO
var message := "Encontre recursos e transforme o abrigo em uma base."
var message_time := 6.0
var characters: Array[Dictionary] = []
var buildings: Array[Dictionary] = []
var trees: Array[Vector2] = []
var rocks: Array[Vector2] = []
var bushes: Array[Vector2] = []
var collection_panel: PanelContainer
var formula_discovered := false
var lab_unlocked := false
var potion_brewed := false
var ui: CanvasLayer
var status_label: Label
var mode_button: Button
var joystick_area: Control

func _ready() -> void:
	_generate_world()
	_create_ui()
	queue_redraw()

func _generate_world() -> void:
	trees.clear()
	rocks.clear()
	bushes.clear()
	for y in range(3, MAP_H - 3):
		for x in range(3, MAP_W - 3):
			if (x * 17 + y * 31) % 13 == 0 and not (x > 16 and x < 28 and y > 10 and y < 21):
				trees.append(Vector2(x * TILE + 16, y * TILE + 16))
			if (x * 23 + y * 11) % 47 == 0:
				rocks.append(Vector2(x * TILE + 16, y * TILE + 16))
			if (x * 19 + y * 7) % 37 == 0:
				bushes.append(Vector2(x * TILE + 16, y * TILE + 16))
	characters = [
		{"id":0, "name":"Você", "pos":Vector2(690, 470), "color":Color(0.82,0.72,0.55), "hp":100, "job":"Explorador", "selected":true, "task":""},
		{"id":1, "name":"Marta", "pos":Vector2(760, 500), "color":Color(0.65,0.76,0.85), "hp":100, "job":"Coletora", "selected":false, "task":""},
		{"id":2, "name":"Jonas", "pos":Vector2(730, 550), "color":Color(0.77,0.65,0.55), "hp":100, "job":"Construtor", "selected":false, "task":""}
	]
	buildings = [
		{"kind":"Abrigo", "pos":Vector2(704, 544), "size":Vector2(96,64), "color":Color(0.35,0.27,0.22)}
	]

func _create_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var top := PanelContainer.new()
	top.position = Vector2(12, 10)
	top.custom_minimum_size = Vector2(330, 54)
	ui.add_child(top)
	status_label = Label.new()
	status_label.text = _status_text()
	status_label.add_theme_font_size_override("font_size", 16)
	top.add_child(status_label)

	var info := Label.new()
	info.text = "PRIMEIRO ABRIGO  •  FLORESTA DE TINGEN"
	info.position = Vector2(360, 18)
	info.add_theme_font_size_override("font_size", 16)
	info.add_theme_color_override("font_color", Color(0.91,0.84,0.68))
	ui.add_child(info)

	var bottom := PanelContainer.new()
	bottom.anchor_left = 0.5
	bottom.anchor_right = 0.5
	bottom.anchor_top = 1.0
	bottom.anchor_bottom = 1.0
	bottom.offset_left = -220
	bottom.offset_right = 220
	bottom.offset_top = -62
	bottom.offset_bottom = -8
	ui.add_child(bottom)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 7)
	bottom.add_child(actions)
	_add_button(actions, "Controlar", _toggle_control)
	_add_button(actions, "Construir", _cycle_build)
	_add_button(actions, "Coletar", _gather)
	_add_button(actions, "Pesquisar", _research)

	collection_panel = PanelContainer.new()
	collection_panel.position = Vector2(18, 82)
	collection_panel.visible = false
	ui.add_child(collection_panel)
	var collect_list := VBoxContainer.new()
	collection_panel.add_child(collect_list)
	var collect_title := Label.new()
	collect_title.text = "Coletar com personagem selecionado"
	collect_list.add_child(collect_title)
	_add_button(collect_list, "Cortar madeira", func(): _assign_collection("madeira"))
	_add_button(collect_list, "Quebrar pedra", func(): _assign_collection("pedra"))
	_add_button(collect_list, "Buscar alimentos", func(): _assign_collection("comida"))

	var hint := Label.new()
	hint.text = "Toque em um personagem para selecioná-lo • WASD/analógico para mover"
	hint.anchor_left = 0.5
	hint.anchor_right = 0.5
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.offset_left = -300
	hint.offset_right = 300
	hint.offset_top = -92
	hint.offset_bottom = -70
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(0.9,0.87,0.78))
	ui.add_child(hint)

	var msg := Label.new()
	msg.name = "Message"
	msg.position = Vector2(350, 52)
	msg.add_theme_font_size_override("font_size", 14)
	msg.add_theme_color_override("font_color", Color(1.0,0.84,0.55))
	ui.add_child(msg)

	joystick_area = Control.new()
	joystick_area.position = Vector2(24, 330)
	joystick_area.size = Vector2(180, 180)
	joystick_area.mouse_filter = Control.MOUSE_FILTER_STOP
	joystick_area.draw.connect(_draw_joystick.bind(joystick_area))
	joystick_area.gui_input.connect(_on_joystick_input)
	ui.add_child(joystick_area)

func _add_button(parent: Control, title: String, callback: Callable) -> void:
	var b := Button.new()
	b.text = title
	b.custom_minimum_size = Vector2(98, 42)
	b.pressed.connect(callback)
	parent.add_child(b)

func _status_text() -> String:
	return "Dia %d  •  %02d:00\nMadeira %d   Comida %d   Pedra %d" % [day, int(hour), wood, food, stone]

func _process(delta: float) -> void:
	hour += delta * 0.18
	if hour >= 24.0:
		hour -= 24.0
		day += 1
		food = max(0, food - characters.size() * 2)
		if food == 0:
			_set_message("A comida acabou! Seus sobreviventes estão passando fome.")
		else:
			_set_message("Um novo dia começou. A colônia consumiu alimentos.")
	if control_mode and controlled_id >= 0:
		var direction := move_vector
		if direction == Vector2.ZERO:
			direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
			if direction == Vector2.ZERO:
				direction.x = float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
				direction.y = float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
		characters[controlled_id].pos += direction.normalized() * 155.0 * delta
		characters[controlled_id].pos.x = clamp(characters[controlled_id].pos.x, 32.0, WORLD_W - 32.0)
		characters[controlled_id].pos.y = clamp(characters[controlled_id].pos.y, 32.0, WORLD_H - 32.0)
	else:
		_auto_work(delta)
	message_time = max(0.0, message_time - delta)
	status_label.text = _status_text()
	var message_label = ui.get_node_or_null("Message")
	if message_label:
		message_label.text = message if message_time > 0 else ""
	queue_redraw()

func _auto_work(delta: float) -> void:
	for i in range(characters.size()):
		if control_mode and i == controlled_id:
			continue
		var task: String = str(characters[i].get("task", ""))
		if task == "":
			continue
		var nodes: Array[Vector2] = _nodes_for(task)
		if nodes.is_empty():
			characters[i]["task"] = ""
			continue
		var target: Vector2 = nodes[0]
		for node in nodes:
			if characters[i].pos.distance_to(node) < characters[i].pos.distance_to(target):
				target = node
		var p: Vector2 = characters[i].pos
		if p.distance_to(target) > 20.0:
			characters[i].pos = p.move_toward(target, 75.0 * delta)
		else:
			_complete_collection(i, task, target)

func _draw() -> void:
	draw_set_transform(get_viewport_rect().size / 2.0 - camera_pos, 0.0, Vector2.ONE)
	_draw_world()
	_draw_trees()
	_draw_buildings()
	_draw_characters()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_world() -> void:
	draw_rect(Rect2(0,0,WORLD_W,WORLD_H), Color(0.16,0.22,0.17))
	for y in range(MAP_H):
		for x in range(MAP_W):
			var p := Vector2(x*TILE,y*TILE)
			var n := (x*7+y*13)%5
			var c: Color = [Color(0.20,0.29,0.20),Color(0.22,0.31,0.22),Color(0.18,0.27,0.19),Color(0.24,0.30,0.21),Color(0.19,0.28,0.20)][n]
			draw_rect(Rect2(p,Vector2(TILE-1,TILE-1)),c)
	for x in range(0, MAP_W):
		var river_y := 6 + int(sin(float(x)*0.22)*2.0)
		draw_rect(Rect2(x*TILE,river_y*TILE,TILE,TILE*2),Color(0.12,0.25,0.34))
	# clearing around the first shelter
	draw_rect(Rect2(560,390,320,300),Color(0.30,0.31,0.23,0.45))
	draw_rect(Rect2(0,0,WORLD_W,WORLD_H),Color(0.03,0.04,0.05,0.12),false,5.0)

func _draw_trees() -> void:
	for p in trees:
		draw_rect(Rect2(p+Vector2(-5,2),Vector2(10,14)),Color(0.25,0.17,0.12))
		draw_circle(p+Vector2(0,-5),13,Color(0.10,0.22,0.13))
		draw_circle(p+Vector2(-6,-8),8,Color(0.14,0.28,0.16))
	for p in rocks:
		draw_circle(p,9,Color(0.38,0.39,0.35))
		draw_circle(p+Vector2(-3,-3),4,Color(0.52,0.52,0.46))
	for p in bushes:
		draw_circle(p,10,Color(0.25,0.34,0.15))
		draw_circle(p+Vector2(-4,-3),5,Color(0.42,0.48,0.20))

func _draw_buildings() -> void:
	for b in buildings:
		var r := Rect2(b.pos - b.size/2.0,b.size)
		draw_rect(r,b.color)
		draw_rect(r,Color(0.12,0.10,0.09),false,3)
		draw_rect(Rect2(r.position+Vector2(8,8),Vector2(r.size.x-16,8)),Color(0.48,0.34,0.23))
		draw_rect(Rect2(r.position+r.size/2.0-Vector2(8,2),Vector2(16,18)),Color(0.12,0.10,0.09))
		draw_string(ThemeDB.fallback_font,r.position+Vector2(5,-5),str(b.kind),HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color(0.96,0.88,0.70))

func _draw_characters() -> void:
	for c in characters:
		var p: Vector2 = c.pos
		draw_circle(p+Vector2(0,5),9,Color(0.05,0.06,0.05,0.55))
		draw_rect(Rect2(p+Vector2(-6,-7),Vector2(12,17)),c.color)
		draw_circle(p+Vector2(0,-10),6,Color(0.77,0.62,0.48))
		if c.id == controlled_id:
			draw_arc(p,17,0,TAU,32,Color(1.0,0.83,0.36),2.5)
		draw_string(ThemeDB.fallback_font,p+Vector2(-23,-23),str(c.name),HORIZONTAL_ALIGNMENT_CENTER,48,11,Color(1,1,1))

func _toggle_control() -> void:
	control_mode = not control_mode
	if control_mode:
		controlled_id = 0
		_set_message("Você está controlando o protagonista. Use o analógico ou WASD.")
	else:
		move_vector = Vector2.ZERO
		_set_message("Controle automático ativado. O protagonista voltou à rotina.")
	queue_redraw()

func _cycle_build() -> void:
	var options := ["Casa","Plantação"]
	var idx := options.find(build_mode)
	build_mode = options[(idx+1)%options.size()]
	_set_message("Construção selecionada: %s. Toque no terreno livre para posicionar." % build_mode)

func _gather() -> void:
	collection_panel.visible = not collection_panel.visible
	_set_message("Escolha o recurso para %s coletar." % characters[controlled_id].name)

func _nodes_for(kind: String) -> Array[Vector2]:
	if kind == "madeira":
		return trees
	if kind == "pedra":
		return rocks
	return bushes

func _assign_collection(kind: String) -> void:
	if controlled_id == 2 and kind == "comida":
		_set_message("Jonas é construtor; atribua a ele madeira ou pedra.")
		return
	if _nodes_for(kind).is_empty():
		_set_message("Não há recursos desse tipo no mapa.")
		return
	characters[controlled_id]["task"] = kind
	collection_panel.visible = false
	_set_message("%s vai coletar %s." % [characters[controlled_id].name, kind])

func _complete_collection(character_index: int, kind: String, target: Vector2) -> void:
	var nodes: Array[Vector2] = _nodes_for(kind)
	var index := nodes.find(target)
	if index >= 0:
		nodes.remove_at(index)
		if kind == "madeira":
			wood += 3
		elif kind == "pedra":
			stone += 2
		else:
			food += 3
	characters[character_index]["task"] = ""
	_set_message("%s coletou recursos." % characters[character_index].name)

func _research() -> void:
	if not formula_discovered:
		if wood < 4 or stone < 2:
			_set_message("Precisa de 4 madeiras e 2 pedras para pesquisar as anotações.")
			return
		wood -= 4
		stone -= 2
		formula_discovered = true
		_set_message("Fórmula descoberta: Vidente — Sequência 9. Ingredientes: erva-da-lua, água limpa e fragmento de criatura.")
	elif not lab_unlocked:
		if wood < 6 or stone < 4:
			_set_message("Fórmula descoberta! Junte 6 madeiras e 4 pedras para desbloquear o laboratório.")
			return
		wood -= 6
		stone -= 4
		lab_unlocked = true
		buildings.append({"kind":"Laboratório alquímico","pos":Vector2(820,560),"size":Vector2(80,64),"color":Color(0.25,0.23,0.37)})
		_set_message("Laboratório alquímico desbloqueado e construído na base.")
	elif not potion_brewed:
		if food < 3 or stone < 2:
			_set_message("No laboratório: faltam 3 alimentos e 2 pedras como reagentes iniciais.")
			return
		food -= 3
		stone -= 2
		potion_brewed = true
		_set_message("Poção de Vidente preparada! Pesquise novamente para consumi-la.")
	else:
		potion_brewed = false
		_set_message("Poção consumida! Protagonista alcançou Vidente — Sequência 9.")
	status_label.text = _status_text()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			_toggle_control()
		elif event.keycode == KEY_B:
			_cycle_build()
		elif event.keycode == KEY_E:
			_gather()
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var world_pos: Vector2 = (event.position - get_viewport_rect().size/2.0) / zoom_level + camera_pos
		_handle_world_click(world_pos)

func _handle_world_click(p: Vector2) -> void:
	for i in range(characters.size()):
		if characters[i].pos.distance_to(p) < 22:
			controlled_id = i
			camera_pos = characters[i].pos
			for j in range(characters.size()):
				characters[j].selected = (j == i)
			_set_message("%s selecionado — função: %s." % [characters[i].name, characters[i].job])
			if control_mode:
				_set_message("Agora você controla %s." % characters[i].name)
			return
	if build_mode != "":
		var cost: Array = {"Casa":[8,0,0],"Plantação":[3,0,0],"Laboratório":[10,4,0]}[build_mode]
		if wood >= cost[0] and stone >= cost[1]:
			wood -= cost[0]
			stone -= cost[1]
			var size := Vector2(64,64) if build_mode == "Casa" else Vector2(80,48)
			var color := Color(0.34,0.26,0.21) if build_mode == "Casa" else (Color(0.24,0.35,0.18) if build_mode == "Plantação" else Color(0.25,0.23,0.37))
			buildings.append({"kind":build_mode,"pos":Vector2(round(p.x/TILE)*TILE+16,round(p.y/TILE)*TILE+16),"size":size,"color":color})
			_set_message("%s construída!" % build_mode)
			build_mode = ""
		else:
			_set_message("Recursos insuficientes para construir %s." % build_mode)
	queue_redraw()

func _draw_joystick(area: Control) -> void:
	var center := Vector2(90,90)
	area.draw_circle(center,62,Color(0.05,0.07,0.08,0.55))
	area.draw_arc(center,62,0,TAU,48,Color(0.82,0.78,0.67,0.65),3)
	area.draw_circle(center+joystick_value*38,24,Color(0.78,0.72,0.59,0.75))

func _on_joystick_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			joystick_touch = event.index
			_update_joystick(event.position)
		elif event.index == joystick_touch:
			joystick_touch = -1
			joystick_value = Vector2.ZERO
			move_vector = Vector2.ZERO
	elif event is InputEventScreenDrag and event.index == joystick_touch:
		_update_joystick(event.position)
	elif event is InputEventMouseButton:
		if event.pressed:
			joystick_touch = 0
			_update_joystick(event.position)
		else:
			joystick_touch = -1
			joystick_value = Vector2.ZERO
			move_vector = Vector2.ZERO
	elif event is InputEventMouseMotion and joystick_touch == 0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_update_joystick(event.position)

func _update_joystick(p: Vector2) -> void:
	joystick_value = ((p-Vector2(90,90))/58.0).limit_length(1.0)
	move_vector = joystick_value
	joystick_area.queue_redraw()

func _set_message(value: String) -> void:
	message = value
	message_time = 5.0
	var label = ui.get_node_or_null("Message") if ui else null
	if label:
		label.text = value
