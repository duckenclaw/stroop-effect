// The logo in the menu: waves of the three colors spread from the letters without end, while the
// letters sway. The texture holds each pixel's distance from the letters, so everything stays sharp at
// any size. Both come from store/logo/make_logo.py; distances are in the same units.
shader_type canvas_item;

uniform vec4 cream : source_color = vec4(1.0, 0.957, 0.863, 1.0);
uniform vec4 ink : source_color = vec4(0.039, 0.039, 0.071, 1.0);
uniform vec4 first_color : source_color = vec4(0.302, 1.0, 0.533, 1.0);
uniform vec4 second_color : source_color = vec4(0.184, 0.608, 1.0, 1.0);
uniform vec4 third_color : source_color = vec4(1.0, 0.247, 0.341, 1.0);
uniform float wave_speed = 0.35;  // waves per second
uniform float sway = 0.007;       // share of the logo's size
uniform float sway_speed = 1.3;

// What black and white in the texture stand for.
const float NEAREST = -10.0;
const float FURTHEST = 46.0;
const float GAP = 6.0;     // ink around the letters
const float WAVE = 12.0;   // one color and the ink after it
const float EDGE = 42.0;   // where the logo ends

void fragment() {
	vec2 uv = UV;
	uv.x += sin(UV.y * 7.0 + TIME * sway_speed) * sway;
	uv.y += sin(UV.x * 9.0 + TIME * sway_speed * 0.8) * sway * 2.0;
	float away = mix(NEAREST, FURTHEST, texture(TEXTURE, uv).r);
	float soft = max(fwidth(away), 0.001) * 0.75;

	float wave = (away - GAP) / WAVE - TIME * wave_speed;
	float number = mod(floor(wave), 3.0);
	vec3 paint = number < 0.5 ? first_color.rgb : number < 1.5 ? second_color.rgb : third_color.rgb;
	// Distance to the middle of the colored half of the wave.
	float stripe = abs(fract(wave) - 0.25);
	stripe = min(stripe, 1.0 - stripe) * WAVE;
	vec3 color = mix(paint, ink.rgb, smoothstep(WAVE * 0.25 - soft, WAVE * 0.25 + soft, stripe));
	color = mix(ink.rgb, color, smoothstep(GAP - soft, GAP + soft, away));
	color = mix(color, ink.rgb, smoothstep(EDGE - GAP - soft, EDGE - GAP + soft, away));
	color = mix(cream.rgb, color, smoothstep(-soft, soft, away));
	COLOR = vec4(color, COLOR.a * (1.0 - smoothstep(EDGE - soft, EDGE + soft, away)));
}
