shader_type canvas_item;
// Pulses the pixels that match up to three glow colors toward white, so eyes and
// crystals seem to glow. The colors come from the palette in the art doc. It reads
// the unmodulated texture, so the node's own modulate (a hit flash, say) still applies.
// A glow color with a negative red is an unused slot.

uniform vec3 glow_color_a = vec3(-1.0);
uniform vec3 glow_color_b = vec3(-1.0);
uniform vec3 glow_color_c = vec3(-1.0);
// How far a pixel may be from a glow color (the largest channel difference, 0 to 1)
// and still count. The edge fades out, so antialiased pixels pulse a little less.
uniform float tolerance = 0.2;
// How close to white a glow pixel gets at the peak of the pulse, 0 to 1.
uniform float strength = 0.6;
// Pulses per second times two pi.
uniform float speed = 3.0;
// Where in the pulse this sprite starts. The enemy script randomizes it.
uniform float phase = 0.0;

float key_match(vec3 pixel, vec3 key) {
	if (key.r < 0.0) {
		return 0.0;
	}
	vec3 diff = abs(pixel - key);
	float distance_to_key = max(diff.r, max(diff.g, diff.b));
	return 1.0 - smoothstep(tolerance * 0.5, tolerance, distance_to_key);
}

void fragment() {
	vec3 pixel = texture(TEXTURE, UV).rgb;
	float mask = max(
			key_match(pixel, glow_color_a),
			max(key_match(pixel, glow_color_b), key_match(pixel, glow_color_c))
	);
	float pulse = 0.5 + 0.5 * sin(TIME * speed + phase);
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0), mask * strength * pulse);
}
