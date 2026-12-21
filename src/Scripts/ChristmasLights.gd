extends Node3D
## Made by Yni, licensed under MIT License.

var rng: RandomNumberGenerator

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if Settings.current_season == Settings.Season.CHRISTMAS:
		#set random color
		rng = get_tree().root.get_node("Game").rng
		if get_node_or_null("MultiMeshInstance3D") != null:
			if OS.get_name() == "Android" || OS.has_feature("Lite"):
				var mat: StandardMaterial3D = StandardMaterial3D.new()
				mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				mat.albedo_color = Color(rng.randf_range(0.5, 1.0), rng.randf_range(0.5, 1.0), rng.randf_range(0.5, 1.0))
				$MultiMeshInstance3D.multimesh.mesh.surface_set_material(1, mat)
			else:
				var mat: ShaderMaterial = $MultiMeshInstance3D.multimesh.mesh.surface_get_material(1)
				#if OS.get_name() == "Android" || OS.has_feature("Lite"):
				#	mat.set_shader_parameter("flicker", false)
				mat.set_shader_parameter("emission", Color(rng.randf_range(0.5, 1.0), rng.randf_range(0.5, 1.0), rng.randf_range(0.5, 1.0)))
				$MultiMeshInstance3D.multimesh.mesh.surface_set_material(1, mat)
