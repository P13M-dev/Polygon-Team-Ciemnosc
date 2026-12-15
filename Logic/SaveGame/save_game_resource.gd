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


static func create_game_save() -> SaveGameResource:
	var result := SaveGameResource.new()
	result.level_path = Game.level.resource_path
	result.wave_idx = Game.gm.wave_number
	result.current_mana = Game.mana.mana
	result.max_mana = Game.mana.max_mana
	result.cards_hand = serialize_cards(Game.gm.hand_node)
	result.cards_discard = serialize_cards(Game.gm.discard_node)
	result.cards_deck = serialize_cards(Game.gm.deck_node)
	result.cards_exile = serialize_cards(Game.gm.exile_node)
	
	result.fields = [] as Array[SaveGameFieldResource]
	for y in BoardManager.BOARD_SIZE:
		for x in BoardManager.BOARD_SIZE:
			result.fields.append(Game.bm.get_tile(x,y).save())
	
	var error := ResourceSaver.save(result, "user://last_save.tres")
	if error != OK:
		push_error("Failed to save resource: ", error)
	for i in result.fields.size():
		if result.fields[i].effects.size(): print ("NON EMPTY Effects: ",i)
		if result.fields[i].unit: print ("NON EMPTY Unit: ",i)
		
	return result


static func load_last_save() -> void:
	#  var class_str = (SaveGameResource as GDScript).get_global_name()
	var save := ResourceLoader.load("user://last_save.tres")
	if not save:
		push_error("Failed to load user://last_save.tres")
		return
	load_game_save(save)


static func load_game_save(save : SaveGameResource) -> void:
	Game.loading_save = true

	var level := load(save.level_path) as Level
	Game.start_level(level)

	# init GameManager, BoardManager, Mana etc
	await Game.get_tree().scene_changed

	Game.mana.mana = save.current_mana
	Game.mana.max_mana = save.max_mana
	Game.gm.wave_number = save.wave_idx
	Game.gm.clear_zones()
	for c in deserialize_cards(save.cards_hand):
		Game.gm.move_to_hand(c)
	for c in deserialize_cards(save.cards_discard):
		Game.gm.move_to_discard(c)
	for c in deserialize_cards(save.cards_deck):
		Game.gm.move_to_deck_bottom(c)
	for c in deserialize_cards(save.cards_exile):
		Game.gm.exile_card(c)


	for y in BoardManager.BOARD_SIZE:
		for x in BoardManager.BOARD_SIZE:
			var t := Game.bm.get_tile(x,y)
			t.load(save.fields[x + y * BoardManager.BOARD_SIZE])

	Game.loading_save = false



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


static func deserialize_cards(cards:Array[String])->Array[CardNode]:
	var result := []
	for s in cards:
		var cr := load(s) as CardBase
		if not cr: 
			push_error("not a valid card: ",s)
			pass
		result.append(CardNode.create(cr))
	return result
