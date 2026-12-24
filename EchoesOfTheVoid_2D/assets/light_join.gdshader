shader_type canvas_item;
render_mode unshaded;
// Puts the picture under its light. Works on the small picture, so nothing here is finer than one art pixel.
uniform sampler2D mask : filter_nearest, repeat_disable;
uniform sampler2D lamps : filter_nearest, repeat_disable;
uniform vec3 ambient = vec3(0.72, 0.74, 0.82);
uniform vec3 air = vec3(0.6, 0.7, 0.8);
uniform float haze = 0.16;
uniform vec2 cam;
uniform vec2 wind = vec2(4.0, 2.0);
uniform float clock;
uniform int shade_len = 13;
uniform bool occlude = true;
uniform vec4 low_glow = vec4(0.0);
float rand(vec2 c) { vec3 q = fract(vec3(c.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float field(vec2 g) { vec2 i = floor(g), f = fract(g); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(rand(i), rand(i + vec2(1, 0)), f.x), mix(rand(i + vec2(0, 1)), rand(i + vec2(1, 1)), f.x), f.y); }
float bayer(vec2 p) {
	ivec2 q = ivec2(p) & ivec2(3);
	int m[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return float(m[q.y * 4 + q.x]) / 16.0 - 0.47;
}
void fragment() {
	vec2 size = vec2(textureSize(TEXTURE, 0));
	ivec2 p = ivec2(floor(UV * size));
	vec4 c = texelFetch(TEXTURE, p, 0);
	vec4 here = texelFetch(mask, p, 0);
	vec3 lamp = texelFetch(lamps, p, 0).rgb;
	lamp /= 1.0 + 0.55 * max(lamp.r, max(lamp.g, lamp.b));  // many lamps on one spot do not add up to white
	float dark = 0.0;
	if (here.r < 0.3) {  // the shape of what stands there, thrown to the lower right, longer the taller it is
		for (int i = 1; i <= shade_len; i++) {
			float r = texelFetch(mask, p - ivec2(int(round(float(i) * 0.62)), int(round(float(i) * 0.78))), 0).r;
			if (r > here.r + 0.1 && r * 20.0 > float(i)) { dark = 0.42; break; }
		}
	}
	if (occlude) {
		float near = 0.0;
		for (int i = 0; i < 8; i++) {
			vec2 o = vec2(cos(float(i) * 0.785), sin(float(i) * 0.785));
			near += texelFetch(mask, p + ivec2(round(o * 2.0)), 0).r > here.r + 0.1 ? 1.0 : 0.0;
			near += texelFetch(mask, p + ivec2(round(o * 4.5)), 0).r > here.r + 0.1 ? 0.6 : 0.0;
		}
		dark = max(dark, floor(min(near / 8.0, 1.0) * 3.0) / 3.0 * 0.34);
	}
	vec3 light = ambient * 1.24 * (1.0 - dark) + lamp * 1.35 * (1.0 - dark * 0.5);
	vec2 w = floor(vec2(p) + cam);
	if (here.g > 0.5) {  // water and lava: glints that run with the light
		float s = field(w * vec2(0.05, 0.16) + vec2(clock * 0.35, clock * 0.22)) + field(w * vec2(0.11, 0.3) - vec2(clock * 0.5, 0.0));
		if (s > 1.32 + bayer(w) * 0.1) { c.rgb += 0.06 + lamp * 0.4; }
		light += low_glow.rgb * low_glow.a;
	}
	float top = max(c.r, max(c.g, c.b));
	float pure = top - min(c.r, min(c.g, c.b));
	float own = smoothstep(0.42, 0.62, pure) * smoothstep(0.55, 0.8, top);  // lava, shots and warnings shine by themselves and never dim
	light = mix(light, clamp(light, vec3(1.04), vec3(1.10)), own);
	vec3 o = c.rgb * light;
	o = mix(o, 1.0 - (1.0 - 0.75) * exp(-(o - 0.75) / 0.25), step(0.75, o));  // bright places bend, they do not clip
	float veil = field((w + wind * clock) / 74.0) * 0.65 + field((w + wind * clock * 1.7) / 27.0) * 0.35;
	veil = floor(smoothstep(0.42, 0.86, veil) * 4.0 + bayer(w) * 0.8 + 0.4) / 4.0;
	if (here.b < 0.5) { o = mix(o, air * (light * 0.6 + 0.25), clamp(veil, 0.0, 1.0) * haze); }
	COLOR = vec4(o, 1.0);
}
