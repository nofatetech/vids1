// Silent film: black and white with a warm print tone, gate weave (frame shake), exposure
// flicker, grain, dust and scratches, and a rounded, darkened gate. Every random value is per
// frame from TIME, which Movie Maker fixes per recorded frame, so renders are repeatable.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float fps = 18.0;          // how often the "film" changes (weave, flicker, dirt)
uniform float weave = 0.0025;      // frame shake, fraction of the screen
uniform float flicker = 0.10;
uniform float grain = 0.14;
uniform float dirt = 0.6;          // dust specks and scratches, 0 = clean print
uniform float contrast = 1.35;
uniform float exposure = 0.55;     // <1 brightens shadows: night scenes read as day-for-night
uniform vec4 tone : source_color = vec4(1.0, 0.95, 0.85, 1.0);

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	float f = floor(TIME * fps);
	vec2 uv = SCREEN_UV + (vec2(hash(vec2(f, 1.0)), hash(vec2(f, 2.0))) - 0.5) * weave;
	vec3 c = texture(screen_tex, uv).rgb;
	float l = pow(dot(c, vec3(0.299, 0.587, 0.114)), exposure);
	l = clamp((l - 0.5) * contrast + 0.5, 0.0, 1.0);
	l *= 1.0 + (hash(vec2(f, 3.0)) - 0.5) * flicker * 2.0;
	l += (hash(SCREEN_UV * vec2(1280.0, 720.0) + f) - 0.5) * grain;

	// dust: a few dark specks per frame
	for (int i = 0; i < 4; i++) {
		vec2 p = vec2(hash(vec2(f, 10.0 + float(i))), hash(vec2(f, 20.0 + float(i))));
		float r = 0.002 + 0.004 * hash(vec2(f, 30.0 + float(i)));
		float d = length((SCREEN_UV - p) * vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0));
		l *= mix(1.0, smoothstep(r * 0.5, r, d), dirt * step(0.5, hash(vec2(f, 40.0 + float(i)))));
	}
	// scratch: a thin vertical line on some frames
	float sx = hash(vec2(f, 50.0));
	float on = step(0.7, hash(vec2(f, 51.0))) * dirt;
	l = mix(l, l * 1.25 + 0.1, on * (1.0 - smoothstep(0.0, 0.0012, abs(SCREEN_UV.x - sx))));

	// gate: rounded, darkened corners
	vec2 d = abs(SCREEN_UV - 0.5) * 2.0;
	float corner = length(max(d - vec2(0.86, 0.80), 0.0)) / 0.2;
	float vig = clamp(1.0 - 0.55 * dot(SCREEN_UV - 0.5, SCREEN_UV - 0.5) * 2.2, 0.0, 1.0);
	l *= vig * (1.0 - smoothstep(0.6, 1.0, corner));

	COLOR = vec4(clamp(vec3(l) * tone.rgb, 0.0, 1.0), 1.0);
}
