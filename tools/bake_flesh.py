#!/usr/bin/env python3
# dev tool: paints the raw flesh used by the monster, wounds and guts: muscle fibre, marbled fat, membrane, veins. Tiles in both directions.
# usage: python3 tools/bake_flesh.py <old flesh_h.png to match levels with> <output folder>
import sys
import numpy as np
from PIL import Image
N = 1024; rng = np.random.default_rng(7); fy = np.fft.fftfreq(N)[:, None] * N; fx = np.fft.fftfreq(N)[None, :] * N
def rank(a): o = np.empty(N * N); o[np.argsort(a.ravel(), kind="stable")] = np.linspace(0, 1, N * N); return o.reshape(N, N)
def noise(sx, sy, p=1.0): # periodic noise: sx and sy are how many blobs fit across and down
    f = np.sqrt((fx / sx) ** 2 + (fy / sy) ** 2); w = np.exp(-f ** 2 * 0.5) + 0.35 * p * np.exp(-(f / 2.6) ** 2 * 0.5) * (f > 0); return np.real(np.fft.ifft2(np.fft.fft2(rng.standard_normal((N, N))) * w))
def z(a): return (a - a.mean()) / a.std()
def warp(a, dx, dy): y, x = np.mgrid[0:N, 0:N]; return a[(y + dy).astype(int) % N, (x + dx).astype(int) % N]
def sm(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
wx = z(noise(2, 2, 0)) * 26; wy = z(noise(1.6, 1.2, 0)) * 34 # broad and gentle: muscle bends, it does not swirl
fib = warp(z(noise(5, 95)), wx, wy) * 0.6 + warp(z(noise(9, 210)), wx, wy) * 0.4          # long muscle strands that bend
bun = warp(z(noise(2.2, 11)), wx, wy); gap = 1 - sm(0.0, 0.22, np.abs(bun))                # the dark seams between bundles
lump = z(noise(5, 5)); fatm = warp(z(noise(4, 7)), wx, wy); fat = sm(0.75, 1.35, fatm + 0.30 * z(noise(30, 30))) # fat lies in streaks and pads
vein = np.zeros((N, N))
for s, w, g in [(3, 0.035, 1.0), (6, 0.045, 0.7), (12, 0.055, 0.45)]: vein = np.maximum(vein, g * (1 - sm(0, w, np.abs(warp(z(noise(s, s)), wx * 0.5, wy * 0.5)))) * sm(-0.3, 0.6, z(noise(4, 4))))
memb = sm(0.5, 1.6, z(noise(3, 4))); clot = sm(1.1, 2.6, z(noise(7, 7)) + 0.12 * z(noise(40, 40)))
fine = z(noise(150, 150))
C = lambda r, g, b: np.array([r, g, b], float)[None, None] / 255
def mix(a, b, t): return a * (1 - t[..., None]) + b * t[..., None]
t = np.clip(0.5 + 0.20 * fib + 0.10 * lump, 0, 1); c = mix(C(88, 18, 18) * np.ones((N, N, 1)), C(168, 52, 44), t); c = mix(c, C(196, 96, 80), sm(0.9, 2.0, fib) * 0.55) # strands catch pale sinew
c = mix(c, C(48, 8, 10), gap * 0.75); f = mix(C(206, 164, 104) * np.ones((N, N, 1)), C(178, 116, 78), np.clip(0.5 + 0.35 * z(noise(26, 26)), 0, 1)); c = mix(c, f, fat * 0.88)
c = mix(c, C(186, 128, 120), memb * 0.22); c = mix(c, C(82, 26, 50), vein * 0.72); c = mix(c, C(46, 5, 8), clot * 0.8); c *= (1 + 0.035 * fine)[..., None]
Image.fromarray((np.clip(c, 0, 1) * 255).astype(np.uint8)).save(sys.argv[2] + "/flesh.png")
hgt = 0.40 * fib * (1 - fat) + 0.9 * lump + 0.8 * np.sqrt(np.abs(bun)) - 1.3 * gap + 0.9 * fat + 0.8 * vein + 0.12 * fine - 0.5 * clot; rough = 0.9 * fat - 0.8 * memb - 1.0 * clot + 0.5 * gap + 0.45 * z(noise(18, 18)) + 0.2 * fine
old = np.asarray(Image.open(sys.argv[1]).convert("RGB")).astype(float); out = np.empty((N, N, 3)) # same spread of levels as before, so every threshold in the shaders still means the same thing
for i, a in enumerate([hgt, rough, vein + 1e-3 * z(noise(6, 6))]): out[..., i] = np.sort(old[..., i].ravel())[(rank(a) * (N * N - 1)).astype(int)]
Image.fromarray(out.astype(np.uint8)).save(sys.argv[2] + "/flesh_h.png")
g = hgt + 2.2 * lump + 1.6 * np.sqrt(np.abs(bun)) - 1.0 * gap + 0.8 * fat; dx = (np.roll(g, -1, 1) - np.roll(g, 1, 1)); dy = (np.roll(g, -1, 0) - np.roll(g, 1, 0)); k = 1.15; n = np.dstack([-dx * k, dy * k, np.ones((N, N))]); n /= np.linalg.norm(n, axis=2, keepdims=True)
Image.fromarray(((n * 0.5 + 0.5) * 255).astype(np.uint8)).save(sys.argv[2] + "/flesh_n.png")
