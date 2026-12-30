shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Lays a mesh flat on the road, away from the sun: its shadow. It is drawn
// on top of the mesh's own material, as an overlay.
//
// The stencil lets every spot get dark only once, however many arms and
// legs fall on it.
stencil_mode read, write, compare_not_equal, 1;

#include "res://assets/weather/light.gdshaderinc"
#include "res://assets/weather/road.gdshaderinc"

void vertex() {
	vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 slant = SUN.xz / SUN.y;
	vec2 spot = at.xz - slant * max(at.y - road_height(at.z), 0.0);
	// Once more, now with the height of the road where it lands.
	spot = at.xz - slant * max(at.y - road_height(spot.y), 0.0);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(spot.x, road_height(spot.y) + 0.025, spot.y, 1.0);
	if (CAMERA_POSITION_WORLD.y < road_height(CAMERA_POSITION_WORLD.z)) {
		// The mirror looks from below and must not see it.
		POSITION = vec4(2.0, 2.0, 2.0, 1.0);
	}
}

void fragment() {
	ALBEDO = vec3(0.07, 0.08, 0.14);
	ALPHA = 0.5 * smoothstep(0.45, 0.9, weather.x) * (1.0 - weather.y);
}
