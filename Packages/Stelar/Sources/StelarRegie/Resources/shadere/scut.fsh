// Scutul: suprafață care ondulează din punctul de impact. a_p = impact x, y, vârstă 0…1, prezență; a_q = culoare, opacitate
void main() {
    vec2 p = v_tex_coord * 2.0 - 1.0;
    float r = length(p);
    float z = sqrt(max(0.0, 1.0 - r * r));
    float f = 1.0 - z; f = f * f * f;
    vec2 d = p - a_p.xy; float l = length(d);
    float t = a_p.z;
    float fr = l - t * 2.1;
    float val = exp(-fr * fr * 46.0) * (1.0 - t) * (1.0 - t);
    float ond = sin(fr * 26.0) * exp(-fr * fr * 7.0) * (1.0 - t) * (1.0 - t);
    vec2 h = (p + p * ond * 0.05) * vec2(6.4, 7.39) / (0.55 + 0.45 * z);
    vec2 h1 = abs(fract(h) - 0.5); vec2 h2 = abs(fract(h + 0.5) - 0.5);
    float ret = min(max(h1.x * 1.0 + h1.y * 0.58, h1.y * 1.15), max(h2.x * 1.0 + h2.y * 0.58, h2.y * 1.15));
    float cel = clamp((ret - 0.36) * 9.0, 0.0, 1.0);
    float loc = exp(-l * l * 2.6) * (1.0 - t);
    float marg = clamp((1.0 - r) * 24.0, 0.0, 1.0);
    float v = (f * 0.60 * a_p.w + val * 0.95 + max(0.0, ond) * 0.25 + cel * (loc * 0.95 + val * 0.6 + f * 0.25 * a_p.w)) * marg;
    gl_FragColor = vec4(a_q.rgb * v + vec3(1.0) * (val * loc + loc * loc * loc * 0.8) * marg, v * 0.35) * a_q.a;
}
