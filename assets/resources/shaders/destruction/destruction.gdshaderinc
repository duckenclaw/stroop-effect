// What every destruction effect gets to work with. destruction.gd sets these for each block, so the
// materials can be shared.
//
// Positions are measured from the middle of the block along the world's axes, in metres: +y is up
// and +z is toward the camera, whichever way the block's mesh was turned.
instance uniform float progress : hint_range(0.0, 1.0), instance_index(1) = 0.0;
instance uniform vec3 hit_point : instance_index(2) = vec3(0.0, 0.0, 0.5);
instance uniform vec3 half_size : instance_index(3) = vec3(0.5);
instance uniform float reach : instance_index(4) = 1.0;  // from the hit to the farthest corner
instance uniform float side : instance_index(5) = 1.0;  // 1 or -1, for effects that draw the block twice

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

// Smooth noise from -1 to 1.
float noise(vec3 p) {
	vec3 cell = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec2 o = vec2(0.0, 1.0);
	float low = mix(mix(hash(cell), hash(cell + o.yxx), f.x), mix(hash(cell + o.xyx), hash(cell + o.yyx), f.x), f.y);
	float high = mix(mix(hash(cell + o.xxy), hash(cell + o.yxy), f.x), mix(hash(cell + o.xyy), hash(cell + o.yyy), f.x), f.y);
	return mix(low, high, f.z) * 2.0 - 1.0;
}

// Fast at first, so the way ahead of the player clears at once.
float ease_out(float t) {
	return 1.0 - (1.0 - t) * (1.0 - t);
}
