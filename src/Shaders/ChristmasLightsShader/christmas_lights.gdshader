// NOTE: Shader automatically converted from Godot Engine 4.5.1.stable's StandardMaterial3D.

// Made by Yni
// License: CC0

shader_type spatial;
render_mode blend_mix, vertex_lighting;

uniform bool flicker = true;
uniform vec3 emission : source_color;

void fragment() {
	// Emission Operator: Add
	EMISSION = flicker ? emission * sin(TIME * 4.0) : emission;
}
