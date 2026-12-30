shader_type spatial;
render_mode unshaded;
// Wet ground. It shows the picture of the mirror camera, broken up by
// puddles, ripples and rain. Colours work as in scenery.gdshader.

#include "res://assets/night/night.gdshaderinc"
#include "res://assets/night/surfaces.gdshaderinc"

uniform sampler2D mirror : filter_linear, repeat_disable, hint_default_black;
uniform float mirror_on = 0.0;

varying vec3 spot;
varying vec3 at;
varying vec3 facing;

// Rings of raindrops, as a push sideways.
vec2 drops(vec2 p, float size) {
	vec2 cell = floor(p / size);
	vec2 q = fract(p / size) - 0.5;
	float when = hash(cell);
	float age = fract(TIME * 1.3 + when);
	q -= (vec2(hash(cell + floor(TIME * 1.3 + when)), hash(cell + 7.0 + floor(TIME * 1.3 + when))) - 0.5) * 0.5;
	float r = length(q) + 0.0001;
	float ring = sin((r - age * 0.4) * 60.0) * smoothstep(0.08, 0.0, abs(r - age * 0.4)) * (1.0 - age);
	return q / r * ring;
}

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
	vec2 place = vec2(at.x, mod(at.z, 300.0));
	float far = -VERTEX.z;
	// Low spots hold water; the rest is only damp.
	float pool = smoothstep(0.4, 0.62, noise(place * vec2(0.55, 0.28)) * 0.75 + noise(place * 1.9) * 0.25);
	float damp = 0.62;
	if (surface == 9) {
		pool = 1.0;
	} else if (surface == 7) {
		pool = 0.0;
		damp = 0.05;
	} else if (surface == 0) {
		pool *= 0.5;
		damp = 0.3;
	}
	base *= mix(0.55, 0.28, pool);
	vec2 rough = vec2(noise(place * vec2(3.0, 5.0)) - 0.5, noise(place * vec2(3.0, 5.0) + 19.0) - 0.5);
	vec2 push = rough * mix(0.02, 0.007, pool);
	push += drops(place, 0.55) * 0.011 * pool * smoothstep(22.0, 6.0, far);
	vec3 bumpy = normalize(normal + vec3(rough.x, 0.0, rough.y) * mix(0.3, 0.05, pool));
	vec3 shine;
	vec3 light = night_light(at, bumpy, view, mix(0.25, 1.0, pool), shine);
	vec3 color = base * light + shine * mix(0.22, 0.5, pool);
	float graze = pow(1.0 - clamp(dot(normal, view), 0.0, 1.0), 2.5);
	float strength = mix(damp * (0.45 + 0.55 * graze), 0.55 + 0.45 * graze, pool) * mirror_on * smoothstep(0.5, 0.9, normal.y);
	if (strength > 0.01) {
		vec2 uv = vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y) + push;
		// Damp ground smears lights downwards.
		float smear = mix(0.075, 0.012, pool);
		vec3 seen = vec3(0.0);
		for (int i = -2; i <= 2; i++) {
			vec3 one = textureLod(mirror, uv + vec2(0.0, float(i) * smear * 0.5), 0.0).rgb;
			seen += one * one;
		}
		seen *= 0.2;
		color = mix(color, seen * 1.35, clamp(strength, 0.0, 0.92));
	}
	color = mix(color, base * 5.0, UV.y);
	ALBEDO = to_screen(color);
}
