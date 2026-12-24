shader_type canvas_item;
// Swaps the marker colours of a body part (tools/foes.py) for a palette of four materials, five tones each. White: the flash when struck.

uniform vec4 tones[20];
uniform bool white = false;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.g < 0.01 && c.b > 0.99) {
		c.rgb = tones[clamp(int(round((c.r * 255.0 - 10.0) / 9.0)), 0, 19)].rgb;
	}
	COLOR = vec4(white ? vec3(1.0) : c.rgb, c.a);
}
