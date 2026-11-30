// A glowing wave ring on the map diorama; `dashed` makes it a goal outline.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

uniform vec4 color : source_color = vec4(1.0, 0.416, 0.0, 1.0);
uniform bool dashed = false;

varying vec3 v_local;

void vertex() {
	v_local = VERTEX;
}

void fragment() {
	float a = 0.85;
	if (dashed) {
		float ang = atan(v_local.z, v_local.x);
		a = step(0.5, fract(ang * 18.0)) * 0.9;
		if (a < 0.01) { discard; }
	}
	ALBEDO = color.rgb;
	ALPHA = a;
}
