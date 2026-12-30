shader_type spatial;
// Shared by every character. Vertex colour holds the base colour, its alpha
// the roughness, and UV.x picks a pattern. Patterns are drawn per pixel, so
// they stay sharp on light meshes. Numbers match tools/karakter/pahat.js.
render_mode unshaded;

#include "res://assets/weather/light.gdshaderinc"

uniform vec3 tint : source_color = vec3(1.0);

varying vec3 spot;
varying vec3 at;
varying vec3 facing;

// Tiles the body with cells and returns the position inside one, from -1 to 1.
vec2 cell(float angle, float height, float around, float tall) {
	float row = floor(height / tall);
	float column = angle * around / TAU + 0.5 * mod(row, 2.0);
	return vec2(fract(column), fract(height / tall)) * 2.0 - 1.0;
}

float line(float value, float width, float soft) {
	float d = abs(fract(value) - 0.5);
	return smoothstep(0.5 - width - soft, 0.5 - width + soft, d);
}

void vertex() {
	spot = VERTEX;
	vec4 world = MODEL_MATRIX * vec4(VERTEX, 1.0);
	at = vec3(world.x, 1.0, world.z);
	facing = MODEL_NORMAL_MATRIX * NORMAL;
}

void fragment() {
	int pattern = int(round(UV.x));
	vec3 base = COLOR.rgb;
	float soft = length(fwidth(spot)) + 0.0004;
	float angle = atan(spot.x, -spot.z);
	float spark = 0.0;

	if (pattern == 1) {
		float y = spot.y + 0.012 * sin(spot.x * 9.0);
		float bands = smoothstep(0.342 - soft, 0.342 + soft, y) * smoothstep(0.392 + soft, 0.392 - soft, y);
		bands += smoothstep(0.268 - soft, 0.268 + soft, y) * smoothstep(0.318 + soft, 0.318 - soft, y);
		base = mix(base, vec3(0.96, 0.91, 0.81) * (0.4 + 0.6 * COLOR.g / 0.604), clamp(bands, 0.0, 1.0));
	} else if (pattern == 2) {
		float across = -spot.x * 0.8 - (spot.y - 0.29) * 0.6;
		float along = -spot.x * 0.6 + (spot.y - 0.29) * 0.8 - spot.z * 0.5;
		float a = line(across / 0.05, 0.13, soft / 0.05);
		float b = line(along / 0.07, 0.11, soft / 0.07);
		float shade = COLOR.r / 0.557;
		base = mix(base, vec3(0.91, 0.66, 0.25) * shade, max(a, b) * 0.9);
		base = mix(base, vec3(1.0, 0.93, 0.76) * shade, a * b);
	} else if (pattern == 3) {
		vec2 q = cell(angle, spot.y, 11.0, 0.12);
		float petals = 0.44 + 0.13 * cos(atan(q.y, q.x) * 5.0);
		float r = length(q), blur = soft / 0.06;
		float shade = COLOR.r / 0.761;
		base = mix(base, vec3(1.0, 0.95, 0.88) * shade, smoothstep(petals + blur, petals - blur, r));
		base = mix(base, vec3(0.98, 0.78, 0.22) * shade, smoothstep(0.17 + blur, 0.17 - blur, r));
	} else if (pattern == 4) {
		// Kawung: four ovals around a dot.
		vec2 q = cell(angle, spot.y, 13.0, 0.105);
		float blur = soft / 0.05, shade = COLOR.r / 0.427;
		vec2 d = vec2(q.x + q.y, q.x - q.y) * 0.7071;
		vec2 leaf = abs(d.x) > abs(d.y) ? d : d.yx;
		float oval = length((vec2(abs(leaf.x), leaf.y) - vec2(0.5, 0.0)) / vec2(0.4, 0.23));
		base = mix(base, vec3(0.93, 0.72, 0.38) * shade, smoothstep(1.0 + blur * 3.0, 1.0 - blur * 3.0, oval));
		base = mix(base, vec3(0.36, 0.17, 0.08) * shade, smoothstep(0.42 + blur * 3.0, 0.42 - blur * 3.0, oval));
		base = mix(base, vec3(0.93, 0.72, 0.38) * shade, smoothstep(0.1 + blur, 0.1 - blur, length(q)));
	} else if (pattern == 5) {
		float side = sign(spot.x);
		vec2 q = vec2(spot.x - side * 0.104, spot.y - 0.352);
		float r = length(q);
		vec3 iris = mix(vec3(0.23, 0.11, 0.05), vec3(0.66, 0.37, 0.15), clamp((0.02 - q.y) / 0.05, 0.0, 1.0));
		iris *= 0.9 + 0.1 * sin(atan(q.y, q.x) * 24.0);
		if (spot.z < 0.0) {
			base = mix(base, vec3(0.13, 0.06, 0.04), smoothstep(0.053 + soft, 0.053 - soft, r));
			base = mix(base, iris, smoothstep(0.047 + soft, 0.047 - soft, r));
			base = mix(base, vec3(0.06, 0.03, 0.03), smoothstep(0.024 + soft, 0.024 - soft, r));
			float shine = length((q - vec2(-0.019, 0.024)) / vec2(1.0, 1.2));
			base = mix(base, vec3(1.0), smoothstep(0.012 + soft, 0.012 - soft, shine));
			spark = smoothstep(0.012 + soft, 0.012 - soft, shine);
		}
	} else if (pattern == 6) {
		float strands = sin(angle * 46.0 + spot.y * 30.0) * 0.5 + sin(angle * 97.0 - spot.y * 44.0) * 0.3;
		base *= 1.05 + 0.2 * strands;
	} else if (pattern == 7) {
		float a = line(angle * 11.0 / TAU, 0.07, soft / 0.13);
		float b = line(spot.y / 0.12, 0.08, soft / 0.12);
		float shade = COLOR.g / 0.42;
		base = mix(base, base * 0.62, line(angle * 11.0 / TAU + 0.5, 0.16, soft / 0.13) * 0.8);
		base = mix(base, vec3(0.94, 0.78, 0.35) * shade, max(a, b) * 0.95);
	} else if (pattern == 8) {
		base *= tint;
	}
	base = clamp(base, 0.0, 1.0);
	base *= base;
	vec3 normal = normalize(facing);
	vec3 view = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
	vec3 shine;
	vec3 light = street_light(at, normal, view, 1.0 - COLOR.a, shine);
	// A soft light near the camera keeps faces readable.
	float front = max(dot(normal, normalize(view + vec3(0.0, 0.5, 0.0))), 0.0);
	light += vec3(0.42, 0.40, 0.40) * front * mix(1.0, 0.55, weather.x);
	float rim = pow(1.0 - clamp(dot(normal, view), 0.0, 1.0), 3.0) * (0.4 + 0.6 * clamp(normal.y, 0.0, 1.0));
	vec3 color = base * light + shine * 0.10 + rim * vec3(0.30, 0.27, 0.25) * mix(1.0, 0.7, weather.x);
	ALBEDO = to_screen(color + vec3(spark));
}
