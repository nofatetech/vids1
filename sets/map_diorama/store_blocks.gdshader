// Store blocks of the map diorama, one MultiMesh instance per store. Animation runs on the
// GPU from per-instance custom data, so 8,000 blocks cost one draw call:
//   r = time the block lights up (0 = never), g = time it starts to rise (0 = never),
//   b = how many times its own height it rises (a bar growing out of the store).
shader_type spatial;

uniform float now = 0.0;
uniform vec4 lit_color : source_color = vec4(1.0, 0.416, 0.0, 1.0);
uniform vec4 rise_color : source_color = vec4(0.086, 0.635, 0.286, 1.0);
uniform float light_fade = 0.6;
uniform float rise_dur = 1.4;

varying float v_lit;
varying float v_rise;
varying float v_top;

void vertex() {
	float tl = INSTANCE_CUSTOM.r;
	float tr = INSTANCE_CUSTOM.g;
	float h = INSTANCE_CUSTOM.b;
	v_lit = tl > 0.0 ? smoothstep(tl, tl + light_fade, now) : 0.0;
	v_rise = tr > 0.0 ? smoothstep(tr, tr + rise_dur, now) : 0.0;
	v_top = VERTEX.y + 0.5;   // 0 at the bottom, 1 at the top of the unit box
	VERTEX.y = (VERTEX.y + 0.5) * (1.0 + h * v_rise) - 0.5;   // grow up, keep the base
}

void fragment() {
	vec3 base = COLOR.rgb;
	vec3 lit = mix(base, lit_color.rgb, 0.95);
	vec3 bar = mix(lit_color.rgb, rise_color.rgb, smoothstep(0.2, 0.9, v_top));
	vec3 c = mix(base, lit, v_lit);
	c = mix(c, bar, v_rise);
	ALBEDO = c;
	ROUGHNESS = 0.8;
	EMISSION = mix(lit_color.rgb, rise_color.rgb, v_rise) * (v_lit * 0.9 + v_rise * 0.5);
}
