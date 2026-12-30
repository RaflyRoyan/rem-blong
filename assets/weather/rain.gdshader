shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Falling drops in a box around the camera. Every drop is one thin quad
// whose corner is in UV and whose place comes from its colour.

global uniform vec4 weather;

uniform vec3 box = vec3(13.0, 10.0, 17.0);

varying float fade;

void vertex() {
	vec3 eye = CAMERA_POSITION_WORLD;
	vec3 home = COLOR.rgb * box;
	home.y -= TIME * (13.0 + 5.0 * COLOR.a);
	// Stay put in the world, but wrap around with the camera.
	vec3 off = mod(home - eye, box) - box * 0.5;
	vec3 side = normalize(cross(vec3(0.06, 1.0, 0.0), off));
	vec3 corner = off + vec3(0.06, 1.0, 0.0) * (UV.y - 0.5) * 0.55 + side * (UV.x - 0.5) * 0.013;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(eye + corner, 1.0);
	fade = smoothstep(0.8, 2.5, length(off)) * smoothstep(8.5, 5.0, length(off));
}

void fragment() {
	ALBEDO = vec3(0.62, 0.7, 0.8) * mix(0.36, 0.5, weather.x) * weather.z * fade * sin(UV.y * PI);
}
