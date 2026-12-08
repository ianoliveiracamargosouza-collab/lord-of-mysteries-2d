extends RefCounted
class_name BeyonderSystem

const PATHS := {
	"Tolo": ["Vidente", "Palhaço", "Mágico", "Sem Rosto", "Marionetista", "Bizarro", "Anjo do Mistério", "Anjo do Espaço", "Rei dos Anjos", "O Tolo"],
	"Sol": ["Bardo", "Cantor", "Notário", "Purificador", "Guardião", "Cavaleiro da Luz", "Anjo da Redenção", "Anjo da Pureza", "Rei dos Anjos", "O Sol"],
	"Porta": ["Aprendiz", "Trickmaster", "Astrologer", "Scribe", "Traveler", "Secrets Sorcerer", "Wanderer", "Planeswalker", "Key of Stars", "Door"]
}

static func sequence_title(path_name: String, sequence: int) -> String:
	var list: Array = PATHS.get(path_name, PATHS["Tolo"])
	var index := clampi(9 - sequence, 0, 9)
	return str(list[index])

static func can_advance(sequence: int, acting: int, potion_ready: bool) -> bool:
	return sequence > 0 and acting >= 3 and potion_ready
