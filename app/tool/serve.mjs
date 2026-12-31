import {createServer} from 'node:http';
import {readFile} from 'node:fs/promises';
import {extname} from 'node:path';
import {pathToFileURL} from 'node:url';

const mime = {'.wav':'audio/wav','.js':'text/javascript','.wasm':'application/wasm','.html':'text/html',
  '.json':'application/json','.png':'image/png','.ttf':'font/ttf','.otf':'font/otf'};

export function server(transform = (_, bytes) => bytes) {
  return createServer(async (req, res) => {
    const file = req.url === '/' ? 'index.html' : req.url.slice(1);
    try {
      if (!/^[\w.-]+(?:\/[\w.-]+)*$/.test(file) || file.includes('..')) throw Error();
      const bytes = transform(file, await readFile('build/web/' + file));
      res.writeHead(200, {'Content-Type':mime[extname(file)] || 'application/octet-stream',
        'Cache-Control':'no-store'});
      res.end(bytes);
    } catch {
      res.writeHead(404).end();
    }
  });
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
  server().listen(8732, '127.0.0.1', () => console.log('http://127.0.0.1:8732/'));
}
