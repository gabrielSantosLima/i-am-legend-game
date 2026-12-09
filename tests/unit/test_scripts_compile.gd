extends TestCase
## Every gameplay and core script must parse, so a broken reference fails the
## checks instead of only failing when its scene loads.


func test_feature_and_core_scripts_compile() -> void:
	var scripts := _find_scripts("res://features")
	scripts.append_array(_find_scripts("res://core"))
	for path in scripts:
		assert_true(load(path) != null, "%s compiles" % path)


func _find_scripts(dir_path: String) -> Array[String]:
	var found: Array[String] = []
	for directory in DirAccess.get_directories_at(dir_path):
		found.append_array(_find_scripts(dir_path + "/" + directory))
	for file in DirAccess.get_files_at(dir_path):
		if file.ends_with(".gd"):
			found.append(dir_path + "/" + file)
	return found
