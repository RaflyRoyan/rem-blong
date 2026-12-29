shader_type sky;
// Shows the picture made by tools/langit/langit.js.

uniform sampler2D picture : source_color, filter_linear, repeat_enable;

void sky() {
	float around = atan(EYEDIR.x, -EYEDIR.z) / TAU + 0.5;
	float up = degrees(asin(clamp(EYEDIR.y, -1.0, 1.0))) / 60.0;
	COLOR = textureLod(picture, vec2(around, clamp(1.0 - up, 0.002, 0.998)), 0.0).rgb;
}
