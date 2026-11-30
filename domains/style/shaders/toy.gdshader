// Toy (miniature world): tilt-shift blur away from a horizontal focus band, a little more
// colour and contrast, a soft vignette. Over a low-poly set it reads as a tabletop model.
// Canvas post pass: it sees the rendered 3D frame through hint_screen_texture.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float focus_center = 0.55;   // band centre, 0 = top, 1 = bottom
uniform float focus_width = 0.18;    // half-height of the sharp band
uniform float max_blur = 2.4;        // mip level at the frame edges
uniform float saturation = 1.3;
uniform float contrast = 1.06;
uniform float vignette = 0.22;

void fragment() {
	vec2 uv = SCREEN_UV;
	float d = abs(uv.y - focus_center);
	float blur = smoothstep(focus_width, focus_width + 0.32, d) * max_blur;
	vec3 c = textureLod(screen_tex, uv, blur).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, saturation);
	c = (c - 0.5) * contrast + 0.5;
	vec2 v = uv - 0.5;
	c *= 1.0 - vignette * smoothstep(0.25, 0.75, dot(v, v) * 2.0);
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
