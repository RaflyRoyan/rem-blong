shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// The glow around lamps, as quads that always face the camera. All corners
// start at the lamp; UV says where they go and COLOR.a holds the radius.

global uniform vec4 weather;

const float WIDEST = 4.0;

varying float dim;

void vertex() {
	vec4 center = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	float far = length(center.xyz);
	// A little closer, so the lamp itself does not cut the glow.
	center.xyz *= 1.0 - min(0.35 / far, 0.5);
	center.xy += UV * COLOR.a * WIDEST;
	POSITION = PROJECTION_MATRIX * center;
	dim = smoothstep(1.0, 4.0, far) * smoothstep(90.0, 30.0, far);
	// Lamps hardly show by day, a little more in the rain.
	dim *= mix(1.0, 0.1 + 0.25 * weather.y, smoothstep(0.3, 0.7, weather.x));
}

void fragment() {
	float r = length(UV);
	float glow = max(1.0 - r, 0.0);
	glow = glow * glow * 0.55 + pow(glow, 7.0) * 0.6;
	ALBEDO = COLOR.rgb * glow * dim;
}
