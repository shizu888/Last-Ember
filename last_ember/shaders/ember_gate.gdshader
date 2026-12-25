shader_type canvas_item;

uniform float time_offset = 0.0;
uniform vec4 tint_color : source_color = vec4(0.88, 0.22, 0.14, 0.65);

void fragment() {
	vec2 uv = UV;
	float edge_x = 1.0 - abs(uv.x - 0.5) * 2.0;
	edge_x = pow(max(edge_x, 0.0), 1.4);
	float fade_y = smoothstep(0.0, 0.28, uv.y) * smoothstep(1.0, 0.72, uv.y);
	float wave = sin(uv.y * 28.0 + TIME * 4.5 + time_offset) * 0.5 + 0.5;
	float wave2 = sin(uv.y * 54.0 + TIME * 7.2 - uv.x * 12.0) * 0.5 + 0.5;
	float wisps = 0.55 + 0.45 * mix(wave, wave2, 0.4);
	float a = edge_x * fade_y * wisps * tint_color.a;
	vec3 col = mix(tint_color.rgb, vec3(1.0, 0.62, 0.24), wave2 * edge_x * 0.45);
	COLOR = vec4(col, a);
}
