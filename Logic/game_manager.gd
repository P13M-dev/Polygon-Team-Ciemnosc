class_name GameManager
extends Node

var is_player_turn:bool=true
var anim_time:float=0.0
var max_anim_time:float=1.0

var wave_number=0

signal update_board_signal()

var card_scene : PackedScene = preload("res://Logic/UI/Card/card_node.tscn")

@export var empty_card:PackedScene
@export var upgrade:UpgradeCardCollection
@export var deck:CardDeck
@export var wave:WaveResource
@export var wave2:WaveResource
@export var card_pos_anim := true

@onready var shop:Node = $"../Shop"
@onready var shop_cards_preview:Node = $"../Shop/DeckPreview"

@onready var hand_node:Node = $"../Hand"
@onready var deck_node:Node = $"../Deck"
@onready var trash_node:Node = $"../Trash"

@onready var mana_node:Mana = $"../Mana"

@onready var zone_to_node:Dictionary = {
	"Trash":trash_node,
	"DECK":deck_node,
	"Hand":hand_node,
}
@onready var current_zone_label:Label = $CardsShown/Label
@onready var enemy_turn_splash:Node = $EnemyTurnSplash
@onready var game_end_splash = $"../GameEnding"

var is_shop:bool = false
var request_show_deck:bool
var request_show_discard:bool
var is_player_turn_old:bool = true
var turn_num:int=0

func _enter_tree() -> void:
	Game.gm = self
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
			var cn:CardNode=card_scene.instantiate()
			cn.card=c[i]
			var parent:Node = hand_node
			if i >= deck.first_draw:
				parent = deck_node
			parent.add_child(cn)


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
	for n:Node in trash_node.get_children():
		n.queue_free()


func hide_zones() -> void:
	deck_node.visible=false
	hand_node.visible=false
	trash_node.visible=false


func position_cards(node:Node, delta:float) -> void:
	var pos_x:float=300.0
	for c:CardNode in node.get_children():
		var goal_position:=Vector2(pos_x,0.0)
		if card_pos_anim:
			c.position+=(goal_position-c.position)*min(1.0,delta*3.0)
		else:
			c.position=goal_position
		pos_x+=c.size.x+10.0


func position_shop_items() -> void:
	var pos_x:float=0.0
	var pos_y:float=0.0
	for c:CardNode in shop.get_node("DeckPreview").get_children():
		c.position.x=pos_x
		c.position.y=pos_y
		pos_x+=c.size.x+50.0
		if c.position.x>1000.0:
			pos_x=0.0
			pos_y+=c.size.y


func get_current_visible_zone() -> String:
	if Input.is_key_pressed(KEY_U) or request_show_discard:
		return "Trash"
	if Input.is_key_pressed(KEY_I) or request_show_deck:
		return "DECK"
	return "Hand"


func show_shop() -> void:
	is_shop=true
	for c:Control in zone_to_node.values():
		for i in range(c.get_child_count()):
			c.get_child(0).reparent(shop_cards_preview)


func end_shop() -> void:
	is_shop=false
	for i in range(shop_cards_preview.get_child_count()):
		shop_cards_preview.get_child(0).reparent(deck_node)
	new_turn()


func new_turn() -> void:
	if not is_shop:
		turn_num += 1
		mana_node.new_turn()
		var numer_draw:int=3
		for i in range(numer_draw):
			if deck_node.get_child_count()==0:
				shuffle()
			if deck_node.get_child_count() == 0:
				print("DECK EMPTY, SKIPPING DRAW")
				break
			print("DRAW")
			deck_node.get_child(0).reparent(hand_node)
	
func next_wave()->void:
	wave_number+=1
	if wave_number<Game.level.waves.size():
		print(Game.level.deck.upgrades.size())
		assert(wave_number<=Game.level.deck.upgrades.size())
		shop.get_node("CardsToAdd").spawn(empty_card,Game.level.deck.upgrades[wave_number-1])
		show_shop()
		Game.bm.spawn_wave(Game.level.waves[wave_number])
	else:
		game_end_splash.win()

func shuffle() -> void:
	var ssize:int=trash_node.get_child_count()
	for i in range(ssize):
		var cid:int=randi()%(ssize-i)
		print("REP")
		trash_node.get_child(cid).reparent(deck_node)
	
func _on_end_turn_button_pressed() -> void:
	if is_player_turn:
		is_player_turn=false
		anim_time=0.0
		for c in hand_node.get_children():
			c.reparent(trash_node)
