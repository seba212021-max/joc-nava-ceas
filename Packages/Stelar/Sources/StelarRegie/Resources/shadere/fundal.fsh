// Planeta care se rotește sub navă, cu nori, umbra lor, atmosferă și orașe pe partea de noapte.
// u_vedere = centrul planetei x, y, raza, rotirea; u_nori = rotirea norilor, luminozitate, deplasarea cerului, efecte
// u_aer = culoarea atmosferei, lumina orașelor; u_ton = nuanța suprafeței, lumina cerului
// u_unda1, u_unda2 = centrul undei, raza, puterea; u_gaura = centrul, raza, puterea
void main() {
    vec2 p = v_tex_coord * u_ecran;
    vec2 a = p - u_unda1.xy; float la = length(a) + 0.001; float ka = 1.0 - clamp(abs(la - u_unda1.z) / 17.0, 0.0, 1.0);
    vec2 b = p - u_unda2.xy; float lb = length(b) + 0.001; float kb = 1.0 - clamp(abs(lb - u_unda2.z) / 17.0, 0.0, 1.0);
    vec2 g = p - u_gaura.xy; float lg = length(g) + 0.001; float kg = u_gaura.z * u_gaura.z / (lg + 6.0);
    p += a / la * (ka * ka * u_unda1.w) + b / lb * (kb * kb * u_unda2.w) - g / lg * (min(kg, lg * 1.6) * u_gaura.w);
    vec2 s = (p - u_vedere.xy) / u_vedere.z;
    float r = length(s);
    float z = sqrt(max(0.0001, 1.0 - min(r * r, 0.9999)));
    vec3 n = vec3(s, z);
    float cs = sqrt(max(0.0004, 1.0 - min(s.x * s.x, 0.9996)));
    vec2 uv = vec2(asin(clamp(s.x, -0.9998, 0.9998)) * u_vedere.z / 512.0 + 0.5, asin(clamp(s.y / cs, -0.9998, 0.9998)) * u_vedere.z / 1024.0);
    vec3 sup = texture2D(u_texture, fract(uv + vec2(0.0, u_vedere.w))).rgb;
    vec3 mas = texture2D(u_straturi, fract(uv + vec2(0.0, u_vedere.w))).rgb;
    float nor = texture2D(u_straturi, fract(uv + vec2(0.013, u_nori.x))).r;
    float umb = texture2D(u_straturi, fract(uv + vec2(0.013, u_nori.x) + u_soare.xy * vec2(0.012, 0.006))).r;
    float l = dot(n, u_soare.xyz);
    float zi = clamp(l * 1.7 + 0.16, 0.0, 1.0); zi = zi * zi * (3.0 - 2.0 * zi);
    float luc = max(0.0, dot(n, normalize(u_soare.xyz + vec3(0.0, 0.0, 1.0))));
    luc = pow(luc, 26.0) * mas.g * (1.0 - nor);
    vec3 amurg = mix(vec3(1.0, 0.46, 0.22), vec3(1.0, 0.97, 0.93), clamp(l * 3.2, 0.0, 1.0));
    vec3 c = sup * u_ton.rgb * (1.0 - umb * 0.62) * zi * amurg;
    c += vec3(0.75, 0.88, 1.0) * luc * zi * 0.42;
    c = mix(c, amurg * (0.93 * zi) + vec3(0.012, 0.02, 0.045), nor * 0.92);
    c += vec3(1.0, 0.66, 0.30) * mas.b * (1.0 - zi) * (1.0 - nor * 0.8) * 0.95 * u_aer.a;
    float f = 1.0 - z; f = f * f;
    c = mix(c, u_aer.rgb * (0.16 + 0.95 * zi), clamp(f * 1.05, 0.0, 0.94));
    float af = max(0.0, r - 1.0);
    vec3 cer = texture2D(u_cer, fract(p / vec2(256.0, 320.0) + vec2(0.1, u_nori.z))).rgb * u_ton.a;
    float la2 = clamp(dot(s / r, u_soare.xy) * 0.6 + 0.62, 0.05, 1.2);
    cer += u_aer.rgb * vec3(0.80, 0.88, 1.0) * (exp(-af * 26.0) * 0.85 + exp(-af * 7.0) * 0.20) * la2;
    float marg = clamp((1.0 - r) * u_vedere.z * 1.3 + 0.5, 0.0, 1.0);
    c = mix(cer, c, marg);
    c += vec3(0.35, 0.62, 1.0) * (ka * ka * abs(u_unda1.w) + kb * kb * abs(u_unda2.w)) * 0.016;
    gl_FragColor = vec4(c * u_nori.y, 1.0);
}
