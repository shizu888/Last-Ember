shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float active : hint_range(0.0, 1.0) = 0.0;
uniform float invert : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec4 col = texture(screen_texture, SCREEN_UV);
	float lum = dot(col.rgb, vec3(0.299, 0.587, 0.114));
	float bw = step(0.24, lum);
	float final_bw = mix(bw, 1.0 - bw, invert);
	COLOR = vec4(mix(col.rgb, vec3(final_bw), active), 1.0);
}
