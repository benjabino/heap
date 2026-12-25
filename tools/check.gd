extends SceneTree
# dev tool: does every script load? answers in a second or two
func _init():
	var bad = 0
	for f in DirAccess.get_files_at("res://src"): if f.ends_with(".gd"): var s = load("res://src/" + f); if s == null or not s.can_instantiate(): bad += 1; print("BROKEN ", f)
	print("scripts ok" if bad == 0 else "scripts broken"); quit(bad)
