// Arcul ultimatei, sub navă. a_p = plin, strălucire, folosiri (0 = fără trepte), clipire; a_q = culoare, opacitate
void main() {
    vec2 p = v_tex_coord * 2.0 - 1.0;
    float r = length(p);
    float a = atan(p.x, -p.y) / 1.12;
    float in1 = clamp((1.0 - abs(a)) * 26.0, 0.0, 1.0);
    float plin = clamp((a_p.x * 2.0 - 1.0 - a) * 30.0, 0.0, 1.0) * step(0.004, a_p.x);
    float tr = abs(r - 0.90);
    float linie = clamp(1.0 - (tr - 0.028) * 28.0, 0.0, 1.0);
    float halo = exp(-tr * tr * 120.0) * in1;
    float pas = 1.0;
    if (a_p.z > 1.5) { pas = clamp(abs(fract((a * 0.5 + 0.5) * a_p.z + 0.5) - 0.5) * 30.0 / a_p.z, 0.0, 1.0); }
    float v = linie * in1 * pas;
    vec3 c = a_q.rgb * (v * (0.16 + 0.84 * plin)) + a_q.rgb * (halo * plin * (0.16 + a_p.y * 0.55)) + vec3(1.0) * (v * plin * (a_p.y * 0.5 + a_p.w));
    gl_FragColor = vec4(c, v * (0.30 + 0.6 * plin)) * a_q.a;
}
