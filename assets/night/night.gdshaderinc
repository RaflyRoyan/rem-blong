// The light of a rainy night. It is worked out here instead of with light
// nodes, so any number of street lamps costs the phone the same.
//
// Colours are squared to get light and rooted to get back to the screen.

// Where the rider is: x and z in the world.
global uniform vec4 rider;

// Lamps stand every 15 m, on the slabs where Scenery.has_lamp() is true.
const float LAMP_EVERY = 15.0;
const vec2 LAMP = vec2(-2.6, 6.3);
const vec3 LAMP_COLOR = vec3(1.0, 0.62, 0.27);
const vec3 SKY_LIGHT = vec3(0.075, 0.105, 0.17);
const vec3 STREET_GLOW = vec3(0.075, 0.05, 0.045);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

// Light falling on a spot, given as world x, height above the road and
// world z. The shine is added to what the surface reflects.
vec3 night_light(vec3 at, vec3 normal, vec3 view, float gloss, out vec3 shine) {
	vec3 light = mix(STREET_GLOW, SKY_LIGHT, normal.y * 0.5 + 0.5);
	shine = vec3(0.0);
	float near = round(at.z / LAMP_EVERY) * LAMP_EVERY;
	float other = near + (at.z > near ? LAMP_EVERY : -LAMP_EVERY);
	for (int i = 0; i < 2; i++) {
		vec3 to = vec3(LAMP, i == 0 ? near : other) - at;
		float far = dot(to, to);
		to *= inversesqrt(far);
		float reach = 30.0 / (far + 5.0) * smoothstep(0.1, 0.65, to.y);
		light += LAMP_COLOR * reach * (0.12 + 0.88 * max(dot(normal, to), 0.0));
		shine += LAMP_COLOR * reach * pow(max(dot(normal, normalize(to + view)), 0.0), 8.0 + 60.0 * gloss);
	}
	// The dynamo lamp of the bike lights the road ahead.
	float ahead = rider.y - at.z;
	float aside = (at.x - rider.x) / (0.7 + 0.2 * max(ahead, 0.0));
	light += vec3(0.95, 0.9, 0.75) * smoothstep(0.0, 2.5, ahead) * exp(-0.085 * max(ahead, 0.0) - aside * aside) * (1.0 - smoothstep(0.6, 2.6, at.y)) * 0.75;
	return light;
}

// Rolls off bright spots, then cools the shadows and warms the lights.
vec3 to_screen(vec3 light) {
	light = 1.0 - exp(-2.0 * light);
	vec3 color = sqrt(max(light, 0.0));
	float bright = dot(color, vec3(0.3, 0.59, 0.11));
	return clamp(color * mix(vec3(0.9, 1.0, 1.1), vec3(1.05, 1.0, 0.93), smoothstep(0.05, 0.7, bright)), 0.0, 1.0);
}
