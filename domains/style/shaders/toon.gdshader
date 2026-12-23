// Toon / cel look: brightness quantised into a few bands (hue kept), a little extra colour and
// a warm paper tint. Pairs with the 3D ink outlines (style `toon`).
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float bands = 4.0;
uniform float saturation = 1.25;
uniform float exposure = 0.7;            // <1 brightens shadows (gamma)
uniform vec4 paper : source_color = vec4(1.0, 0.97, 0.9, 1.0);

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	c = pow(c, vec3(exposure));               // lift dark scenes so the bands have room
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	float q = (floor(l * bands) + 0.5) / bands;
	q = mix(q, l, 0.15);                      // soften the steps a touch
	vec3 chroma = (c - l) * saturation;       // colour kept apart from brightness: no hue blow-up in the dark
	vec3 col = (vec3(q) + chroma * smoothstep(0.0, 0.15, l)) * paper.rgb;
	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
