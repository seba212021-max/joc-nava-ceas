// Orizontul Negru: stele a căror lumină se curbează, gaura cu inelul ei de materie, epave îndepărtate, epave apropiate luminate dinspre inel, apoi praful tras de maree.
// u_texture = foaia de decor, u_straturi = normala x, y și cât luminează singură materia, u_cer = dungile inelului, praful și stelele
// u_vedere = deplasarea foii apropiate x, y, scara, deplasarea laterală a celei îndepărtate; u_nori = derularea foii îndepărtate, luminozitate, timpul, puterea mareei cu semn
// u_ton = centrul găurii x, y, raza și cât de înclinat este inelul; u_aer = culoarea luminii și cât a dus mareea praful
void main() {
    vec2 p = v_tex_coord * u_ecran;
    vec2 a = p - u_unda1.xy; float la = length(a) + 0.001; float ka = 1.0 - clamp(abs(la - u_unda1.z) / 17.0, 0.0, 1.0);
    vec2 b = p - u_unda2.xy; float lb = length(b) + 0.001; float kb = 1.0 - clamp(abs(lb - u_unda2.z) / 17.0, 0.0, 1.0);
    vec2 g = p - u_gaura.xy; float lg = length(g) + 0.001; float kg = u_gaura.z * u_gaura.z / (lg + 6.0);
    p += a / la * (ka * ka * u_unda1.w) + b / lb * (kb * kb * u_unda2.w) - g / lg * (min(kg, lg * 1.6) * u_gaura.w);
    float t = u_nori.z;
    vec2 d = p - u_ton.xy; float ld = length(d) + 0.001; float r = ld / u_ton.z; vec2 dir = d / ld;
    vec2 ps = p - d * min(2.4 / (r * r), 3.0);
    vec3 m = texture2D(u_cer, fract(ps / 256.0 + vec2(0.0, t * 5.0))).rgb;
    float praf = texture2D(u_cer, fract(ps / 340.0 + vec2(t * 2.0, t * 9.0))).g;
    float gol = smoothstep(0.985, 1.05, r); float mare = clamp((u_ton.z - 34.0) / 60.0, 0.0, 1.0);
    vec3 cer = vec3(0.004, 0.005, 0.011) + u_aer.rgb * (praf * praf * 0.17 + (0.10 - 0.07 * mare) / (0.7 + r * r * 0.35)) + vec3(0.86, 0.92, 1.0) * (m.b * (1.0 - 0.7 * praf));
    cer *= gol;
    vec2 e = vec2(d.x, d.y / u_ton.w); float re = length(e) / u_ton.z; float fi = atan(e.y, e.x) * 0.159155;
    float dop = 1.0 - 0.62 * dir.x;
    float i1 = texture2D(u_cer, fract(vec2(re * 0.21 - 0.13, fi * 2.0 + t * 36.0)).yx).r;
    float i2 = texture2D(u_cer, fract(vec2(re * 0.37 + 0.31, fi * 3.0 + t * 64.0)).yx).r;
    float banda = smoothstep(1.55, 1.95, re) * smoothstep(5.2, 2.6, re);
    float disc = banda * (0.22 + 1.25 * i1 * i2 + 0.35 * i1) * mix(gol, 1.0, step(d.y, 0.0));
    float arc = smoothstep(1.10, 1.24, r) * smoothstep(2.05 - 0.60 * mare, 1.30 - 0.16 * mare, r) * (0.30 + 0.70 * smoothstep(-0.25, 0.75, dir.y));
    float fa = atan(d.y, d.x) * 0.159155; float i3 = texture2D(u_cer, fract(vec2(fa * 3.0 + t * 48.0, r * 0.30))).r;
    float foton = 1.0 - clamp(abs(r - 1.075) / 0.050, 0.0, 1.0);
    float lum = (disc * (0.95 - 0.58 * mare) + arc * (0.30 + 0.95 * i3)) * dop;
    vec3 inel = u_aer.rgb * lum * 0.95 + vec3(1.0, 0.985, 0.96) * (lum * lum * 0.42 + foton * foton * 1.15);
    cer = cer * (1.0 - clamp(disc * 0.9, 0.0, 0.9)) + inel;
    vec2 foaie = vec2(1024.0, 1024.0);
    vec2 pc = p - d * (0.62 / (1.0 + r * r));
    vec4 f = texture2D(u_texture, fract((pc * 1.9 + vec2(u_vedere.w, u_nori.x)) / foaie));
    vec3 spate = mix(cer, f.rgb * (vec3(0.10, 0.12, 0.17) + u_aer.rgb * (0.52 / (0.6 + r * 0.45))) + u_aer.rgb * 0.018, f.a * 0.93);
    vec2 pa = p - d * (0.30 / (1.0 + r * r));
    vec2 uv = fract(((pa - vec2(104.0, 0.0)) / u_vedere.z + u_vedere.xy) / foaie);
    vec4 c = texture2D(u_texture, uv);
    vec3 h = texture2D(u_straturi, uv).rgb;
    vec2 q = h.xy * 2.0 - 1.004;
    vec3 n = vec3(q, sqrt(max(0.03, 1.0 - dot(q, q))));
    vec3 lu = normalize(vec3(-d, u_ton.z * 0.9 + 26.0));
    float l = max(0.0, dot(n, lu)); float cade = 1.0 / (0.55 + ld * 0.0058);
    float mz = max(0.0, dot(n, normalize(lu + vec3(0.0, 0.0, 1.0))));
    float fr = 1.0 - n.z;
    vec3 fata = c.rgb * (vec3(0.10, 0.12, 0.18) + (u_aer.rgb * 0.75 + 0.25) * (1.85 * l * l * cade)) + (u_aer.rgb * 0.6 + 0.4) * ((pow(mz, 26.0) * 0.42 + fr * fr * l * 0.55) * cade * c.a);
    float clipa = 0.55 + 0.45 * step(0.0, sin(p.y * 0.11 + t * 1005.3) + 0.55);
    fata = mix(fata, c.rgb * (u_aer.rgb * 0.5 + 0.5) * (0.62 * clipa), clamp(h.z * 1.1 - 0.05, 0.0, 1.0));
    vec3 o = spate * (1.0 - c.a) + fata;
    float tr = abs(u_nori.w);
    float d1 = texture2D(u_cer, fract(vec2(p.x / 300.0 - u_aer.a, p.y / 210.0 + t * 24.0))).r;
    float d2 = texture2D(u_cer, fract(vec2(p.x / 190.0 - u_aer.a * 2.0, p.y / 120.0 + 0.37 + t * 47.0))).r;
    o += (u_aer.rgb * 0.5 + vec3(0.30, 0.42, 0.62)) * ((smoothstep(0.62, 0.95, d1) * 0.16 + smoothstep(0.70, 1.0, d2) * 0.30) * tr);
    o += vec3(0.70, 0.80, 1.0) * (ka * ka * abs(u_unda1.w) + kb * kb * abs(u_unda2.w)) * 0.016;
    gl_FragColor = vec4(o * u_nori.y, 1.0);
}
