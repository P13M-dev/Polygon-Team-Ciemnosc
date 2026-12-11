class_name SaveGameResource
extends Resource

@export var level_path : String
@export var wave_idx : int

@export var max_mana : int
@export var current_mana : int

@export var cards_hand : Array[String]
@export var cards_discard : Array[String]
@export var cards_deck : Array[String]
@export var cards_exile : Array[String]

@export var fields : Array[SaveGameFieldResource]

class SaveGameFieldResource extends Resource:
	@export var unit:SaveGameUnitResource
	@export var effects:Array[SaveGameEffectResource]
	

class SaveGameUnitResource extends Resource:
	pass
	
class SaveGameEffectResource extends Resource:
	pass


static func create_game_save() -> SaveGameResource:
	var result := SaveGameResource.new()
	result.level_path = Game.level.resource_path
	result.current_mana = Game.mana.mana
	result.max_mana = Game.mana.max_mana
	result.cards_hand = serialize_cards(Game.gm.hand_node)
	result.cards_discard = serialize_cards(Game.gm.discard_node)
	result.cards_deck = serialize_cards(Game.gm.deck_node)
	result.cards_exile = serialize_cards(Game.gm.exile_node)
	var error := ResourceSaver.save(result, "user://last_save.tres")
	if error != OK:
		push_error("Failed to save resource: ", error)
	return result

static func serialize_cards(zone:Node) -> Array[String]:
	var result := [] as Array[String]
	for c in zone.get_children():
		var cn := c as CardNode
		if not cn: pass
		var card_path := cn.card.resource_path
		if not card_path or card_path.strip_edges().is_empty():
			push_error("No base resource for card: %s"%[cn.get_path()])
			pass
		result.append(cn.card.resource_path)
	return result
