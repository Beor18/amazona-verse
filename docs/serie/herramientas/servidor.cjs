// Servidor mínimo del repo + Chromium con el estudio abierto. Lo usa render_vistas.cjs.
const http = require('http'), fs = require('fs'), path = require('path');
const { chromium } = require('playwright');
const REPO = path.resolve(__dirname, '../../..');
const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.json': 'application/json', '.jpg': 'image/jpeg', '.png': 'image/png', '.glb': 'model/gltf-binary' };
exports.abrir = async (pagina = 'estudio.html', espera = 'window.ESTUDIO') => {
  const srv = http.createServer((q, r) => {
    const f = path.join(REPO, decodeURIComponent(q.url.split('?')[0]));
    if (!f.startsWith(REPO + path.sep) || !fs.existsSync(f) || !fs.statSync(f).isFile()) { r.writeHead(404); return r.end(); }
    r.writeHead(200, { 'content-type': MIME[path.extname(f)] || 'application/octet-stream' }); fs.createReadStream(f).pipe(r);
  });
  await new Promise(ok => srv.listen(0, '127.0.0.1', ok));
  const nav = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const g = await nav.newPage({ viewport: { width: 1536, height: 1536 } });
  g.on('console', m => { if (m.type() === 'error' || m.type() === 'warning') console.log('consola:', m.text().slice(0, 300)); });
  g.on('pageerror', e => console.log('error:', e.message));
  await g.goto(`http://127.0.0.1:${srv.address().port}/docs/serie/herramientas/${pagina}`);
  await g.waitForFunction(espera);
  return { g, cerrar: async () => { await nav.close(); srv.close(); } };
};
exports.guardar = (dataURL, f) => { fs.mkdirSync(path.dirname(f), { recursive: true }); fs.writeFileSync(f, Buffer.from(dataURL.split(',')[1], 'base64')); };
