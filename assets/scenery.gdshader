shader_type spatial;
// Shared by everything built with MeshKit. Vertex colour is the base colour
// and UV.x picks a surface, numbered as in mesh_kit.gd. Surfaces repeat
// within 5 m so that road slabs join without a seam.

varying vec3 spot;

vec3 linear(vec3 c) {
	return pow(c, vec3(2.2));
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

// 1 in the joints between blocks. Also returns the block's number.
float joints(vec2 p, vec2 size, float gap, out vec2 block) {
	vec2 q = p / size;
	q.y += 0.5 * mod(floor(q.x), 2.0);
	block = floor(q);
	vec2 edge = (0.5 - abs(fract(q) - 0.5)) * size;
	vec2 soft = fwidth(p) + 0.002;
	vec2 near = 1.0 - smoothstep(vec2(gap) - soft * 0.5, vec2(gap) + soft, edge);
	return max(near.x, near.y) * clamp(1.6 - 9.0 * max(soft.x, soft.y), 0.0, 1.0);
}

void vertex() {
	spot = VERTEX;
}

void fragment() {
	int surface = int(round(UV.x));
	vec3 base = COLOR.rgb;
	vec2 block;
	if (surface == 1) {
		// Painted plaster: damp near the ground, a little worn.
		vec2 p = vec2(spot.z + spot.x, spot.y);
		base *= 0.93 + 0.12 * noise(p * vec2(2.0, 3.0));
		float damp = smoothstep(0.75, 0.0, spot.y - 0.35 * noise(p * 5.0));
		base = mix(base, base * vec3(0.66, 0.68, 0.6), damp);
	} else if (surface == 2) {
		// Clay roof tiles.
		float row = spot.y * 5.6;
		float wave = abs(sin(spot.z * TAU * 2.0 + PI * 0.5 * mod(floor(row), 2.0)));
		float fade = clamp(1.4 - 9.0 * fwidth(row) * 0.3, 0.0, 1.0);
		float shade = smoothstep(0.0, 0.35, fract(row + wave * 0.25)) * (0.75 + 0.25 * wave);
		base *= mix(0.88, 0.62 + 0.45 * shade, fade);
		base *= 0.88 + 0.24 * hash(floor(vec2(spot.z * 4.0, row)));
	} else if (surface == 3) {
		// Corrugated iron with rust.
		float wave = sin(spot.z * TAU * 8.0);
		base *= 1.0 + 0.2 * wave * clamp(1.5 - 12.0 * fwidth(spot.z), 0.0, 1.0);
		float rust = smoothstep(0.56, 0.78, noise(spot.xz * vec2(3.5, 2.2) + 7.0));
		base = mix(base, vec3(0.56, 0.31, 0.18), rust * 0.65);
	} else if (surface == 4) {
		// Concrete paving blocks.
		float gap = joints(spot.xz, vec2(0.25, 0.5), 0.012, block);
		base *= 0.9 + 0.2 * hash(mod(block, vec2(64.0, 10.0)));
		base *= 0.92 + 0.14 * noise(spot.xz * 1.6);
		base = mix(base, base * vec3(0.6, 0.62, 0.56), gap);
	} else if (surface == 5) {
		// Woven bamboo.
		vec2 q = vec2(spot.z + spot.x, spot.y) * 8.0;
		float over = mod(floor(q.x) + floor(q.y), 2.0);
		float strand = over > 0.5 ? abs(fract(q.x) - 0.5) : abs(fract(q.y) - 0.5);
		base *= mix(0.9, 0.78 + 0.16 * over + 0.4 * (0.5 - strand), clamp(1.5 - 1.6 * fwidth(q.y), 0.0, 1.0));
	} else if (surface == 6) {
		// Bare bricks.
		float gap = joints(vec2(spot.y, spot.z + spot.x), vec2(0.14, 0.3), 0.012, block);
		base *= 0.82 + 0.3 * hash(block);
		base = mix(base, vec3(0.76, 0.7, 0.62), gap);
	} else if (surface == 7) {
		// Trodden earth with grass.
		float grass = smoothstep(0.42, 0.6, noise(spot.xz * 2.4) * 0.7 + noise(spot.xz * 9.0) * 0.3);
		base = mix(base, vec3(0.45, 0.62, 0.25), grass);
		base *= 0.9 + 0.2 * noise(spot.xz * 14.0);
	}
	SPECULAR = 0.2;
	ROUGHNESS = 1.0;
	if (surface == 8) {
		// Patched asphalt.
		base *= 0.9 + 0.2 * noise(spot.xz * 22.0) * clamp(1.5 - 14.0 * fwidth(spot.x), 0.0, 1.0);
		base *= 0.9 + 0.18 * noise(spot.xz * vec2(1.3, 0.8));
	} else if (surface == 9) {
		// Muddy water that mirrors the sky.
		float ripple = sin(length(spot.xz - vec2(0.2, -0.6)) * 26.0 - TIME * 5.0) * 0.5 + 0.5;
		float cloud = noise(spot.xz * 2.2 + vec2(TIME * 0.12, 0.0));
		base = mix(base, vec3(0.62, 0.8, 0.93), 0.35 + 0.45 * smoothstep(0.4, 0.75, cloud));
		base += 0.07 * ripple;
		ROUGHNESS = 0.15;
		SPECULAR = 0.6;
	}
	base = clamp(base, 0.0, 1.0);
	ALBEDO = OUTPUT_IS_SRGB ? base : linear(base);
}
