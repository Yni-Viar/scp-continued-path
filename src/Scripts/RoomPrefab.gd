extends StaticBody3D
## Room prefab script
## Made by Yni, licensed under MIT License.
class_name RoomPrefab

@export_node_path("RoomMesh") var mesh_paths: Array[NodePath]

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

## Activate SCP-649 effect on the room
func scp_649_activate(enable: bool):
	for mesh_path in mesh_paths:
		var mesh: RoomMesh = get_node_or_null(mesh_path)
		if mesh != null:
			if mesh.scp_649_floor_index != -1:
				if enable:
					mesh.set_surface_override_material(mesh.scp_649_floor_index, load("res://Shaders/SnowShader/snow.tres"))
				else:
					mesh.set_surface_override_material(mesh.scp_649_floor_index, null)
