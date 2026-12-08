extends Node2D

const TILE := 32
const MAP_W := 128
const MAP_H := 96
const WORLD_W := MAP_W * TILE
const WORLD_H := MAP_H * TILE
const TERRAIN_ATLAS: Texture2D = preload("res://assets/textures/terrain_atlas.svg")
const WORLD_PROPS: Texture2D = preload("res://assets/textures/world_props.svg")

var camera_pos := Vector2(704, 480)
var current_region := 0
var region_names: Array[String] = ["Floresta de Tingen", "Vila Abandonada", "Cavernas Sobrenaturais"]
var region_creature_hp: Array[int] = [60, 85, 110]
var region_creature_defeated: Array[bool] = [false, false, false]
var region_creature_respawn_day: Array[int] = [0, 0, 0]
var region_creature_variant: Array[int] = [0, 0, 0]
var creature_name := "Beyonder Descontrolado"
var region_label: Label
var region_info_label: Label
var explored_tiles_by_region: Array = [{}, {}, {}]
var landmarks: Array[Vector2] = []
var zoom_level := 1.0
var wood := 18
var food := 12
var stone := 5
var scrap := 0
var crystal := 0
var base_storage_capacity := 60
var warehouse_capacity := 120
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
var world_npcs: Array[Dictionary] = []
var social_panel: PanelContainer
var social_npc_index := -1
var buildings: Array[Dictionary] = []
var trees: Array[Vector2] = []
var rocks: Array[Vector2] = []
var bushes: Array[Vector2] = []
var scrap_nodes: Array[Vector2] = []
var crystal_nodes: Array[Vector2] = []
var collection_panel: PanelContainer
var formula_discovered := false
var lab_unlocked := false
var potion_brewed := false
var moon_herb := 0
var clean_water := 0
var creature_essence := 0
var ui: CanvasLayer
var status_label: Label
var mode_button: Button
var joystick_area: Control
var spiritual_vision_time := 0.0
var spiritual_vision_cooldown := 0.0
var spiritual_clues: Array[Vector2] = []
var discovered_spiritual_clues: Array[Vector2] = []
var spiritual_fragments := 0
var investigation_evidence := 0
var occult_notes_found := 0
var divination_unlocked := false
var seer_acting := 0.0
var loss_of_control := 0.0
var creature_pos := Vector2(880, 470)
var creature_hp := 78
var creature_max_hp := 78
var creature_defeated := false
var creature_attack_cooldown := 0.0
var creature_attack_damage := 8
var creature_attack_range := 38.0
var creature_aggro_range := 460.0
var creature_move_speed := 68.0
var player_attack_cooldown := 0.0
var beyonder_panel: PanelContainer
var admin_panel: PanelContainer
var admin_sequence_option: OptionButton
var notebook_panel: PanelContainer
var notebook_body: Label
var skill_action_bar: HBoxContainer
var equipped_beyonder_skills: Array[String] = []
var available_beyonder_skills: Array[String] = ["Visão Espiritual", "Adivinhação"]
var clown_acting := 0.0
var magician_acting := 0.0
var marionettist_acting := 0.0
var bizarro_acting := 0.0
var scholar_acting := 0.0
var miracle_acting := 0.0
var attendant_acting := 0.0
var fool_acting := 0.0
var accumulated_wishes := 0
var historical_records: Array[Dictionary] = []
var historical_projections: Array[Dictionary] = []
var historical_projection_cooldown := 0.0
var self_projection_cooldown := 0.0
var miracle_cooldown := 0.0
var spirit_passage_cooldown := 0.0
var divine_miracle_cooldown := 0.0
var authority_time := 0.0
var spirit_passage_time := 0.0
var remote_puppet_mode := false
var puppet_swap_cooldown := 0.0
var spirit_thread_targeting := false
var spirit_thread_time := 0.0
var spirit_thread_cooldown := 0.0
var marionettes: Array[Dictionary] = []
var marionette_control_mode := false
var remembered_identity := ""
var remembered_identity_role := ""
var remembered_identity_color := Color("#8b8b8b")
var active_disguise := ""
var active_disguise_role := ""
var active_disguise_color := Color("#8b8b8b")
var body_alteration_active := false
var disguise_suspicion := 0.0
var archive_unlocked := false
var archive_read := false
var paper_substitution_cooldown := 0.0
var flame_circle_cooldown := 0.0
var flame_circle_time := 0.0
var precognition_time := 0.0
var intuition_warning_cooldown := 0.0
var intuition_indicator: Label
var acting_action_cooldown := 0.0
var dodge_cooldown := 0.0
var tracked_clue := Vector2(-1, -1)
var first_beyonder_defeated := false
var backpack_dropped := false
var backpack_pos := Vector2.ZERO
var backpack_panel: PanelContainer

func _ready() -> void:
	creature_name = "Beyonder Descontrolado"
	creature_pos = Vector2(880, 470)
	creature_hp = 78
	creature_max_hp = 78
	_generate_world()
	_reveal_fog()
	spiritual_clues = [Vector2(740, 520), Vector2(500, 310), Vector2(980, 420), Vector2(1180, 720), Vector2(420, 780), Vector2(1850, 1160), Vector2(2780, 2040), Vector2(3450, 2700)]
	_initialize_world_npcs()
	_create_ui()
	queue_redraw()

func _generate_world() -> void:
	trees.clear()
	rocks.clear()
	bushes.clear()
	scrap_nodes.clear()
	crystal_nodes.clear()
	landmarks.clear()
	for y in range(3, MAP_H - 3):
		for x in range(3, MAP_W - 3):
			var seed_offset: int = current_region * 41
			if (x * 17 + y * 31 + seed_offset) % (12 if current_region == 0 else (28 if current_region == 1 else 999999)) == 0 and not (current_region == 0 and x > 16 and x < 28 and y > 10 and y < 21):
				trees.append(Vector2(x * TILE + 16, y * TILE + 16))
			if (x * 23 + y * 11 + seed_offset) % (43 if current_region == 0 else (31 if current_region == 1 else 19)) == 0:
				rocks.append(Vector2(x * TILE + 16, y * TILE + 16))
			if (x * 19 + y * 7 + seed_offset) % (27 if current_region == 0 else (29 if current_region == 1 else 23)) == 0:
				bushes.append(Vector2(x * TILE + 16, y * TILE + 16))
			if current_region == 1 and (x * 13 + y * 29 + seed_offset) % 24 == 0:
				scrap_nodes.append(Vector2(x * TILE + 16, y * TILE + 16))
			if current_region == 2 and (x * 31 + y * 17 + seed_offset) % 47 == 0:
				crystal_nodes.append(Vector2(x * TILE + 16, y * TILE + 16))
	if characters.is_empty():
		characters = [
			{"id":0, "name":"Você", "pos":Vector2(690, 470), "color":Color(0.82,0.72,0.55), "hp":100, "max_hp":100, "downed":false, "job":"Explorador", "specialties":["madeira","pedra","comida","sucata","cristal"], "selected":true, "task":"", "stamina":100.0, "max_stamina":100.0, "work_timer":0.0, "work_anim":0.0, "working":false, "moving":false, "facing":Vector2(1,0), "cargo":{}, "resting":false, "beyonder":false, "pathway":"", "sequence":10, "region":0},
			{"id":1, "name":"Marta", "pos":Vector2(760, 500), "color":Color(0.65,0.76,0.85), "hp":100, "max_hp":100, "downed":false, "job":"Coletora", "specialties":["madeira","comida","sucata"], "selected":false, "task":"", "stamina":100.0, "max_stamina":100.0, "work_timer":0.0, "work_anim":0.0, "working":false, "moving":false, "facing":Vector2(1,0), "cargo":{}, "resting":false, "beyonder":false, "pathway":"", "sequence":10, "region":0},
			{"id":2, "name":"Jonas", "pos":Vector2(730, 550), "color":Color(0.77,0.65,0.55), "hp":100, "max_hp":100, "downed":false, "job":"Construtor", "specialties":["madeira","pedra","cristal"], "selected":false, "task":"", "stamina":100.0, "max_stamina":100.0, "work_timer":0.0, "work_anim":0.0, "working":false, "moving":false, "facing":Vector2(1,0), "cargo":{}, "resting":false, "beyonder":false, "pathway":"", "sequence":10, "region":0}
		]
	if current_region == 1:
		for ruin_index in range(11):
			landmarks.append(Vector2((14 + posmod(ruin_index * 29, 98)) * TILE + 16, (13 + posmod(ruin_index * 19, 68)) * TILE + 16))
	elif current_region == 2:
		for crystal_index in range(22):
			landmarks.append(Vector2((8 + posmod(crystal_index * 17, 110)) * TILE + 16, (9 + posmod(crystal_index * 31, 76)) * TILE + 16))
	if buildings.is_empty():
		buildings = [{"kind":"Abrigo", "pos":Vector2(704, 544), "size":Vector2(96,64), "color":Color(0.35,0.27,0.22), "region":0}]

func _create_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var top := PanelContainer.new()
	top.position = Vector2(12, 10)
	top.custom_minimum_size = Vector2(390, 0)
	ui.add_child(top)
	status_label = Label.new()
	status_label.text = _status_text()
	status_label.add_theme_font_size_override("font_size", 16)
	top.add_child(status_label)

	region_label = Label.new()
	region_label.text = "REGIÃO 1/3  •  " + region_names[current_region].to_upper()
	region_label.position = Vector2(420, 18)
	region_label.add_theme_font_size_override("font_size", 16)
	region_label.add_theme_color_override("font_color", Color(0.91,0.84,0.68))
	ui.add_child(region_label)
	var info := Label.new()
	info.text = _region_resource_hint()
	info.position = Vector2(420, 42)
	region_info_label = info
	info.add_theme_font_size_override("font_size", 12)
	info.add_theme_font_size_override("font_size", 16)
	info.add_theme_color_override("font_color", Color(0.91,0.84,0.68))
	ui.add_child(info)

	intuition_indicator = Label.new()
	intuition_indicator.text = "◉ PRESENÇA SOBRENATURAL PRÓXIMA"
	intuition_indicator.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intuition_indicator.position = Vector2(0, 76)
	intuition_indicator.anchor_left = 0.5
	intuition_indicator.anchor_right = 0.5
	intuition_indicator.offset_left = -150
	intuition_indicator.offset_right = 150
	intuition_indicator.add_theme_font_size_override("font_size", 14)
	intuition_indicator.add_theme_color_override("font_color", Color("#e8c98a"))
	intuition_indicator.visible = false
	ui.add_child(intuition_indicator)

	var zoom_panel := PanelContainer.new()
	zoom_panel.position = Vector2(770, 12)
	ui.add_child(zoom_panel)
	var zoom_buttons := HBoxContainer.new()
	zoom_panel.add_child(zoom_buttons)
	var zoom_out_button := Button.new()
	zoom_out_button.text = "−"
	zoom_out_button.custom_minimum_size = Vector2(42, 40)
	zoom_out_button.pressed.connect(_zoom_out)
	zoom_buttons.add_child(zoom_out_button)
	var zoom_in_button := Button.new()
	zoom_in_button.text = "+"
	zoom_in_button.custom_minimum_size = Vector2(42, 40)
	zoom_in_button.pressed.connect(_zoom_in)
	zoom_buttons.add_child(zoom_in_button)
	var previous_region_button := Button.new()
	previous_region_button.text = "‹ P"
	previous_region_button.tooltip_text = "Personagem anterior"
	previous_region_button.custom_minimum_size = Vector2(38, 40)
	previous_region_button.pressed.connect(_cycle_character.bind(-1))
	zoom_buttons.add_child(previous_region_button)
	var next_region_button := Button.new()
	next_region_button.text = "P ›"
	next_region_button.tooltip_text = "Próximo personagem"
	next_region_button.custom_minimum_size = Vector2(38, 40)
	next_region_button.pressed.connect(_cycle_character.bind(1))
	zoom_buttons.add_child(next_region_button)
	var admin_button := Button.new()
	admin_button.text = "ADMIN"
	admin_button.custom_minimum_size = Vector2(76, 40)
	admin_button.pressed.connect(_toggle_admin_panel)
	zoom_buttons.add_child(admin_button)

	var bottom := PanelContainer.new()
	bottom.anchor_left = 0.5
	bottom.anchor_right = 0.5
	bottom.anchor_top = 1.0
	bottom.anchor_bottom = 1.0
	bottom.offset_left = -305
	bottom.offset_right = 305
	bottom.offset_top = -112
	bottom.offset_bottom = -8
	ui.add_child(bottom)
	var bottom_content := VBoxContainer.new()
	bottom_content.add_theme_constant_override("separation", 4)
	bottom.add_child(bottom_content)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 5)
	bottom_content.add_child(actions)
	_add_button(actions, "Controlar", _toggle_control)
	_add_button(actions, "Construir", _cycle_build)
	_add_button(actions, "Coletar", _gather)
	_add_button(actions, "Pesquisar", _research)
	_add_button(actions, "Caderno", _open_formula_notebook)
	_add_button(actions, "Beyonder", _toggle_beyonder_panel)
	_add_button(actions, "Atacar", _attack_creature)
	_add_button(actions, "Pessoas", _toggle_social_panel)
	skill_action_bar = HBoxContainer.new()
	skill_action_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	skill_action_bar.add_theme_constant_override("separation", 4)
	bottom_content.add_child(skill_action_bar)
	_rebuild_skill_action_bar()

	notebook_panel = PanelContainer.new()
	notebook_panel.position = Vector2(230, 76)
	notebook_panel.custom_minimum_size = Vector2(500, 390)
	notebook_panel.visible = false
	ui.add_child(notebook_panel)
	var notebook_layout := VBoxContainer.new()
	notebook_panel.add_child(notebook_layout)
	var notebook_heading := Label.new()
	notebook_heading.text = "CADERNO DE INVESTIGAÇÃO"
	notebook_heading.add_theme_font_size_override("font_size", 18)
	notebook_layout.add_child(notebook_heading)
	var notebook_scroll := ScrollContainer.new()
	notebook_scroll.custom_minimum_size = Vector2(480, 320)
	notebook_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	notebook_layout.add_child(notebook_scroll)
	notebook_body = Label.new()
	notebook_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notebook_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	notebook_body.text = "Ainda não há anotações."
	notebook_scroll.add_child(notebook_body)
	var notebook_close := Button.new()
	notebook_close.text = "Fechar caderno"
	notebook_close.pressed.connect(func(): notebook_panel.visible = false)
	notebook_layout.add_child(notebook_close)

	beyonder_panel = PanelContainer.new()
	beyonder_panel.position = Vector2(250, 105)
	beyonder_panel.custom_minimum_size = Vector2(340, 0)
	beyonder_panel.visible = false
	ui.add_child(beyonder_panel)
	_build_beyonder_panel()
	_create_admin_panel()

	social_panel = PanelContainer.new()
	social_panel.position = Vector2(250, 100)
	social_panel.custom_minimum_size = Vector2(360, 0)
	social_panel.visible = false
	ui.add_child(social_panel)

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
	hint.offset_top = -132
	hint.offset_bottom = -110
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
	b.custom_minimum_size = Vector2(84, 38)
	b.pressed.connect(callback)
	parent.add_child(b)

func _create_admin_panel() -> void:
	admin_panel = PanelContainer.new()
	admin_panel.position = Vector2(220, 70)
	admin_panel.custom_minimum_size = Vector2(430, 0)
	admin_panel.visible = false
	admin_panel.z_index = 20
	ui.add_child(admin_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 7)
	admin_panel.add_child(layout)
	var heading := Label.new()
	heading.text = "PAINEL ADMINISTRADOR — TESTES"
	heading.add_theme_font_size_override("font_size", 18)
	layout.add_child(heading)
	var warning := Label.new()
	warning.text = "Ferramentas locais de teste: não consomem poções nem materiais."
	warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(warning)
	var selected_label := Label.new()
	selected_label.name = "AdminCharacterInfo"
	selected_label.text = "Personagem selecionado"
	layout.add_child(selected_label)
	admin_sequence_option = OptionButton.new()
	for sequence_number in range(9, -1, -1):
		admin_sequence_option.add_item("Sequência %d — %s" % [sequence_number, _sequence_title(sequence_number)], sequence_number)
	layout.add_child(admin_sequence_option)
	var set_sequence_button := Button.new()
	set_sequence_button.text = "Aplicar sequência selecionada"
	set_sequence_button.pressed.connect(_admin_set_selected_sequence)
	layout.add_child(set_sequence_button)
	var row := HBoxContainer.new()
	layout.add_child(row)
	var previous_button := Button.new()
	previous_button.text = "Avançar uma sequência"
	previous_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	previous_button.pressed.connect(_admin_advance_sequence)
	row.add_child(previous_button)
	var next_button := Button.new()
	next_button.text = "Recuar uma sequência"
	next_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next_button.pressed.connect(_admin_rewind_sequence)
	row.add_child(next_button)
	var tools_row := HBoxContainer.new()
	layout.add_child(tools_row)
	var resources_button := Button.new()
	resources_button.text = "Recursos de teste"
	resources_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resources_button.pressed.connect(_admin_grant_test_resources)
	tools_row.add_child(resources_button)
	var skills_button := Button.new()
	skills_button.text = "Equipar habilidades atuais"
	skills_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	skills_button.pressed.connect(_admin_equip_current_skills)
	tools_row.add_child(skills_button)
	var close_button := Button.new()
	close_button.text = "Fechar painel"
	close_button.pressed.connect(_toggle_admin_panel)
	layout.add_child(close_button)

func _toggle_admin_panel() -> void:
	if admin_panel == null:
		return
	admin_panel.visible = not admin_panel.visible
	if admin_panel.visible:
		_update_admin_panel()

func _update_admin_panel() -> void:
	if admin_panel == null or characters.is_empty():
		return
	var info := admin_panel.find_child("AdminCharacterInfo", true, false) as Label
	if info != null:
		var actor: Dictionary = characters[controlled_id]
		info.text = "Controlado: %s  •  %s" % [str(actor.get("name", "Personagem")), "Sequência %d — %s" % [int(actor.get("sequence", 10)), _sequence_title(int(actor.get("sequence", 10)))] if bool(actor.get("beyonder", false)) else "Humano"]
	if admin_sequence_option != null:
		var current_sequence: int = int(characters[controlled_id].get("sequence", 9))
		if current_sequence >= 0 and current_sequence <= 9:
			admin_sequence_option.select(9 - current_sequence)

func _admin_set_selected_sequence() -> void:
	if characters.is_empty() or admin_sequence_option == null:
		return
	var sequence_number: int = admin_sequence_option.get_selected_id()
	_admin_apply_sequence(sequence_number)

func _admin_advance_sequence() -> void:
	if characters.is_empty():
		return
	var actor: Dictionary = characters[controlled_id]
	var current_sequence: int = int(actor.get("sequence", 10)) if bool(actor.get("beyonder", false)) else 10
	if current_sequence <= 0:
		_set_message("Você já está na Sequência 0 — O Tolo.")
		return
	_admin_apply_sequence(current_sequence - 1)

func _admin_rewind_sequence() -> void:
	if characters.is_empty():
		return
	var actor: Dictionary = characters[controlled_id]
	var current_sequence: int = int(actor.get("sequence", 9)) if bool(actor.get("beyonder", false)) else 9
	if current_sequence >= 9:
		_set_message("Você já está na Sequência 9 — Vidente.")
		return
	_admin_apply_sequence(current_sequence + 1)

