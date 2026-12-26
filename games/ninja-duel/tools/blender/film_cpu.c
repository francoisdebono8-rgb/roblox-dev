/* Draws a film exported by p8_film.py --draw, on the processor alone: boxes in the sun, shadows, an ink line round the body.
   gcc -O3 -march=native -ffast-math -o film_cpu film_cpu.c -lm
   film_cpu FILM.bin FROM TO > frames.rgb24 */
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct { float x, y, z; } V;
typedef struct { V p[3], n; float c[3]; int mat; } T;   /* mat: 0 plain, 1 the ground, 2 the body */
static V sub(V a, V b) { V r = {a.x - b.x, a.y - b.y, a.z - b.z}; return r; }
static float dot(V a, V b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
static V cross(V a, V b) { V r = {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; return r; }
static V norm(V a) { float l = sqrtf(dot(a, a)); if (l < 1e-9f) l = 1; V r = {a.x / l, a.y / l, a.z / l}; return r; }
static int W, H, SS, NS, ND, NF, TW;
static float *zbuf; static int32_t *idb; static uint8_t *tex, *out, *ink;
static V L, LR, LU;                                      /* the sun, and its screen */
#define SM 4096
#define DM 768
static float *sm, *dm; static float smx, smy, smk, dmx, dmy, dmk = DM / 16.f;

static void shade_map(float *m, int size, float ox, float oy, float k, const T *t, int n) {
    for (int i = 0; i < size * size; i++) m[i] = -1e9f;
    for (int i = 0; i < n; i++) {
        float x[3], y[3], z[3];
        for (int j = 0; j < 3; j++) { x[j] = (dot(t[i].p[j], LR) - ox) * k + size / 2; y[j] = (dot(t[i].p[j], LU) - oy) * k + size / 2; z[j] = dot(t[i].p[j], L); }
        float a = (x[1] - x[0]) * (y[2] - y[0]) - (x[2] - x[0]) * (y[1] - y[0]); if (fabsf(a) < 1e-6f) continue;
        int x0 = fmaxf(0, floorf(fminf(x[0], fminf(x[1], x[2])))), x1 = fminf(size - 1, ceilf(fmaxf(x[0], fmaxf(x[1], x[2]))));
        int y0 = fmaxf(0, floorf(fminf(y[0], fminf(y[1], y[2])))), y1 = fminf(size - 1, ceilf(fmaxf(y[0], fmaxf(y[1], y[2]))));
        for (int v = y0; v <= y1; v++) for (int u = x0; u <= x1; u++) {
            float px = u + .5f, py = v + .5f, b1 = ((px - x[0]) * (y[2] - y[0]) - (x[2] - x[0]) * (py - y[0])) / a, b2 = ((x[1] - x[0]) * (py - y[0]) - (px - x[0]) * (y[1] - y[0])) / a;
            if (b1 < 0 || b2 < 0 || b1 + b2 > 1) continue;
            float d = z[0] + b1 * (z[1] - z[0]) + b2 * (z[2] - z[0]); if (d > m[v * size + u]) m[v * size + u] = d;
        }
    }
}
static float lit(const float *m, int size, float ox, float oy, float k, V p, float bias) {
    float x = (dot(p, LR) - ox) * k + size / 2, y = (dot(p, LU) - oy) * k + size / 2, d = dot(p, L) + bias; int s = 0, n = 0;
    for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) { int u = (int)floorf(x + i * .8f), v = (int)floorf(y + j * .8f); n++; if (u < 0 || v < 0 || u >= size || v >= size || m[v * size + u] <= d) s++; }
    return (float)s / n;
}
typedef struct { V eye, r, u, f; float k; } Cam;
static void raster(const Cam *c, const T *t, int n, int base) {
    int w = W * SS, h = H * SS;
    for (int i = 0; i < n; i++) {
        V q[8]; int m = 0; const float NEAR = .3f; V a[3];
        for (int j = 0; j < 3; j++) { V d = sub(t[i].p[j], c->eye); a[j].x = dot(d, c->r); a[j].y = dot(d, c->u); a[j].z = dot(d, c->f); }
        for (int j = 0; j < 3; j++) { V A = a[j], B = a[(j + 1) % 3]; if (A.z > NEAR) q[m++] = A; if ((A.z > NEAR) != (B.z > NEAR)) { float s = (NEAR - A.z) / (B.z - A.z); V I = {A.x + s * (B.x - A.x), A.y + s * (B.y - A.y), NEAR}; q[m++] = I; } }
        for (int j = 1; j + 1 < m; j++) {
            V v[3] = {q[0], q[j], q[j + 1]}; float x[3], y[3], z[3];
            for (int e = 0; e < 3; e++) { z[e] = 1 / v[e].z; x[e] = w * .5f + v[e].x * z[e] * c->k; y[e] = h * .5f - v[e].y * z[e] * c->k; }
            float ar = (x[1] - x[0]) * (y[2] - y[0]) - (x[2] - x[0]) * (y[1] - y[0]); if (fabsf(ar) < 1e-7f) continue;
            float ia = 1 / ar; int y0 = fmaxf(0, floorf(fminf(y[0], fminf(y[1], y[2])))), y1 = fminf(h - 1, ceilf(fmaxf(y[0], fmaxf(y[1], y[2]))));
            for (int py = y0; py <= y1; py++) {
                float Y = py + .5f, lo = 0, hi = w - 1;           /* the span of this line */
                float b1x = (y[2] - y[0]) * ia, b1c = (-(x[0]) * (y[2] - y[0]) - (x[2] - x[0]) * (Y - y[0])) * ia, b2x = -(y[1] - y[0]) * ia, b2c = ((x[1] - x[0]) * (Y - y[0]) + x[0] * (y[1] - y[0])) * ia;
                float ex[3] = {b1x, b2x, -(b1x + b2x)}, ec[3] = {b1c, b2c, 1 - b1c - b2c}; int none = 0;
                for (int e = 0; e < 3; e++) { if (fabsf(ex[e]) < 1e-12f) { if (ec[e] < 0) none = 1; continue; } float r = -ec[e] / ex[e] - .5f; if (ex[e] > 0) { if (r > lo) lo = r; } else if (r < hi) hi = r; }
                if (none) continue;
                float dz = b1x * (z[1] - z[0]) + b2x * (z[2] - z[0]), z0 = z[0] + b1c * (z[1] - z[0]) + b2c * (z[2] - z[0]);
                float *zb = zbuf + (size_t)py * w; int32_t *ib = idb + (size_t)py * w;
                int px0 = (int)ceilf(lo), px1 = (int)floorf(hi); if (px0 < 0 || px1 > w - 1) continue;      /* (a sliver of a triangle, no width to speak of: its span is not a number) */
                for (int px = px0; px <= px1; px++) { float d = z0 + dz * (px + .5f); if (d > zb[px]) { zb[px] = d; ib[px] = base + i; } }
            }
        }
    }
}
int main(int argc, char **argv) {
    FILE *f = fopen(argv[1], "rb"); int hd[7]; float s[3]; if (!f || fread(hd, 4, 7, f) != 7) return 1;
    W = hd[0]; H = hd[1]; SS = hd[2]; NS = hd[3]; ND = hd[4]; NF = hd[5]; TW = hd[6]; if (fread(s, 4, 3, f) != 3) return 1;
    int from = atoi(argv[2]), to = atoi(argv[3]); if (to > NF) to = NF;
    T *st = calloc(NS + ND, sizeof(T)), *dy = st + NS; tex = malloc(TW * TW * 3); if (fread(tex, 3, TW * TW, f) != (size_t)TW * TW) return 1;
    for (int i = 0; i < NS + ND; i++) { float a[4]; if (fread(a, 4, 4, f) != 4) return 1; memcpy(st[i].c, a, 12); st[i].mat = (int)a[3]; }
    float *b = malloc(sizeof(float) * 9 * (NS > ND ? NS : ND)); if (fread(b, 36, NS, f) != (size_t)NS) return 1;
    float lo[2] = {1e9f, 1e9f}, hi[2] = {-1e9f, -1e9f}; V up = {0, 0, 1};
    L.x = s[0]; L.y = s[1]; L.z = s[2]; L = norm(L); LR = norm(cross(up, L)); LU = cross(L, LR);
    for (int i = 0; i < NS; i++) { memcpy(st[i].p, b + 9 * i, 36); st[i].n = norm(cross(sub(st[i].p[1], st[i].p[0]), sub(st[i].p[2], st[i].p[0]))); if (st[i].mat != 1) for (int j = 0; j < 3; j++) { float u = dot(st[i].p[j], LR), v = dot(st[i].p[j], LU); lo[0] = fminf(lo[0], u); hi[0] = fmaxf(hi[0], u); lo[1] = fminf(lo[1], v); hi[1] = fmaxf(hi[1], v); } }
    smx = (lo[0] + hi[0]) / 2; smy = (lo[1] + hi[1]) / 2; smk = SM / (fmaxf(hi[0] - lo[0], hi[1] - lo[1]) + 4);
    sm = malloc(4 * SM * SM); dm = malloc(4 * DM * DM); shade_map(sm, SM, smx, smy, smk, st, NS);
    int w = W * SS, h = H * SS; zbuf = malloc(4 * (size_t)w * h); idb = malloc(4 * (size_t)w * h); ink = malloc((size_t)w * h); out = malloc(W * H * 3); float *img = malloc(sizeof(float) * 3 * (size_t)w * h);
    static uint8_t gam[4096]; for (int i = 0; i < 4096; i++) gam[i] = (uint8_t)(255 * powf(i / 4095.f, 1 / 2.2f) + .5f);
    size_t fr = 13 * 4 + (size_t)ND * 36; long start = ftell(f);
    for (int q = from; q < to; q++) {
        fseek(f, start + (long)(fr * q), SEEK_SET); float c[13]; if (fread(c, 4, 13, f) != 13 || fread(b, 36, ND, f) != (size_t)ND) return 1;
        Cam cam; memcpy(&cam, c, 52); cam.k = c[12] * h; V mid = {0, 0, 0};
        for (int i = 0; i < ND; i++) { memcpy(dy[i].p, b + 9 * i, 36); dy[i].n = norm(cross(sub(dy[i].p[1], dy[i].p[0]), sub(dy[i].p[2], dy[i].p[0]))); mid.x += dy[i].p[0].x / ND; mid.y += dy[i].p[0].y / ND; mid.z += dy[i].p[0].z / ND; }
        dmx = dot(mid, LR); dmy = dot(mid, LU); shade_map(dm, DM, dmx, dmy, dmk, dy, ND);
        memset(zbuf, 0, 4 * (size_t)w * h); memset(idb, 255, 4 * (size_t)w * h); raster(&cam, st, NS + ND, 0);
        for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
            float *o = img + 3 * ((size_t)y * w + x); int id = idb[(size_t)y * w + x]; float u = (x + .5f - w * .5f) / cam.k, v = -(y + .5f - h * .5f) / cam.k;
            V d = {cam.f.x + u * cam.r.x + v * cam.u.x, cam.f.y + u * cam.r.y + v * cam.u.y, cam.f.z + u * cam.r.z + v * cam.u.z};
            float up_ = fmaxf(0, fminf(1, 1.6f * d.z / sqrtf(dot(d, d)) + .15f)), sky[3] = {.52f - .38f * up_, .70f - .34f * up_, .88f - .12f * up_};
            if (id < 0) { o[0] = sky[0]; o[1] = sky[1]; o[2] = sky[2]; continue; }
            const T *t = st + id; float z = 1 / zbuf[(size_t)y * w + x]; V p = {cam.eye.x + d.x * z, cam.eye.y + d.y * z, cam.eye.z + d.z * z}, n = t->n; if (dot(n, d) > 0) { n.x = -n.x; n.y = -n.y; n.z = -n.z; }
            float col[3] = {t->c[0], t->c[1], t->c[2]};
            if (t->mat == 1) { float tx = p.x * 16, ty = p.y * 16; int ix = (int)floorf(tx), iy = (int)floorf(ty); const uint8_t *k = tex + 3 * (((iy % TW + TW) % TW) * TW + ((ix % TW + TW) % TW)); for (int e = 0; e < 3; e++) col[e] = (k[e] / 255.f) * (k[e] / 255.f); }
            float nl = dot(n, L), sh = nl <= 0 ? 0 : nl * lit(sm, SM, smx, smy, smk, p, .25f) * lit(dm, DM, dmx, dmy, dmk, p, .12f), am = .34f + .20f * n.z;
            float fog = 1 - expf(-z * .0011f), li[3] = {am * .86f + 1.12f * sh, am * .95f + 1.02f * sh, am * 1.12f + .86f * sh};
            for (int e = 0; e < 3; e++) { float a = col[e] * li[e]; o[e] = a + (sky[e] - a) * fog; }
        }
        memset(ink, 0, (size_t)w * h);
        /* the ink line: where the body stops, and where one of its limbs passes before another */
        for (int y = 1; y < h - 1; y++) for (int x = 1; x < w - 1; x++) {
            size_t i = (size_t)y * w + x; int me = idb[i] >= NS; float a = 0; static const int D[4][2] = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};
            for (int e = 0; e < 4; e++) { size_t j = i + D[e][1] * w + D[e][0]; int he = idb[j] >= NS; if (he && !me && zbuf[j] > zbuf[i]) a = 1; else if (he && me && 1 / zbuf[i] - 1 / zbuf[j] > .45f) a = 1; }
            ink[i] = a > 0;
        }
        for (size_t i = 0; i < (size_t)w * h; i++) if (ink[i]) { img[3 * i] = .012f; img[3 * i + 1] = .01f; img[3 * i + 2] = .014f; }
        for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) for (int e = 0; e < 3; e++) {
            float a = 0; for (int j = 0; j < SS; j++) for (int k = 0; k < SS; k++) a += img[3 * ((size_t)(y * SS + j) * w + x * SS + k) + e];
            a /= SS * SS; int g = (int)(a * 4095); out[3 * (y * W + x) + e] = gam[g < 0 ? 0 : g > 4095 ? 4095 : g];
        }
        fwrite(out, 3, W * H, stdout);
    }
    return 0;
}
