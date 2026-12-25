# Hoja de modelo por personaje (2880x1620, sin texto para no ensuciar las generaciones) y copia ligera de las vistas.
# Uso: python3 hojas.py <carpeta de render_vistas> <salida>
import sys, os
from concurrent.futures import ProcessPoolExecutor
from PIL import Image
SRC, OUT = sys.argv[1], sys.argv[2]
def hoja(rel):
    d, o = os.path.join(SRC, rel), os.path.join(OUT, rel); os.makedirs(o, exist_ok=True)
    fs = {f[:-4]: f for f in sorted(os.listdir(d)) if f.endswith('.png')}
    im = {n: Image.open(os.path.join(d, f)).convert('RGB') for n, f in fs.items()}
    fondo = im['frente'].getpixel((3, 3)); W, H = 2880, 1620; sh = Image.new('RGB', (W, H), fondo)
    def pon(n, x, y, w, h):
        i = im[n]; N = i.width; e = max(w, h) / N; lado = i.resize((round(N * e),) * 2, Image.LANCZOS)
        cx, cy = (lado.width - w) // 2, (lado.height - h) // 2; sh.paste(lado.crop((cx, cy, cx + w, cy + h)), (x, y))
    if 'cara_frente' in im:
        for k, n in enumerate(['frente', 'tres_cuartos_izq', 'lado_izq', 'tres_cuartos_atras_izq', 'espalda']): pon(n, k * 576, 0, 576, 900)
        ab = ['cara_frente', 'cara_tres_cuartos', 'cara_lado'] + [n for n in ('accion_celebra', 'vuelo_tres_cuartos', 'accion_explicar', 'accion_correr') if n in im]
        ab = ab[:4]; a = W // 4
        for k, n in enumerate(ab): pon(n, k * a, 900, a, 720)
    else:
        for k, n in enumerate(['tres_cuartos_izq', 'lado_izq', 'frente', 'tres_cuartos_atras_izq', 'espalda', 'desde_arriba']): pon(n, (k % 3) * 960, (k // 3) * 810, 960, 810)
    sh.save(os.path.join(o, 'hoja.jpg'), quality=92)
    ex = [n for n in im if n.startswith('expresion_')]
    if len(ex) == 8: # hoja de expresiones, 4 x 2
        im['hoja_expresiones'] = h = Image.new('RGB', (2880, 1440))
        for k, n in enumerate(ex): h.paste(im[n].resize((720, 720), Image.LANCZOS), ((k % 4) * 720, (k // 4) * 720))
    for n, i in im.items(): i.save(os.path.join(o, n + '.jpg'), quality=92)
    return rel
if __name__ == '__main__':
    L = [os.path.relpath(r, SRC) for r, _, f in os.walk(SRC) if 'frente.png' in f]
    with ProcessPoolExecutor() as p: print(len(list(p.map(hoja, L))), 'personajes')
