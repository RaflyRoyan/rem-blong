shader_type sky;
// The sky for every hour and weather, with towers in the haze.

global uniform vec4 weather;
global uniform vec4 haze;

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
	float day = weather.x;
	float cover = weather.y;
	float dusk = 4.0 * day * (1.0 - day);
	float cloud = noise(vec2(around * 40.0, up * 9.0)) * 0.65 + noise(vec2(around * 90.0, up * 22.0)) * 0.35;
	// Under clouds: lit by the city at night, plain grey by day.
	vec3 grey = mix(vec3(0.085, 0.1, 0.14), vec3(0.42, 0.46, 0.52), day) * (0.72 + 0.55 * cloud);
	vec3 open = mix(vec3(0.035, 0.05, 0.12), vec3(0.2, 0.47, 0.8), day);
	open = mix(open, vec3(0.4, 0.3, 0.5), dusk * 0.7);
	vec2 star = vec2(around * 420.0, up * 70.0);
	float twinkle = step(0.985, hash(floor(star.x) + floor(star.y) * 91.0)) * smoothstep(0.32, 0.05, length(fract(star) - 0.5));
	open += twinkle * 0.7 * (1.0 - smoothstep(0.0, 0.4, day));
	vec3 fluffy = mix(mix(vec3(0.1, 0.11, 0.17), vec3(0.97, 0.97, 0.98), day), vec3(1.0, 0.62, 0.45), dusk * 0.8);
	open = mix(open, fluffy, smoothstep(0.52, 0.78, cloud) * 0.85);
	vec3 air = haze.rgb * 1.08;
	vec3 color = mix(air, mix(open, grey, cover), smoothstep(0.0, mix(0.4, 0.6, cover), up));
	float column = around * 150.0;
	float tower = floor(column);
	float top = 0.05 + 0.2 * hash(tower) * hash(tower + 9.0) * 1.6;
	if (up < top && fract(column) > 0.06) {
		vec2 pane = vec2(floor(fract(column) * 7.0), floor(up * 170.0));
		float glass = step(0.2, fract(fract(column) * 7.0)) * step(0.35, fract(up * 170.0));
		float lit = step(0.74, hash(pane.x + pane.y * 17.0 + tower * 31.0)) * glass;
		vec3 wall = mix(air * 0.85, mix(vec3(0.135, 0.135, 0.16), vec3(0.5, 0.58, 0.66), day), smoothstep(0.0, 0.3, up));
		wall *= 1.0 - 0.07 * glass * day;
		color = mix(wall, vec3(0.62, 0.48, 0.3), lit * 0.45 * (1.0 - smoothstep(0.3, 0.7, day)));
	}
	COLOR = color;
}