func _admin_apply_sequence(sequence_number: int) -> void:
	if characters.is_empty():
		return
	var actor: Dictionary = characters[controlled_id]
	actor["beyonder"] = true
	actor["pathway"] = "Tolo"
	actor["sequence"] = clampi(sequence_number, 0, 9)
	actor["spirituality"] = 900.0 if sequence_number == 0 else 650.0 if sequence_number <= 1 else 520.0 if sequence_number == 2 else 420.0 if sequence_number == 3 else 300.0
	actor["max_stamina"] = 500.0 if sequence_number == 0 else 150.0
	actor["stamina"] = float(actor["max_stamina"])
	actor["hp"] = int(actor.get("max_hp", 100))
	actor["downed"] = false
	seer_acting = 100.0
	clown_acting = 100.0
	magician_acting = 100.0
	marionettist_acting = 100.0
	bizarro_acting = 100.0
	scholar_acting = 100.0
	miracle_acting = 100.0
	attendant_acting = 100.0
	fool_acting = 100.0
	accumulated_wishes = maxi(accumulated_wishes, 12)
	if sequence_number <= 3 and historical_records.is_empty():
		_add_historical_record(creature_name)
		_add_historical_record("Beyonder Descontrolado")
	_build_beyonder_panel()
	_rebuild_skill_action_bar()
	_update_admin_panel()
	_set_message("ADMIN: %s agora está na Sequência %d — %s." % [str(actor.get("name", "Personagem")), sequence_number, _sequence_title(sequence_number)])

func _admin_equip_current_skills() -> void:
	if characters.is_empty() or not bool(characters[controlled_id].get("beyonder", false)):
		_set_message("Primeiro escolha uma sequência no painel Admin.")
		return
	var current_sequence: int = int(characters[controlled_id].get("sequence", 9))
	var all_skills: Array[String] = _skills_for_sequence(current_sequence)
	equipped_beyonder_skills.clear()
	var first_index: int = maxi(0, all_skills.size() - 2)
	for i in range(first_index, all_skills.size()):
		equipped_beyonder_skills.append(all_skills[i])
	_build_beyonder_panel()
	_rebuild_skill_action_bar()
	_set_message("Habilidades principais da Sequência %d equipadas." % current_sequence)

func _admin_grant_test_resources() -> void:
	moon_herb += 50
	creature_essence += 50
	clean_water += 50
	spiritual_fragments += 100
	investigation_evidence += 50
	accumulated_wishes = 12
	if not historical_records.is_empty():
		return
	_add_historical_record(creature_name)
	_add_historical_record("Beyonder Descontrolado")
	_set_message("ADMIN: materiais, fragmentos, evidências e desejos de teste adicionados.")

func _build_beyonder_panel() -> void:
	for old_child in beyonder_panel.get_children():
		beyonder_panel.remove_child(old_child)
		old_child.queue_free()
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 5)
	beyonder_panel.add_child(content)
	var heading := Label.new()
	heading.text = "CAMINHO DO TOLO — SEQUÊNCIA %d: %s" % [int(characters[controlled_id].get("sequence", 9)), _sequence_title(int(characters[controlled_id].get("sequence", 9)))]
	heading.add_theme_font_size_override("font_size", 15)
	content.add_child(heading)
	var explanation := Label.new()
	explanation.text = "Sequência 9 — Vidente. Duas habilidades ativas e duas passivas permanentes. As passivas não ocupam espaços de habilidade."
	explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(explanation)
	var active_heading := Label.new()
	active_heading.text = "HABILIDADES ATIVAS"
	content.add_child(active_heading)
	for skill in _skills_for_sequence(int(characters[controlled_id].get("sequence", 9))):
		var check := CheckButton.new()
		check.text = skill
		check.button_pressed = equipped_beyonder_skills.has(skill)
		check.toggled.connect(_on_beyonder_skill_toggled.bind(skill))
		content.add_child(check)
	var passive_heading := Label.new()
	passive_heading.text = "PASSIVAS (SEMPRE ATIVAS)"
	content.add_child(passive_heading)
	var passive_intuition := Label.new()
	passive_intuition.text = "• Intuição Espiritual — alerta quando uma ameaça se aproxima."
	content.add_child(passive_intuition)
	var passive_body := Label.new()
	var sequence_number: int = int(characters[controlled_id].get("sequence", 9))
	if sequence_number == 9:
		passive_body.text = "PASSIVAS: Intuição Espiritual — seta aponta para ameaça próxima; Espiritualidade Aprimorada — reserva espiritual maior."
	elif sequence_number == 8:
		passive_body.text = "PASSIVAS: Esquiva Instintiva — 20% de chance de desviar; Agilidade Sobrenatural — mais velocidade e menos gasto de estamina."
	elif sequence_number == 7:
		passive_body.text = "PASSIVAS: Corpo de Mágico — controle corporal superior; Reflexos Aprimorados — reação e esquiva melhores."
	elif sequence_number == 6:
		passive_body.text = "PASSIVAS: Memória de Aparência — memoriza rostos e vozes observados; Controle Corporal — equilíbrio, flexibilidade e movimentos precisos."
	elif sequence_number == 5:
		passive_body.text = "PASSIVAS: Percepção dos Fios — percebe seres vivos próximos; Controle Preciso — mantém uma marionete com menor esforço espiritual."
	elif sequence_number == 4:
		passive_body.text = "PASSIVAS: Corpo Bizarro — 35% menos dano recebido e movimentos 15% mais rápidos; Fios Ampliados — até 3 marionetes, maior alcance e controle mais econômico."
	elif sequence_number == 3:
		passive_body.text = "PASSIVAS: Arquivo Histórico — registra até 8 criaturas derrotadas; Conhecimento do Passado — projeções históricas recebem mais tempo e poder."
	elif sequence_number == 2:
		passive_body.text = "PASSIVAS: Acúmulo de Desejos — derrotar ameaças acumula desejos; Corpo de Milagre — seus milagres restauram vida e espiritualidade."
	elif sequence_number == 1:
		passive_body.text = "PASSIVAS: Conhecimento dos Mistérios — percebe ameaças sobrenaturais; Corpo Espiritual Elevado — reduz muito o dano recebido."
	else:
		passive_body.text = "PASSIVAS DIVINAS: Autoridade da Enganação — confunde os sentidos; Autoridade do Mistério — reduz o dano recebido e fortalece projeções e marionetes."
	passive_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(passive_body)
	var acting_status := Label.new()
	var acting_value: float = seer_acting
	if sequence_number == 8: acting_value = clown_acting
	elif sequence_number == 7: acting_value = magician_acting
	elif sequence_number == 6: acting_value = marionettist_acting
	elif sequence_number == 5: acting_value = bizarro_acting
	elif sequence_number == 4: acting_value = scholar_acting
	elif sequence_number == 3: acting_value = miracle_acting
	elif sequence_number == 2: acting_value = attendant_acting
	elif sequence_number == 1: acting_value = fool_acting
	acting_status.text = "Digestão da sequência atual: %d%%." % int(acting_value)
	acting_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(acting_status)
	var divination_button := Button.new()
	divination_button.text = "Realizar Adivinhação (3 evidências + 2 fragmentos)"
	divination_button.pressed.connect(_divination)
	content.add_child(divination_button)
	var close_button := Button.new()
	close_button.text = "Fechar"
	close_button.pressed.connect(func(): beyonder_panel.visible = false)
	content.add_child(close_button)

func _toggle_beyonder_panel() -> void:
	if not bool(characters[controlled_id].get("beyonder", false)):
		_set_message("Este personagem ainda não é um Beyonder.")
		return
	beyonder_panel.visible = not beyonder_panel.visible

func _on_beyonder_skill_toggled(enabled: bool, skill: String) -> void:
	if enabled:
		if equipped_beyonder_skills.size() >= 11:
			_set_message("Você atingiu o limite de habilidades ativas disponíveis.")
			_build_beyonder_panel()
			return
		if not equipped_beyonder_skills.has(skill):
			equipped_beyonder_skills.append(skill)
	else:
		equipped_beyonder_skills.erase(skill)
	_rebuild_skill_action_bar()

func _rebuild_skill_action_bar() -> void:
	if skill_action_bar == null:
		return
	for child in skill_action_bar.get_children():
		child.queue_free()
	if not bool(characters[controlled_id].get("beyonder", false)):
		return
	for skill in equipped_beyonder_skills:
		var button := Button.new()
		button.text = skill
		button.custom_minimum_size = Vector2(82, 34)
		button.add_theme_font_size_override("font_size", 10)
		button.pressed.connect(_use_beyonder_skill.bind(skill))
		skill_action_bar.add_child(button)

func _use_beyonder_skill(skill: String) -> void:
	if not bool(characters[controlled_id].get("beyonder", false)):
		_set_message("Somente Beyonders podem usar estas habilidades.")
		return
	match skill:
		"Visão Espiritual":
			_spiritual_vision()
		"Adivinhação":
			_divination()
		"Acrobacia":
			_seer_step()
		"Círculo de Chamas":
			_cast_flame_circle()
		"Substituição de Papel":
			_cast_paper_substitution()
		"Transformação Facial":
			_toggle_facial_disguise()
		"Mudança Corporal":
			_toggle_body_alteration()
		"Fios Espirituais":
			_start_spirit_threads()
		"Controle de Marionete":
			_toggle_marionette_control()
		"Troca de Marionete":
			_swap_with_marionette()
		"Controle Remoto":
			_toggle_remote_puppet_control()
		"Projeção Histórica":
			_summon_historical_projection()
		"Projeção de Si Mesmo":
			_summon_self_projection()
		"Concessão de Desejo":
			_grant_wish()
		"Milagre":
			_perform_miracle()
		"Passagem Espiritual":
			_open_spirit_passage()
		"Projeção de Autoridade":
			_project_authority()
		"Milagre Divino":
			_perform_divine_miracle()

func _sequence_title(sequence_number: int) -> String:
	match sequence_number:
		9: return "Vidente"
		8: return "Palhaço"
		7: return "Mágico"
		6: return "Sem Rosto"
		5: return "Marionetista"
		4: return "Feiticeiro Bizarro"
		3: return "Scholar of Yore"
		2: return "Invocador de Milagres"
		1: return "Atendente dos Mistérios"
		0: return "O Tolo"
	return "Desconhecida"

func _skills_for_sequence(sequence_number: int) -> Array[String]:
	var result: Array[String] = ["Visão Espiritual", "Adivinhação"]
	if sequence_number <= 8: result.append("Acrobacia")
	if sequence_number <= 7:
		result.append("Círculo de Chamas")
		result.append("Substituição de Papel")
	if sequence_number <= 6:
		result.append("Transformação Facial")
		result.append("Mudança Corporal")
	if sequence_number <= 5:
		result.append("Fios Espirituais")
		result.append("Controle de Marionete")
	if sequence_number <= 4:
		result.append("Troca de Marionete")
		result.append("Controle Remoto")
	if sequence_number <= 3:
		result.append("Projeção Histórica")
		result.append("Projeção de Si Mesmo")
	if sequence_number <= 2:
		result.append("Concessão de Desejo")
		result.append("Milagre")
	if sequence_number <= 1:
		result.append("Passagem Espiritual")
		result.append("Projeção de Autoridade")
	if sequence_number <= 0:
		result.append("Milagre Divino")
	return result

func _cast_flame_circle() -> void:
	if flame_circle_cooldown > 0.0:
		_set_message("Círculo de Chamas em recarga."); return
	var actor: Dictionary = characters[controlled_id]
	if float(actor.get("spirituality", 100.0)) < 25.0 or creature_defeated or actor.pos.distance_to(creature_pos) > 300.0:
		_set_message("Precisa de 25 de espiritualidade e um inimigo próximo."); return
	actor["spirituality"] = float(actor.get("spirituality", 100.0)) - 25.0
	flame_circle_time = 4.0
	flame_circle_cooldown = 12.0
	_set_message("Círculo de Chamas! O fogo sobrenatural envolve o inimigo.")

func _cast_paper_substitution() -> void:
	if paper_substitution_cooldown > 0.0:
		_set_message("Substituição de Papel em recarga."); return
	var actor: Dictionary = characters[controlled_id]
	if float(actor.get("spirituality", 100.0)) < 20.0:
		_set_message("Espiritualidade insuficiente."); return
	actor["spirituality"] = float(actor.get("spirituality", 100.0)) - 20.0
	var away: Vector2 = (actor.pos - creature_pos).normalized() if not creature_defeated else Vector2.RIGHT
	actor.pos = (actor.pos + away * 125.0).clamp(Vector2(32,32), Vector2(WORLD_W-32,WORLD_H-32))
	paper_substitution_cooldown = 10.0
	_set_message("Substituição de Papel! Uma figura de papel recebe o golpe enquanto você reaparece adiante.")
	queue_redraw()

func _status_text() -> String:
	var c: Dictionary = characters[controlled_id] if not characters.is_empty() else {}
	var stamina_text := ""
	if not c.is_empty():
		stamina_text = "\nEstamina %d/%d  •  %s" % [int(c.stamina), int(c.max_stamina), "Beyonder" if c.beyonder else "Humano"]
	var disguise_text := ""
	var puppet_text := "\nMarionetes: %d  •  Ordem: %s" % [marionettes.size(), "Atacar" if marionette_control_mode else "Seguir"] if not marionettes.is_empty() else ""
	var ascension_text := "\nDesejos: %d  •  Registros históricos: %d  •  Projeções: %d" % [accumulated_wishes, historical_records.size(), historical_projections.size()] if not c.is_empty() and bool(c.get("beyonder", false)) and int(c.get("sequence", 10)) <= 3 else ""
	if active_disguise != "":
		disguise_text = "\nIdentidade: %s  •  Suspeita: %d%%" % [active_disguise, int(disguise_suspicion)]
	return ("Dia %d  •  %02d:00  •  Sobreviventes %d\nMadeira %d   Comida %d   Pedra %d%s\nSucata %d   Cristal %d\nEstoque %d/%d  •  Erva %d  •  Água %d  •  Essência %d\nFragmentos: %d  •  Evidências: %d\nDigestão: %d%%  •  Controle: %d%%" % [day, int(hour), characters.size(), wood, food, stone, stamina_text, scrap, crystal, _stored_total(), _storage_capacity(), moon_herb, clean_water, creature_essence, spiritual_fragments, investigation_evidence, int(seer_acting), int(100.0 - loss_of_control)]) + disguise_text + puppet_text + ascension_text

