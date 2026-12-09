// E9: unshaded 3-band toon. Light is fixed in VIEW space so every direction/frame is lit the same.
shader_type spatial;
render_mode unshaded, cull_back, depth_draw_opaque;

uniform sampler2D albedo_tex : source_color, filter_nearest;
uniform bool use_tex = false;
uniform bool use_vcol = false;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec3 key_dir = vec3(-0.55, 0.80, 0.30);
uniform float band_hi = 0.40;
uniform float band_lo = -0.30;
uniform float mid = 0.80;
uniform float dark = 0.62;

void fragment() {
	vec3 base = tint.rgb;
	if (use_tex) { base *= texture(albedo_tex, UV).rgb; }
	if (use_vcol) { base *= COLOR.rgb; }
	float d = dot(normalize(NORMAL), normalize(key_dir));
	float s = d > band_hi ? 1.0 : (d > band_lo ? mid : dark);
	ALBEDO = base * s;
}
