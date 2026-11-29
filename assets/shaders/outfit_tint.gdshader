shader_type canvas_item;
// Recolors the green key used by the modular outfit on the character body.

uniform vec4 target : source_color = vec4(0.36, 0.62, 0.42, 1.0);
uniform vec4 shade : source_color = vec4(0.22, 0.42, 0.27, 1.0);
uniform vec4 highlight : source_color = vec4(0.66, 0.84, 0.68, 1.0);

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float greenish = step(c.r + 0.08, c.g) * step(c.b + 0.08, c.g) * step(0.35, c.g);
	float is_shade = 1.0 - step(0.86, c.g);
	float is_highlight = step(0.40, c.r);
	vec3 out_col = mix(target.rgb, shade.rgb, is_shade);
	out_col = mix(out_col, highlight.rgb, is_highlight);
	vec3 tinted = mix(c.rgb, out_col, greenish);
	COLOR = vec4(tinted, c.a);
}
