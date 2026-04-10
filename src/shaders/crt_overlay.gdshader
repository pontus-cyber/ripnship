shader_type canvas_item;

// CRT scanline overlay — ported from HTML prototype CSS:
// repeating-linear-gradient(0deg, transparent 0 2px, rgba(255,255,255,0.025) 2px 3px)
// Plus subtle vignette for screen depth.

uniform float scanline_opacity : hint_range(0.0, 0.1) = 0.025;
uniform float scanline_spacing : hint_range(1.0, 6.0) = 3.0;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.3;

void fragment() {
	// Scanlines — horizontal lines every N pixels
	float y_pixel = FRAGCOORD.y;
	float line = mod(y_pixel, scanline_spacing);
	float scanline = step(scanline_spacing - 1.0, line) * scanline_opacity;

	// Vignette — darken edges
	vec2 uv = UV * 2.0 - 1.0;
	float vignette = 1.0 - dot(uv, uv) * vignette_strength;
	vignette = clamp(vignette, 0.0, 1.0);

	COLOR = vec4(vec3(1.0), scanline * vignette);
}
