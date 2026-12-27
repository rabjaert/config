// A faint glow around bright text for Ghostty (custom-shader in ghostty.conf).
// Only pixels brighter than THRESHOLD glow, so the background picture does not.
const float STRENGTH = 0.22;
const float THRESHOLD = 0.40;
const float RADIUS = 7.0; // pixels
const int SAMPLES = 24;

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec4 base = texture(iChannel0, uv);

    vec3 glow = vec3(0.0);
    float total = 0.0;
    for (int i = 0; i < SAMPLES; i++) {
        // points spread evenly over a disc (golden angle spiral)
        float r = sqrt((float(i) + 0.5) / float(SAMPLES));
        float a = float(i) * 2.39996;
        vec2 offset = vec2(cos(a), sin(a)) * r * RADIUS / iResolution.xy;
        vec3 c = texture(iChannel0, clamp(uv + offset, 0.0, 1.0)).rgb;
        float luma = dot(c, vec3(0.299, 0.587, 0.114));
        float weight = 1.0 - 0.7 * r;
        glow += c * smoothstep(THRESHOLD, THRESHOLD + 0.2, luma) * weight;
        total += weight;
    }
    glow = glow / total * STRENGTH;

    // screen blend: brightens the dark around the text, never burns out
    fragColor = vec4(1.0 - (1.0 - base.rgb) * (1.0 - glow), base.a);
}
