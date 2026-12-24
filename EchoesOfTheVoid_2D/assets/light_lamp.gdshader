shader_type canvas_item;
render_mode blend_add, unshaded;
// One light, one art pixel at a time. Its brightness falls in steps, and whatever stands between a pixel and the lamp throws a shadow.
uniform sampler2D mask : filter_nearest, repeat_disable;
uniform int steps = 16;
varying vec4 tint;
varying flat vec2 half_size;
void vertex() { tint = COLOR; half_size = vec2(1.0); }
float bayer(vec2 p) {
	ivec2 q = ivec2(p) & ivec2(3);
	int m[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return float(m[q.y * 4 + q.x]) / 16.0 - 0.47;
}
void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float d = length(q);
	if (d > 1.0) { discard; }
	float reach = 1.0 / abs(dFdx(UV.x)) * 0.5;
	vec2 px = FRAGCOORD.xy;
	vec2 grid = vec2(textureSize(mask, 0));
	vec2 lamp = px - q * reach;
	vec4 here = texelFetch(mask, ivec2(px), 0);
	float k = pow(1.0 - d, 1.6);
	float away = length(lamp - px);
	if (steps > 0 && away > 4.0) {
		vec2 dir = (lamp - px) / away;
		float run = min(away - 3.0, 60.0);
		float seen = 1.0;
		for (int i = 1; i <= steps; i++) {
			float at = (float(i) - 0.5) / float(steps) * run + 1.0;
			vec4 m = texelFetch(mask, ivec2(px + dir * at), 0);
			if (m.r > here.r + 0.1 + at / 260.0) { seen = 0.25; break; }
		}
		k *= seen;
	}
	if (here.r > 0.05) {  // a figure or a wall: the side towards the lamp catches it
		vec2 dir = (lamp - px) / max(away, 1.0);
		float open = 0.0;
		for (int i = 1; i <= 3; i++) { open += here.r - texelFetch(mask, ivec2(px + dir * float(i)), 0).r > 0.12 ? 1.0 : 0.0; }
		k *= 0.75 + open * 0.55;
	}
	k = floor(k * 9.0 + 0.5 + bayer(px) * 0.55) / 9.0;
	COLOR = vec4(tint.rgb * k * tint.a, 1.0);
}
