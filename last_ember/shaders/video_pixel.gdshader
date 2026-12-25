shader_type canvas_item;

uniform vec2 pixel_grid = vec2(640.0, 360.0);
uniform float vignette_strength = 0.22;

void fragment() {
	vec2 q_uv = floor(UV * pixel_grid + 0.5) / pixel_grid;
	vec4 col = texture(TEXTURE, clamp(q_uv, vec2(0.0), vec2(1.0)));
	vec2 d = UV - vec2(0.5);
	float vig = 1.0 - smoothstep(0.32, 0.86, length(d)) * vignette_strength;
	COLOR = vec4(col.rgb * vig, col.a);
}
