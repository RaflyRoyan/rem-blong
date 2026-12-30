shader_type spatial;
render_mode unshaded;
// Everything built with MeshKit that stands above the ground. Vertex colour
// is the base colour, UV.x the surface and UV.y how much it shines by itself.

#include "res://assets/weather/light.gdshaderinc"
#include "res://assets/weather/surfaces.gdshaderinc"

varying vec3 spot;
varying vec3 at;
varying vec3 facing;

void vertex() {
	spot = VERTEX;
	vec4 world = MODEL_MATRIX * vec4(VERTEX, 1.0);
	at = vec3(world.x, VERTEX.y, world.z);
	facing = MODEL_NORMAL_MATRIX * NORMAL;
}

void fragment() {
	int surface = int(round(UV.x));
	vec3 base = clamp(surface_color(surface, COLOR.rgb, spot), 0.0, 1.0);
	base *= base;
	vec3 normal = normalize(facing);
	vec3 view = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
	vec3 shine;
	vec3 light = street_light(at, normal, view, 0.35, shine);
	// Rain makes everything darker, and edges catch the light.
	base *= 1.0 - 0.22 * weather.w * weather.x;
	float rim = pow(1.0 - abs(dot(normal, view)), 4.0);
	vec3 color = base * light + shine * mix(0.04, 0.10, weather.w) + rim * light * 0.10 * weather.w;
	color = mix(color, base * 1.7, UV.y * mix(0.35, 1.0, lamps_on()));
	ALBEDO = to_screen(color);
}
