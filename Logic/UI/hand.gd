class_name  Hand
extends Control

var active_card:CardNode = null

@export var mouse:Mouse3D
@export var library:WidgetLibrary
@export var card_leftover:PackedScene

@onready var hand_anims_node:Node = $"../HandAnim"

func _ready() -> void:
	Game.hand = self

var current_widgets:Array[CardWidgetBase]=[]
var current_widget_id:int=-2
var current_widget:CardWidgetBase=null
var widgets_results:Array[CardWidgetBase.WidgetResult]=[]

func _process(_delta: float) -> void:
	if current_widgets.size() > 0:
		_process_widgets()
		return

	if Input.is_action_just_pressed("mouse_click"):
		for c:CardNode in self.get_children():
			if c.get_global_rect().has_point(c.get_global_mouse_position()):
				clicked_card(c)


func _process_widgets()->void:
	assert(active_card != null)
	if current_widget == null:
		current_widget_id += 1
		print("NEXT WIDGET ", current_widget_id)
		
		if current_widget_id < current_widgets.size():
			current_widget=current_widgets[current_widget_id]
			activate_widget(current_widget)
		else:
			cast_active_card()

func clicked_card(c:CardNode)->void:
	if not Game.mana.has_mana(c.card.mana_cost):
		widget_failed()
		Game.toast.display_toast("Not enough mana.")
		return

	active_card = c
	current_widgets = c.card.get_widget(library)
	current_widget_id = -1
	widgets_results=[]
	


func activate_widget(w:CardWidgetBase) -> void:
	w.widget_ready(active_card.card)
	
	# TODO: fix move widget not to share instances and remove this check
	if w.widget_input.get_connections().any(\
			func(conn:Variant)->bool: return conn.callable == on_widget_completed):
		w.widget_input.disconnect(on_widget_completed) 
	
	w.widget_input.connect(on_widget_completed)


func on_widget_completed(r:CardWidgetBase.WidgetResult)->void:
	print("WIDGET COMPLETED RESULT:")
	if r == null:
		print("FAILURE")
		widget_failed()
		return
	r.print_widget_debug_value()
	widgets_results.append(r)
	current_widget = null


func widget_failed() -> void:
	print("CLEANING WIDGETS up to idx", current_widget_id)
	for i in range(current_widgets.size()):
		if i > current_widget_id:
			pass
		current_widgets[i].on_fail()
	active_card = null
	current_widget = null
	current_widgets = []
	current_widget_id = -1


func cast_active_card() -> void:
	var card_name := active_card.card.name
	print('TRY CASTING CARD: "', card_name , '"')
	var mana_cost := active_card.card.mana_cost
	if not Game.mana.has_mana(mana_cost):
		print("NOT ENOUG MANA ",  Game.mana.mana)
		widget_failed()
		return

	print("WIDGET RESULTS:")
	for w in widgets_results:
		w.print_widget_debug_value()
	print("#### WIDGET RESULTS END ####")
	
	for wid in range(current_widgets.size()):
		current_widgets[wid].on_play(active_card.card,widgets_results[wid])
	
	active_card.card.cast(widgets_results)
	Game.mana.use_mana(mana_cost)
	animate_card(active_card)

	print('CARD EFFECT COMPLETED: "', card_name, '"')

	if active_card.card.exile:
		Game.gm.exile_card(active_card)
		print('CARD EXILED')
	else:
		Game.gm.move_to_discard(active_card)

	active_card=null
	current_widgets=[]
	current_widget_id = -1
	print('CARD CASTING COMPLETED: "', card_name, '"')


func animate_card(c : CardNode) -> void:
	var cl:TextureRect = card_leftover.instantiate()
	hand_anims_node.add_child(cl)
	cl.position = c.position
	cl.set_up(c.card)
	Music.make_sound(c.card.sound)
