shader_type canvas_item;
// Paints a whole map once: the floor (layer 0) or what stands above and below it (layer 1). Flat tones only, like the sprites.
// lay: signed distance in pixels to sunken ground, high ground, the second ground and shallow water; 0.5 is the edge.

uniform int layer = 0;
uniform sampler2D lay : filter_linear, repeat_disable;
uniform sampler2D ground_a : filter_nearest, repeat_enable;
uniform sampler2D ground_b : filter_nearest, repeat_enable;
uniform vec2 slide = vec2(0.0);  // where on the ground picture this map lies
uniform float salt = 0.0;
// Two of everything that has to do with height: the planet's own, and that of a place of another nature inside it.
uniform sampler2D under : filter_linear, repeat_disable;  // signed distance to that place
uniform sampler2D ground_c : filter_nearest, repeat_enable;  // and what it stands on
uniform bool has_under = false;
uniform vec3 light = vec3(1.0);  // the hour of the day
uniform int low_kind[2];  // 0 water, 1 crevasse, 2 lava, 3 open sea, 4 the void
uniform int high_kind[2];  // 0 rock, 1 canopy
uniform bool border = true;  // the edge of the map is high ground
uniform float ragged = 0.0;  // how far the second ground's edge breaks up; 0 keeps it to the grid
uniform bool striped = false;  // hazard paint along the second ground
uniform bool lipped = false;  // a raised kerb along every drop
uniform vec4 low_pal[12];
uniform int low_n[2];
uniform vec4 foam[2];
uniform vec4 low_light[2];
uniform vec4 low_dark[2];
uniform vec4 high_pal[12];
uniform int high_n[2];
uniform vec4 cap_pal[4];
uniform int cap_n = 0;
uniform vec4 glow[2];  // what lies below lights the ground around it; a = strength
uniform float glow_reach = 12.0;
uniform vec4 shadow = vec4(0.02, 0.03, 0.05, 0.58);
uniform float cast = 12.0;
uniform vec4 ovals[10];  // ice sheets or round decks: middle and radii in pixels
uniform int oval_n = 0;
uniform int oval_kind = 0;  // 1 ice, 2 deck

const vec2 SIZE = vec2(3200.0, 2400.0);

float rand(vec2 c, float s) {
	vec3 q = fract(vec3(c.xyx) * vec3(0.1031, 0.1030, 0.0973) + s * 0.137);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float field(vec2 p, float cell, float s) {
	vec2 g = p / cell + 7.0;
	vec2 i = floor(g);
	vec2 f = fract(g);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(rand(i, s), rand(i + vec2(1.0, 0.0), s), f.x), mix(rand(i + vec2(0.0, 1.0), s), rand(i + vec2(1.0, 1.0), s), f.x), f.y);
}

