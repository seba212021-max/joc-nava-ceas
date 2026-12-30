// Forja Solară: suprafața stelei fierbe dedesubt, deasupra ei decorul îndepărtat, apoi cel apropiat, luminat de jos, și jarul care urcă.
// u_texture = foaia de decor, u_straturi = normala x, y și cât de topită este materia, u_cer = granulația, filamentele și petele stelei
// u_vedere = deplasarea foii apropiate x, y, scara, deplasarea laterală a celei îndepărtate; u_nori = derularea foii îndepărtate, luminozitate, derularea stelei, efecte
// u_soare = direcția luminii; u_aer = culoarea căldurii, cât de aprinsă este steaua; u_ton = nuanța rocii, strălucirea magmei
void main() {
    vec2 p = v_tex_coord * u_ecran;
    vec2 a = p - u_unda1.xy; float la = length(a) + 0.001; float ka = 1.0 - clamp(abs(la - u_unda1.z) / 17.0, 0.0, 1.0);
    vec2 b = p - u_unda2.xy; float lb = length(b) + 0.001; float kb = 1.0 - clamp(abs(lb - u_unda2.z) / 17.0, 0.0, 1.0);
    vec2 g = p - u_gaura.xy; float lg = length(g) + 0.001; float kg = u_gaura.z * u_gaura.z / (lg + 6.0);
    p += a / la * (ka * ka * u_unda1.w) + b / lb * (kb * kb * u_unda2.w) - g / lg * (min(kg, lg * 1.6) * u_gaura.w);
    float t = u_nori.z;
    vec2 cald = vec2(sin(p.y * 0.11 + t * 1005.3) + sin(p.y * 0.047 - t * 628.3), 0.0) * (0.55 * (1.0 - v_tex_coord.y));
    vec2 su = p / 210.0;
    vec3 m = texture2D(u_cer, fract(su * 0.55 + vec2(0.0, t * 9.0))).rgb;
    vec2 cu = su + (m.gb - 0.5) * 0.07;
    vec3 s1 = texture2D(u_cer, fract(cu + vec2(t, t * 17.0))).rgb;
    vec3 s2 = texture2D(u_cer, fract(cu * 1.9 + vec2(-t * 6.0, t * 23.0))).rgb;
    float jos = 1.0 - v_tex_coord.y;
    float c1 = 1.0 - s1.r; float c2 = 1.0 - s2.r;
    float f = c1 * c1 * (0.55 + 0.75 * m.b) + c2 * c2 * 0.20 + s1.g * s1.g * 0.42 * m.b;
    f = f * (0.30 + 0.80 * jos * jos) * u_aer.a;
    vec3 stea = vec3(0.030, 0.007, 0.016) + vec3(u_aer.r, u_aer.g * 0.42, u_aer.b * 0.7) * (0.050 + 0.10 * m.b + 0.13 * jos * jos) * u_aer.a + vec3(u_aer.r, u_aer.g * 0.78, u_aer.b * 0.5) * (f * 0.50) + vec3(1.0, 0.72, 0.30) * (f * f * f * 0.55);
    vec2 foaie = vec2(1024.0, 1024.0);
    vec4 d = texture2D(u_texture, fract((((p + cald) * 1.9) + vec2(u_vedere.w, u_nori.x)) / foaie));
    vec3 spate = mix(stea, d.rgb * u_ton.rgb * 0.30 + vec3(u_aer.r, u_aer.g * 0.4, u_aer.b) * (0.020 + 0.05 * jos), d.a * 0.90);
    vec2 uv = fract(((p + cald * 0.4 - vec2(104.0, 0.0)) / u_vedere.z + u_vedere.xy) / foaie);
    vec4 c = texture2D(u_texture, uv);
    vec3 h = texture2D(u_straturi, uv).rgb;
    vec2 q = h.xy * 2.0 - 1.004;
    vec3 n = vec3(q, sqrt(max(0.03, 1.0 - dot(q, q))));
    float l = max(0.0, dot(n, u_soare.xyz));
    float sub = max(0.0, -n.y * 0.85 + n.z * 0.18);
    float fr = 1.0 - n.z;
    vec3 roca = c.rgb * u_ton.rgb * (0.12 + 1.05 * l) + (c.rgb * 1.3 + 0.05) * vec3(u_aer.r, u_aer.g * 0.8, u_aer.b * 0.6) * (sub * (0.45 + 0.85 * jos));
    float mz = max(0.0, dot(n, normalize(u_soare.xyz + vec3(0.0, 0.0, 1.0))));
    roca += u_ton.rgb * (pow(mz, 26.0) * 0.16) + u_aer.rgb * (fr * fr * 0.14);
    float puls = 0.78 + 0.22 * sin(p.y * 0.045 + t * 703.7 + s1.g * 5.0);
    vec3 topit = c.rgb * vec3(1.30, 0.80 + 0.20 * c.b, 0.55) * (0.34 + 0.62 * puls * u_ton.a);
    vec3 o = spate * (1.0 - c.a) + mix(roca, topit * c.a, clamp(h.z * 1.15 - 0.05, 0.0, 1.0));
    vec2 je = p * vec2(0.034, 0.020) + vec2(sin(p.y * 0.03 + t * 502.7) * 0.12, -t * 190.0);
    vec2 jc = fract(je) - 0.5; vec2 ji = floor(je); float ha = fract(sin(dot(ji, vec2(12.7, 78.2))) * 437.5);
    float jar = max(0.0, 1.0 - length((jc - vec2(ha - 0.5, fract(ha * 7.3) - 0.5) * 0.7) * vec2(29.0, 50.0)) / (0.9 + ha));
    o += vec3(1.0, 0.48, 0.14) * (jar * step(0.62, ha) * 0.75 * u_nori.w * (0.35 + jos));
    o += vec3(1.0, 0.55, 0.30) * (ka * ka * abs(u_unda1.w) + kb * kb * abs(u_unda2.w)) * 0.016;
    gl_FragColor = vec4(o * u_nori.y, 1.0);
}
