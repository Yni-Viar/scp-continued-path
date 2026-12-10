extends StaticBody3D
## Room prefab script
## Made by Yni, licensed under MIT License.
class_name StaticRoomPrefab

@export_group("LightmapGI system")
@export var lightmap_gi: LightmapGI
@export_file("*.lmbake") var lightmap_texture: String = ""

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if Settings.setting_res.lighting == SettingsResource.Lighting.LIGHTMAP && !OS.has_feature("Lite"):
		if lightmap_gi != null:
			if lightmap_gi.light_data != null:
				Console.print_warning("Lightmap is shown on start! This make Web builds impossible!")
			lightmap_gi.light_data = load(lightmap_texture)
	
#
#
## Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	#pass
