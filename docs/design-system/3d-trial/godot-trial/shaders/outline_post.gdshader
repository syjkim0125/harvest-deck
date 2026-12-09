// E9: 1px silhouette outline at native resolution (4-neighbour alpha test), no filtering.
shader_type canvas_item;
render_mode unshaded;

uniform vec4 line_color : source_color = vec4(0.10, 0.08, 0.16, 1.0);
uniform bool enabled = true;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 px = TEXTURE_PIXEL_SIZE;
	if (c.a >= 0.5) {
		COLOR = vec4(c.rgb, 1.0);
	} else if (enabled) {
		float n = texture(TEXTURE, UV + vec2(px.x, 0.0)).a + texture(TEXTURE, UV - vec2(px.x, 0.0)).a
			+ texture(TEXTURE, UV + vec2(0.0, px.y)).a + texture(TEXTURE, UV - vec2(0.0, px.y)).a;
		COLOR = n > 0.5 ? line_color : vec4(0.0);
	} else {
		COLOR = vec4(0.0);
	}
}
