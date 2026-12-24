extends SceneTree
## Loads every script so parse errors show: godot --headless --path . --script res://tools/check.gd


func _initialize() -> void:
	var bad := 0
	for dir in ["res://scripts", "res://tools"]:
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".gd") and f != "check.gd" and not (load(dir + "/" + f) as GDScript).can_instantiate():
				bad += 1
	print("CHECK bad=%d" % bad)
	quit(bad)
