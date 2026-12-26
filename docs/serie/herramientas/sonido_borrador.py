# Sonido del borrador, golpe por golpe. Uso: python3 sonido_borrador.py <pasos.json> <musica.mp3> <salida.wav>
import sys, json, subprocess, wave, os
import numpy as np
SR = 44100; FIN = 6.0; N = int(SR * FIN); mez = np.zeros(N + SR); sfx = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../../assets/audio/sfx/')
rng = np.random.default_rng(3)
def lee(f): return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', f, '-ac', '1', '-ar', str(SR), '-f', 's16le', '-'], capture_output=True).stdout, np.int16).astype(float) / 32768
def pon(t, x, g=1.0):
    i = int(t * SR); x = x[:max(0, len(mez) - i)]; mez[i:i + len(x)] += x * g
def T(d): return np.arange(int(SR * d)) / SR
def paso(f=95): t = T(.11); return (np.sin(2 * np.pi * (f * t + 25 * np.exp(-t * 60) / 60)) * np.exp(-t * 38) + .25 * rng.standard_normal(len(t)) * np.exp(-t * 90))
def silbo(a, b, d): t = T(d); f = a * (b / a) ** (t / d); ph = np.cumsum(f) / SR * 2 * np.pi; return np.sin(ph + .5 * np.sin(2 * np.pi * 7 * t)) * np.minimum(1, t * 40) * np.minimum(1, (d - t) * 25)
def boing(): t = T(.7); return np.sin(2 * np.pi * np.cumsum(150 + 70 * np.sin(2 * np.pi * 9 * t) * np.exp(-t * 4)) / SR) * np.exp(-t * 6)
def cruje(d): t = T(d); g = (np.sin(2 * np.pi * (28 + 14 * np.sin(5 * t)) * t) > .82).astype(float) * rng.standard_normal(len(t)); return np.convolve(g, np.ones(9) / 9, 'same') * np.sin(np.pi * t / d)
def pop(f): t = T(.06); return np.sin(2 * np.pi * (f + 5000 * t) * t) * np.exp(-t * 60)
for p in json.load(open(sys.argv[1])): pon(p, paso(), .55)
for k in range(10): pon(.12 + k * .116, paso(210), .22)
S = {n: lee(sfx + n + '.mp3') for n in ('frenada', 'lanzar', 'encaje', 'aleteo')}
pon(1.3, S['frenada'], .8); pon(1.4, cruje(.55), .5); pon(.5, S['aleteo'], .35)
pon(2.34, pop(900), .4); pon(2.62, cruje(.4), .28); pon(3.12, cruje(.2), .3)
pon(3.3, S['lanzar'], .9); pon(3.45, silbo(420, 1500, .33), .16); pon(3.82, pop(1100), .4); pon(3.96, pop(900), .3); pon(4.04, silbo(1500, 330, .26), .17)
pon(4.3, S['encaje'], .9); pon(4.3, paso(60), 1.0); pon(4.31, boing(), .3); pon(4.34, cruje(.35), .4)
M = lee(sys.argv[2]); a = M[:int(1.42 * SR)].copy(); a[-1200:] *= np.linspace(1, 0, 1200); pon(0, a, .5)
b = M[int(22.9 * SR):int((22.9 + FIN - 4.36) * SR)].copy(); b[:300] *= np.linspace(0, 1, 300); pon(4.36, b, .6)
m = mez[:N]; m[-3000:] *= np.linspace(1, 0, 3000); m = np.tanh(m * 1.1); m *= .85 / np.abs(m).max()
w = wave.open(sys.argv[3], 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((m * 32767).astype('<i2').tobytes()); w.close()
