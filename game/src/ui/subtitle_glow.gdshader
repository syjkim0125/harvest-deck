shader_type canvas_item;
// Soft subtitle backing: one feathered band per text line, merged with max() so
// overlaps never double-darken. Each band's ends follow that line's own width.
uniform vec2 area_size = vec2(480.0, 854.0);
uniform vec4 line0 = vec4(0.0);
uniform vec4 line1 = vec4(0.0);
uniform vec4 line2 = vec4(0.0);
uniform vec4 line3 = vec4(0.0);
uniform int line_count = 0;
uniform vec2 feather = vec2(34.0, 16.0);
uniform vec4 tint : source_color = vec4(0.02, 0.03, 0.06, 0.62);

float band(vec2 p, vec4 r) {
	vec2 c = (r.xy + r.zw) * 0.5;
	vec2 h = (r.zw - r.xy) * 0.5;
	vec2 d = max(abs(p - c) - h, vec2(0.0)) / feather;
	return 1.0 - smoothstep(0.0, 1.0, length(d));
}

void fragment() {
	vec2 p = UV * area_size;
	float a = 0.0;
	if (line_count > 0) a = max(a, band(p, line0));
	if (line_count > 1) a = max(a, band(p, line1));
	if (line_count > 2) a = max(a, band(p, line2));
	if (line_count > 3) a = max(a, band(p, line3));
	COLOR = vec4(tint.rgb, tint.a * a);
}
