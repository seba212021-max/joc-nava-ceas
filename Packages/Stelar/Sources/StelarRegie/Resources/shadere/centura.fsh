// Centura de Cristal: patru straturi care alunecă cu viteze diferite. Cristalele refractă ce este în spatele lor și rup lumina în culori.
// u_texture = foaia de decor, u_straturi = normala x, y și masca de sticlă, u_cer = vălul și stelele
// u_vedere = deplasarea foii apropiate x, y, scara, deplasarea laterală a celei îndepărtate; u_nori = derularea foii îndepărtate, luminozitate, derularea cerului, efecte
// u_soare = direcția luminii; u_aer = culoarea ceții, cât de deasă este; u_ton = nuanța pietrei, strălucirea cristalelor
void main() {
    vec2 p = v_tex_coord * u_ecran;
    vec2 a = p - u_unda1.xy; float la = length(a) + 0.001; float ka = 1.0 - clamp(abs(la - u_unda1.z) / 17.0, 0.0, 1.0);
    vec2 b = p - u_unda2.xy; float lb = length(b) + 0.001; float kb = 1.0 - clamp(abs(lb - u_unda2.z) / 17.0, 0.0, 1.0);
    vec2 g = p - u_gaura.xy; float lg = length(g) + 0.001; float kg = u_gaura.z * u_gaura.z / (lg + 6.0);
    p += a / la * (ka * ka * u_unda1.w) + b / lb * (kb * kb * u_unda2.w) - g / lg * (min(kg, lg * 1.6) * u_gaura.w);
    vec2 foaie = vec2(1024.0, 1024.0);
    vec2 uv = fract(((p - vec2(104.0, 0.0)) / u_vedere.z + u_vedere.xy) / foaie);
    vec4 c = texture2D(u_texture, uv);
    vec3 h = texture2D(u_straturi, uv).rgb;
    vec2 q = h.xy * 2.0 - 1.004;
    vec3 n = vec3(q, sqrt(max(0.03, 1.0 - dot(q, q))));
    float st = clamp(h.z * 1.12 - 0.06, 0.0, 1.0) * c.a;
    vec2 r = p + n.xy * (st * 26.0);
    vec4 d = texture2D(u_texture, fract((r * 1.9 + vec2(u_vedere.w, u_nori.x)) / foaie));
    vec2 cu = r / vec2(256.0, 320.0) + vec2(0.1, u_nori.z);
    vec2 di = n.xy * (st * 0.055);
    vec3 cer = vec3(texture2D(u_cer, fract(cu + di)).r, texture2D(u_cer, fract(cu)).g, texture2D(u_cer, fract(cu - di)).b);
    vec3 spate = cer + u_aer.rgb * (0.05 + 0.10 * v_tex_coord.y) * u_aer.a;
    spate = mix(spate, u_aer.rgb * 0.16 * u_aer.a, d.a * 0.55) * (1.0 - d.a * 0.35) + d.rgb * u_ton.rgb * 0.34;
    float l = max(0.0, dot(n, u_soare.xyz));
    vec3 piatra = c.rgb * u_ton.rgb * (0.09 + 0.86 * l);
    float mz = max(0.0, dot(n, normalize(u_soare.xyz + vec3(0.0, 0.0, 1.0))));
    float sc = pow(mz, 38.0);
    float fr = 1.0 - n.z;
    vec3 cur = 0.5 + 0.5 * cos(vec3(0.0, 2.1, 4.2) + (n.x * 5.0 - n.y * 7.0 + p.y * 0.035));
    vec3 cristal = c.rgb * (0.22 + 0.62 * l) * u_ton.a + spate * 1.5 * (0.35 + c.rgb) + cur * (fr * fr * 0.34 * u_ton.a) + mix(cur, vec3(1.0), 0.55) * (sc * 0.85 * u_ton.a);
    cristal += c.rgb * (ka * ka * abs(u_unda1.w) + kb * kb * abs(u_unda2.w)) * 0.10;
    vec3 o = spate * (1.0 - c.a) + mix(piatra, cristal, st);
    o += u_aer.rgb * (c.a * fr * fr * 0.30);
    o += vec3(0.35, 0.72, 1.0) * (ka * ka * abs(u_unda1.w) + kb * kb * abs(u_unda2.w)) * 0.016;
    gl_FragColor = vec4(o * u_nori.y, 1.0);
}
