// Singularitatea: orizont negru, inel de fotoni și disc de materie care se răsucește. a_p = deschidere, timp, intensitate, implozie; a_q = culoare, opacitate
void main() {
    vec2 p = (v_tex_coord * 2.0 - 1.0) / max(0.05, a_p.x);
    float r = length(p) + 0.0001;
    float a = atan(p.y, p.x) / 6.2831853;
    float sp = a + a_p.y * (0.55 + 0.35 / (r + 0.25)) + 0.55 / (r + 0.18);
    float n = texture2D(u_texture, fract(vec2(sp, r * 0.55 - a_p.y * 0.18))).r;
    float m = texture2D(u_texture, fract(vec2(sp * 2.0 + 0.3, r * 1.3 + a_p.y * 0.25))).g;
    float oriz = 1.0 - smoothstep(0.235, 0.265, r);
    float fot = exp(-(r - 0.285) * (r - 0.285) * 2600.0);
    float disc = smoothstep(0.25, 0.36, r) * exp(-(r - 0.34) * 4.3) * (1.0 - smoothstep(0.75, 1.0, r));
    float val = disc * (0.25 + 1.5 * n * m + 0.8 * pow(m, 4.0));
    float parte = 1.0 + 0.55 * cos((a - 0.12) * 6.2831853);
    vec3 c = mix(a_q.rgb, vec3(1.0, 0.95, 0.9), clamp(val * parte * 1.15 - 0.35, 0.0, 1.0)) * (val * parte * 1.7) + vec3(0.86, 0.92, 1.0) * fot * 1.15;
    c *= 1.0 - oriz;
    float al = max(oriz, clamp(val * 0.6, 0.0, 0.8));
    gl_FragColor = vec4(c * a_p.z, al) * a_q.a;
}
