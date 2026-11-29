@tool
extends Control

var filenames :Array[String]
var cn : CardNode
var card_display_scene = preload("res://addons/editor/form/card_display.tscn")

func _ready() -> void:
	filenames = []
	$CardsList.clear()
	filenames.clear()
	refresh()


func _on_button_pressed() -> void:
	refresh()


func refresh() -> void:
	print("Refreshing editor")

	var efs: EditorFileSystem = EditorInterface.get_resource_filesystem()
	var dir: EditorFileSystemDirectory = efs.get_filesystem_path("res://GameLogic/Cards/collecion/")
	
	if dir == null:
		push_error("Directory not found in editor cache.")
		return

	$TextEdit.text = "Inspecting: " + dir.get_path()
	$CardsList.clear()
	filenames.clear()
	print("Inspecting: ", dir.get_path())
	for i in dir.get_file_count():
		var file_name: String = dir.get_file(i)
		var file_path: String = dir.get_file_path(i)
		var res_type: StringName = dir.get_file_type(i) # e.g., &"CompressedTexture2D", &"PackedScene"
		var is_valid: bool = dir.get_file_import_is_valid(i)
		var s = "- %s | Type: %s | Valid Import: %s | Path: %s" % [file_name, res_type, is_valid, file_path]
		print(s)
		if file_name.ends_with(".tres"):
			file_name = file_name.substr(0, file_name.length()-5)
		$CardsList.add_item(file_name, i)
		filenames.push_back(file_path)
		$TextEdit.text += "\n"+s


func _on_cards_list_item_selected(index: int) -> void:
	$TextEdit.text = "Selected "+ filenames[index]
	var c = load(filenames[index]) as SpawnCard
	if not c: return
	$TextEdit.text += "\nSpawn %d" % [c.spawn]
	$TextEdit.text += "\nR %d" % [c.r]
	$TextEdit.text += "\nImg %s" % [c.image]
	$TextEdit.text += "\nTile %s"% [c.tile]
	
	if cn:
		cn.queue_free()
	cn = card_display_scene.instantiate()
	cn.card=c
	add_child(cn)
	
	
