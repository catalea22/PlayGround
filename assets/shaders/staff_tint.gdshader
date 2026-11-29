shader_type canvas_item;
// Recolors the cyan crystal key on the staff sprite sheets.

uniform vec4 target : source_color = vec4(0.50, 0.90, 0.90, 1.0);
uniform vec4 glow : source_color = vec4(0.78, 0.98, 1.0, 1.0);

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float key = step(0.45, c.g) * step(0.45, c.b) * (1.0 - step(0.45, c.r));
	float bright = step(0.86, c.g);
	vec3 out_col = mix(target.rgb, glow.rgb, bright);
	vec3 tinted = mix(c.rgb, out_col, key);
	COLOR = vec4(tinted, c.a);
}
