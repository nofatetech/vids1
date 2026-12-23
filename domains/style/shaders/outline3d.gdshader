// Ink outlines for the 3D stage (style `outline` > 0). A fullscreen quad drawn last: it reads
// the depth buffer and draws ink where depth jumps (silhouettes, object edges), plus optional
// colour edges (luma Sobel) for lines inside a shape. Works on the Compatibility renderer, so
// sets and actors share one line without touching their materials.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, blend_mix, fog_disabled, shadows_disabled;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float thickness = 1.5;      // line width in pixels (at 720p; scales with height)
uniform float depth_threshold = 0.06; // relative depth jump that counts as an edge
uniform float color_edges = 0.5;   // 0 = silhouettes only, 1 = strong inner lines
uniform vec4 ink : source_color = vec4(0.06, 0.05, 0.04, 1.0);

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 0.0, 1.0);
}

float linear_depth(vec2 uv, mat4 inv_proj) {
	float d = texture(depth_tex, uv).x;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(uv, d) * 2.0 - 1.0;
#else
	vec3 ndc = vec3(uv * 2.0 - 1.0, d);
#endif
	vec4 v = inv_proj * vec4(ndc, 1.0);
	return -v.z / v.w;
}

float luma(vec2 uv) {
	return dot(texture(screen_tex, uv).rgb, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec2 px = thickness * (VIEWPORT_SIZE.y / 720.0) / VIEWPORT_SIZE;
	vec2 uv = SCREEN_UV;
	float dc = linear_depth(uv, INV_PROJECTION_MATRIX);
	float dl = linear_depth(uv - vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	float dr = linear_depth(uv + vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	float du = linear_depth(uv - vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	float dd = linear_depth(uv + vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	float jump = max(max(abs(dl - dc), abs(dr - dc)), max(abs(du - dc), abs(dd - dc)));
	float e_depth = smoothstep(depth_threshold * 0.5, depth_threshold, jump / max(dc, 0.001));

	float gx = luma(uv + vec2(px.x, 0.0)) - luma(uv - vec2(px.x, 0.0));
	float gy = luma(uv + vec2(0.0, px.y)) - luma(uv - vec2(0.0, px.y));
	float e_color = smoothstep(0.12, 0.3, length(vec2(gx, gy))) * color_edges;

	// no line along the frame border (neighbour samples fall off screen there)
	vec2 inside = step(px * 2.0, uv) * step(uv, 1.0 - px * 2.0);
	ALBEDO = ink.rgb;
	ALPHA = clamp(max(e_depth, e_color), 0.0, 1.0) * ink.a * inside.x * inside.y;
}
