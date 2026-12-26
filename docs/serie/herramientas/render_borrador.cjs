// Borrador animado de la serie. Uso: node render_borrador.cjs <carpeta> [ancho=540] [muestras=1] [parte/partes] [cada=1]
// Cada proceso simula todo y pinta solo sus cuadros, así se reparte entre núcleos y el resultado es el mismo.
const path = require('path'), fs = require('fs'), { abrir } = require('./servidor.cjs');
const [out, ancho = 540, muestras = 1, pp = '0/1', cada = 1] = process.argv.slice(2), [parte, partes] = pp.split('/').map(Number);
(async () => {
  fs.mkdirSync(out, { recursive: true });
  const { g, cerrar } = await abrir('borrador.html?w=' + ancho, 'window.BORRADOR'); g.setDefaultTimeout(0);
  const info = await g.evaluate(() => BORRADOR.listo()), fin = await g.evaluate(() => BORRADOR.FIN), t0 = Date.now(); let k = 0;
  if (!parte) console.log(JSON.stringify(info));
  for (let n = 0; n < Math.round(fin * 24); n++) {
    const pinta = n % cada === 0 && Math.floor(n / cada) % partes === parte, d = await g.evaluate(([n, m, p]) => BORRADOR.cuadro(n, m, p), [n, +muestras, pinta]);
    if (pinta) { k++; fs.writeFileSync(path.join(out, String(n).padStart(4, '0') + '.jpg'), Buffer.from(d.split(',')[1], 'base64')); }
  }
  if (!parte) fs.writeFileSync(path.join(out, 'pasos.json'), JSON.stringify(await g.evaluate(() => BORRADOR.pasos)));
  console.log(pp, k, 'cuadros', ((Date.now() - t0) / 1000).toFixed(0) + ' s'); await cerrar();
})().catch(e => { console.error(e); process.exit(1); });
