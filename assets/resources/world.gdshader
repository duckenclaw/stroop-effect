// Dusk sky: a fixed vertical gradient with slow, ink-like bands drifting through it.
//
// Everything is sampled from the 3D view direction. Angles (atan) would pinch the pattern to a
// point at the horizon, which is exactly where the player looks for obstacles.
// The palette avoids saturated blue, green and red on purpose: those belong to the gameplay.
shader_type sky;

group_uniforms Gradient;
uniform vec3 zenith_color : source_color = vec3(0.09, 0.08, 0.2);
uniform vec3 upper_color : source_color = vec3(0.27, 0.17, 0.36);
// Keep in step with fog_light_color in environment.tres, so the track fades into the sky.
uniform vec3 horizon_color : source_color = vec3(0.62, 0.41, 0.49);
uniform vec3 lower_color : source_color = vec3(0.23, 0.16, 0.33);
uniform vec3 abyss_color : source_color = vec3(0.07, 0.11, 0.19);

group_uniforms Bands;
uniform vec3 band_light : source_color = vec3(0.42, 0.31, 0.5);
uniform vec3 band_dark : source_color = vec3(0.09, 0.17, 0.25);
uniform float band_strength : hint_range(0.0, 1.0) = 0.8;
uniform float band_scale : hint_range(0.5, 6.0) = 1.7;
uniform float band_count : hint_range(1.0, 20.0) = 12.0;
uniform float drift_speed : hint_range(0.0, 0.5) = 0.05;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.71, 0.113, 0.419));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float value_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x),
			mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x),
			mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y),
		f.z);
}

vec3 gradient(float h) {
	vec3 above = mix(horizon_color, upper_color, smoothstep(0.0, 0.25, h));
	above = mix(above, zenith_color, smoothstep(0.2, 0.9, h));
	vec3 below = mix(horizon_color, lower_color, smoothstep(0.02, 0.35, -h));
	below = mix(below, abyss_color, smoothstep(0.3, 0.9, -h));
	return h > 0.0 ? above : below;
}

void sky() {
	vec3 color = gradient(EYEDIR.y);

	// Nothing reflects the sky, so the cubemap pass gets by with the plain gradient.
	if (!AT_CUBEMAP_PASS) {
		float t = TIME * drift_speed;
		vec3 p = EYEDIR * band_scale;
		vec3 warp = vec3(
			value_noise(p * 1.3 + vec3(t, 0.0, 4.7)),
			value_noise(p * 1.3 + vec3(8.3, -t, 1.1)),
			value_noise(p * 1.1 + vec3(2.9, 6.1, t)));
		float field = value_noise(p + warp * 1.8) + 0.35 * value_noise(p * 2.0 - warp + vec3(0.0, t, 0.0));

		float wave = 0.5 + 0.5 * sin(field * band_count + t * 2.0);
		float light_band = smoothstep(0.55, 0.8, wave);
		float dark_band = smoothstep(0.55, 0.8, 1.0 - wave);

		// Calm at the horizon, where obstacles appear.
		float strength = band_strength * smoothstep(0.02, 0.3, abs(EYEDIR.y));
		color = mix(color, band_light, light_band * strength * 0.6);
		color = mix(color, band_dark, dark_band * strength);
	}
	COLOR = color;
}
