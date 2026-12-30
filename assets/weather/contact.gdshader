shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// The soft dark spot where feet and wheels touch the ground. UV runs from
// -1 to 1 across it.

#include "res://assets/weather/road.gdshaderinc"

void vertex() {
	vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	at.y = road_height(at.z) + 0.02;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(at, 1.0);
}

void fragment() {
	float inside = max(1.0 - dot(UV, UV), 0.0);
	ALBEDO = vec3(0.03, 0.03, 0.05);
	ALPHA = inside * inside * 0.72;
}
