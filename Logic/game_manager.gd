class_name GameManager
extends Node

var is_player_turn:bool=true
var anim_time:float=0.0
var max_anim_time:float=1.0

var wave_number=0

signal update_board_signal()

var card_scene : PackedScene = preload("res://Logic/Cards/card_empty.tscn")

@export var empty_card:PackedScene
@export var upgrade:UpgradeCardCollection
@export var deck:CardDeck
@export var wave:WaveResource
@export var wave2:WaveResource

var is_shop:bool=false

var request_show_deck : bool
var request_show_discard : bool

@onready var shop:Node = $"../Shop"

func _enter_tree() -> void:
	Game.gm = self
	if Game.deck!=null:
		self.deck=Game.deck
	if Game.wave!=null:
		self.wave=Game.wave

func _ready() -> void:
	if deck!=null:
		for n:Node in $"../Deck".get_children():
			n.queue_free()
		for n:Node in $"../Hand".get_children():
			n.queue_free()
		var c:Array[CardBase]=deck.cards
		for i in range(c.size()):
				var parent:Node=$"../Hand" if i<deck.first_draw else $"../Deck"
				var cn:CardNode=card_scene.instantiate()
				cn.card=c[i]
				parent.add_child(cn)
var is_player_turn_old:bool=true
@export var card_pos_anim:=true
func _process(delta: float) -> void:

	var map:Dictionary={
		"Trash":$"../Trash",
		"DECK":$"../Deck",
		"Hand":$"../Hand",
	}
	if not is_shop:
		shop.visible=false
		var current_mode_name:String = get_current_visible_zone()
		if current_mode_name!="":
				$"../Trash".visible=false
				$"../Hand".visible=false
				$"../Deck".visible=false
				$CardsShown/Label.text=current_mode_name
				map[current_mode_name].visible=true

		var pos_x:float=300.0
		for c:CardNode in map[current_mode_name].get_children():
			var goal_position:=Vector2(pos_x,0.0)
			if card_pos_anim:
				c.position+=(goal_position-c.position)*min(1.0,delta*3.0)
			else:
				c.position=goal_position
			pos_x+=c.size.x+10.0
		if not is_player_turn:
			if is_player_turn_old!=is_player_turn:
				Game.get_board().update_board()
				#emit_signal("update_board_signal")
			anim_time+=delta
			if anim_time>max_anim_time:
				is_player_turn=true
				if not Game.bm.is_enemy_life:
					next_wave()
				else:
					new_turn()
		$EnemyTurnSplash.visible=not is_player_turn
	else:
		$"../Trash".visible=false
		$"../Hand".visible=false
		$"../Deck".visible=false
		shop.visible=true
		var pos_x:float=0.0
		var pos_y:float=0.0
		for c:CardNode in shop.get_node("DeckPreview").get_children():
			c.position.x=pos_x
			c.position.y=pos_y
			pos_x+=c.size.x+50.0
			if c.position.x>1000.0:
				pos_x=0.0
				pos_y+=c.size.y
		if Input.is_key_pressed(KEY_R):
			end_shop()
	is_player_turn_old=is_player_turn

func get_current_visible_zone() -> String:
	if Input.is_key_pressed(KEY_U) or request_show_discard:
		return "Trash"
	if Input.is_key_pressed(KEY_I) or request_show_deck:
		return "DECK"
	return "Hand"

func show_shop() -> void:
	is_shop=true
	for c:Control in [$"../Deck",$"../Hand",$"../Trash"]:
		for i in range(c.get_child_count()):
			c.get_child(0).reparent(shop.get_node("DeckPreview"))

func end_shop() -> void:
	is_shop=false
	for i in range(shop.get_node("DeckPreview").get_child_count()):
		shop.get_node("DeckPreview").get_child(0).reparent($"../Deck")
	new_turn()

var turn_num:int=0
func new_turn() -> void:
	if not is_shop:
		
		turn_num+=1
		$"../Mana".mana=$"../Mana".max_mana
		var numer_draw:int=3
		#if turn_num==2:
			#show_shop()
			#shop.get_node("CardsToAdd").spawn(empty_card,upgrade)
		#	return
		for i in range(numer_draw):
			if $"../Deck".get_child_count()==0:
				shuffle()
			assert($"../Deck".get_child_count()!=0)
			print("DRAW")
			$"../Deck".get_child(0).reparent($"../Hand")
	
func next_wave()->void:
	wave_number+=1
	if wave_number==1:
		shop.get_node("CardsToAdd").spawn(empty_card,upgrade)
		show_shop()
		Game.bm.spawn_wave(wave2)
	else:
		$"../GameEnding".win()

func shuffle() -> void:
	var ssize:int=$"../Trash".get_child_count()
	for i in range(ssize):
		var cid:int=randi()%(ssize-i)
		print("REP")
		$"../Trash".get_child(cid).reparent($"../Deck")
	
func _on_end_turn_button_pressed() -> void:
	if is_player_turn:
		is_player_turn=false
		anim_time=0.0
		for c in $"../Hand".get_children():
			c.reparent($"../Trash")
