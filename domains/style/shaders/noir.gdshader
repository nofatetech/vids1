// Noir: hard black and white with crushed blacks, a cold tint, deep vignette and light grain.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float contrast = 1.5;
uniform float exposure = 0.6;      // <1 brightens shadows before the contrast crush
uniform float lift = -0.04;
uniform float grain = 0.06;
uniform vec4 tint : source_color = vec4(0.88, 0.94, 1.0, 1.0);

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	l = pow(clamp(l, 0.0, 1.0), exposure);
	l = clamp((l - 0.45) * contrast + 0.45 + lift, 0.0, 1.0);
	l += (hash(SCREEN_UV * vec2(1280.0, 720.0) + vec2(TIME)) - 0.5) * grain;
	vec2 d = SCREEN_UV - 0.5;
	l *= clamp(1.0 - 0.8 * dot(d, d) * 2.2, 0.0, 1.0);
	COLOR = vec4(clamp(vec3(l) * tint.rgb, 0.0, 1.0), 1.0);
}
