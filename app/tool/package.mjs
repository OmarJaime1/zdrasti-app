// Run from app/ after flutter build web. Ship only the packaged directory.
import { readdirSync, readFileSync, writeFileSync, copyFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { createHash } from 'node:crypto';

const read = file => readFileSync(file, 'utf8');
const flutter = JSON.parse(read('.dart_tool/package_config.json')).packages
  .find(p => p.name === 'flutter');
const fonts = resolve(fileURLToPath(flutter.rootUri), '../../bin/cache/artifacts/material_fonts');
// Flutter's extracted filenames can differ in case across host platforms.
const fontFiles = new Map(readdirSync(fonts).map(file => [file.toLowerCase(), file]));
function sdkFont(name) {
  const file = fontFiles.get(name);
  if (!file) throw Error('Missing SDK font asset ' + name + ' in ' + [...fontFiles.values()]);
  return resolve(fonts, file);
}
const path = name => 'build/web/' + name;
const fontFile = path('assets/FontManifest.json');
const families = JSON.parse(read(fontFile)).filter(f => f.family !== 'Roboto');
const roboto = ['regular','medium','bold','black'].map((style, i) => {
  const name = 'roboto-' + style + '.ttf';
  copyFileSync(sdkFont(name), path('assets/fonts/' + name));
  return {asset:'fonts/' + name, weight:[400,500,700,900][i]};
});
copyFileSync(sdkFont('roboto_license.txt'), path('roboto_license.txt'));
families.push({family:'Roboto', fonts:roboto});
writeFileSync(fontFile, JSON.stringify(families));

const index = path('index.html');
const marker = '<script src="offline.js"></script>';
const html = read(index);
if (!html.includes(marker)) writeFileSync(index, html.replace('<body>', '<body>\n  ' + marker));
if (!read(index).includes(marker) || !read(path('flutter_bootstrap.js')).includes('document.baseURI')) {
  throw Error('Unexpected Flutter output');
}
copyFileSync('tool/offline.js', path('offline.js'));
const files = [
  'index.html','offline.js','flutter_bootstrap.js','main.dart.js','manifest.json',
  'favicon.png','version.json','roboto_license.txt',
  ...JSON.parse(read(path('manifest.json'))).icons.map(icon => icon.src),
  'assets/AssetManifest.bin','assets/AssetManifest.bin.json','assets/FontManifest.json',
  'assets/NOTICES','assets/shaders/ink_sparkle.frag','assets/shaders/stretch_effect.frag',
  ...families.flatMap(f => f.fonts.map(font => 'assets/' + font.asset)),
  ...['','chromium/'].flatMap(dir => ['js','wasm'].map(ext => 'canvaskit/' + dir + 'canvaskit.' + ext))
];
const hash = data => createHash('sha256').update(data).digest('base64');
const resources = {};
for (const file of files) {
  if (!/^[\w.-]+(?:\/[\w.-]+)*$/.test(file) || file.includes('..')) throw Error(file);
  const bytes = readFileSync(path(file));
  if (!bytes.length) throw Error(file);
  resources[file] = 'sha256-' + hash(bytes);
}
const worker = read('tool/worker.js');
const manifest = JSON.stringify(resources);
const version = hash(manifest + worker);
writeFileSync(path('offline-worker.js'),
  'const version = ' + JSON.stringify(version) + ', resources = ' + manifest + ';\n' + worker);
console.log(Object.keys(resources).length, 'verified shell files', version);