float bayer(vec2 p) {
	ivec2 q = ivec2(p) & ivec2(3);
	int m[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return float(m[q.y * 4 + q.x]) / 16.0 - 0.47;
}

int tone(float v, int n, float grain, vec2 p) {
	return clamp(int(floor(v * float(n) + bayer(p) * grain)), 0, n - 1);
}

vec4 raw(vec2 p) {
	return (texture(lay, (p + 0.5) / SIZE) - 0.5) * 128.0;
}

float below(vec2 p) {  // how far inside the other place
	return has_under ? (texture(under, (p + 0.5) / SIZE).r - 0.5) * 128.0 + (field(p, 9.0, salt + 31.0) - 0.5) * 8.0 + (field(p, 31.0, salt + 32.0) - 0.5) * 12.0 : -99.0;
}

// distances with the steps of the grid rounded off and the edge a little rough
vec4 dist(vec2 p) {
	vec4 d = (raw(p + vec2(6.0, 0.0)) + raw(p - vec2(6.0, 0.0)) + raw(p + vec2(0.0, 6.0)) + raw(p - vec2(0.0, 6.0))) * 0.25;
	float rough = (field(p, 9.0, salt) - 0.5) * 4.0 + (field(p, 27.0, salt + 1.0) - 0.5) * 5.0;
	d += rough;
	if (border) {
		vec2 e = min(p, SIZE - 1.0 - p);
		d.g = max(d.g, 20.0 - min(e.x, e.y) + rough);
	}
	return d;
}

float swell(vec2 p) {  // the sea
	float b = field(p, 30.0, salt + 5.0);
	return sin((p.y + p.x * 0.4) * 0.085 + field(p, 90.0, salt + 4.0) * 11.0 + b * 2.5) * 0.9 + b * 0.8 + field(p, 8.0, salt + 6.0) * 0.35;
}

float ledge(vec2 p) {  // rock stepping up from its edge
	float n = field(p, 26.0, salt + 8.0) * 0.65 + field(p, 8.0, salt + 9.0) * 0.35;
	return min(9.0, floor((max(0.0, dist(p).g) + n * 16.0) / 7.0)) + n * 0.8;
}

float crown(vec2 p) {  // canopy: overlapping round clumps
	float best = 0.0;
	vec2 c = floor(p / 15.0);
	for (int y = -2; y <= 2; y++) {
		for (int x = -2; x <= 2; x++) {
			vec2 q = c + vec2(float(x), float(y));
			vec2 at = (q + vec2(rand(q, salt + 11.0), rand(q, salt + 12.0))) * 15.0;
			float r = 9.0 + 12.0 * rand(q, salt + 13.0);
			float d = length(p - at);
			if (d < r) {
				best = max(best, rand(q, salt + 14.0) * 0.7 + sqrt(1.0 - d * d / (r * r + 1.0)) * r / 14.0);
			}
		}
	}
	return best;
}

vec4 sunk(vec2 p, float d, int w) {
	float v;
	if (low_kind[w] == 0) {
		float chop = field(p, 9.0, salt + 3.0);
		if (d > 3.5 && d < 5.5 && chop > 0.42) {
			return foam[w];
		}
		v = 0.44 + sin(p.y * 0.16 + field(p, 30.0, salt + 2.0) * 13.0) * 0.17 + (chop - 0.5) * 0.35 + max(0.0, 7.0 - d) * 0.045;
		return low_pal[w * 6 + tone(v, low_n[w], 0.3, p)];
	}
	if (low_kind[w] == 1) {
		return low_pal[w * 6 + tone(0.95 - d / 30.0 + (field(p, 13.0, salt + 2.0) - 0.5) * 0.35, low_n[w], 0.35, p)];
	}
	if (low_kind[w] == 2) {
		float crust = abs(field(p, 34.0, salt + 2.0) * 0.62 + field(p, 11.0, salt + 3.0) * 0.38 - 0.5);
		return low_pal[w * 6 + tone(1.02 - crust * 9.0 + max(0.0, 6.0 - d) * 0.05, low_n[w], 0.5, p)];
	}
	if (low_kind[w] == 3) {
		float s = swell(p);
		float chop = field(p, 8.0, salt + 6.0);
		if (s > 1.62 && chop > 0.5) {
			return chop > 0.68 ? foam[w] : mix(foam[w], low_pal[w * 6 + 3], 0.6);
		}
		return low_pal[w * 6 + tone(0.40 + (s - swell(p - 2.0)) * 0.75 + s * 0.09, low_n[w], 0.5, p)];
	}
	float r = rand(p, salt + 7.0);
	vec2 near = floor(p / 40.0);
	vec2 star = abs(p - floor((near + 0.2 + 0.6 * vec2(rand(near, salt + 1.0), rand(near, salt + 2.0))) * 40.0));
	if (rand(near, salt + 3.0) < 0.07 && min(star.x, star.y) < 0.5 && max(star.x, star.y) < 1.5) {
		return vec4(0.91, 0.89, 1.0, 1.0);
	}
	if (r > 0.9965) {
		return r > 0.9985 ? vec4(0.78, 0.75, 0.94, 1.0) : vec4(0.35, 0.3, 0.55, 1.0);
	}
	v = (field(p, 120.0, salt + 2.0) * 0.6 + field(p, 32.0, salt + 3.0) * 0.4 - 0.36) * 1.7;
	return low_pal[w * 6 + tone(v, low_n[w], 0.7, p)];
}

vec4 raised(vec2 p, float d, int w) {
	if (high_kind[w] == 1) {
		float h = crown(p);
		if (rand(floor(p / 2.0), salt + 15.0) > 0.9988) {
			return vec4(0.86, 0.49, 0.72, 1.0);  // blossom
		}
		return high_pal[w * 6 + tone(0.36 + (h - crown(p - 3.0)) * 1.15 + h * 0.06, high_n[w], 0.5, p)];
	}
	float n = field(p, 26.0, salt + 8.0) * 0.65 + field(p, 8.0, salt + 9.0) * 0.35;
	if (w == 0 && cap_n > 0 && d + n * 14.0 > 17.0) {  // snow lies on top
		float up = field(p - 2.0, 26.0, salt + 8.0) * 0.65 + field(p - 2.0, 8.0, salt + 9.0) * 0.35;
		return cap_pal[tone(0.62 + (n - up) * 3.0, cap_n, 0.35, p)];
	}
	float h = ledge(p);
	return high_pal[w * 6 + tone(0.3 + (h - ledge(p - 2.0)) * 0.24 + h * 0.035, high_n[w], 0.5, p)];
}

// The floor of the other place, and the broken edge where one gives way to the other.
vec4 under_at(vec2 p, vec4 d, float deep) {
	vec4 c = texture(ground_c, (p + slide + 0.5) / vec2(1600.0, 1200.0));
	if (deep < 2.0) {
		c.rgb *= 0.28;
	} else if (deep < 12.0) {
		c.rgb *= 0.5 + 0.05 * floor(deep / 2.0);
	}
	float away = -d.r;
	if (away > 0.0 && away < 20.0) {
		c.rgb = mix(c.rgb, glow[1].rgb, glow[1].a * (1.0 - floor(away / 4.0) * 4.0 / 21.0));
	}
	return vec4(c.rgb, 1.0);
}

vec4 floor_at(vec2 p, vec4 d, float deep) {
	if (deep > 0.0) {
		return under_at(p, d, deep);
	}
	vec2 uv = (p + slide + 0.5) / vec2(1600.0, 1200.0);
	vec4 c = texture(ground_a, uv);
	bool second = ragged > 0.0 ? d.b + (field(p, 14.0, salt + 20.0) - 0.5) * ragged > 0.0 : raw(floor(p / 20.0) * 20.0 + 10.0).b > 0.0;
	if (second) {
		c = texture(ground_b, uv);
		if (ragged == 0.0) {
			float e = raw(p).b;
			if (striped && e < 5.0) {
				c = e < 1.0 || (int(p.x + p.y) / 7) % 2 == 0 ? vec4(0.086, 0.078, 0.102, 1.0) : vec4(0.604, 0.424, 0.173, 1.0);
			} else if (e < 4.0) {  // the edge plate: a dark joint, then a worn rim
				c.rgb *= e < 2.0 ? 0.45 : 1.35;
			}
		}
	}
	for (int i = 0; i < oval_n; i++) {
		vec4 o = ovals[i];
		vec2 q = (p - o.xy) / o.zw;
		float k = length(q);
		if (oval_kind == 1) {
			float bend = (field(p, 90.0, salt + 21.0) - 0.5) * 0.12;
			if (dot(q, q) + bend < 0.97) {
				c = texture(ground_b, uv);
				vec2 u = (p - 2.0 - o.xy) / o.zw;
				vec2 l = (p + 2.0 - o.xy) / o.zw;
				if (dot(u, u) + bend > 0.97) {
					c = vec4(0.125, 0.22, 0.306, 1.0);
				} else if (dot(l, l) + bend > 0.97) {
					c = vec4(0.549, 0.706, 0.8, 1.0);
				}
			}
		} else if (oval_kind == 2 && k <= 1.0) {  // laid in rings from its own middle
			float m = k * min(o.z, o.w);
			float band = floor(m / 26.0);
			float turn = (atan(q.y, q.x) / 6.2832 + 1.0) * (8.0 + band * 6.0);
			int pick = (int(band) * 5 + int(turn) * 3) % 4;
			c = pick == 0 ? vec4(0.18, 0.231, 0.275, 1.0) : pick == 1 ? vec4(0.204, 0.259, 0.306, 1.0) : pick == 2 ? vec4(0.161, 0.208, 0.251, 1.0) : vec4(0.227, 0.286, 0.341, 1.0);
			if (mod(m, 26.0) < 1.0 || fract(turn) < 0.3 / (band + 1.0)) {
				c = vec4(0.082, 0.114, 0.145, 1.0);
			} else if (mod(m, 26.0) < 2.0) {
				c = vec4(0.353, 0.439, 0.502, 1.0);
			}
			if ((k > 0.8 && k < 0.825) || (k > 0.4 && k < 0.42)) {
				c = mix(c, vec4(0.314, 0.816, 0.91, 1.0), 0.55);
			}
		}
	}
	if (d.a > 0.0) {  // a ford: the same water, shallow enough to wade
		float v = 0.45 + sin(p.y * 0.2 + field(p, 30.0, salt + 2.0) * 14.0) * 0.2 + (field(p, 9.0, salt + 3.0) - 0.5) * 0.4;
		vec4 bed[4] = vec4[4](vec4(0.11, 0.227, 0.196, 1.0), vec4(0.141, 0.29, 0.243, 1.0), vec4(0.18, 0.361, 0.298, 1.0), vec4(0.29, 0.502, 0.408, 1.0));
		c = bed[tone(v, 4, 0.5, p)];
	}
	float away = -d.r;
	if (lipped && away <= 6.0) {
		float e = floor(max(0.0, away));
		bool lamp = int(p.x * 3.0 + p.y * 2.0) % 58 < 4 && (e == 2.0 || e == 3.0);
		c = lamp ? vec4(0.549, 0.941, 1.0, 1.0) : e < 1.0 ? vec4(0.078, 0.106, 0.133, 1.0) : e < 2.0 ? vec4(0.659, 0.737, 0.784, 1.0) : e < 3.0 ? vec4(0.486, 0.565, 0.612, 1.0) : e < 5.0 ? vec4(0.337, 0.408, 0.455, 1.0) : vec4(0.102, 0.137, 0.169, 1.0);
	} else if (away > 0.0 && away < glow_reach) {
		c.rgb = mix(c.rgb, glow[0].rgb, glow[0].a * (1.0 - floor(away / 4.0) * 4.0 / (glow_reach + 1.0)));
	}
	if (deep > -5.0) {  // ground lifting before it breaks
		c.rgb = deep > -2.0 ? c.rgb * 1.5 + 0.05 : c.rgb * 0.7;
	}
	return vec4(c.rgb, 1.0);
}

void fragment() {
	vec2 p = floor(UV * SIZE);
	vec4 d = dist(p);
	float deep = below(p);
	int w = deep > 0.0 ? 1 : 0;
	if (layer == 2) {  // for the light: red is high ground, green is what lies below
		COLOR = vec4(d.g > 0.0 ? 1.0 : 0.0, d.g <= 0.0 && d.r > 0.0 ? 1.0 : 0.0, 0.0, 1.0);
	} else if (layer == 0) {
		COLOR = floor_at(p, d, deep);
	} else if (d.g > 0.0) {
		if (dist(p - 2.0).g <= 0.0) {
			COLOR = high_pal[w * 6 + high_n[w] - 1];
		} else if (dist(p + 2.0).g <= 0.0) {
			COLOR = high_pal[w * 6];
		} else {
			COLOR = raised(p, d.g, w);
		}
	} else {
		vec4 c = vec4(0.0);
		if (d.r > 0.0) {  // sunken, so the near bank is the dark one
			if (dist(p - 2.0).r <= 0.0) {
				c = low_dark[w];
			} else if (dist(p + 2.0).r <= 0.0) {
				c = low_light[w];
			} else {
				c = sunk(p, d.r, w);
			}
		}
		for (float s = 2.0; s <= cast; s += 2.0) {
			vec4 e = dist(p - s);
			if (e.g > 0.0 || (lipped && w == 0 && d.r > 0.0 && e.r <= 0.0)) {
				c = vec4(mix(c.rgb, shadow.rgb, c.a > 0.0 ? shadow.a : 1.0), max(c.a, shadow.a));
				break;
			}
		}
		COLOR = c;
	}
	if (layer != 2) { COLOR.rgb *= light; }
}
