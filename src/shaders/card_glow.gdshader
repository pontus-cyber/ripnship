shader_type canvas_item;

// Rarity glow effect for cards. Applied as a modulate/outline.
// Common: no glow. Rare: teal pulse. Full Art: gold + rainbow rotation. Manga: pink multilayer + pulse.

uniform vec4 glow_color : source_color = vec4(1.0, 1.0, 1.0, 0.0);
uniform float glow_intensity : hint_range(0.0, 3.0) = 0.0;
uniform float pulse_speed : hint_range(0.0, 5.0) = 0.0;
uniform bool rainbow_enabled = false;

void fragment() {
	vec4 tex_color = texture(TEXTURE, UV);

	// Rainbow hue rotation for full art cards
	vec4 final_glow = glow_color;
	if (rainbow_enabled) {
		float hue_shift = TIME * 0.5;
		float r = sin(hue_shift) * 0.5 + 0.5;
		float g = sin(hue_shift + 2.094) * 0.5 + 0.5;
		float b = sin(hue_shift + 4.189) * 0.5 + 0.5;
		final_glow = vec4(r, g, b, glow_color.a);
	}

	// Pulse animation
	float pulse = 1.0;
	if (pulse_speed > 0.0) {
		pulse = 0.7 + 0.3 * sin(TIME * pulse_speed);
	}

	// Apply glow as additive blend on edges
	float edge = 1.0 - smoothstep(0.0, 0.15, min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y)));
	vec3 glow = final_glow.rgb * glow_intensity * pulse * edge;

	COLOR = vec4(tex_color.rgb + glow, tex_color.a);
}
