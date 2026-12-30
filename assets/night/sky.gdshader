shader_type sky;
// Low clouds lit from below by the city, with towers in the haze.

float hash(float n) {
	return fract(sin(n * 127.1) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(i.x + i.y * 57.0), hash(i.x + 1.0 + i.y * 57.0), f.x), mix(hash(i.x + i.y * 57.0 + 57.0), hash(i.x + 58.0 + i.y * 57.0), f.x), f.y);
}

void sky() {
	// Folded, so both ends meet behind the rider.
	float around = abs(atan(EYEDIR.x, -EYEDIR.z)) / TAU;
	float up = asin(clamp(EYEDIR.y, -1.0, 1.0));
	vec3 color = mix(vec3(0.36, 0.29, 0.25), vec3(0.085, 0.1, 0.14), smoothstep(0.0, 0.6, up));
	float cloud = noise(vec2(around * 40.0, up * 9.0)) * 0.65 + noise(vec2(around * 90.0, up * 22.0)) * 0.35;
	color *= 0.72 + 0.55 * cloud;
	float column = around * 150.0;
	float tower = floor(column);
	float top = 0.05 + 0.2 * hash(tower) * hash(tower + 9.0) * 1.6;
	if (up < top && fract(column) > 0.06) {
		vec2 pane = vec2(floor(fract(column) * 7.0), floor(up * 170.0));
		float lit = step(0.74, hash(pane.x + pane.y * 17.0 + tower * 31.0)) * step(0.2, fract(fract(column) * 7.0)) * step(0.35, fract(up * 170.0));
		vec3 wall = mix(vec3(0.3, 0.245, 0.215), vec3(0.135, 0.135, 0.16), smoothstep(0.0, 0.3, up));
		color = mix(wall, vec3(0.62, 0.48, 0.3), lit * 0.45);
	}
	COLOR = color;
}
