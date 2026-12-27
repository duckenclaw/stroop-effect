// The shield around the player: a ball of six-sided panels that each move on their own.
//
// UV and UV2.x hold the middle of a vertex's panel, UV2.y is 0 at the panel's edge and 1 in its
// middle. Three amounts, each from 0 to 1, tell what is happening:
// `appear` closes the panels from the front to the back, `shatter` throws them away from `hit`, and
// `fade` lets go of them from the top down.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform vec3 tint : source_color = vec3(1.0, 0.78, 0.25);
uniform float appear : hint_range(0.0, 1.0) = 1.0;
uniform float shatter : hint_range(0.0, 1.0) = 0.0;
uniform float fade : hint_range(0.0, 1.0) = 0.0;
uniform float warning : hint_range(0.0, 1.0) = 0.0;  // it is about to run out
uniform vec3 hit = vec3(0.0, 0.0, -1.0);  // direction of the hit, seen from the middle

varying float strength;
varying float broken;
varying float twinkle;
varying float ahead;

float random(vec3 p) {
	return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

vec3 turned(vec3 p, vec3 axis, float angle) {
	return p * cos(angle) + cross(axis, p) * sin(angle) + axis * dot(axis, p) * (1.0 - cos(angle));
}

// How far a panel is when each starts up to `spread` later than the first.
float staggered(float amount, float delay, float spread) {
	return clamp((amount - delay * spread) / (1.0 - spread), 0.0, 1.0);
}

void vertex() {
	vec3 middle = vec3(UV, UV2.x);
	vec3 local = VERTEX - middle;
	float luck = random(middle);
	vec3 away = vec3(luck, random(middle.yzx), random(middle.zxy)) * 2.0 - 1.0;

	float closed = staggered(appear, 0.5 + 0.5 * middle.z, 0.6);
	closed = 1.0 - pow(1.0 - closed, 3.0);
	float flying = staggered(shatter, acos(clamp(dot(middle, hit), -1.0, 1.0)) / PI, 0.2);
	float thrown = 1.0 - pow(1.0 - flying, 2.0);
	float gone = staggered(fade, 0.5 - 0.5 * middle.y + luck * 0.2, 0.55);

	float size = closed * (1.0 - flying * flying) * (1.0 - gone);
	local = turned(local, normalize(away + 0.01), flying * (3.0 + 7.0 * luck)) * size;
	middle += middle * ((1.0 - closed) * 0.6 + gone * 0.25);
	middle += (normalize(middle - hit * 0.5) + away * 0.5) * thrown * (0.7 + luck);
	middle.y += gone * 0.3 - flying * flying * 0.8;
	VERTEX = middle + local;

	strength = closed * (1.0 - gone) * (1.0 - flying * flying);
	broken = max(step(0.001, flying), 1.0 - closed);
	twinkle = pow(0.5 + 0.5 * sin(TIME * (1.0 + luck) + luck * 40.0), 6.0);
	ahead = middle.z;
}

void fragment() {
	// The far half would only make the player harder to see.
	if (!FRONT_FACING && broken < 0.01) {
		discard;
	}
	float rim = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 2.2);
	float soft = fwidth(UV2.y);
	float line = 1.0 - smoothstep(0.1 - soft, 0.1 + soft, UV2.y);
	// A band of light that keeps running from the front to the back.
	float wave = smoothstep(0.25, 0.0, abs(ahead - mix(-1.6, 1.6, fract(TIME * 0.45))));

	float glow = 0.05 + rim * 0.7 + line * (0.32 + 0.6 * rim) + twinkle * 0.12 + wave * (0.08 + line * 0.35);
	glow = mix(glow, 0.55 + 0.45 * line, broken);
	glow *= 1.0 - warning * (0.45 + 0.45 * sin(TIME * 16.0));
	ALBEDO = mix(tint, vec3(1.0, 0.97, 0.88), clamp(line * 0.6 + rim * 0.3 + wave * 0.3, 0.0, 1.0));
	ALPHA = clamp(glow * strength, 0.0, 1.0);
}
