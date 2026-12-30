// What everything built with MeshKit is made of. UV.x picks a surface,
// numbered as in mesh_kit.gd. Surfaces repeat within 5 m so that road
// slabs join without a seam.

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

vec3 surface_color(int surface, vec3 base, vec3 spot) {
	vec2 block;
	if (surface == 1) {
		// Painted plaster: damp near the ground, streaked by years of rain.
		vec2 p = vec2(spot.z + spot.x, spot.y);
		float stain = noise(p * vec2(1.3, 1.7));
		float streak = noise(p * vec2(9.0, 0.7));
		base *= 0.62 + 0.4 * stain;
		base = mix(base, base * vec3(0.5, 0.5, 0.47), smoothstep(0.52, 0.85, streak) * 0.75);
		float damp = smoothstep(1.1, 0.0, spot.y - 0.6 * noise(p * 4.0));
		base = mix(base, base * vec3(0.42, 0.45, 0.4), damp);
		// Bare cement where the paint has come off.
		base = mix(base, vec3(0.4, 0.38, 0.35), smoothstep(0.72, 0.78, noise(p * 2.6 + 31.0)) * 0.8);
	} else if (surface == 2) {
		// Clay roof tiles.
		float row = spot.y * 5.6;
		float wave = abs(sin(spot.z * TAU * 2.0 + PI * 0.5 * mod(floor(row), 2.0)));
		float fade = clamp(1.4 - 9.0 * fwidth(row) * 0.3, 0.0, 1.0);
		float shade = smoothstep(0.0, 0.35, fract(row + wave * 0.25)) * (0.75 + 0.25 * wave);
		base *= mix(0.88, 0.62 + 0.45 * shade, fade);
		base *= 0.6 + 0.45 * hash(floor(vec2(spot.z * 4.0, row)));
	} else if (surface == 3) {
		// Corrugated iron with rust.
		float wave = sin(spot.z * TAU * 8.0);
		base *= 1.0 + 0.2 * wave * clamp(1.5 - 12.0 * fwidth(spot.z), 0.0, 1.0);
		float rust = smoothstep(0.42, 0.7, noise(spot.xz * vec2(3.5, 2.2) + 7.0));
		base = mix(base, vec3(0.46, 0.25, 0.14), rust * 0.85);
	} else if (surface == 4) {
		// Concrete paving blocks.
		float gap = joints(spot.xz, vec2(0.25, 0.5), 0.012, block);
		base *= 0.78 + 0.34 * hash(mod(block, vec2(64.0, 10.0)));
		base *= 0.75 + 0.35 * noise(spot.xz * 1.6);
		base = mix(base, base * vec3(0.55, 0.56, 0.54), gap);
	} else if (surface == 5) {
		// Woven bamboo.
		vec2 q = vec2(spot.z + spot.x, spot.y) * 8.0;
		float over = mod(floor(q.x) + floor(q.y), 2.0);
		float strand = over > 0.5 ? abs(fract(q.x) - 0.5) : abs(fract(q.y) - 0.5);
		base *= mix(0.9, 0.78 + 0.16 * over + 0.4 * (0.5 - strand), clamp(1.5 - 1.6 * fwidth(q.y), 0.0, 1.0));
	} else if (surface == 6) {
		// Bare bricks.
		float gap = joints(vec2(spot.y, spot.z + spot.x), vec2(0.14, 0.3), 0.012, block);
		base *= 0.7 + 0.4 * hash(block);
		base = mix(base, vec3(0.5, 0.46, 0.4), gap);
	} else if (surface == 7) {
		// Trodden earth with grass.
		float grass = smoothstep(0.42, 0.6, noise(spot.xz * 2.4) * 0.7 + noise(spot.xz * 9.0) * 0.3);
		base = mix(base * 0.6, vec3(0.28, 0.4, 0.17), grass);
		base *= 0.8 + 0.3 * noise(spot.xz * 14.0);
	} else if (surface == 8) {
		// Patched, cracked asphalt.
		base *= 0.75 + 0.5 * noise(spot.xz * 26.0) * clamp(1.5 - 14.0 * fwidth(spot.x), 0.0, 1.0);
		base *= 0.75 + 0.4 * noise(spot.xz * vec2(1.3, 0.8));
		float crack = abs(noise(spot.xz * vec2(2.1, 1.6) + 3.0) - 0.5);
		base *= mix(0.72, 1.0, smoothstep(0.0, 0.014 + fwidth(spot.x), crack + 0.05 * step(0.5, noise(spot.xz * 0.9))));
	}
	return base;
}
