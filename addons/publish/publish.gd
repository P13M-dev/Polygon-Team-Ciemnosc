@tool
extends EditorPlugin

const ACTION_NAME := "Export and publish to itch"

var godot_binary := "Godot_v4.7.2-stable_win64.exe"
var itch_target := "amoaqua/project-darkness-winter-2026"
var project_path:String

func _enable_plugin() -> void:
	# Add autoloads here.
	pass


func _disable_plugin() -> void:
	# Remove autoloads here.
	pass


func _enter_tree():
	project_path = ProjectSettings.globalize_path("res://")
	add_tool_menu_item(ACTION_NAME, export_and_publish)


func _exit_tree():
	remove_tool_menu_item(ACTION_NAME)


func export_and_publish():
	print("Running export and publish for ", project_path)
	print("Itch target ", itch_target)

	print("WEB")
	DirAccess.open(project_path).make_dir_recursive("export/web")
	await export("Web", "export/web/index.html")
	await zip("export/web.zip", project_path+"/export/web/*")
	await upload("web", "export/web.zip")

	print("WIN")
	DirAccess.open(project_path).make_dir_recursive("export/win")
	await export("Win", "export/win/game.exe")
	await zip("export/win.zip", project_path+"export/win/*")
	await upload("win", "export/win.zip")
	
	print("Export done")

func export(build, path):
	var out = []
	print("Exporting ", build)

	var commands = [
		"/c",
		"cd \"%s\"" % [project_path],
		"&& %s --headless --export-debug \"%s\" %s" % [godot_binary, build, path]
	]
	await get_tree().create_timer(0.1).timeout
	OS.execute("cmd",commands,out, true)
	#for s in out:
		#print(s)

func zip(output:String, filter:String):
	var out = []
	print("Creating a zip archive ")
	var commands = [
		"/c",
		"cd \"%s\"" % [project_path],
		"&& 7z a %s %s" % [output, filter]
	]
	await get_tree().create_timer(0.1).timeout
	OS.execute("cmd",commands,out, true)
	#for s in out:
		#print(s)

func upload(build:String, file:String):
	var out = []
	print("Uploading to itch")
	var commands = [
		"/c",
		"cd \"%s\"" % [project_path],
		"&& butler.exe push %s %s:%s" % [file, itch_target, build]
	]
	await get_tree().create_timer(0.1).timeout
	OS.execute("cmd",commands,out, true)
	#for s in out:
		#print(s)
