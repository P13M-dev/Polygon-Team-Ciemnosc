class_name GameManager
extends Node

var is_player_turn := true
var anim_time:float = 0.0
var max_anim_time:float = 1.0

var wave_number:int = 0

@export var empty_card:PackedScene
@export var upgrade:UpgradeCardCollection
@export var deck:CardDeck
@export var wave:WaveResource
@export var card_pos_anim := true

@onready var shop:Node = $"../Shop"
@onready var shop_cards_to_add:ShopCardsToAdd = $"../Shop/CardsToAdd"
@onready var shop_old_cards_preview:Node = $"../Shop/DeckPreview"

@onready var hand_node:Hand = $"../Hand"
@onready var deck_node:Node = $"../Deck"
@onready var discard_node:Node = $"../Discard"
@onready var exile_node:Node = $"../Exile"


@onready var mana_node:Mana = $"../Mana"

## Exile zone ommited by design
@onready var zone_to_node:Dictionary = {
	"Discard" : discard_node,
	"Deck" : deck_node,
	"Hand" : hand_node,
}
@onready var current_zone_label:Label = $CardsShown/Label
@onready var enemy_turn_splash:Node = $EnemyTurnSplash
@onready var game_end_splash:Node = $"../GameEnding"

var is_shop:bool = false
var request_show_deck:bool
var request_show_discard:bool
var is_player_turn_old:bool = true
var turn_num:int=0

func _enter_tree() -> void:
	Game.gm = self
	if Game.loading_save:
		return
	if Game.level!=null:
		if Game.level.deck!=null:
			self.deck=Game.level.deck
		if Game.level.waves!=null:
			self.wave=Game.level.waves[0]

func _ready() -> void:
	if deck!=null:
		clear_zones()
		var c:Array[CardBase]=deck.cards
		for i in range(c.size()):
			if i < deck.first_draw:
				move_to_hand(CardNode.create(c[i]))
			else:
				move_to_deck_bottom(CardNode.create(c[i]))


func _process(delta: float) -> void:
	if is_shop:
		process_shop()
	else:
		process_game(delta)
	
	is_player_turn_old=is_player_turn


func process_game(delta:float) -> void:
	shop.visible=false
	var current_zone_name:String = get_current_visible_zone()
	var current_zone_node:Node = zone_to_node[current_zone_name]

	current_zone_label.text=current_zone_name
	hide_zones()
	current_zone_node.visible=true
	position_cards(current_zone_node, delta)
	
	if not is_player_turn:
		if is_player_turn_old!=is_player_turn:
			Game.get_board().update_board()
		anim_time+=delta
		if anim_time>max_anim_time:
			is_player_turn=true
			if not Game.bm.is_enemy_life:
				next_wave()
			else:
				new_turn()
	enemy_turn_splash.visible= not is_player_turn


func process_shop()->void:
	hide_zones()
	shop.visible=true
	position_shop_items()
	if Input.is_key_pressed(KEY_R):
		end_shop()


func clear_zones() -> void:
	for n:Node in deck_node.get_children():
		n.queue_free()
	for n:Node in hand_node.get_children():
		n.queue_free()
	for n:Node in discard_node.get_children():
		n.queue_free()


func hide_zones() -> void:
	deck_node.visible = false
	hand_node.visible = false
	discard_node.visible = false


func move_to_hand(card:CardNode)->void:
	if card.get_parent():
		card.reparent(hand_node)
	else:
		hand_node.add_child(card)


func move_to_discard(card:CardNode)->void:
	if card.get_parent():
		card.reparent(discard_node)
	else:
		discard_node.add_child(card)


func move_to_deck_bottom(card:CardNode)->void:
	if card.get_parent():
		card.reparent(deck_node)
	else:
		deck_node.add_child(card)


func exile_card(card:CardNode)->void:
	if card.get_parent():
		card.reparent(exile_node)
	else:
		exile_node.add_child(card)


func is_deck_empty()->bool:
	return deck_node.get_child_count() == 0


func get_all_cards() -> Array[CardNode]:
	var result := []
	for zone:Control in zone_to_node.values():
		result.append_array(zone.get_children())
	return result

func draw_a_card()->bool:
	if is_deck_empty():
		shuffle_discard_below_deck()
	if is_deck_empty():
		print("DECK EMPTY, SKIPPING DRAW")
		return false
	print("DRAW")
	deck_node.get_child(0).reparent(hand_node)
	return true


func position_cards(node:Node, delta:float) -> void:
	var pos_x:float=300.0
	for c:CardNode in node.get_children():
		var goal_position:=Vector2(pos_x,0.0)
		if c == hand_node.active_card:
			goal_position.y -= 30
		if card_pos_anim:
			c.position+=(goal_position-c.position)*min(1.0,delta*3.0)
		else:
			c.position=goal_position
		pos_x+=c.size.x+10.0


func position_shop_items() -> void:
	var pos_x:float=0.0
	var pos_y:float=0.0
	for c:CardNode in shop_old_cards_preview.get_children():
		c.position.x=pos_x
		c.position.y=pos_y
		pos_x+=c.size.x+50.0
		if c.position.x>1000.0:
			pos_x=0.0
			pos_y+=c.size.y


func get_current_visible_zone() -> String:
	if Input.is_key_pressed(KEY_U) or request_show_discard:
		return "Discard"
	if Input.is_key_pressed(KEY_I) or request_show_deck:
		return "Deck"
	return "Hand"


func show_shop() -> void:
	is_shop=true
	for c in get_all_cards():
		c.reparent(shop_old_cards_preview)


func end_shop() -> void:
	is_shop=false
	for c in shop_old_cards_preview.get_children():
		move_to_deck_bottom(c)
	new_turn()


func new_turn() -> void:
	if not is_shop:
		turn_num += 1
		mana_node.new_turn()
		var numer_draw:int = 3
		for i in range(numer_draw):
			var result := draw_a_card()
			if not result:
				break


func next_wave()->void:
	wave_number += 1
	if wave_number >= Game.level.waves.size():
		print("LAST WAVE : ",wave_number," GAME WON")
		game_end_splash.win()
		return
	
	print("WAVE : ",wave_number," Upgrades for waves count ", Game.level.deck.upgrades.size())
	assert(wave_number <= Game.level.deck.upgrades.size())
	var current_upgrades := Game.level.deck.upgrades[wave_number-1]
	shop_cards_to_add.spawn(empty_card, current_upgrades)
	show_shop()
	Game.bm.spawn_wave(Game.level.waves[wave_number])


func shuffle_discard_below_deck() -> void:
	print("shuffling all DISCARD -> DECK")
	var cards := discard_node.get_children()
	cards.shuffle()
	for c in cards:
		move_to_deck_bottom(c)


func _on_end_turn_button_pressed() -> void:
	if is_player_turn:
		is_player_turn = false
		anim_time = 0.0
		for c in hand_node.get_children():
			move_to_discard(c)
