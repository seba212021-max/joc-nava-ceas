// Ceața vie: un nor cu volum, luminat de sus, cu marginea roasă de vânt și licăriri care trec prin el. a_p = cât de des, timp, sămânță, cât a fost lovit; a_q = culoare, opacitate
void main() {
    vec2 p = v_tex_coord * 2.0 - 1.0;
    vec2 u = p * vec2(0.21, 0.13) + vec2(a_p.z, a_p.z * 0.37);
    vec2 v1 = vec2(a_p.y * 0.012, -a_p.y * 0.008);
    vec2 v2 = vec2(-a_p.y * 0.019, a_p.y * 0.011);
    float n = texture2D(u_texture, fract(u + v1)).g;
    float m = texture2D(u_texture, fract(u * 2.1 + v2)).r;
    float ns = texture2D(u_texture, fract(u + v1 + vec2(0.012, 0.022))).g;
    float ms = texture2D(u_texture, fract(u * 2.1 + v2 + vec2(0.016, 0.030))).r;
    float f = n * 0.66 + m * 0.34;
    float fs = ns * 0.66 + ms * 0.34;
    float r = dot(p, p);
    float d = (1.0 - r) * 1.45 + (f - 0.52) * 1.9 * (0.30 + r) - (1.0 - a_p.x) * (1.2 + 0.6 * f);
    float al = smoothstep(0.0, 0.95, d) * smoothstep(1.0, 0.70, r);
    float lum = clamp(0.50 + (f - fs) * 2.1 + 0.24 * p.y - 0.10 * p.x, 0.0, 1.0);
    float puls = 0.5 + 0.5 * sin(a_p.y * 1.57 + p.x * 2.4 + a_p.z * 9.0);
    float licar = smoothstep(0.60, 0.95, m) * (0.25 + 0.75 * puls);
    vec3 rece = vec3(a_q.r * 0.45 + 0.05, a_q.g * 1.3 + 0.30, a_q.b * 1.02);
    vec3 c = a_q.rgb * (0.26 + 0.40 * lum) + (rece * 0.45 + a_q.rgb * 0.55) * (lum * lum * 0.42) + rece * (licar * 0.24) + rece * ((1.0 - al) * al * 0.75) + vec3(0.70, 0.88, 1.0) * (a_p.w * lum * 0.34);
    al *= a_q.a;
    gl_FragColor = vec4(c * al, al);
}
