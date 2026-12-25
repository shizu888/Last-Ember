shader_type canvas_item;

uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

void fragment() {
	vec4 base = texture(TEXTURE, UV) * COLOR;
	vec4 tinted = vec4(base.rgb * tint_color.rgb, base.a * tint_color.a);
	COLOR = vec4(mix(tinted.rgb, flash_color.rgb, flash_amount), tinted.a);
}
