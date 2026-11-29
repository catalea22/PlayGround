shader_type canvas_item;
// Recolors the magenta key used by the modular hair sprite sheets.

uniform vec4 target : source_color = vec4(0.54, 0.33, 0.20, 1.0);
uniform vec4 shade : source_color = vec4(0.34, 0.19, 0.12, 1.0);
uniform vec4 highlight : source_color = vec4(0.72, 0.49, 0.32, 1.0);

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float key = step(0.55, c.r) * (1.0 - step(0.42, c.g)) * step(0.55, c.b);
	float lum = (c.r + c.b) * 0.5;
	vec3 out_col = mix(shade.rgb, target.rgb, smoothstep(0.72, 0.92, lum));
	out_col = mix(out_col, highlight.rgb, step(0.55, c.g));
	vec3 tinted = mix(c.rgb, out_col, key);
	COLOR = vec4(tinted, c.a);
}
