shader_type canvas_item;

render_mode unshaded;

#define MAXCOLORS 16

uniform float dither_strength : hint_range(0.0, 1.0) = 0.5;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

uniform bool enabled = true;
uniform bool dithering = true;
uniform int colors : hint_range(2, MAXCOLORS) = 12;
uniform int dither_size : hint_range(1, 8) = 1;

float dithering_pattern(ivec2 fragcoord) {
	const float pattern[16] = float[](
		0.00, 0.50, 0.10, 0.65,
		0.75, 0.25, 0.90, 0.35,
		0.20, 0.70, 0.05, 0.50,
		0.95, 0.40, 0.80, 0.30
	);

	int x = fragcoord.x % 4;
	int y = fragcoord.y % 4;

	return pattern[y * 4 + x];
}

float reduce_color(float raw, float dither, int depth) {
	if (depth <= 0) {
		return raw;
	}

	float div = 1.0 / float(depth);
	int i = 0;

	while (i < depth) {
		if (raw > div * float(i + 1)) {
			i += 1;
			continue;
		}

		if (raw * float(depth) - float(i) <= dither * 0.999) {
			return div * float(i);
		} else {
			return div * float(i + 1);
		}
	}

	return 1.0;
}

void fragment() {
	vec4 raw = texture(screen_texture, SCREEN_UV);
	ivec2 uv = ivec2(FRAGCOORD.xy / float(dither_size));

	if (enabled) {
		float dithering_value = 1.0;
		if (dithering) {
			float bayer = dithering_pattern(uv);
			dithering_value = clamp(0.5 + (bayer - 0.5) * dither_strength, 0.0, 1.0);
		}

		int depth = max(colors - 1, 1);

		COLOR.r = reduce_color(raw.r, dithering_value, depth);
		COLOR.g = reduce_color(raw.g, dithering_value, depth);
		COLOR.b = reduce_color(raw.b, dithering_value, depth);
		COLOR.a = raw.a;
	} else {
		COLOR = raw;
	}
}
