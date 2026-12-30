shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Lamp light hanging in the wet air. UV.y runs from 0 to 0.5 down the cone.

uniform vec3 color : source_color = vec3(1.0, 0.66, 0.32);

global uniform vec4 weather;

varying float away;

void vertex() {
	away = -(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z;
}

void fragment() {
	float soft = pow(abs(dot(normalize(NORMAL), VIEW)), 1.8);
	float down = pow(1.0 - clamp(UV.y * 2.0, 0.0, 1.0), 1.4);
	ALBEDO = color * soft * down * 0.34 * smoothstep(3.0, 9.0, away) * smoothstep(75.0, 35.0, away)
			* (1.0 - smoothstep(0.3, 0.7, weather.x)) * mix(0.4, 1.0, weather.y);
}
