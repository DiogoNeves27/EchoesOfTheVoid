shader_type canvas_item;
// What stands in the way of light: red is how high it is, green is water or lava, blue is a figure (it is lit on the near side).
varying vec4 how;
void vertex() { how = COLOR; }
void fragment() {
	float a = texture(TEXTURE, UV).a;
	if (a < 0.9) { discard; }
	COLOR = vec4(how.b > 0.99 && how.g > 0.99 ? texture(TEXTURE, UV).rgb : how.rgb, 1.0);
}
