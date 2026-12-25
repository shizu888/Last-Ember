shader_type canvas_item;

uniform float fade_left : hint_range(0.0, 0.5) = 0.0;
uniform float fade_right : hint_range(0.0, 0.5) = 0.0;

void fragment() {
	vec4 col = texture(TEXTURE, UV) * COLOR;
	float a = 1.0;
	if (fade_left > 0.001) {
		a *= smoothstep(0.0, fade_left, UV.x);
	}
	if (fade_right > 0.001) {
		a *= smoothstep(0.0, fade_right, 1.0 - UV.x);
	}
	col.a *= a;
	COLOR = col;
}
