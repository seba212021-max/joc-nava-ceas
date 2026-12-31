// Nebuloasa Vie: gaz adânc cu fibre care luminează pe rând, creaturile îndepărtate, cele apropiate, care pulsează, apoi un văl de ceață și planctonul.
// u_texture = foaia de decor, u_straturi = normala x, y și cât luminează singură materia, u_cer = norii, fibrele și stelele
// u_vedere = deplasarea foii apropiate x, y, scara, deplasarea laterală a celei îndepărtate; u_nori = derularea foii îndepărtate, luminozitate, derularea gazului, efecte
// u_soare = direcția luminii; u_aer = culoarea gazului, cât de des este; u_ton = nuanța țesutului, strălucirea luminilor vii
void main() {
    vec2 p = v_tex_coord * u_ecran;
    vec2 a = p - u_unda1.xy; float la = length(a) + 0.001; float ka = 1.0 - clamp(abs(la - u_unda1.z) / 17.0, 0.0, 1.0);
    vec2 b = p - u_unda2.xy; float lb = length(b) + 0.001; float kb = 1.0 - clamp(abs(lb - u_unda2.z) / 17.0, 0.0, 1.0);
    vec2 g = p - u_gaura.xy; float lg = length(g) + 0.001; float kg = u_gaura.z * u_gaura.z / (lg + 6.0);
    p += a / la * (ka * ka * u_unda1.w) + b / lb * (kb * kb * u_unda2.w) - g / lg * (min(kg, lg * 1.6) * u_gaura.w);
    float t = u_nori.z;
    vec2 su = p / 250.0;
    vec3 m = texture2D(u_cer, fract(su * 0.70 + vec2(-t * 2.0, t * 11.0))).rgb;
    vec2 cu = su + (m.rg - 0.5) * 0.10;
    vec3 s1 = texture2D(u_cer, fract(cu + vec2(t * 3.0, t * 19.0))).rgb;
    float stele = texture2D(u_cer, fract(p / 256.0 + vec2(0.0, t * 5.0))).b;
    float val = p.y * 0.021 + m.r * 5.0;
    float puls = 0.5 + 0.5 * sin(val - t * 716.28);
    float puls2 = 0.5 + 0.5 * sin(val * 1.7 + 2.1 - t * 502.65);
    vec3 alta = vec3(u_aer.b * 0.16, u_aer.g * 0.55 + 0.30, u_aer.b * 0.62);
    vec3 gaz = u_aer.rgb * (m.r * m.r * 0.30 + s1.r * 0.11) + alta * (m.g * (0.10 + 0.34 * puls) * (0.35 + s1.r)) + mix(alta, u_aer.rgb, s1.r) * (s1.g * s1.g * (0.10 + 0.42 * puls2));
    vec3 cer = vec3(0.010, 0.007, 0.030) + gaz * u_aer.a + vec3(0.82, 0.88, 1.0) * (stele * (1.0 - 0.8 * s1.r) * 0.85);
    vec2 leagan = vec2(sin(p.y * 0.026 + t * 1005.3), cos(p.x * 0.031 + t * 816.81));
    vec2 foaie = vec2(1024.0, 1024.0);
    vec4 d = texture2D(u_texture, fract(((p + leagan * 1.1) * 1.9 + vec2(u_vedere.w, u_nori.x)) / foaie));
    vec3 spate = mix(cer, d.rgb * u_ton.rgb * (0.26 + 0.16 * puls2) + u_aer.rgb * (0.045 * u_aer.a), d.a * 0.88);
    vec2 uv = fract(((p + leagan * 0.8 - vec2(104.0, 0.0)) / u_vedere.z + u_vedere.xy) / foaie);
    vec4 c = texture2D(u_texture, uv);
    vec3 h = texture2D(u_straturi, uv).rgb;
    vec2 q = h.xy * 2.0 - 1.004;
    vec3 n = vec3(q, sqrt(max(0.03, 1.0 - dot(q, q))));
    float l = max(0.0, dot(n, u_soare.xyz));
    float fr = 1.0 - n.z;
    float bate = 0.42 + 0.58 * smoothstep(0.15, 0.95, 0.5 + 0.5 * sin(p.y * 0.034 + p.x * 0.012 - t * 716.28 + s1.r * 3.0));
    float mz = max(0.0, dot(n, normalize(u_soare.xyz + vec3(0.0, 0.0, 1.0))));
    vec3 viu = c.rgb * u_ton.rgb * (0.30 + 0.85 * l) + (u_aer.rgb * 0.5 + alta * 0.5) * (fr * fr * (0.22 + 0.30 * bate) * c.a) + vec3(0.85, 0.92, 1.0) * (pow(mz, 30.0) * 0.13 * c.a);
    viu = mix(viu, c.rgb * (0.40 + 1.05 * bate * u_ton.a), clamp(h.z * 1.2 - 0.06, 0.0, 1.0));
    float lu = dot(viu, vec3(0.34, 0.33, 0.33)); float al = smoothstep(0.30, 0.85, lu);
    viu = mix(viu, (alta * 0.9 + u_aer.rgb * 0.7) * lu * 1.35, al * 0.55) * (1.0 - 0.34 * al);
    vec3 o = spate * (1.0 - c.a) + viu;
    float ceata = smoothstep(0.42, 0.95, s1.r) * 0.20 * u_aer.a;
    o = o * (1.0 - ceata) + (u_aer.rgb * 0.36 + alta * (0.10 + 0.16 * puls)) * ceata;
    vec2 je = p * vec2(0.036, 0.023) + vec2(sin(p.y * 0.035 + t * 628.32) * 0.35, t * 60.0);
    vec2 jc = fract(je) - 0.5; vec2 ji = floor(je); float ha = fract(sin(dot(ji, vec2(12.7, 78.2))) * 437.5);
    float pl = max(0.0, 1.0 - length((jc - vec2(ha - 0.5, fract(ha * 7.3) - 0.5) * 0.7) * vec2(27.0, 43.0)) / (0.8 + ha));
    o += mix(vec3(0.35, 1.0, 0.86), vec3(0.72, 0.50, 1.0), step(0.80, ha)) * (pl * step(0.58, ha) * (0.18 + 0.62 * puls2) * u_nori.w);
    o += vec3(0.55, 0.65, 1.0) * (ka * ka * abs(u_unda1.w) + kb * kb * abs(u_unda2.w)) * 0.016;
    gl_FragColor = vec4(o * u_nori.y, 1.0);
}
