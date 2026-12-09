shader_type canvas_item;

uniform vec4 outline_color : source_color = vec4(1.0, 0.84, 0.2, 1.0);

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 c = texture(TEXTURE, UV);
	float n = max(
		max(texture(TEXTURE, UV + vec2(px.x, 0.0)).a, texture(TEXTURE, UV - vec2(px.x, 0.0)).a),
		max(texture(TEXTURE, UV + vec2(0.0, px.y)).a, texture(TEXTURE, UV - vec2(0.0, px.y)).a)
	);
	COLOR = c.a > 0.5 ? c : (n > 0.5 ? outline_color : vec4(0.0));
}