func _process(delta: float) -> void:
	if control_mode and controlled_id >= 0:
		camera_pos = camera_pos.lerp(characters[controlled_id].pos, min(1.0, delta * 4.0))
	_clamp_camera()
	hour += delta * 0.18
	spiritual_vision_time = maxf(0.0, spiritual_vision_time - delta)
	flame_circle_time = maxf(0.0, flame_circle_time - delta)
	historical_projection_cooldown = maxf(0.0, historical_projection_cooldown - delta)
	self_projection_cooldown = maxf(0.0, self_projection_cooldown - delta)
	miracle_cooldown = maxf(0.0, miracle_cooldown - delta)
	spirit_passage_cooldown = maxf(0.0, spirit_passage_cooldown - delta)
	divine_miracle_cooldown = maxf(0.0, divine_miracle_cooldown - delta)
	authority_time = maxf(0.0, authority_time - delta)
	spirit_passage_time = maxf(0.0, spirit_passage_time - delta)
	_update_historical_projections(delta)
	spirit_thread_cooldown = maxf(0.0, spirit_thread_cooldown - delta)
	puppet_swap_cooldown = maxf(0.0, puppet_swap_cooldown - delta)
	if spirit_thread_targeting and not creature_defeated:
		spirit_thread_time += delta
		var max_thread_range: float = 260.0 if int(characters[controlled_id].get("sequence", 10)) <= 4 else 190.0
		if characters[controlled_id].pos.distance_to(creature_pos) > max_thread_range:
			spirit_thread_targeting = false
			spirit_thread_time = 0.0
			_set_message("Os fios espirituais se romperam: você se afastou demais.")
		elif spirit_thread_time >= (3.0 if int(characters[controlled_id].get("sequence", 10)) <= 4 else 4.0):
			_capture_creature_as_marionette()
	_update_marionettes(delta)
	disguise_suspicion = maxf(0.0, disguise_suspicion - delta * 1.5)
	flame_circle_cooldown = maxf(0.0, flame_circle_cooldown - delta)
	paper_substitution_cooldown = maxf(0.0, paper_substitution_cooldown - delta)
	if flame_circle_time > 0.0 and not creature_defeated and characters[controlled_id].pos.distance_to(creature_pos) < 100.0:
		creature_hp = maxi(0, creature_hp - int(12.0 * delta))
		region_creature_hp[current_region] = creature_hp
		if creature_hp <= 0: _on_creature_defeated(true)
	spiritual_vision_cooldown = maxf(0.0, spiritual_vision_cooldown - delta)
	precognition_time = maxf(0.0, precognition_time - delta)
	dodge_cooldown = maxf(0.0, dodge_cooldown - delta)
	player_attack_cooldown = maxf(0.0, player_attack_cooldown - delta)
	creature_attack_cooldown = maxf(0.0, creature_attack_cooldown - delta)
	_update_creature_ai(delta)
	intuition_warning_cooldown = maxf(0.0, intuition_warning_cooldown - delta)
	var intuition_active := false
	if controlled_id >= 0 and controlled_id < characters.size():
		var intuition_actor: Dictionary = characters[controlled_id]
		intuition_active = bool(intuition_actor.get("beyonder", false)) and str(intuition_actor.get("pathway", "")) == "Tolo" and int(intuition_actor.get("sequence", 10)) in [9, 5] and not creature_defeated and intuition_actor.pos.distance_to(creature_pos) < 300.0
	if is_instance_valid(intuition_indicator):
		intuition_indicator.visible = intuition_active
	loss_of_control = maxf(0.0, loss_of_control - delta * 0.12)
	if loss_of_control >= 100.0 and bool(characters[controlled_id].get("beyonder", false)):
		characters[controlled_id].hp = max(1, int(characters[controlled_id].hp) - 1)
		loss_of_control = 75.0
		_set_message("%s sofreu uma crise de perda de controle!" % str(characters[controlled_id].name))
	if hour >= 24.0:
		hour -= 24.0
		day += 1
		_update_creature_respawns()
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
		var actor: Dictionary = characters[controlled_id]
		if direction.length() > 0.05 and float(actor.stamina) > 0.0:
			var sequence_level: int = int(actor.get("sequence", 10)) if bool(actor.get("beyonder", false)) else 10
			var move_speed: float = 155.0 if float(actor.stamina) > 18.0 else 85.0
			if sequence_level <= 4:
				move_speed *= 1.15
			var stamina_cost: float = 5.0
			if sequence_level <= 8:
				move_speed *= 1.18
				stamina_cost *= 0.65
			if sequence_level <= 7:
				move_speed *= 1.08
				stamina_cost *= 0.85
			actor.pos += direction.normalized() * move_speed * delta
			actor.stamina = maxf(0.0, float(actor.stamina) - stamina_cost * delta)
		else:
			actor.stamina = minf(float(actor.max_stamina), float(actor.stamina) + 4.0 * delta)
		actor.pos.x = clamp(actor.pos.x, 32.0, WORLD_W - 32.0)
		actor.pos.y = clamp(actor.pos.y, 32.0, WORLD_H - 32.0)
		if actor.pos.x >= WORLD_W - 42.0 and absf(actor.pos.y - WORLD_H * 0.5) <= 86.0 and current_region < region_names.size() - 1:
			_change_region(1)
		elif actor.pos.x <= 42.0 and absf(actor.pos.y - WORLD_H * 0.5) <= 86.0 and current_region > 0:
			_change_region(-1)
	_reveal_fog()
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
		var actor: Dictionary = characters[i]
		actor["work_anim"] = float(actor.get("work_anim", 0.0)) + delta
		actor["working"] = false
		actor["moving"] = false
		var task: String = str(actor.get("task", ""))
		var carried: Dictionary = actor.get("cargo", {})
		if task == "" and _cargo_total(carried) > 0:
			var return_depot: Vector2 = _storage_position(int(actor.get("region", current_region)), actor.pos)
			if actor.pos.distance_to(return_depot) > 24.0:
				actor["moving"] = true
				actor["facing"] = (return_depot - actor.pos).normalized()
				actor.pos = actor.pos.move_toward(return_depot, 82.0 * delta)
			else:
				_deposit_cargo(actor)
			actor.stamina = minf(float(actor.max_stamina), float(actor.stamina) + 2.0 * delta)
			continue
		if task == "":
			actor.stamina = minf(float(actor.max_stamina), float(actor.stamina) + 5.0 * delta)
			continue
		# Personagens em outra região trabalham como uma equipe de expedição.
		if int(actor.get("region", 0)) != current_region:
			if bool(actor.resting):
				actor.stamina = minf(float(actor.max_stamina), float(actor.stamina) + 5.0 * delta)
				if float(actor.stamina) >= 70.0:
					actor.resting = false
				continue
			if float(actor.stamina) <= 20.0:
				actor.resting = true
				continue
			actor.work_timer = float(actor.work_timer) + delta
			if float(actor.work_timer) >= 3.0:
				actor.work_timer = 0.0
				var remote_cost: float = 7.0 if bool(actor.beyonder) else 12.0
				actor.stamina = maxf(0.0, float(actor.stamina) - remote_cost)
				_yield_resource(task, Vector2.ZERO, {}, int(actor.get("region", current_region)))
			continue
		# Na região atual, o personagem caminha até o recurso antes de trabalhar.
		if bool(actor.resting):
			actor.stamina = minf(float(actor.max_stamina), float(actor.stamina) + 5.0 * delta)
			if float(actor.stamina) >= 70.0:
				actor.resting = false
			continue
		if float(actor.stamina) <= 20.0:
			actor.resting = true
			continue
		var nodes: Array[Vector2] = _nodes_for(task)
		var cargo: Dictionary = actor.get("cargo", {})
		var cargo_total: int = _cargo_total(cargo)
		if cargo_total > 0 and (cargo_total >= 6 or nodes.is_empty()):
			var depot: Vector2 = _storage_position(int(actor.get("region", current_region)), actor.pos)
			if actor.pos.distance_to(depot) > 24.0:
				actor["moving"] = true
				actor["facing"] = (depot - actor.pos).normalized()
				actor.pos = actor.pos.move_toward(depot, 82.0 * delta)
				actor.stamina = maxf(0.0, float(actor.stamina) - 1.0 * delta)
			else:
				_deposit_cargo(actor)
				if _cargo_total(actor.get("cargo", {})) == 0:
					_set_message("%s guardou os materiais no estoque da colônia." % str(actor.name))
				else:
					actor["task"] = ""
					_set_message("Estoque cheio! Construa um Armazém para ampliar a capacidade.")
				continue
			continue
		if nodes.is_empty():
			actor["task"] = ""
			actor.work_timer = 0.0
			_set_message("%s terminou: não há mais recursos de %s nesta região." % [str(actor.name), task])
			continue
		var target: Vector2 = nodes[0]
		for node in nodes:
			if actor.pos.distance_to(node) < actor.pos.distance_to(target):
				target = node
		if actor.pos.distance_to(target) > 20.0:
			actor["moving"] = true
			actor["facing"] = (target - actor.pos).normalized()
			actor.pos = actor.pos.move_toward(target, 75.0 * delta)
			actor.stamina = maxf(0.0, float(actor.stamina) - 1.5 * delta)
		else:
			actor["working"] = true
			actor["facing"] = (target - actor.pos).normalized() if actor.pos.distance_to(target) > 0.1 else actor.get("facing", Vector2(1,0))
			actor.work_timer = float(actor.work_timer) + delta
			if float(actor.work_timer) >= 3.0:
				actor.work_timer = 0.0
				var work_cost: float = 7.0 if bool(actor.beyonder) else 12.0
				actor.stamina = maxf(0.0, float(actor.stamina) - work_cost)
				_yield_resource(task, target, actor)
				_set_message("%s coletou %s. Carga: %d/6." % [str(actor.name), task, _cargo_total(actor.get("cargo", {}))])

