// Where the road is, so that shadows can lie on it over bumps and dips.

// Heights where road slabs meet: four behind the rider and four ahead.
global uniform vec4 road_behind;
global uniform vec4 road_ahead;
// How far along the road the first of them is.
global uniform float road_start;

const float SLAB = 5.0;

float road_height(float z) {
	float place = clamp((-z - road_start) / SLAB, 0.0, 6.999);
	int i = int(place);
	float near = i < 4 ? road_behind[i] : road_ahead[i - 4];
	float far = i < 3 ? road_behind[i + 1] : road_ahead[i - 3];
	return mix(near, far, fract(place));
}
