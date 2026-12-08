extends RefCounted

const SAVE_PATH := "user://lord_of_mysteries_save.json"

static func save_game(data: Dictionary) -> bool:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Não foi possível abrir o arquivo de salvamento.")
		return false
	file.store_string(JSON.stringify(data))
	return true

static func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		return parsed
	push_warning("O arquivo de salvamento está inválido; uma nova jornada será iniciada.")
	return {}

static func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)