func _draw() -> void:
	var screen_center: Vector2 = get_viewport_rect().size / 2.0
	draw_set_transform(screen_center - camera_pos * zoom_level, 0.0, Vector2.ONE * zoom_level)
	_draw_world()
	_draw_trees()
	_draw_landmarks()
	_draw_buildings()
	_draw_characters()
	_draw_world_npcs()
	_draw_marionettes()
	_draw_historical_projections()
	_draw_spiritual_clues()
	_draw_region_exit()
	_draw_creature()
	_draw_ground_items()
	_draw_fog()
	if flame_circle_time > 0.0 and not creature_defeated:
		draw_arc(creature_pos, 55.0, 0.0, TAU, 40, Color("#ff8a3d"), 5.0)
		draw_arc(creature_pos, 66.0, 0.0, TAU, 40, Color("#ffd36b"), 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_world() -> void:
	var map_background: Color = Color("#17251b") if current_region == 0 else (Color("#29271f") if current_region == 1 else Color("#1b242d"))
	draw_rect(Rect2(0, 0, WORLD_W, WORLD_H), map_background)
	var grass: Array[Color] = [Color("#243b28"), Color("#293f2c"), Color("#203625"), Color("#2d432e"), Color("#263a29")]
	var view_size: Vector2 = get_viewport_rect().size / maxf(zoom_level, 0.1)
	var min_x: int = maxi(0, int(floor((camera_pos.x - view_size.x * 0.5) / TILE)) - 2)
	var max_x: int = mini(MAP_W - 1, int(ceil((camera_pos.x + view_size.x * 0.5) / TILE)) + 2)
	var min_y: int = maxi(0, int(floor((camera_pos.y - view_size.y * 0.5) / TILE)) - 2)
	var max_y: int = mini(MAP_H - 1, int(ceil((camera_pos.y + view_size.y * 0.5) / TILE)) + 2)
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var tile_pos := Vector2(x * TILE, y * TILE)
			var variant: int = posmod(x * 37 + y * 19 + x * y * 3, grass.size())
			var atlas_x: float = float(current_region * 96 + posmod(variant, 3) * 32)
			draw_texture_rect_region(TERRAIN_ATLAS, Rect2(tile_pos, Vector2(TILE, TILE)), Rect2(atlas_x, 0, TILE, TILE))
			if current_region == 2 and posmod(x * 7 + y * 11, 17) == 0:
				draw_circle(tile_pos + Vector2(16, 16), 3.0, Color("#7e9b9a", 0.45))
				draw_line(tile_pos + Vector2(3, 27), tile_pos + Vector2(14, 19), Color("#111a20", 0.7), 2.0)
			elif current_region == 1 and posmod(x * 5 + y * 13, 19) == 0:
				draw_rect(Rect2(tile_pos + Vector2(7, 7), Vector2(18, 2)), Color("#756548", 0.5))
				draw_rect(Rect2(tile_pos + Vector2(11, 12), Vector2(7, 3)), Color("#25231f", 0.55))
			var sx: float = float(posmod(x * 13 + y * 7, 23) + 4)
			var sy: float = float(posmod(x * 5 + y * 17, 21) + 5)
			draw_rect(Rect2(tile_pos + Vector2(sx, sy), Vector2(2, 2)), Color("#526345", 0.55))
			if posmod(x * 11 + y * 23, 9) == 0:
				draw_line(tile_pos + Vector2(8, 25), tile_pos + Vector2(11, 19), Color("#65744a", 0.8), 2.0)
	if current_region == 0:
		# Clareira irregular do primeiro abrigo.
		var clearing := PackedVector2Array([Vector2(540, 420), Vector2(610, 390), Vector2(790, 402), Vector2(870, 470), Vector2(860, 650), Vector2(770, 690), Vector2(570, 670), Vector2(520, 570)])
		draw_colored_polygon(clearing, Color("#596044", 0.38))
		# Trilha de terra que liga o abrigo à margem.
		draw_line(Vector2(748, 560), Vector2(700, 470), Color("#594b32"), 25.0)
		draw_line(Vector2(700, 470), Vector2(650, 390), Color("#594b32"), 21.0)
		draw_line(Vector2(748, 560), Vector2(700, 470), Color("#8b7650", 0.55), 2.0)
	# Rio sinuoso exclusivo da floresta inicial.
	if current_region == 0:
		for x in range(MAP_W):
			var river_y: float = 6.0 + sin(float(x) * 0.22) * 1.7
			var water := Rect2(x * TILE, river_y * TILE, TILE + 1, TILE * 2.0)
			draw_rect(Rect2(water.position + Vector2(-2, -5), water.size + Vector2(4, 10)), Color("#8b8054"))
			draw_rect(water, Color("#244e61"))
			draw_line(water.position + Vector2(2, 13), water.position + Vector2(27, 13), Color("#5e8990", 0.55), 2.0)
			if posmod(x, 4) == 0:
				draw_circle(water.position + Vector2(15, 42), 3.0, Color("#a1b4a0", 0.65))
		# Ponte de madeira cruzando o rio.
		draw_rect(Rect2(700, 145, 18, 58), Color("#493b2a"))
		for plank in range(6):
			draw_line(Vector2(700, 147 + plank * 10), Vector2(718, 147 + plank * 10), Color("#a18455"), 2.0)
		draw_line(Vector2(697, 145), Vector2(697, 203), Color("#30291f"), 3.0)
		draw_line(Vector2(721, 145), Vector2(721, 203), Color("#30291f"), 3.0)
	# Contorno do território.
	draw_rect(Rect2(0, 0, WORLD_W, WORLD_H), Color("#101812"), false, 6.0)

func _draw_trees() -> void:
	var view_size: Vector2 = get_viewport_rect().size / maxf(zoom_level, 0.1)
	var visible_rect := Rect2(camera_pos - view_size * 0.5 - Vector2(64, 64), view_size + Vector2(128, 128))
	for p in trees:
		if not visible_rect.has_point(p):
			continue
		draw_texture_rect_region(WORLD_PROPS, Rect2(p + Vector2(-16, -25), Vector2(32, 48)), Rect2(0, 0, 32, 48))
	for p in rocks:
		if not visible_rect.has_point(p):
			continue
		draw_texture_rect_region(WORLD_PROPS, Rect2(p + Vector2(-16, -16), Vector2(32, 32)), Rect2(32, 0, 32, 32))
	for p in bushes:
		if not visible_rect.has_point(p):
			continue
		draw_texture_rect_region(WORLD_PROPS, Rect2(p + Vector2(-16, -16), Vector2(32, 32)), Rect2(64, 0, 32, 32))
	for p in scrap_nodes:
		if not visible_rect.has_point(p):
			continue
		draw_circle(p + Vector2(2, 7), 10, Color("#151512", 0.5))
		draw_rect(Rect2(p + Vector2(-11, -5), Vector2(21, 11)), Color("#66513c"))
		draw_rect(Rect2(p + Vector2(-8, -9), Vector2(12, 5)), Color("#8b7659"))
		draw_line(p + Vector2(-8, -4), p + Vector2(8, 5), Color("#b28d60"), 2.0)
		draw_line(p + Vector2(8, -7), p + Vector2(-5, 7), Color("#393d3b"), 3.0)
	for p in crystal_nodes:
		if not visible_rect.has_point(p):
			continue
		draw_circle(p + Vector2(2, 7), 11, Color("#0d171b", 0.55))
		draw_colored_polygon(PackedVector2Array([p + Vector2(-11, 7), p + Vector2(-7, -5), p + Vector2(-2, -15), p + Vector2(2, -4), p + Vector2(8, -12), p + Vector2(11, 7)]), Color("#426e75"))
		draw_line(p + Vector2(-2, -12), p + Vector2(-2, 4), Color("#a8e0d8"), 2.0)
		draw_line(p + Vector2(7, -8), p + Vector2(8, 3), Color("#8dcac5"), 2.0)

func _draw_landmarks() -> void:
	for landmark in landmarks:
		if current_region == 1:
			draw_rect(Rect2(landmark + Vector2(-20, -14), Vector2(40, 30)), Color("#26231f"))
			draw_rect(Rect2(landmark + Vector2(-16, -10), Vector2(32, 22)), Color("#65513a"))
			draw_rect(Rect2(landmark + Vector2(-22, -18), Vector2(44, 8)), Color("#382c25"))
			draw_rect(Rect2(landmark + Vector2(-4, 2), Vector2(9, 12)), Color("#1b1b19"))
		else:
			draw_colored_polygon(PackedVector2Array([landmark + Vector2(0, -22), landmark + Vector2(10, 0), landmark + Vector2(0, 17), landmark + Vector2(-9, 0)]), Color("#4d858b"))
			draw_line(landmark + Vector2(0, -17), landmark + Vector2(0, 12), Color("#a2d5d1"), 2.0)

func _draw_buildings() -> void:
	for b in buildings:
		if int(b.get("region", 0)) != current_region:
			continue
		var r := Rect2(b.pos - b.size * 0.5, b.size)
		if str(b.kind) == "Armazém":
			draw_rect(Rect2(r.position + Vector2(3, 7), r.size), Color("#121811", 0.45))
			draw_rect(r, Color("#755332"))
			draw_rect(r, Color("#30251d"), false, 3.0)
			draw_colored_polygon(PackedVector2Array([Vector2(r.position.x - 5, r.position.y + 13), Vector2(r.position.x + r.size.x * 0.5, r.position.y - 12), Vector2(r.end.x + 5, r.position.y + 13)]), Color("#493226"))
			for crate_index in range(3):
				var crate_pos := r.position + Vector2(10 + crate_index * 24, 29)
				draw_rect(Rect2(crate_pos, Vector2(18, 18)), Color("#a47743"))
				draw_line(crate_pos + Vector2(2, 2), crate_pos + Vector2(16, 16), Color("#5b4028"), 2.0)
				draw_line(crate_pos + Vector2(16, 2), crate_pos + Vector2(2, 16), Color("#5b4028"), 2.0)
		elif str(b.kind) == "Plantação":
			draw_rect(r, Color("#4b3928"))
			for row in range(3):
				var y: float = r.position.y + 10 + row * 13
				draw_line(Vector2(r.position.x + 7, y), Vector2(r.end.x - 7, y), Color("#8c6940"), 3.0)
				for col in range(4):
					draw_circle(Vector2(r.position.x + 15 + col * 15, y - 3), 3.0, Color("#77934c"))
		else:
			draw_rect(Rect2(r.position + Vector2(3, 7), r.size), Color("#121811", 0.45))
			draw_rect(r, b.color)
			draw_rect(r, Color("#171a16"), false, 3.0)
			var roof := PackedVector2Array([Vector2(r.position.x - 5, r.position.y + 12), Vector2(r.position.x + r.size.x * 0.5, r.position.y - 13), Vector2(r.end.x + 5, r.position.y + 12)])
			draw_colored_polygon(roof, Color("#69452f") if str(b.kind) != "Laboratório" else Color("#373c50"))
			draw_line(roof[0], roof[1], Color("#a17a4d"), 2.0)
			draw_line(roof[1], roof[2], Color("#a17a4d"), 2.0)
			if str(b.kind) == "Laboratório":
				draw_rect(Rect2(r.position + Vector2(10, 18), Vector2(15, 17)), Color("#80b8b0"))
				draw_rect(Rect2(r.position + Vector2(34, 18), Vector2(15, 17)), Color("#80b8b0"))
				draw_circle(r.position + Vector2(r.size.x * 0.5, r.size.y - 10), 5.0, Color("#b77b42"))
			else:
				draw_rect(Rect2(r.position + Vector2(9, 23), Vector2(13, 13)), Color("#a7b7a0"))
				draw_rect(Rect2(r.position + Vector2(r.size.x - 22, 23), Vector2(13, 13)), Color("#a7b7a0"))
				draw_rect(Rect2(r.position + Vector2(r.size.x * 0.5 - 7, r.size.y - 23), Vector2(14, 23)), Color("#35271f"))
		draw_string(ThemeDB.fallback_font, r.position + Vector2(3, -17), str(b.kind), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#f0dfbd"))

func _character_title(c: Dictionary) -> String:
	var title: String = str(c.name)
	if int(c.get("id", -1)) == controlled_id and active_disguise != "":
		return "%s (disfarçado)" % active_disguise
	if bool(c.get("beyonder", false)):
		var pathway: String = str(c.get("pathway", "Desconhecido"))
		var sequence_number: int = int(c.get("sequence", 9))
		return "%s (%s • Seq. %d)" % [title, pathway, sequence_number]
	return "%s (Humano)" % title

func _draw_characters() -> void:
	for c in characters:
		if int(c.get("region", 0)) != current_region:
			continue
		var p: Vector2 = c.pos
		draw_circle(p + Vector2(1, 8), 7.0, Color("#0b100d", 0.55))
		var anim_phase: float = float(c.get("work_anim", 0.0)) * (9.0 if bool(c.get("working", false)) else 5.0)
		var walk_bob: float = sin(anim_phase) * 1.8 if bool(c.get("moving", false)) else 0.0
		var body_pos := p + Vector2(0, walk_bob)
		var outfit_color: Color = c.color
		var body_offset := Vector2(-6, -7)
		var body_size := Vector2(12, 17)
		if int(c.get("id", -1)) == controlled_id and active_disguise != "":
			outfit_color = active_disguise_color
			if body_alteration_active:
				body_offset = Vector2(-7, -9)
				body_size = Vector2(14, 20)
		draw_rect(Rect2(body_pos + body_offset, body_size), outfit_color)
		draw_rect(Rect2(body_pos + body_offset, Vector2(body_size.x, 4)), outfit_color.darkened(0.28))
		var leg_swing: float = sin(anim_phase) * 3.0 if bool(c.get("moving", false)) else 0.0
		draw_line(body_pos + Vector2(-3, 8), body_pos + Vector2(-4 - leg_swing, 16), Color("#332c27"), 3.0)
		draw_line(body_pos + Vector2(3, 8), body_pos + Vector2(4 + leg_swing, 16), Color("#332c27"), 3.0)
		if c == characters[controlled_id] and intuition_indicator != null and intuition_indicator.visible and not creature_defeated:
			var to_enemy: Vector2 = (creature_pos - p).normalized()
			var arrow_center: Vector2 = body_pos + to_enemy * 27.0
			var arrow_side: Vector2 = Vector2(-to_enemy.y, to_enemy.x)
			var arrow_tip: Vector2 = arrow_center + to_enemy * 9.0
			var arrow_base: Vector2 = arrow_center - to_enemy * 6.0
			draw_colored_polygon(PackedVector2Array([arrow_tip, arrow_base + arrow_side * 6.0, arrow_base - arrow_side * 6.0]), Color("#f0c66e"))
			draw_line(arrow_center - to_enemy * 8.0, arrow_center + to_enemy * 3.0, Color("#3a2a16"), 2.0)
		draw_circle(body_pos + Vector2(0, -10), 6, Color("#c49a78"))
		var facing: Vector2 = c.get("facing", Vector2(1,0)).normalized()
		var hand_start: Vector2 = body_pos + facing * 5.0 + Vector2(0, -2)
		if bool(c.get("working", false)):
			var swing: float = sin(anim_phase) * 7.0
			var tool_tip: Vector2 = hand_start + facing * 13.0 + Vector2(swing, -8.0 - absf(swing) * 0.35)
			draw_line(body_pos + Vector2(-5, -3), hand_start, Color("#c49a78"), 3.0)
			draw_line(hand_start, tool_tip, Color("#765536"), 2.5)
			if str(c.get("task", "")) == "madeira":
				draw_line(tool_tip, tool_tip + Vector2(5, -5), Color("#c2c7bd"), 4.0)
			elif str(c.get("task", "")) == "pedra" or str(c.get("task", "")) == "cristal":
				draw_line(tool_tip, tool_tip + Vector2(-5, -5), Color("#aeb7b2"), 4.0)
			elif str(c.get("task", "")) == "sucata":
				draw_line(tool_tip, tool_tip + Vector2(5, -5), Color("#c28b54"), 4.0)
			else:
				draw_circle(tool_tip, 3.0, Color("#7b9c45"))
		else:
			draw_line(body_pos + Vector2(-5, -3), body_pos + Vector2(-8, 3), Color("#c49a78"), 2.5)
			draw_line(body_pos + Vector2(5, -3), body_pos + Vector2(8, 3), Color("#c49a78"), 2.5)
		draw_rect(Rect2(p + Vector2(-6, -15), Vector2(12, 4)), Color("#302b29"))
		if c.id == controlled_id:
			draw_arc(p, 18, 0, TAU, 32, Color("#f2c96c"), 2.5)
		draw_string(ThemeDB.fallback_font, p + Vector2(-76, -25), _character_title(c), HORIZONTAL_ALIGNMENT_CENTER, 152, 11, Color("#f1e9d6"))
		var carried_amount: int = _cargo_total(c.get("cargo", {}))
		if carried_amount > 0:
			draw_rect(Rect2(p + Vector2(7, -7), Vector2(7, 9)), Color("#8c6038"))
			draw_line(p + Vector2(8, -4), p + Vector2(13, 1), Color("#d0a36b"), 2.0)
			draw_string(ThemeDB.fallback_font, p + Vector2(12, 17), str(carried_amount), HORIZONTAL_ALIGNMENT_LEFT, 18, 9, Color("#f1d29a"))
		var current_task: String = str(c.get("task", ""))
		if current_task != "":
			draw_string(ThemeDB.fallback_font, p + Vector2(-22, 27), "∞ " + current_task, HORIZONTAL_ALIGNMENT_CENTER, 60, 9, Color("#e6d49a"))
		if bool(c.get("beyonder", false)):
			draw_arc(p + Vector2(0, -2), 13, 0, TAU, 24, Color("#8bd5c5", 0.75), 1.5)
		if c.id == controlled_id:
			var stamina_ratio: float = float(c.stamina) / maxf(1.0, float(c.max_stamina))
			draw_rect(Rect2(p + Vector2(-12, 17), Vector2(24, 3)), Color("#182019"))
			draw_rect(Rect2(p + Vector2(-12, 17), Vector2(24 * stamina_ratio, 3)), Color("#d5bd69") if not bool(c.beyonder) else Color("#70c7bd"))
			var hp_ratio: float = float(c.hp) / maxf(1.0, float(c.get("max_hp", 100)))
			draw_rect(Rect2(p + Vector2(-12, 22), Vector2(24, 3)), Color("#271b1b"))
			draw_rect(Rect2(p + Vector2(-12, 22), Vector2(24 * hp_ratio, 3)), Color("#c94f54"))
			if bool(c.get("downed", false)):
				draw_string(ThemeDB.fallback_font, p + Vector2(-24, 39), "CAÍDO", HORIZONTAL_ALIGNMENT_CENTER, 48, 10, Color("#f28b82"))

func _reveal_fog() -> void:
	if characters.is_empty():
		return
	var revealed: Dictionary = explored_tiles_by_region[current_region]
	var reveal_centers: Array[Vector2] = []
	var actor: Dictionary = characters[controlled_id]
	if int(actor.get("region", 0)) == current_region:
		reveal_centers.append(actor.pos)
	if not creature_defeated:
		reveal_centers.append(creature_pos)
	for npc in world_npcs:
		if int(npc.get("region", 0)) == current_region and not bool(npc.get("recruited", false)):
			reveal_centers.append(npc.pos)
	if backpack_dropped and current_region == 0:
		reveal_centers.append(backpack_pos)
	for center in reveal_centers:
		var center_x: int = int(floor(center.x / TILE))
		var center_y: int = int(floor(center.y / TILE))
		for y in range(maxi(0, center_y - 8), mini(MAP_H, center_y + 9)):
			for x in range(maxi(0, center_x - 8), mini(MAP_W, center_x + 9)):
				if Vector2(x - center_x, y - center_y).length_squared() <= 64.0:
					revealed["%d:%d" % [x, y]] = true
	explored_tiles_by_region[current_region] = revealed

func _draw_fog() -> void:
	var view_size: Vector2 = get_viewport_rect().size / maxf(zoom_level, 0.1)
	var min_x: int = maxi(0, int(floor((camera_pos.x - view_size.x * 0.5) / TILE)) - 1)
	var max_x: int = mini(MAP_W - 1, int(ceil((camera_pos.x + view_size.x * 0.5) / TILE)) + 1)
	var min_y: int = maxi(0, int(floor((camera_pos.y - view_size.y * 0.5) / TILE)) - 1)
	var max_y: int = mini(MAP_H - 1, int(ceil((camera_pos.y + view_size.y * 0.5) / TILE)) + 1)
	var revealed: Dictionary = explored_tiles_by_region[current_region]
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			if not revealed.has("%d:%d" % [x, y]):
				draw_rect(Rect2(x * TILE, y * TILE, TILE, TILE), Color(0.015, 0.02, 0.025, 0.94))

func _precognition() -> void:
	if not bool(characters[controlled_id].get("beyonder", false)) or str(characters[controlled_id].get("pathway", "")) != "Tolo":
		_set_message("Somente um Beyonder do caminho do Tolo pode prever movimentos.")
		return
	if precognition_time > 0.0:
		_set_message("A previsão ainda está ativa.")
		return
	precognition_time = 5.0
	_set_message("Previsão Breve: você antecipa os movimentos da ameaça por 5 segundos.")
	queue_redraw()

func _spiritual_vision() -> void:
	if not bool(characters[controlled_id].get("beyonder", false)) or str(characters[controlled_id].get("pathway", "")) != "Tolo":
		_set_message("Somente um Beyonder do caminho do Vidente pode usar Visão Espiritual.")
		return
	if spiritual_vision_cooldown > 0.0:
		_set_message("Sua percepção precisa descansar. Aguarde %.1f segundos." % spiritual_vision_cooldown)
		return
	spiritual_vision_time = 8.0
	spiritual_vision_cooldown = 22.0
	_set_message("Visão Espiritual ativada! Procure marcas sobrenaturais brilhando pelo mapa.")
	queue_redraw()

func _draw_ground_items() -> void:
	if backpack_dropped and current_region == 0:
		var p := backpack_pos
		draw_circle(p + Vector2(0, 8), 17.0, Color("#090b0b", 0.6))
		draw_rect(Rect2(p + Vector2(-11, -9), Vector2(22, 20)), Color("#6c4a2d"))
		draw_rect(Rect2(p + Vector2(-8, -13), Vector2(16, 7)), Color("#987047"))
		draw_rect(Rect2(p + Vector2(-3, -8), Vector2(6, 18)), Color("#b38b51"))
		draw_string(ThemeDB.fallback_font, p + Vector2(-45, -20), "MOCHILA", HORIZONTAL_ALIGNMENT_CENTER, 90, 12, Color("#f2d69b"))

func _draw_spiritual_clues() -> void:
	var observer: Vector2 = characters[controlled_id].pos
	if tracked_clue.x >= 0.0:
		draw_line(observer, tracked_clue, Color("#e8c875", 0.72), 2.0)
		draw_arc(tracked_clue, 24.0, 0.0, TAU, 32, Color("#f2d17c"), 3.0)
	for clue in spiritual_clues:
		if discovered_spiritual_clues.has(clue):
			continue
		var distance: float = observer.distance_to(clue)
		if spiritual_vision_time > 0.0 and distance <= 420.0:
			draw_circle(clue, 15.0, Color(0.25, 0.85, 0.78, 0.18))
			draw_arc(clue, 18.0, 0.0, TAU, 32, Color(0.55, 1.0, 0.88, 0.95), 2.5)
			draw_line(clue + Vector2(-8, 0), clue + Vector2(8, 0), Color(0.75, 1.0, 0.92), 2.0)
			draw_line(clue + Vector2(0, -8), clue + Vector2(0, 8), Color(0.75, 1.0, 0.92), 2.0)
		elif distance <= 150.0:
			# Vestígio físico discreto: qualquer humano atento pode examiná-lo de perto.
			draw_circle(clue, 5.0, Color("#a99a78", 0.28))
			draw_arc(clue, 9.0, 0.0, TAU, 20, Color("#b9a985", 0.45), 1.2)

func _try_collect_spiritual_clue(p: Vector2) -> bool:
	for clue in spiritual_clues:
		if not discovered_spiritual_clues.has(clue) and p.distance_to(clue) <= 28.0 and characters[controlled_id].pos.distance_to(clue) <= 90.0:
			discovered_spiritual_clues.append(clue)
			spiritual_fragments += 1
			investigation_evidence += 1
			occult_notes_found += 1
			tracked_clue = Vector2(-1, -1)
			if bool(characters[controlled_id].get("beyonder", false)) and str(characters[controlled_id].get("pathway", "")) == "Tolo":
				if int(characters[controlled_id].get("sequence", 9)) == 9: seer_acting = minf(100.0, seer_acting + 8.0)
				elif int(characters[controlled_id].get("sequence", 9)) == 8: clown_acting = minf(100.0, clown_acting + 8.0)
				elif int(characters[controlled_id].get("sequence", 9)) == 7: magician_acting = minf(100.0, magician_acting + 8.0)
		elif int(characters[controlled_id].get("sequence", 9)) == 6: marionettist_acting = minf(100.0, marionettist_acting + 8.0)
				_set_message("Você investigou o vestígio como um Vidente: +1 fragmento, +1 evidência e Digestão +8%.")
			else:
				_set_message("Você encontrou um vestígio oculto: +1 fragmento e +1 evidência. Continue investigando para decifrar as anotações.")
			if occult_notes_found >= 2 and not formula_discovered:
				_set_message("As duas pistas formam parte de uma anotação sobre a poção do Vidente. Use Pesquisar para decifrá-la.")
			return true
	return false

func _seer_step() -> void:
	if dodge_cooldown > 0.0:
		_set_message("Você precisa recuperar o equilíbrio. %.1f s." % dodge_cooldown)
		return
	var actor: Dictionary = characters[controlled_id]
	if float(actor.stamina) < 15.0:
		_set_message("Você precisa de 15 pontos de estamina para executar o Passo do Vidente.")
		return
	var direction: Vector2 = move_vector
	if direction.length() < 0.1:
		if not creature_defeated and actor.pos.distance_to(creature_pos) < 150.0:
			direction = (actor.pos - creature_pos).normalized()
		else:
			direction = Vector2.RIGHT
	actor.pos += direction.normalized() * 150.0
	actor.pos.x = clampf(actor.pos.x, 32.0, WORLD_W - 32.0)
	actor.pos.y = clampf(actor.pos.y, 32.0, WORLD_H - 32.0)
	actor.stamina = maxf(0.0, float(actor.stamina) - 15.0)
	dodge_cooldown = 4.0
	player_attack_cooldown = maxf(player_attack_cooldown, 0.2)
	_set_message("Passo do Vidente! Você se reposicionou rapidamente e escapou do alcance do inimigo.")
	_reveal_fog()
	queue_redraw()

func _track_next_ingredient() -> void:
	var actor: Dictionary = characters[controlled_id]
	var nearest := Vector2(-1, -1)
	var nearest_distance := INF
	for clue in spiritual_clues:
		if discovered_spiritual_clues.has(clue):
			continue
		var distance: float = actor.pos.distance_to(clue)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = clue
	if nearest.x < 0.0:
		_set_message("Não há novos vestígios nesta região. Explore outra região para procurar ingredientes e pistas.")
		return
	tracked_clue = nearest
	var direction_name := "leste" if nearest.x > actor.pos.x else "oeste"
	if absf(nearest.y - actor.pos.y) > absf(nearest.x - actor.pos.x):
		direction_name = "sul" if nearest.y > actor.pos.y else "norte"
	_set_message("Você percebe um rastro espiritual ao %s, a aproximadamente %d metros. Pode conter pistas ou componentes da próxima poção." % [direction_name, int(nearest_distance / 32.0)])
	queue_redraw()

func _divination() -> void:
	if not bool(characters[controlled_id].get("beyonder", false)) or str(characters[controlled_id].get("pathway", "")) != "Tolo":
		_set_message("Somente um Vidente pode realizar esta adivinhação.")
		return
	if investigation_evidence < 3 or spiritual_fragments < 2:
		_set_message("Adivinhação exige 3 evidências e 2 fragmentos espirituais.")
		return
	investigation_evidence -= 3
	spiritual_fragments -= 2
	divination_unlocked = true
	seer_acting = minf(100.0, seer_acting + 12.0)
	loss_of_control = minf(100.0, loss_of_control + 5.0)
	_set_message("Adivinhação concluída: você previu uma ameaça na floresta. Digestão +12%, instabilidade +5%.")

func _beyonder_strike() -> void:
	if creature_defeated:
		_set_message("Não há alvo para seu golpe.")
		return
	var actor: Dictionary = characters[controlled_id]
	if actor.pos.distance_to(creature_pos) > 72.0:
		_set_message("Aproxime-se da criatura para usar o Golpe Beyonder.")
		return
	if float(actor.stamina) < 12.0:
		_set_message("Estamina insuficiente para o Golpe Beyonder.")
		return
	actor.stamina = maxf(0.0, float(actor.stamina) - 12.0)
	creature_hp = maxi(0, creature_hp - 35)
	region_creature_hp[current_region] = creature_hp
	loss_of_control = minf(100.0, loss_of_control + 6.0)
	if creature_hp <= 0:
		_on_creature_defeated(true)
	else:
		_set_message("Golpe Beyonder acertou! Vida da criatura: %d/%d." % [creature_hp, creature_max_hp])

func _attack_creature() -> void:
	if not control_mode:
		_set_message("Ative Controlar para atacar com o personagem.")
		return
	if bool(characters[controlled_id].get("downed", false)):
		_set_message("Este personagem está caído e não pode atacar.")
		return
	if creature_defeated:
		_set_message("A criatura já foi derrotada.")
		return
	if player_attack_cooldown > 0.0:
		return
	var actor: Dictionary = characters[controlled_id]
	if int(actor.get("sequence", 10)) <= 8 and bool(actor.get("beyonder", false)):
		if player_attack_cooldown > 0.0: return
		if float(actor.stamina) < 4.0:
			_set_message("Estamina insuficiente para atacar."); return
		player_attack_cooldown = 0.38
		actor.stamina = maxf(0.0, float(actor.stamina) - 4.0)
		var ranged_damage := 17 if int(actor.get("sequence", 10)) == 8 else 20
		creature_hp = maxi(0, creature_hp - ranged_damage)
		if int(actor.get("sequence", 10)) <= 7: creature_hp = maxi(0, creature_hp - 20)
		region_creature_hp[current_region] = creature_hp
		_set_message("Palhaço: faca precisa!" if int(actor.get("sequence", 10)) == 8 else "Mágico: sequência de facas e projéteis de ar!")
		if creature_hp <= 0: _on_creature_defeated(false)
		return
	if actor.pos.distance_to(creature_pos) > 68.0:
		_set_message("Aproxime-se da criatura para atacar."); return
	if float(actor.stamina) < 8.0:
		_set_message("Você está sem estamina para atacar.")
		return
	player_attack_cooldown = 0.45
	actor.stamina = maxf(0.0, float(actor.stamina) - 8.0)
	var attack_damage: int = 30 if spiritual_vision_time > 0.0 else 20
	creature_hp = maxi(0, creature_hp - attack_damage)
	region_creature_hp[current_region] = creature_hp
	if creature_hp <= 0:
		_on_creature_defeated(false)
	else:
		_set_message("Ataque físico acertou! Criatura: %d/%d de vida." % [creature_hp, creature_max_hp])
	queue_redraw()


func _cycle_character(direction: int) -> void:
	if characters.is_empty():
		return
	var candidates: Array[int] = []
	for i in range(characters.size()):
		if int(characters[i].get("region", 0)) == current_region:
			candidates.append(i)
	if candidates.size() <= 1:
		_set_message("Não há outro sobrevivente nesta região para selecionar.")
		return
	var current_index: int = candidates.find(controlled_id)
	if current_index < 0:
		current_index = 0
	else:
		current_index = posmod(current_index + direction, candidates.size())
	controlled_id = candidates[current_index]
	for j in range(characters.size()):
		characters[j]["selected"] = (j == controlled_id)
	_rebuild_skill_action_bar()
	if control_mode:
		move_vector = Vector2.ZERO
		_set_message("Agora você controla %s." % str(characters[controlled_id].name))
	else:
		_set_message("Selecionado: %s — %s." % [str(characters[controlled_id].name), str(characters[controlled_id].job)])
	if status_label != null:
		status_label.text = _status_text()
	queue_redraw()

func _creature_variant_name(region_id: int, variant_id: int) -> String:
	var variants: Array = [
		["Lobo Corrompido", "Parasita de Sombra", "Espantalho Vivo"],
		["Cadáver Errante", "Saqueador Possuído", "Sombra Faminta"],
		["Rastejante Cristalino", "Aranha de Névoa", "Guardião das Cavernas"]
	]
	return str(variants[region_id][posmod(variant_id, 3)])

func _creature_base_hp(region_id: int, variant_id: int) -> int:
	return [60, 85, 110][region_id] + posmod(variant_id, 3) * 15

func _on_creature_defeated(beyonder_kill: bool) -> void:
	creature_defeated = true
	var first_fallen_beyonder := current_region == 0 and not first_beyonder_defeated
	if first_fallen_beyonder:
		first_beyonder_defeated = true
		backpack_dropped = true
		backpack_pos = creature_pos
	region_creature_defeated[current_region] = true
	region_creature_hp[current_region] = 0
	region_creature_respawn_day[current_region] = day + 2
	region_creature_variant[current_region] = posmod(region_creature_variant[current_region] + 1, 3)
	spiritual_fragments += 2
	investigation_evidence += 1
	if bool(characters[controlled_id].get("beyonder", false)) and str(characters[controlled_id].get("pathway", "")) == "Tolo":
		if int(characters[controlled_id].get("sequence", 9)) == 9: seer_acting = minf(100.0, seer_acting + 10.0)
		elif int(characters[controlled_id].get("sequence", 9)) == 8: clown_acting = minf(100.0, clown_acting + 10.0)
		elif int(characters[controlled_id].get("sequence", 9)) == 7: magician_acting = minf(100.0, magician_acting + 10.0)
		elif int(characters[controlled_id].get("sequence", 9)) == 6: marionettist_acting = minf(100.0, marionettist_acting + 10.0)
		elif int(characters[controlled_id].get("sequence", 9)) == 5: bizarro_acting = minf(100.0, bizarro_acting + 10.0)
		elif int(characters[controlled_id].get("sequence", 9)) == 4: scholar_acting = minf(100.0, scholar_acting + 12.0)
		elif int(characters[controlled_id].get("sequence", 9)) == 3: miracle_acting = minf(100.0, miracle_acting + 12.0)
		elif int(characters[controlled_id].get("sequence", 9)) == 2: attendant_acting = minf(100.0, attendant_acting + 12.0)
		elif int(characters[controlled_id].get("sequence", 9)) == 1: fool_acting = minf(100.0, fool_acting + 12.0)
		if int(characters[controlled_id].get("sequence", 9)) <= 2:
			accumulated_wishes = mini(12, accumulated_wishes + 1)
		if int(characters[controlled_id].get("sequence", 9)) <= 3:
			_add_historical_record(creature_name)
	var essence_chance: float = 0.70 if current_region == 2 else (0.55 if current_region == 1 else 0.40)
	if first_fallen_beyonder:
		_set_message("O Beyonder Descontrolado caiu. Ele deixou uma MOCHILA no chão. Aproxime-se e toque nela para examinar o conteúdo.")
	elif randf() <= essence_chance:
		creature_essence += 1
		_set_message("%s derrotado! Essência obtida (%d%% de chance), 2 fragmentos e 1 evidência. Digestão +10%%." % [creature_name, int(essence_chance * 100.0)])
	else:
		_set_message("%s derrotado! Não deixou essência desta vez (%d%% de chance). Recebeu 2 fragmentos e 1 evidência." % [creature_name, int(essence_chance * 100.0)])
	if beyonder_kill:
		_set_message(message + " Golpe Beyonder confirmado.")
	if status_label != null:
		status_label.text = _status_text()
	queue_redraw()

func _apply_creature_profile(region_id: int) -> void:
	var variant_id: int = region_creature_variant[region_id]
	# Cada família tem um ritmo de combate próprio: caçador, emboscador ou brutamontes.
	if variant_id == 0:
		creature_move_speed = 82.0
		creature_attack_range = 34.0
		creature_attack_damage = 6 + region_id * 2
		creature_attack_cooldown = 1.25
	elif variant_id == 1:
		creature_move_speed = 108.0
		creature_attack_range = 42.0
		creature_attack_damage = 5 + region_id * 2
		creature_attack_cooldown = 1.0
	else:
		creature_move_speed = 48.0
		creature_attack_range = 48.0
		creature_attack_damage = 11 + region_id * 3
		creature_attack_cooldown = 2.0

func _update_creature_respawns() -> void:
	for region_id in range(region_names.size()):
		if region_creature_defeated[region_id] and region_creature_respawn_day[region_id] > 0 and day >= region_creature_respawn_day[region_id]:
			region_creature_defeated[region_id] = false
			region_creature_hp[region_id] = _creature_base_hp(region_id, region_creature_variant[region_id])
			if region_id == current_region:
				creature_defeated = false
				creature_max_hp = region_creature_hp[region_id]
				creature_hp = creature_max_hp
				creature_name = _creature_variant_name(region_id, region_creature_variant[region_id])
				_apply_creature_profile(region_id)
				creature_pos = Vector2(460, WORLD_H * 0.5) if region_id > 0 else Vector2(880, 470)
			_set_message("Uma nova presença sobrenatural surgiu em %s: %s." % [region_names[region_id], _creature_variant_name(region_id, region_creature_variant[region_id])])

func _update_creature_ai(delta: float) -> void:
	if creature_defeated:
		return
	var target_index := -1
	var nearest_distance := creature_aggro_range
	for i in range(characters.size()):
		var candidate: Dictionary = characters[i]
		if int(candidate.get("region", 0)) != current_region or bool(candidate.get("downed", false)):
			continue
		var distance: float = candidate.pos.distance_to(creature_pos)
		if distance < nearest_distance:
			nearest_distance = distance
			target_index = i
	if target_index == -1:
		return
	var target: Dictionary = characters[target_index]
	if nearest_distance > creature_attack_range:
		creature_pos = creature_pos.move_toward(target.pos, creature_move_speed * delta)
	elif creature_attack_cooldown <= 0.0:
		creature_attack_cooldown = 1.5
		var incoming_damage: int = creature_attack_damage
		if bool(target.get("beyonder", false)) and str(target.get("pathway", "")) == "Tolo":
			var target_sequence: int = int(target.get("sequence", 10))
			var damage_factor: float = 0.65 if target_sequence <= 4 else 0.8
			if target_sequence <= 1: damage_factor *= 0.65
			if target_sequence == 0: damage_factor *= 0.55
			incoming_damage = maxi(1, int(round(float(incoming_damage) * damage_factor)))
		if authority_time > 0.0:
			incoming_damage = maxi(1, int(round(float(incoming_damage) * 0.5)))
		if bool(target.get("beyonder", false)) and int(target.get("sequence", 10)) <= 8 and randf() < 0.20:
			_set_message("Esquiva Instintiva! O Palhaço desviou do golpe."); return
	var new_hp: int = maxi(0, int(target.hp) - incoming_damage)
		target.hp = new_hp
		if new_hp <= 0:
			target.downed = true
			target.task = ""
			_set_message("%s foi derrubado pela criatura! Derrote-a para proteger os sobreviventes." % str(target.name))
		else:
			_set_message("A criatura atacou %s! -%d de vida (%d/%d)." % [str(target.name), incoming_damage, new_hp, int(target.max_hp)])
		queue_redraw()


func _draw_creature() -> void:
	if creature_defeated:
		return
	if current_region == 0 and not first_beyonder_defeated:
		var p := creature_pos
		draw_circle(p + Vector2(0, 15), 22.0, Color("#100d12", 0.7))
		draw_rect(Rect2(p + Vector2(-12, -19), Vector2(24, 38)), Color("#29222d"))
		draw_rect(Rect2(p + Vector2(-9, -16), Vector2(18, 29)), Color("#514253"))
		draw_rect(Rect2(p + Vector2(-10, -27), Vector2(20, 12)), Color("#b18b75"))
		draw_rect(Rect2(p + Vector2(-11, -30), Vector2(22, 6)), Color("#201a25"))
		draw_line(p + Vector2(-8, -3), p + Vector2(-20, 13), Color("#b18b75"), 4.0)
		draw_line(p + Vector2(8, -3), p + Vector2(19, 12), Color("#b18b75"), 4.0)
		draw_circle(p + Vector2(-4, -22), 2.0, Color("#e7a5a0"))
		draw_circle(p + Vector2(4, -22), 2.0, Color("#e7a5a0"))
		draw_string(ThemeDB.fallback_font, p + Vector2(-90, -43), "BEYONDER DESCONTROLADO", HORIZONTAL_ALIGNMENT_CENTER, 180, 11, Color("#e9b7c8"))
		draw_rect(Rect2(p + Vector2(-30, 27), Vector2(60, 6)), Color("#241a20"))
		draw_rect(Rect2(p + Vector2(-30, 27), Vector2(60.0 * float(creature_hp) / float(creature_max_hp), 6)), Color("#b84e70"))
		return
	var variant_id: int = region_creature_variant[current_region]
	var palette: Array = [
		[Color("#594b50"), Color("#302a35"), Color("#e58c70")],
		[Color("#344c46"), Color("#1b2a2a"), Color("#8ce0b5")],
		[Color("#716044"), Color("#332b24"), Color("#e7c77d")]
	]
	var colors: Array = palette[posmod(variant_id, 3)]
	var body_color: Color = colors[0]
	var shade: Color = colors[1]
	var eye_color: Color = colors[2]
	draw_circle(creature_pos + Vector2(0, 13), 22.0, Color("#10130f", 0.65))
	match variant_id:
		0:
			# Caçador: corpo baixo, focinho e patas alongadas.
			draw_colored_polygon(PackedVector2Array([creature_pos + Vector2(-23,-5), creature_pos + Vector2(-10,-17), creature_pos + Vector2(13,-14), creature_pos + Vector2(25,-2), creature_pos + Vector2(15,10), creature_pos + Vector2(-17,10)]), body_color)
			draw_colored_polygon(PackedVector2Array([creature_pos + Vector2(9,-12), creature_pos + Vector2(15,-27), creature_pos + Vector2(21,-12)]), shade)
			draw_colored_polygon(PackedVector2Array([creature_pos + Vector2(-8,7), creature_pos + Vector2(-17,23), creature_pos + Vector2(-5,18)]), shade)
			draw_colored_polygon(PackedVector2Array([creature_pos + Vector2(10,7), creature_pos + Vector2(20,21), creature_pos + Vector2(22,8)]), shade)
			draw_circle(creature_pos + Vector2(15,-5), 3.5, eye_color)
		1:
			# Parasita/emboscador: núcleo suspenso e tentáculos.
			draw_circle(creature_pos, 13.0, shade)
			draw_circle(creature_pos, 9.0, body_color)
			for tentacle in range(6):
				var angle: float = TAU * float(tentacle) / 6.0
				var end_point: Vector2 = creature_pos + Vector2(cos(angle) * 27.0, sin(angle) * 27.0)
				draw_line(creature_pos + Vector2(cos(angle) * 8.0, sin(angle) * 8.0), end_point, body_color, 5.0)
				draw_circle(end_point, 3.0, shade)
			draw_circle(creature_pos + Vector2(-4,-2), 3.0, eye_color)
			draw_circle(creature_pos + Vector2(5,2), 3.0, eye_color)
		_:
			# Brutamontes: corpo alto, placas e braços pesados.
			draw_rect(Rect2(creature_pos + Vector2(-17,-22), Vector2(34,43)), shade)
			draw_rect(Rect2(creature_pos + Vector2(-13,-19), Vector2(26,36)), body_color)
			draw_rect(Rect2(creature_pos + Vector2(-26,-9), Vector2(10,24)), shade)
			draw_rect(Rect2(creature_pos + Vector2(16,-9), Vector2(10,24)), shade)
			draw_colored_polygon(PackedVector2Array([creature_pos + Vector2(-14,-18), creature_pos + Vector2(-20,-31), creature_pos + Vector2(-3,-23)]), body_color)
			draw_colored_polygon(PackedVector2Array([creature_pos + Vector2(14,-18), creature_pos + Vector2(20,-31), creature_pos + Vector2(3,-23)]), body_color)
			draw_rect(Rect2(creature_pos + Vector2(-11,15), Vector2(9,13)), shade)
			draw_rect(Rect2(creature_pos + Vector2(3,15), Vector2(9,13)), shade)
			draw_circle(creature_pos + Vector2(-6,-7), 3.0, eye_color)
			draw_circle(creature_pos + Vector2(6,-7), 3.0, eye_color)
	if precognition_time > 0.0:
		draw_arc(creature_pos, 36.0, 0.0, TAU, 32, Color("#f3c96b", 0.95), 3.0)
	draw_string(ThemeDB.fallback_font, creature_pos + Vector2(-75, -39), creature_name, HORIZONTAL_ALIGNMENT_CENTER, 150, 11, Color("#f0d8e4"))
	draw_rect(Rect2(creature_pos + Vector2(-24, 27), Vector2(48, 5)), Color("#241a20"))
	draw_rect(Rect2(creature_pos + Vector2(-24, 27), Vector2(48.0 * float(creature_hp) / float(creature_max_hp), 5)), Color("#d45b70"))
	draw_string(ThemeDB.fallback_font, creature_pos + Vector2(-28, 45), "%d/%d HP" % [creature_hp, creature_max_hp], HORIZONTAL_ALIGNMENT_CENTER, 56, 9, Color("#f0d8e4"))
func _region_resource_hint() -> String:
	match current_region:
		0:
			return "RECURSOS: MADEIRA • PEDRA • ALIMENTOS • ERVAS"
		1:
			return "RECURSOS: PEDRA • SUCATA • SUPRIMENTOS ANTIGOS"
		2:
			return "RECURSOS: CRISTAIS • FUNGOS • PEDRA"
	return "EXPLORAÇÃO"

func _change_region(direction: int) -> void:
	var next_region: int = clampi(current_region + direction, 0, region_names.size() - 1)
	if next_region == current_region:
		_set_message("Não há outra região nessa direção.")
		return
	current_region = next_region
	var actor: Dictionary = characters[controlled_id]
	actor["region"] = current_region
	actor["pos"] = Vector2(128.0, WORLD_H * 0.5) if direction > 0 else Vector2(WORLD_W - 128.0, WORLD_H * 0.5)
	camera_pos = actor.pos
	creature_pos = Vector2(460, WORLD_H * 0.5) if current_region > 0 else Vector2(880, 470)
	creature_max_hp = _creature_base_hp(current_region, region_creature_variant[current_region])
	creature_name = _creature_variant_name(current_region, region_creature_variant[current_region])
	_apply_creature_profile(current_region)
	creature_hp = region_creature_hp[current_region]
	creature_defeated = region_creature_defeated[current_region]
	_generate_world()
	if region_label != null:
		region_label.text = "REGIÃO %d/3  •  %s" % [current_region + 1, region_names[current_region].to_upper()]
	if region_info_label != null:
		region_info_label.text = _region_resource_hint()
	collection_panel.visible = false
	build_mode = ""
	_set_message("Você chegou a %s. Explore, reúna pistas e prepare uma nova base." % region_names[current_region])
	queue_redraw()

func _draw_region_exit() -> void:
	var gate_y: float = WORLD_H * 0.5
	if current_region < region_names.size() - 1:
		var gate_pos := Vector2(WORLD_W - 48.0, gate_y)
		draw_rect(Rect2(gate_pos + Vector2(-22, -34), Vector2(44, 68)), Color("#493d2d"))
		draw_rect(Rect2(gate_pos + Vector2(-16, -28), Vector2(32, 56)), Color("#18251f"))
		draw_arc(gate_pos + Vector2(0, -2), 24.0, PI, TAU, 24, Color("#b59b69"), 3.0)
		draw_string(ThemeDB.fallback_font, gate_pos + Vector2(-55, 52), "PRÓXIMA REGIÃO →", HORIZONTAL_ALIGNMENT_CENTER, 110, 10, Color("#e8d4a4"))
	if current_region > 0:
		var return_pos := Vector2(48.0, gate_y)
		draw_rect(Rect2(return_pos + Vector2(-22, -34), Vector2(44, 68)), Color("#493d2d"))
		draw_rect(Rect2(return_pos + Vector2(-16, -28), Vector2(32, 56)), Color("#18251f"))
		draw_string(ThemeDB.fallback_font, return_pos + Vector2(-55, 52), "← REGIÃO ANTERIOR", HORIZONTAL_ALIGNMENT_CENTER, 110, 10, Color("#e8d4a4"))

func _clamp_camera() -> void:
	var half_view: Vector2 = get_viewport_rect().size / (2.0 * maxf(zoom_level, 0.1))
	camera_pos.x = clampf(camera_pos.x, half_view.x, WORLD_W - half_view.x)
	camera_pos.y = clampf(camera_pos.y, half_view.y, WORLD_H - half_view.y)

func _zoom_in() -> void:
	zoom_level = min(1.5, zoom_level + 0.1)
	_clamp_camera()
	queue_redraw()

func _zoom_out() -> void:
	zoom_level = max(0.75, zoom_level - 0.1)
	_clamp_camera()
	queue_redraw()

func _toggle_control() -> void:
	control_mode = not control_mode
	if control_mode:
		_set_message("Você está controlando %s. Use o analógico ou WASD." % str(characters[controlled_id].name))
	else:
		move_vector = Vector2.ZERO
		_set_message("Controle automático ativado. O protagonista voltou à rotina.")
	queue_redraw()

func _cycle_build() -> void:
	var options := ["Casa", "Plantação", "Armazém"]
	if lab_unlocked:
		options.append("Laboratório")
	var idx := options.find(build_mode)
	build_mode = options[(idx+1)%options.size()]
	_set_message("Construção selecionada: %s. Toque no terreno livre para posicionar." % build_mode)

func _gather() -> void:
	collection_panel.visible = not collection_panel.visible
	if not collection_panel.visible:
		return
	var list := collection_panel.get_child(0) as VBoxContainer
	for child_index in range(list.get_child_count() - 1, 0, -1):
		list.get_child(child_index).queue_free()
	var actor: Dictionary = characters[controlled_id]
	var selected_name: String = str(actor.name)
	var title: Label = list.get_child(0) as Label
	title.text = "Coleta: " + selected_name
	var specialty_label := Label.new()
	specialty_label.text = "Especialidades: " + _specialty_text(actor)
	specialty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(specialty_label)
	var available_tasks: Array[String] = ["madeira", "pedra", "comida", "sucata", "cristal"]
	var task_labels: Dictionary = {"madeira":"Cortar madeira", "pedra":"Quebrar pedra", "comida":"Buscar alimentos", "sucata":"Vasculhar sucata", "cristal":"Extrair cristais"}
	for task in available_tasks:
		if _character_can_collect(actor, task) and not _nodes_for(task).is_empty():
			_add_button(list, str(task_labels[task]), _assign_collection.bind(task))
	if list.get_child_count() <= 2:
		var empty_label := Label.new()
		empty_label.text = "Nenhum recurso disponível para este personagem nesta região."
		empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		list.add_child(empty_label)
	_set_message("Escolha uma tarefa compatível com as especialidades de %s." % selected_name)

func _specialty_text(actor: Dictionary) -> String:
	var names: Dictionary = {"madeira":"madeira", "pedra":"pedra", "comida":"alimentos", "sucata":"sucata", "cristal":"cristais"}
	var labels: Array[String] = []
	for specialty in actor.get("specialties", []):
		labels.append(str(names.get(str(specialty), specialty)))
	return ", ".join(labels)

func _character_can_collect(actor: Dictionary, kind: String) -> bool:
	return actor.get("specialties", []).has(kind)

func _nodes_for(kind: String) -> Array[Vector2]:
	if kind == "madeira":
		return trees
	if kind == "pedra":
		return rocks
	if kind == "comida":
		return bushes
	if kind == "sucata":
		return scrap_nodes
	if kind == "cristal":
		return crystal_nodes
	return []

func _assign_collection(kind: String) -> void:
	var actor: Dictionary = characters[controlled_id]
	if not _character_can_collect(actor, kind):
		_set_message("%s não tem especialização para coletar %s." % [str(actor.name), kind])
		return
	if _nodes_for(kind).is_empty():
		_set_message("Não há recursos de %s nesta região." % kind)
		return
	actor["task"] = kind
	actor["work_timer"] = 0.0
	collection_panel.visible = false
	_set_message("%s iniciou a tarefa contínua: %s." % [str(actor.name), kind])

func _yield_resource(kind: String, target: Vector2 = Vector2.ZERO, actor: Dictionary = {}, region_id: int = -1) -> void:
	# Cada região possui materiais próprios e nós físicos removidos após a coleta.
	var yield_region: int = current_region if region_id < 0 else region_id
	var yields: Dictionary = {}
	match kind:
		"madeira":
			yields = {"madeira":3}
		"pedra":
			yields = {"pedra":2}
		"comida":
			yields = {"comida":2 if yield_region != 2 else 1, "erva":(1 if randf() < 0.65 else 0) if yield_region == 0 else 0, "agua":(1 if randf() < 0.60 else 0) if yield_region == 0 else 0}
		"sucata":
			yields = {"sucata":3}
		"cristal":
			yields = {"cristal":2, "erva":1}
	if actor.is_empty():
		for key in yields:
			_add_resource_to_storage(str(key), int(yields[key]))
	else:
		var cargo: Dictionary = actor.get("cargo", {})
		for key in yields:
			cargo[key] = int(cargo.get(key, 0)) + int(yields[key])
		actor["cargo"] = cargo
	if kind == "madeira" and target != Vector2.ZERO:
		trees.erase(target)
	elif kind == "pedra" and target != Vector2.ZERO:
		rocks.erase(target)
	elif kind == "comida" and target != Vector2.ZERO:
		bushes.erase(target)
	elif kind == "sucata" and target != Vector2.ZERO:
		scrap_nodes.erase(target)
	elif kind == "cristal" and target != Vector2.ZERO:
		crystal_nodes.erase(target)
	if status_label != null:
		status_label.text = _status_text()
	queue_redraw()

func _cargo_total(cargo: Dictionary) -> int:
	var total := 0
	for amount in cargo.values():
		total += int(amount)
	return total

func _stored_total() -> int:
	return wood + stone + food + scrap + crystal + moon_herb + clean_water + creature_essence

func _add_resource_to_storage(kind: String, amount: int) -> void:
	if kind == "madeira":
		wood += amount
	elif kind == "pedra":
		stone += amount
	elif kind == "comida":
		food += amount
	elif kind == "sucata":
		scrap += amount
	elif kind == "cristal":
		crystal += amount
	elif kind == "erva":
		moon_herb += amount
	elif kind == "agua":
		clean_water += amount

func _storage_capacity() -> int:
	var capacity := base_storage_capacity
	for building in buildings:
		if str(building.get("kind", "")) == "Armazém":
			capacity += warehouse_capacity
	return capacity

func _storage_position(region_id: int, from_pos: Vector2) -> Vector2:
	var chosen := Vector2(704, 544)
	var nearest := INF
	for building in buildings:
		if int(building.get("region", 0)) != region_id:
			continue
		if str(building.get("kind", "")) != "Abrigo" and str(building.get("kind", "")) != "Armazém":
			continue
		var distance: float = building.pos.distance_to(from_pos)
		if distance < nearest:
			nearest = distance
			chosen = building.pos + Vector2(0, building.size.y * 0.5 + 22)
	return chosen

func _deposit_cargo(actor: Dictionary) -> void:
	var cargo: Dictionary = actor.get("cargo", {})
	var free_space: int = maxi(0, _storage_capacity() - _stored_total())
	var keys: Array[String] = ["madeira", "pedra", "comida", "sucata", "cristal", "erva", "agua"]
	for key in keys:
		if free_space <= 0:
			break
		var amount: int = int(cargo.get(key, 0))
		var accepted: int = mini(amount, free_space)
		if key == "madeira":
			wood += accepted
		elif key == "pedra":
			stone += accepted
		elif key == "comida":
			food += accepted
		elif key == "sucata":
			scrap += accepted
		elif key == "cristal":
			crystal += accepted
		elif key == "erva":
			moon_herb += accepted
		elif key == "agua":
			clean_water += accepted
		cargo[key] = amount - accepted
		free_space -= accepted
	actor["cargo"] = cargo
	if status_label != null:
		status_label.text = _status_text()
	queue_redraw()

func _open_formula_notebook() -> void:
	if notebook_panel == null:
		return
	var formula_state := "DESCONHECIDA — %d/2 vestígios examinados" % mini(occult_notes_found, 2)
	if formula_discovered:
		formula_state = "DESCOBERTA"
	var lab_state := "projeto ainda bloqueado"
	if lab_unlocked:
		lab_state = "projeto liberado; construído nesta região: %s" % ("sim" if _has_lab_in_region(current_region) else "não")
	var potion_state := "não preparada"
	if potion_brewed:
		potion_state = "pronta para consumo pelo personagem selecionado"
	var recipe_text := "Investigue dois vestígios discretos no mundo. Aproxime-se e toque neles. Depois use Pesquisar para comparar as anotações.\n\nPesquisa: 4 madeiras + 2 pedras. Projeto do laboratório: 6 madeiras + 4 pedras."
	if formula_discovered:
		recipe_text = "RECEITA EXPERIMENTAL — 2 Ervas-da-lua + 1 Água limpa + 1 Essência de criatura.\nErva-da-lua: Floresta de Tingen, Buscar alimentos (65% por coleta).\nÁgua limpa: mesma coleta na floresta (60% por coleta).\nEssência: derrotar criaturas; chance de 40% na floresta, 55% na vila e 70% nas cavernas.\n\nConstrua o Laboratório nesta região. Depois use Pesquisar para preparar e novamente para consumir a poção com o personagem selecionado."
	var bestiary := "BESTIÁRIO\nFloresta: Lobo Corrompido, Parasita de Sombra, Espantalho Vivo.\nVila: Cadáver Errante, Saqueador Possuído, Sombra Faminta.\nCavernas: Rastejante Cristalino, Aranha de Névoa, Guardião das Cavernas.\nArquétipos: Caçador corre e persegue; Emboscador é rápido e ataca em intervalos curtos; Brutamontes é lento, resistente e causa mais dano. Cada um tem silhueta e cores próprias.\nUma criatura aparece por região. Após derrotá-la, outra variação surge depois de 2 dias no jogo.\nEssência: 40% / 55% / 70%, conforme a região."
	var progression := "PROGRESSÃO DO VIDENTE — SEQUÊNCIA 9\nAtuação: investigue vestígios como Vidente e realize adivinhações. Digestão atual: %d%%.\nInstabilidade atual: %d%%. Adivinhações e golpes Beyonder podem aumentar a instabilidade.\nA próxima sequência ainda precisa ser descoberta; não há receita de avanço inventada ou liberada neste estágio." % [int(seer_acting), int(loss_of_control)]
	notebook_body.text = "CADERNO DE INVESTIGAÇÃO\nFórmula: %s\nLaboratório: %s\nPoção: %s\n\n%s\n\n%s\n\n%s" % [formula_state, lab_state, potion_state, recipe_text, bestiary, progression]
	notebook_panel.visible = true

func _has_lab_in_region(region_id: int) -> bool:
	for building in buildings:
		if str(building.get("kind", "")) == "Laboratório" and int(building.get("region", 0)) == region_id:
			return true
	return false

func _research() -> void:
	if not formula_discovered:
		if occult_notes_found < 2:
			_set_message("Ainda faltam pistas. Encontre e examine pelo menos 2 vestígios ocultos no mundo antes de pesquisar.")
			return
		if wood < 4 or stone < 2:
			_set_message("Você encontrou as pistas. Precisa de 4 madeiras e 2 pedras para organizar as anotações.")
			return
		wood -= 4
		stone -= 2
		formula_discovered = true
		_set_message("Fórmula descoberta: Vidente — Sequência 9. Ingredientes: Erva-da-lua, Água limpa e Essência de criatura.")
	elif not lab_unlocked:
		if wood < 6 or stone < 4:
			_set_message("Fórmula descoberta! Junte 6 madeiras e 4 pedras para desbloquear o laboratório.")
			return
		wood -= 6
		stone -= 4
		lab_unlocked = true
		_set_message("Projeto do laboratório desbloqueado! Selecione Construir e coloque-o em um terreno livre.")
	elif not potion_brewed:
		if not _has_lab_in_region(current_region):
			_set_message("Construa o Laboratório nesta região antes de preparar a poção.")
			return
		if moon_herb < 2 or clean_water < 1 or creature_essence < 1:
			_set_message("Faltam ingredientes. Receita: 2 Ervas-da-lua, 1 Água limpa e 1 Essência de criatura. Veja o Caderno.")
			return
		moon_herb -= 2
		clean_water -= 1
		creature_essence -= 1
		potion_brewed = true
		_set_message("Poção de Vidente preparada no laboratório! Pesquise novamente para consumi-la.")
	else:
		var ascended: Dictionary = characters[controlled_id]
		if bool(ascended.get("beyonder", false)):
			_set_message("Este personagem já é um Beyonder. A poção não pode ser desperdiçada.")
			return
		potion_brewed = false
		ascended["beyonder"] = true
		ascended["pathway"] = "Tolo"
		ascended["sequence"] = 9
		ascended["max_stamina"] = 150.0
		ascended["stamina"] = 150.0
		seer_acting = 0.0
		loss_of_control = 0.0
		equipped_beyonder_skills = ["Visão Espiritual", "Adivinhação"]
		_build_beyonder_panel()
		_rebuild_skill_action_bar()
		_set_message("%s consumiu a poção! Vidente — Sequência 9. As habilidades e a digestão agora pertencem a este personagem." % str(ascended.name))
	status_label.text = _status_text()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			_toggle_control()
		elif event.keycode == KEY_B:
			_cycle_build()
		elif event.keycode == KEY_E:
			_gather()
		elif event.keycode == KEY_F8:
			_toggle_admin_panel()
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var world_pos: Vector2 = (event.position - get_viewport_rect().size / 2.0) / zoom_level + camera_pos
		_handle_world_click(world_pos)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
		zoom_level = min(1.5, zoom_level + 0.1)
		queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		zoom_level = max(0.75, zoom_level - 0.1)
		queue_redraw()

func _open_ground_backpack() -> void:
	if backpack_panel == null:
		backpack_panel = PanelContainer.new()
		backpack_panel.position = Vector2(270, 150)
		backpack_panel.custom_minimum_size = Vector2(420, 0)
		ui.add_child(backpack_panel)
	for child in backpack_panel.get_children():
		backpack_panel.remove_child(child)
		child.queue_free()
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	backpack_panel.add_child(content)
	var title := Label.new()
	title.text = "MOCHILA DO BEYONDER DESCONTROLADO"
	title.add_theme_font_size_override("font_size", 17)
	content.add_child(title)
	var details := Label.new()
	details.text = "Dentro há uma poção preparada e anotações manchadas. O rótulo indica: Vidente — Sequência 9. Beber é irreversível."
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(details)
	var drink := Button.new()
	drink.text = "Beber poção — Sequência 9"
	drink.pressed.connect(_drink_backpack_potion)
	content.add_child(drink)
	var close := Button.new()
	close.text = "Fechar"
	close.pressed.connect(func(): backpack_panel.visible = false)
	content.add_child(close)
	backpack_panel.visible = true

func _drink_backpack_potion() -> void:
	if not backpack_dropped or bool(characters[controlled_id].get("beyonder", false)):
		_set_message("A poção não pode ser consumida por este personagem.")
		return
	var ascended: Dictionary = characters[controlled_id]
	ascended["beyonder"] = true
	ascended["pathway"] = "Tolo"
	ascended["sequence"] = 9
	ascended["max_stamina"] = 150.0
	ascended["stamina"] = 150.0
	seer_acting = 0.0
	loss_of_control = 0.0
	equipped_beyonder_skills = ["Visão Espiritual", "Adivinhação"]
	backpack_dropped = false
	backpack_panel.visible = false
	_build_beyonder_panel()
	_rebuild_skill_action_bar()
	_set_message("Você bebeu a poção da mochila. Caminho do Tolo — Vidente, Sequência 9! Duas habilidades e duas passivas foram despertadas.")
	if status_label != null:
		status_label.text = _status_text()
	queue_redraw()

func _initialize_world_npcs() -> void:
	world_npcs = [
		{"name":"Elias", "region":0, "pos":Vector2(820, 620), "role":"Recruta", "color":Color("#6e8291"), "dialogue":"Sou um lenhador de Tingen. Perdi meu grupo na floresta. Posso ajudar a reconstruir o abrigo se houver comida e ferramentas." ,"recruited":false},
		{"name":"Nara", "region":1, "pos":Vector2(420, 1430), "role":"Comerciante", "color":Color("#b18b55"), "dialogue":"Viajo entre os povoados recolhendo materiais. Troco suprimentos por sucata e cristais." ,"recruited":false},
		{"name":"Alda", "region":1, "pos":Vector2(600, 1510), "role":"Recruta", "color":Color("#8c718d"), "dialogue":"Conheço os caminhos da vila e sei identificar ervas. Não vou me juntar a qualquer grupo: preciso ver que vocês conseguem sobreviver." ,"recruited":false},
		{"name":"O Homem Misterioso", "region":1, "pos":Vector2(900, 1280), "role":"Mentor do Tolo", "color":Color("#39364d"), "dialogue":"O caminho do Tolo ainda guarda muitos segredos.", "recruited":false},
		{"name":"Darian", "region":1, "pos":Vector2(1840, 1460), "role":"Guarda da Cidade", "color":Color("#536b78"), "dialogue":"O arquivo da cidade está fechado. Apenas funcionários e membros autorizados podem passar.", "recruited":false},
		{"name":"Silas", "region":1, "pos":Vector2(2320, 1460), "role":"Agente da Facção", "color":Color("#725b83"), "dialogue":"Não deveria estar falando comigo aqui. Há coisas escondidas nos registros da cidade.", "recruited":false}
	]

func _draw_world_npcs() -> void:
	if current_region == 1:
		draw_rect(Rect2(Vector2(2820, 1390), Vector2(170, 140)), Color("#37313b"))
		draw_rect(Rect2(Vector2(2832, 1402), Vector2(146, 116)), Color("#51475a"))
		draw_rect(Rect2(Vector2(2880, 1440), Vector2(50, 90)), Color("#211d29"))
		draw_string(ThemeDB.fallback_font, Vector2(2800, 1372), "ARQUIVO RESTRITO", HORIZONTAL_ALIGNMENT_CENTER, 210, 13, Color("#e8d3a5"))
	for npc in world_npcs:
		if int(npc.get("region", 0)) != current_region or bool(npc.get("recruited", false)):
			continue
		var p: Vector2 = npc.pos
		var cloth: Color = npc.color
		draw_circle(p + Vector2(1, 8), 8.0, Color("#0b100d", 0.5))
		draw_rect(Rect2(p + Vector2(-6, -7), Vector2(12, 17)), cloth)
		draw_rect(Rect2(p + Vector2(-6, -7), Vector2(12, 4)), cloth.darkened(0.35))
		draw_rect(Rect2(p + Vector2(-4, 7), Vector2(3, 9)), Color("#332b28"))
		draw_rect(Rect2(p + Vector2(2, 7), Vector2(3, 9)), Color("#332b28"))
		draw_circle(p + Vector2(0, -11), 6.0, Color("#c49a78"))
		draw_rect(Rect2(p + Vector2(-7, -18), Vector2(14, 4)), Color("#332d2b"))
		draw_string(ThemeDB.fallback_font, p + Vector2(-62, -28), str(npc.name), HORIZONTAL_ALIGNMENT_CENTER, 124, 11, Color("#f1e9d6"))
		draw_string(ThemeDB.fallback_font, p + Vector2(-62, 31), "FALAR", HORIZONTAL_ALIGNMENT_CENTER, 124, 9, Color("#e7cb83"))

func _toggle_social_panel() -> void:
	if social_panel == null:
		return
	social_panel.visible = not social_panel.visible
	if social_panel.visible:
		var content := VBoxContainer.new()
		for child in social_panel.get_children():
			social_panel.remove_child(child)
			child.queue_free()
		social_panel.add_child(content)
		var heading := Label.new()
		heading.text = "PESSOAS E CONTATOS"
		content.add_child(heading)
		var found := false
		for i in range(world_npcs.size()):
			var npc: Dictionary = world_npcs[i]
			if int(npc.get("region", 0)) == current_region and not bool(npc.get("recruited", false)):
				found = true
				var talk := Button.new()
				talk.text = "%s — %s" % [str(npc.name), str(npc.role)]
				talk.pressed.connect(_open_npc_interaction.bind(i))
				content.add_child(talk)
		if not found:
			var none := Label.new()
			none.text = "Nenhum contato disponível nesta região. Explore para encontrar pessoas."
			none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			content.add_child(none)
		var close := Button.new()
		close.text = "Fechar"
		close.pressed.connect(func(): social_panel.visible = false)
		content.add_child(close)

func _open_npc_interaction(npc_index: int) -> void:
	if npc_index < 0 or npc_index >= world_npcs.size():
		return
	social_npc_index = npc_index
	var npc: Dictionary = world_npcs[npc_index]
	social_panel.visible = true
	for child in social_panel.get_children():
		social_panel.remove_child(child)
		child.queue_free()
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 5)
	social_panel.add_child(content)
	var heading := Label.new()
	heading.text = "%s — %s" % [str(npc.name), str(npc.role)]
	heading.add_theme_font_size_override("font_size", 17)
	content.add_child(heading)
	var dialogue := Label.new()
	dialogue.text = str(npc.dialogue)
	dialogue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(dialogue)
	if bool(characters[controlled_id].get("beyonder", false)) and str(characters[controlled_id].get("pathway", "")) == "Tolo" and int(characters[controlled_id].get("sequence", 10)) == 6:
		var observe_button := Button.new()
		observe_button.text = "Observar e memorizar identidade"
		observe_button.pressed.connect(_remember_npc_identity.bind(npc_index))
		content.add_child(observe_button)
	if str(npc.role) == "Guarda da Cidade":
		var checkpoint_button := Button.new()
		checkpoint_button.text = "Passar pelo posto de controle"
		checkpoint_button.pressed.connect(_attempt_guard_checkpoint)
		content.add_child(checkpoint_button)
	elif str(npc.role) == "Mentor do Tolo":
		var mentor_button := Button.new()
		if not bool(characters[controlled_id].get("beyonder", false)) or str(characters[controlled_id].get("pathway", "")) != "Tolo":
			mentor_button.text = "Conversar"
			mentor_button.pressed.connect(func(): _set_message("O homem diz: Tenho algo aqui, mas primeiro você precisa se tornar um Vidente."))
		elif int(characters[controlled_id].get("sequence", 10)) == 9:
			mentor_button.text = "Desafiar — Sequência 8"
			mentor_button.pressed.connect(_mentor_sequence_eight)
		elif int(characters[controlled_id].get("sequence", 10)) == 8:
			mentor_button.text = "Pedir orientação — Sequência 7"
			mentor_button.pressed.connect(_mentor_sequence_seven)
		elif int(characters[controlled_id].get("sequence", 10)) == 7:
			mentor_button.text = "Pedir poção — Sequência 6"
			mentor_button.pressed.connect(_mentor_sequence_six)
		elif int(characters[controlled_id].get("sequence", 10)) == 6:
			mentor_button.text = "Pedir poção — Sequência 5"
			mentor_button.pressed.connect(_mentor_sequence_five)
		elif int(characters[controlled_id].get("sequence", 10)) == 5:
			mentor_button.text = "Pedir poção — Sequência 4"
			mentor_button.pressed.connect(_mentor_sequence_four)
		elif int(characters[controlled_id].get("sequence", 10)) == 4:
			mentor_button.text = "Pedir poção — Sequência 3"
			mentor_button.pressed.connect(_mentor_sequence_three)
		elif int(characters[controlled_id].get("sequence", 10)) == 3:
			mentor_button.text = "Pedir poção — Sequência 2"
			mentor_button.pressed.connect(_mentor_sequence_two)
		elif int(characters[controlled_id].get("sequence", 10)) == 2:
			mentor_button.text = "Pedir poção — Sequência 1"
			mentor_button.pressed.connect(_mentor_sequence_one)
		elif int(characters[controlled_id].get("sequence", 10)) == 1:
			mentor_button.text = "Ascender — Sequência 0"
			mentor_button.pressed.connect(_mentor_sequence_zero)
		else:
			mentor_button.text = "Você já recebeu minha orientação"
		content.add_child(mentor_button)
	elif str(npc.role) == "Recruta":
		var recruit := Button.new()
		recruit.text = "Convidar para a colônia (8 comida + 4 madeira)" if int(npc.region) == 0 else "Convidar para a colônia (8 comida + 5 sucata)"
		recruit.pressed.connect(_recruit_world_npc.bind(npc_index))
		content.add_child(recruit)
	elif str(npc.role) == "Comerciante":
		var food_trade := Button.new()
		food_trade.text = "Trocar 4 sucatas por 6 comidas"
		food_trade.pressed.connect(_trade_with_npc.bind("food"))
		content.add_child(food_trade)
		var essence_trade := Button.new()
		essence_trade.text = "Trocar 3 cristais por 1 essência"
		essence_trade.pressed.connect(_trade_with_npc.bind("essence"))
		content.add_child(essence_trade)
		var water_trade := Button.new()
		water_trade.text = "Trocar 3 comidas por 1 água limpa"
		water_trade.pressed.connect(_trade_with_npc.bind("water"))
		content.add_child(water_trade)
	var close := Button.new()
	close.text = "Encerrar conversa"
	close.pressed.connect(func(): social_panel.visible = false)
	content.add_child(close)

func _mentor_sequence_eight() -> void:
	var actor: Dictionary = characters[controlled_id]
	if seer_acting < 100.0:
		_set_message("O homem diz: Tenho algo aqui, mas você precisa digerir sua poção de Vidente primeiro."); return
	var won: bool = int(actor.get("hp", 100)) >= 50 and not bool(actor.get("downed", false))
	actor["sequence"] = 8
	actor["max_stamina"] = 180.0
	actor["stamina"] = 180.0
	actor["spirituality"] = 120.0
	clown_acting = 0.0
	equipped_beyonder_skills = ["Visão Espiritual", "Adivinhação", "Acrobacia"]
	_build_beyonder_panel(); _rebuild_skill_action_bar()
	_set_message(("Você venceu o desafio. " if won else "Você perdeu. O homem diz: Isso deve ajudar. ") + "Ele entregou a poção de Palhaço — Sequência 8.")

func _mentor_sequence_seven() -> void:
	var actor: Dictionary = characters[controlled_id]
	if clown_acting < 100.0:
		_set_message("O homem diz: digira a poção de Palhaço primeiro."); return
	if moon_herb < 2 or creature_essence < 2 or clean_water < 1:
		_set_message("O mentor revela os componentes: 2 Ervas-da-lua, 2 Essências de criatura e 1 Água limpa."); return
	moon_herb -= 2; creature_essence -= 2; clean_water -= 1
	actor["sequence"] = 7
	actor["spirituality"] = 150.0
	actor["max_stamina"] = 210.0; actor["stamina"] = 210.0
	equipped_beyonder_skills = ["Visão Espiritual", "Adivinhação", "Acrobacia", "Círculo de Chamas", "Substituição de Papel"]
	_build_beyonder_panel(); _rebuild_skill_action_bar()
	_set_message("Com a ajuda do mentor, você preparou a poção de Mágico — Sequência 7!")


func _start_spirit_threads() -> void:
	var actor: Dictionary = characters[controlled_id]
	var actor_sequence: int = int(actor.get("sequence", 10))
	if actor_sequence > 5:
		_set_message("Fios Espirituais exige a Sequência 5 ou superior.")
		return
	var puppet_limit: int = 3 if actor_sequence <= 4 else 1
	if marionettes.size() >= puppet_limit:
		_set_message("Você já atingiu seu limite de %d marionete(s)." % puppet_limit)
		return
	if spirit_thread_cooldown > 0.0:
		_set_message("Os fios espirituais ainda estão se recuperando.")
		return
	var thread_range: float = 260.0 if actor_sequence <= 4 else 190.0
	if creature_defeated or actor.pos.distance_to(creature_pos) > thread_range:
		_set_message("Aproxime-se de uma criatura viva para alcançar seus fios espirituais.")
		return
	if creature_hp > int(float(creature_max_hp) * 0.35):
		_set_message("Enfraqueça a criatura até ela ficar com 35% da vida ou menos.")
		return
	var thread_cost: float = 18.0 if actor_sequence <= 4 else 24.0
	if float(actor.get("spirituality", 100.0)) < thread_cost:
		_set_message("Espiritualidade insuficiente: são necessários %.0f pontos." % thread_cost)
		return
	actor["spirituality"] = float(actor.get("spirituality", 100.0)) - thread_cost
	spirit_thread_targeting = true
	spirit_thread_time = 0.0
	_set_message("Fios conectados! Fique perto por %.0f segundos para dominar a criatura." % (3.0 if actor_sequence <= 4 else 4.0))

func _capture_creature_as_marionette() -> void:
	spirit_thread_targeting = false
	spirit_thread_time = 0.0
	spirit_thread_cooldown = 18.0
	var captured_name: String = creature_name
	marionettes.append({"name":captured_name, "pos":creature_pos + Vector2(42, 0), "region":current_region, "mode":"seguir", "attack_cooldown":0.0})
	creature_defeated = true
	region_creature_defeated[current_region] = true
	region_creature_hp[current_region] = 0
	region_creature_respawn_day[current_region] = day + 2
	region_creature_variant[current_region] = posmod(region_creature_variant[current_region] + 1, 3)
	marionettist_acting = minf(100.0, marionettist_acting + 20.0)
	if int(characters[controlled_id].get("sequence", 10)) == 5:
		bizarro_acting = minf(100.0, bizarro_acting + 15.0)
	_set_message("%s agora é sua marionete permanente! Ela seguirá você e poderá atacar por sua ordem." % captured_name)
	queue_redraw()

func _toggle_marionette_control() -> void:
	if marionettes.is_empty():
		_set_message("Você ainda não possui marionetes. Enfraqueça uma criatura e use Fios Espirituais.")
		return
	marionette_control_mode = not marionette_control_mode
	for i in range(marionettes.size()):
		marionettes[i]["mode"] = "atacar" if marionette_control_mode else "seguir"
	_set_message("Ordem: " + ("atacar a criatura próxima" if marionette_control_mode else "seguir e proteger você") + ".")

func _update_marionettes(delta: float) -> void:
	for i in range(marionettes.size()):
		var puppet: Dictionary = marionettes[i]
		if int(puppet.get("region", 0)) != current_region:
			continue
		puppet["attack_cooldown"] = maxf(0.0, float(puppet.get("attack_cooldown", 0.0)) - delta)
		var actor_pos: Vector2 = characters[controlled_id].pos
		if str(puppet.get("mode", "seguir")) in ["atacar", "remoto"] and not creature_defeated:
			if puppet.pos.distance_to(creature_pos) > 48.0:
				puppet.pos = puppet.pos.move_toward(creature_pos, 105.0 * delta)
			elif float(puppet.get("attack_cooldown", 0.0)) <= 0.0:
				puppet["attack_cooldown"] = 1.4
				var puppet_damage: int = 16 if str(puppet.get("mode", "")) == "remoto" else 8
				creature_hp = maxi(0, creature_hp - puppet_damage)
				region_creature_hp[current_region] = creature_hp
				if creature_hp <= 0:
					_on_creature_defeated(false)
		else:
			var follow_point: Vector2 = actor_pos + Vector2(-36.0 - float(i) * 18.0, 24.0 + float(i % 2) * 18.0)
			if puppet.pos.distance_to(follow_point) > 42.0:
				puppet.pos = puppet.pos.move_toward(follow_point, 120.0 * delta)
		marionettes[i] = puppet

func _draw_marionettes() -> void:
	for puppet in marionettes:
		if int(puppet.get("region", 0)) != current_region:
			continue
		var p: Vector2 = puppet.pos
		draw_line(p + Vector2(-18, -22), p + Vector2(18, -22), Color("#b99be8", 0.8), 1.5)
		draw_line(p + Vector2(-13, -17), p + Vector2(-13, 14), Color("#b99be8", 0.65), 1.0)
		draw_line(p + Vector2(13, -17), p + Vector2(13, 14), Color("#b99be8", 0.65), 1.0)
		draw_rect(Rect2(p + Vector2(-8, -7), Vector2(16, 19)), Color("#655477"))
		draw_circle(p + Vector2(0, -13), 7.0, Color("#b6a0c9"))
		draw_circle(p + Vector2(-3, -14), 1.5, Color("#f0d7ff"))
		draw_circle(p + Vector2(3, -14), 1.5, Color("#f0d7ff"))
		draw_string(ThemeDB.fallback_font, p + Vector2(-62, -27), str(puppet.get("name", "Marionete")), HORIZONTAL_ALIGNMENT_CENTER, 124, 10, Color("#d9c5f5"))

func _mentor_sequence_five() -> void:
	var actor: Dictionary = characters[controlled_id]
	if marionettist_acting < 100.0:
		_set_message("O mentor diz: digira a poção de Sem Rosto primeiro.")
		return
	if moon_herb < 4 or creature_essence < 4 or clean_water < 3:
		_set_message("Reúna 4 Ervas-da-lua, 4 Essências de criatura e 3 Águas limpas para a poção.")
		return
	moon_herb -= 4
	creature_essence -= 4
	clean_water -= 3
	actor["sequence"] = 5
	actor["spirituality"] = 240.0
	actor["max_stamina"] = 260.0
	actor["stamina"] = 260.0
	equipped_beyonder_skills = ["Visão Espiritual", "Adivinhação", "Acrobacia", "Círculo de Chamas", "Substituição de Papel", "Transformação Facial", "Mudança Corporal", "Fios Espirituais", "Controle de Marionete"]
	_build_beyonder_panel()
	_rebuild_skill_action_bar()
	_set_message("Poção de Marionetista — Sequência 5 consumida! Enfraqueça uma criatura, conecte os fios e domine-a.")
	if status_label != null:
		status_label.text = _status_text()

func _toggle_remote_puppet_control() -> void:
	if int(characters[controlled_id].get("sequence", 10)) > 4:
		_set_message("Controle Remoto é uma habilidade da Sequência 4 — Feiticeiro Bizarro.")
		return
	if marionettes.is_empty():
		_set_message("Você precisa dominar ao menos uma marionete primeiro.")
		return
	remote_puppet_mode = not remote_puppet_mode
	for i in range(marionettes.size()):
		marionettes[i]["mode"] = "remoto" if remote_puppet_mode else "seguir"
	_set_message("Controle Remoto %s. %s" % ["ativado" if remote_puppet_mode else "desativado", "Suas marionetes atacam com força ampliada." if remote_puppet_mode else "Suas marionetes voltaram a seguir você."])

func _swap_with_marionette() -> void:
	if int(characters[controlled_id].get("sequence", 10)) > 4:
		_set_message("Troca de Marionete exige a Sequência 4 — Feiticeiro Bizarro.")
		return
	if puppet_swap_cooldown > 0.0:
		_set_message("Troca de Marionete em recarga.")
		return
	var actor: Dictionary = characters[controlled_id]
	var nearest_index := -1
	var nearest_distance := 560.0
	for i in range(marionettes.size()):
		var puppet: Dictionary = marionettes[i]
		if int(puppet.get("region", -1)) != current_region:
			continue
		var distance: float = actor.pos.distance_to(puppet.pos)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_index = i
	if nearest_index < 0:
		_set_message("Nenhuma marionete próxima o suficiente para trocar de lugar.")
		return
	if float(actor.get("spirituality", 100.0)) < 20.0:
		_set_message("Troca de Marionete custa 20 pontos de espiritualidade.")
		return
	var puppet: Dictionary = marionettes[nearest_index]
	var old_position: Vector2 = actor.pos
	actor["pos"] = puppet.pos
	puppet["pos"] = old_position
	marionettes[nearest_index] = puppet
	actor["spirituality"] = float(actor.get("spirituality", 100.0)) - 20.0
	puppet_swap_cooldown = 10.0
	camera_pos = actor.pos
	_set_message("Você trocou de lugar com %s através dos fios espirituais." % str(puppet.get("name", "sua marionete")))
	queue_redraw()

func _mentor_sequence_four() -> void:
	var actor: Dictionary = characters[controlled_id]
	if bizarro_acting < 100.0:
		_set_message("O mentor diz: digira a poção de Marionetista. Use suas marionetes em combate e domine novas criaturas.")
		return
	if moon_herb < 5 or creature_essence < 5 or clean_water < 4:
		_set_message("Para a poção de Feiticeiro Bizarro, reúna 5 Ervas-da-lua, 5 Essências de criatura e 4 Águas limpas.")
		return
	moon_herb -= 5
	creature_essence -= 5
	clean_water -= 4
	actor["sequence"] = 4
	actor["spirituality"] = 300.0
	actor["max_stamina"] = 300.0
	actor["stamina"] = 300.0
	equipped_beyonder_skills = ["Visão Espiritual", "Adivinhação", "Acrobacia", "Círculo de Chamas", "Substituição de Papel", "Transformação Facial", "Mudança Corporal", "Fios Espirituais", "Controle de Marionete", "Troca de Marionete", "Controle Remoto"]
	_build_beyonder_panel()
	_rebuild_skill_action_bar()
	_set_message("Poção de Feiticeiro Bizarro — Sequência 4 consumida! Agora você pode manter até 3 marionetes e trocar de lugar com elas.")
	if status_label != null:
		status_label.text = _status_text()

func _add_historical_record(record_name: String) -> void:
	if record_name == "":
		return
	for record in historical_records:
		if str(record.get("name", "")) == record_name:
			return
	historical_records.append({"name":record_name, "power":1.0})
	if historical_records.size() > 8:
		historical_records.pop_front()

func _summon_historical_projection() -> void:
	var actor: Dictionary = characters[controlled_id]
	if int(actor.get("sequence", 10)) > 3:
		_set_message("Projeção Histórica exige a Sequência 3 — Scholar of Yore."); return
	if historical_projection_cooldown > 0.0 or historical_records.is_empty():
		_set_message("Sem registros disponíveis ou habilidade em recarga."); return
	if float(actor.get("spirituality", 100.0)) < 35.0:
		_set_message("A projeção histórica custa 35 de espiritualidade."); return
	if historical_projections.size() >= (4 if int(actor.get("sequence", 10)) == 0 else 2):
		_set_message("Você já mantém o limite de projeções ativas."); return
	actor["spirituality"] = float(actor.get("spirituality", 100.0)) - 35.0
	var record: Dictionary = historical_records.back()
	var projection_duration: float = 24.0 if int(actor.get("sequence", 10)) == 0 else 18.0
	historical_projections.append({"name":str(record.get("name", "Eco Histórico")), "pos":actor.pos + Vector2(35, 20), "time":projection_duration, "hp":45, "cooldown":0.0, "damage":14 if int(actor.get("sequence", 10)) > 0 else 28, "region":current_region, "decoy":false})
	historical_projection_cooldown = 16.0
	_set_message("Você trouxe uma projeção histórica de %s." % str(record.get("name", "uma criatura")))

func _summon_self_projection() -> void:
	var actor: Dictionary = characters[controlled_id]
	if int(actor.get("sequence", 10)) > 3:
		_set_message("Projeção de Si Mesmo exige a Sequência 3."); return
	if self_projection_cooldown > 0.0 or float(actor.get("spirituality", 100.0)) < 25.0:
		_set_message("Projeção de Si Mesmo está em recarga ou falta espiritualidade."); return
	actor["spirituality"] = float(actor.get("spirituality", 100.0)) - 25.0
	historical_projections.append({"name":"Eco de Você", "pos":actor.pos + Vector2(55, 0), "time":10.0, "hp":35, "cooldown":0.0, "damage":0, "region":current_region, "decoy":true})
	self_projection_cooldown = 20.0
	_set_message("Uma cópia sua surgiu e atrai a atenção da criatura.")

func _update_historical_projections(delta: float) -> void:
	for i in range(historical_projections.size() - 1, -1, -1):
		var projection: Dictionary = historical_projections[i]
		projection["time"] = float(projection.get("time", 0.0)) - delta
		projection["cooldown"] = maxf(0.0, float(projection.get("cooldown", 0.0)) - delta)
		if int(projection.get("region", -1)) == current_region and not creature_defeated:
			if bool(projection.get("decoy", false)):
				projection["pos"] = projection.pos.move_toward(creature_pos + Vector2(48, 0), 90.0 * delta)
			elif projection.pos.distance_to(creature_pos) > 48.0:
				projection["pos"] = projection.pos.move_toward(creature_pos, 100.0 * delta)
			elif float(projection.get("cooldown", 0.0)) <= 0.0:
				projection["cooldown"] = 1.2
				creature_hp = maxi(0, creature_hp - int(projection.get("damage", 14)))
				region_creature_hp[current_region] = creature_hp
				if creature_hp <= 0:
					_on_creature_defeated(false)
		if float(projection.get("time", 0.0)) <= 0.0:
			historical_projections.remove_at(i)
		else:
			historical_projections[i] = projection

func _draw_historical_projections() -> void:
	for projection in historical_projections:
		if int(projection.get("region", -1)) != current_region:
			continue
		var p: Vector2 = projection.pos
		var tint: Color = Color("#b5a2df", 0.62) if bool(projection.get("decoy", false)) else Color("#8fc6d8", 0.78)
		draw_circle(p + Vector2(0, 8), 14.0, Color("#11131b", 0.4))
		draw_rect(Rect2(p + Vector2(-9, -12), Vector2(18, 25)), tint)
		draw_circle(p + Vector2(0, -18), 8.0, tint)
		draw_string(ThemeDB.fallback_font, p + Vector2(-52, -30), str(projection.get("name", "Eco")), HORIZONTAL_ALIGNMENT_CENTER, 104, 9, Color("#d9d2ed"))

func _grant_wish() -> void:
	var actor: Dictionary = characters[controlled_id]
	if int(actor.get("sequence", 10)) > 2:
		_set_message("Concessão de Desejo exige a Sequência 2."); return
	if accumulated_wishes < 1 or miracle_cooldown > 0.0:
		_set_message("Você precisa acumular um desejo e aguardar a recarga."); return
	accumulated_wishes -= 1
	actor["hp"] = mini(int(actor.get("max_hp", 100)), int(actor.get("hp", 100)) + 45)
	actor["spirituality"] = minf(300.0, float(actor.get("spirituality", 100.0)) + 45.0)
	actor["downed"] = false
	miracle_cooldown = 12.0
	_set_message("Desejo concedido: sua vitalidade e espiritualidade foram restauradas.")

func _perform_miracle() -> void:
	var actor: Dictionary = characters[controlled_id]
	if int(actor.get("sequence", 10)) > 2:
		_set_message("Milagre exige a Sequência 2."); return
	if accumulated_wishes < 3 or miracle_cooldown > 0.0 or float(actor.get("spirituality", 100.0)) < 45.0:
		_set_message("Milagre exige 3 desejos, 45 de espiritualidade e recarga disponível."); return
	accumulated_wishes -= 3
	actor["spirituality"] = float(actor.get("spirituality", 100.0)) - 45.0
	actor["hp"] = mini(int(actor.get("max_hp", 100)), int(actor.get("hp", 100)) + 80)
	if not creature_defeated and actor.pos.distance_to(creature_pos) < 360.0:
		creature_hp = maxi(0, creature_hp - 55)
		region_creature_hp[current_region] = creature_hp
		if creature_hp <= 0: _on_creature_defeated(true)
	miracle_cooldown = 28.0
	_set_message("Milagre realizado! A realidade respondeu ao desejo acumulado.")

func _open_spirit_passage() -> void:
	var actor: Dictionary = characters[controlled_id]
	if int(actor.get("sequence", 10)) > 1 or spirit_passage_cooldown > 0.0:
		_set_message("Passagem Espiritual exige a Sequência 1 e está sujeita a recarga."); return
	if float(actor.get("spirituality", 100.0)) < 60.0:
		_set_message("A passagem espiritual custa 60 de espiritualidade."); return
	actor["spirituality"] = float(actor.get("spirituality", 100.0)) - 60.0
	_change_region(1 if current_region < region_names.size() - 1 else -1)
	actor["pos"] = Vector2(WORLD_W * 0.5, WORLD_H * 0.5)
	spirit_passage_cooldown = 35.0
	spirit_passage_time = 4.0
	camera_pos = actor.pos
	_set_message("Você atravessou o mundo espiritual e surgiu em outra região.")

func _project_authority() -> void:
	var actor: Dictionary = characters[controlled_id]
	if int(actor.get("sequence", 10)) > 1 or float(actor.get("spirituality", 100.0)) < 50.0:
		_set_message("Projeção de Autoridade exige a Sequência 1 e 50 de espiritualidade."); return
	actor["spirituality"] = float(actor.get("spirituality", 100.0)) - 50.0
	authority_time = 12.0
	_set_message("Sua autoridade sobrenatural oprime a criatura próxima por 12 segundos.")

func _perform_divine_miracle() -> void:
	var actor: Dictionary = characters[controlled_id]
	if int(actor.get("sequence", 10)) != 0 or divine_miracle_cooldown > 0.0 or accumulated_wishes < 5:
		_set_message("Milagre Divino exige a Sequência 0, cinco desejos e recarga disponível."); return
	accumulated_wishes -= 5
	actor["hp"] = int(actor.get("max_hp", 100))
	actor["spirituality"] = 900.0
	actor["downed"] = false
	if not creature_defeated:
		creature_hp = maxi(0, creature_hp - 150)
		region_creature_hp[current_region] = creature_hp
		if creature_hp <= 0: _on_creature_defeated(true)
	divine_miracle_cooldown = 60.0
	_set_message("MILAGRE DIVINO! Você alterou o curso deste confronto.")

func _mentor_sequence_three() -> void:
	var actor: Dictionary = characters[controlled_id]
	if scholar_acting < 100.0:
		_set_message("O mentor exige que você digira completamente a poção de Feiticeiro Bizarro."); return
	if moon_herb < 6 or creature_essence < 6 or clean_water < 5:
		_set_message("Poção de Scholar of Yore: 6 Ervas-da-lua, 6 Essências e 5 Águas limpas."); return
	moon_herb -= 6
	creature_essence -= 6
	clean_water -= 5
	actor["sequence"] = 3
	actor["spirituality"] = 420.0
	historical_records.clear()
	_build_beyonder_panel()
	_rebuild_skill_action_bar()
	_set_message("Sequência 3 — Scholar of Yore! Criaturas derrotadas agora podem ser registradas e projetadas historicamente.")

func _mentor_sequence_two() -> void:
	var actor: Dictionary = characters[controlled_id]
	if miracle_acting < 100.0:
		_set_message("O mentor exige a digestão completa de Scholar of Yore."); return
	if moon_herb < 7 or creature_essence < 7 or clean_water < 6:
		_set_message("Poção de Invocador de Milagres: 7 Ervas-da-lua, 7 Essências e 6 Águas limpas."); return
	moon_herb -= 7
	creature_essence -= 7
	clean_water -= 6
	actor["sequence"] = 2
	actor["spirituality"] = 520.0
	accumulated_wishes = 0
	_build_beyonder_panel()
	_rebuild_skill_action_bar()
	_set_message("Sequência 2 — Invocador de Milagres! Derrote ameaças para acumular desejos e realizar milagres.")

func _mentor_sequence_one() -> void:
	var actor: Dictionary = characters[controlled_id]
	if attendant_acting < 100.0:
		_set_message("O mentor exige a digestão completa de Invocador de Milagres."); return
	if moon_herb < 8 or creature_essence < 8 or clean_water < 7:
		_set_message("Poção de Atendente dos Mistérios: 8 Ervas-da-lua, 8 Essências e 7 Águas limpas."); return
	moon_herb -= 8
	creature_essence -= 8
	clean_water -= 7
	actor["sequence"] = 1
	actor["spirituality"] = 650.0
	_build_beyonder_panel()
	_rebuild_skill_action_bar()
	_set_message("Sequência 1 — Atendente dos Mistérios! A passagem espiritual e a autoridade foram despertadas.")

func _mentor_sequence_zero() -> void:
	var actor: Dictionary = characters[controlled_id]
	if fool_acting < 100.0:
		_set_message("A ascensão exige a digestão completa de Atendente dos Mistérios."); return
	if moon_herb < 10 or creature_essence < 10 or clean_water < 10 or spiritual_fragments < 20:
		_set_message("A ascensão exige 10 Ervas-da-lua, 10 Essências, 10 Águas limpas e 20 Fragmentos espirituais."); return
	moon_herb -= 10
	creature_essence -= 10
	clean_water -= 10
	spiritual_fragments -= 20
	actor["sequence"] = 0
	actor["spirituality"] = 900.0
	actor["max_stamina"] = 500.0
	actor["stamina"] = 500.0
	accumulated_wishes = maxi(accumulated_wishes, 5)
	_build_beyonder_panel()
	_rebuild_skill_action_bar()
	_set_message("SEQUÊNCIA 0 — O TOLO! Você ascendeu à divindade e despertou o Milagre Divino.")

func _remember_npc_identity(npc_index: int) -> void:
	if npc_index < 0 or npc_index >= world_npcs.size():
		return
	var npc: Dictionary = world_npcs[npc_index]
	remembered_identity = str(npc.get("name", ""))
	remembered_identity_role = str(npc.get("role", ""))
	remembered_identity_color = npc.get("color", Color("#8b8b8b"))
	_set_message("Você memorizou o rosto, a voz e os trejeitos de %s. Agora pode reproduzir essa identidade." % remembered_identity)

func _toggle_facial_disguise() -> void:
	if int(characters[controlled_id].get("sequence", 10)) != 6:
		_set_message("A Transformação Facial exige a Sequência 6 — Sem Rosto.")
		return
	if active_disguise != "":
		active_disguise = ""
		active_disguise_role = ""
		body_alteration_active = false
		_set_message("Você desfez o disfarce e voltou à sua aparência.")
		queue_redraw()
		return
	if remembered_identity == "":
		_set_message("Observe e memorize primeiro a aparência de um NPC.")
		return
	active_disguise = remembered_identity
	active_disguise_role = remembered_identity_role
	active_disguise_color = remembered_identity_color
	disguise_suspicion = 0.0
	_set_message("Você assumiu a identidade de %s." % active_disguise)
	queue_redraw()

func _toggle_body_alteration() -> void:
	if int(characters[controlled_id].get("sequence", 10)) != 6:
		_set_message("A Mudança Corporal exige a Sequência 6 — Sem Rosto.")
		return
	if active_disguise == "":
		_set_message("Use primeiro a Transformação Facial para assumir uma identidade.")
		return
	body_alteration_active = not body_alteration_active
	if body_alteration_active:
		_set_message("Você ajustou altura, voz e postura para combinar melhor com o disfarce. A suspeita cresce mais lentamente.")
	else:
		_set_message("Você desfez os ajustes corporais.")
	queue_redraw()

func _attempt_guard_checkpoint() -> void:
	if active_disguise == "":
		disguise_suspicion = minf(100.0, disguise_suspicion + 30.0)
		_set_message("O guarda barrou sua passagem. Você não tem autorização. Suspeita: %d%%." % int(disguise_suspicion))
		return
	if active_disguise_role != "Agente da Facção" and active_disguise_role != "Guarda da Cidade":
		disguise_suspicion = minf(100.0, disguise_suspicion + (15.0 if body_alteration_active else 25.0))
		_set_message("O guarda percebe que sua identidade não tem autorização. Suspeita: %d%%." % int(disguise_suspicion))
		if disguise_suspicion >= 100.0:
			active_disguise = ""
			active_disguise_role = ""
			body_alteration_active = false
			disguise_suspicion = 55.0
			_set_message("Seu disfarce foi descoberto! O guarda agora está alerta.")
		return
	if disguise_suspicion >= 75.0:
		_set_message("O guarda está desconfiado demais para deixar você passar. Afaste-se e espere a suspeita diminuir.")
		return
	archive_unlocked = true
	disguise_suspicion = minf(100.0, disguise_suspicion + (5.0 if body_alteration_active else 12.0))
	_set_message("O guarda reconheceu a identidade de %s e liberou o acesso ao arquivo." % active_disguise)

func _interact_restricted_archive() -> void:
	if characters[controlled_id].pos.distance_to(Vector2(2900, 1460)) > 150.0:
		_set_message("Aproxime-se do arquivo para examinar a entrada.")
		return
	if not archive_unlocked:
		disguise_suspicion = minf(100.0, disguise_suspicion + 10.0)
		_set_message("A porta do arquivo está trancada. O guarda exige autorização.")
		return
	if archive_read:
		_set_message("Você já examinou os registros secretos deste arquivo.")
		return
	archive_read = true
	investigation_evidence += 3
	spiritual_fragments += 2
	moon_herb += 1
	magician_acting = minf(100.0, magician_acting + 15.0)
	_set_message("Infiltração concluída! Você encontrou registros de uma facção, 3 evidências, 2 fragmentos e 1 Erva-da-lua.")
	if status_label != null:
		status_label.text = _status_text()
	queue_redraw()

func _mentor_sequence_six() -> void:
	var actor: Dictionary = characters[controlled_id]
	if magician_acting < 100.0:
		_set_message("O mentor diz: digira a poção de Mágico e demonstre que entende a arte da atuação primeiro.")
		return
	if moon_herb < 3 or creature_essence < 3 or clean_water < 2:
		_set_message("Para preparar a poção de Sem Rosto, reúna 3 Ervas-da-lua, 3 Essências de criatura e 2 Águas limpas.")
		return
	moon_herb -= 3
	creature_essence -= 3
	clean_water -= 2
	actor["sequence"] = 6
	actor["max_stamina"] = 240.0
	actor["stamina"] = 240.0
	actor["spirituality"] = 180.0
	equipped_beyonder_skills = ["Visão Espiritual", "Adivinhação", "Acrobacia", "Círculo de Chamas", "Substituição de Papel", "Transformação Facial", "Mudança Corporal"]
	_build_beyonder_panel()
	_rebuild_skill_action_bar()
	_set_message("Poção de Sem Rosto — Sequência 6 consumida! Observe NPCs para memorizar identidades e infiltre-se no arquivo da cidade.")
	if status_label != null:
		status_label.text = _status_text()

func _recruit_world_npc(npc_index: int) -> void:
	if npc_index < 0 or npc_index >= world_npcs.size():
		return
	var npc: Dictionary = world_npcs[npc_index]
	if bool(npc.get("recruited", false)):
		return
	var forest_recruit: bool = int(npc.region) == 0
	var food_cost: int = 8
	var material_cost: int = 4 if forest_recruit else 5
	var has_materials: bool = wood >= material_cost if forest_recruit else scrap >= material_cost
	if food < food_cost or not has_materials:
		_set_message("Você precisa de %d comida e %d %s para convencer %s." % [food_cost, material_cost, "madeira" if forest_recruit else "sucata", str(npc.name)])
		return
	food -= food_cost
	if forest_recruit:
		wood -= material_cost
	else:
		scrap -= material_cost
	var new_id: int = characters.size()
	var new_character: Dictionary = {"id":new_id, "name":str(npc.name), "pos":npc.pos + Vector2(34, 0), "color":npc.color, "hp":100, "max_hp":100, "downed":false, "job":"Batedor" if str(npc.name) == "Alda" else "Lenhador", "specialties":["madeira","comida"] if str(npc.name) == "Elias" else ["comida","cristal","sucata"], "selected":false, "task":"", "stamina":100.0, "max_stamina":100.0, "work_timer":0.0, "work_anim":0.0, "working":false, "moving":false, "facing":Vector2(1,0), "cargo":{}, "resting":false, "beyonder":false, "pathway":"", "sequence":10, "region":current_region}
	characters.append(new_character)
	npc["recruited"] = true
	world_npcs[npc_index] = npc
	social_panel.visible = false
	_set_message("%s entrou para a colônia! Agora são %d sobreviventes." % [str(npc.name), characters.size()])
	if status_label != null:
		status_label.text = _status_text()
	queue_redraw()

func _trade_with_npc(trade_kind: String) -> void:
	match trade_kind:
		"food":
			if scrap < 4:
				_set_message("Você precisa de 4 sucatas para esta troca.")
				return
			scrap -= 4
			food += 6
			_set_message("Nara trocou 4 sucatas por 6 comidas.")
		"essence":
			if crystal < 3:
				_set_message("Você precisa de 3 cristais para esta troca.")
				return
			crystal -= 3
			creature_essence += 1
			_set_message("Nara trocou 3 cristais por 1 essência de criatura.")
		"water":
			if food < 3:
				_set_message("Você precisa de 3 comidas para esta troca.")
				return
			food -= 3
			clean_water += 1
			_set_message("Nara trocou 3 comidas por 1 água limpa.")
	if status_label != null:
		status_label.text = _status_text()

func _handle_world_click(p: Vector2) -> void:
	if backpack_dropped and current_region == 0 and p.distance_to(backpack_pos) <= 34.0:
		_open_ground_backpack()
		return
	for npc_index in range(world_npcs.size()):
		var npc: Dictionary = world_npcs[npc_index]
		if int(npc.get("region", 0)) == current_region and not bool(npc.get("recruited", false)) and npc.pos.distance_to(p) <= 28.0 and characters[controlled_id].pos.distance_to(npc.pos) <= 120.0:
			_open_npc_interaction(npc_index)
			return
	for i in range(characters.size()):
		if int(characters[i].get("region", 0)) == current_region and characters[i].pos.distance_to(p) < 22:
			controlled_id = i
			camera_pos = characters[i].pos
			for j in range(characters.size()):
				characters[j].selected = (j == i)
			_rebuild_skill_action_bar()
			_set_message("%s selecionado — função: %s." % [characters[i].name, characters[i].job])
			if control_mode:
				_set_message("Agora você controla %s." % characters[i].name)
			return
	if current_region == 1 and p.distance_to(Vector2(2900, 1460)) <= 105.0:
		_interact_restricted_archive()
		return
	if _try_collect_spiritual_clue(p):
		return
	if current_region < region_names.size() - 1 and p.x >= WORLD_W - 100.0 and absf(p.y - WORLD_H * 0.5) < 100.0:
		_change_region(1)
		return
	if current_region > 0 and p.x <= 100.0 and absf(p.y - WORLD_H * 0.5) < 100.0:
		_change_region(-1)
		return
	if build_mode != "":
		var costs: Dictionary = {"Casa":[8,0], "Plantação":[3,0], "Armazém":[12,6], "Laboratório":[10,4]}
		var sizes: Dictionary = {"Casa":Vector2(64,64), "Plantação":Vector2(80,48), "Armazém":Vector2(88,64), "Laboratório":Vector2(80,64)}
		var colors: Dictionary = {"Casa":Color(0.34,0.26,0.21), "Plantação":Color(0.24,0.35,0.18), "Armazém":Color(0.43,0.32,0.20), "Laboratório":Color(0.25,0.23,0.37)}
		var snapped_pos := Vector2(floor(p.x / TILE) * TILE + TILE * 0.5, floor(p.y / TILE) * TILE + TILE * 0.5)
		var size: Vector2 = sizes[build_mode]
		var cost: Array = costs[build_mode]
		if not _can_place_building(snapped_pos, size):
			_set_message("Terreno ocupado! Não é possível sobrepor construções ou bloquear recursos.")
		elif wood < int(cost[0]) or stone < int(cost[1]):
			_set_message("Recursos insuficientes para construir %s." % build_mode)
		else:
			wood -= int(cost[0])
			stone -= int(cost[1])
			buildings.append({"kind":build_mode,"pos":snapped_pos,"size":size,"color":colors[build_mode],"region":current_region})
			_set_message("%s construída em terreno livre!" % build_mode)
			build_mode = ""
	queue_redraw()

func _can_place_building(center: Vector2, size: Vector2) -> bool:
	var candidate := Rect2(center - size * 0.5, size).grow(-3.0)
	if candidate.position.x < 32 or candidate.position.y < 32 or candidate.end.x > WORLD_W - 32 or candidate.end.y > WORLD_H - 32:
		return false
	var river_row: float = 6.0 + sin((center.x / TILE) * 0.22) * 1.7 if current_region == 0 else -100.0
	var river_area := Rect2(candidate.position.x, river_row * TILE - 5.0, candidate.size.x, TILE * 2.0 + 10.0)
	if candidate.intersects(river_area):
		return false
	for building in buildings:
		var occupied := Rect2(building.pos - building.size * 0.5, building.size).grow(4.0)
		if candidate.intersects(occupied):
			return false
	for resource_pos in trees:
		if candidate.has_point(resource_pos):
			return false
	for resource_pos in rocks:
		if candidate.has_point(resource_pos):
			return false
	for resource_pos in bushes:
		if candidate.has_point(resource_pos):
			return false
	for resource_pos in scrap_nodes:
		if candidate.has_point(resource_pos):
			return false
	for resource_pos in crystal_nodes:
		if candidate.has_point(resource_pos):
			return false
	return true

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
	if status_label != null:
		status_label.text = _status_text()
