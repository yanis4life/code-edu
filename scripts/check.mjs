import { readdirSync, readFileSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
import { join } from 'node:path';
function files(directory) {
  return readdirSync(directory, { withFileTypes: true }).flatMap(entry => entry.isDirectory() ? files(join(directory, entry.name)) : [join(directory, entry.name)]);
}
let count = 0;
for (const file of [...files('src'), ...files('public'), ...files('scripts'), ...files('tests')]) {
  if (/\.(?:mjs|js)$/.test(file)) {
    const result = spawnSync(process.execPath, ['--check', file], { encoding: 'utf8' });
    if (result.status !== 0) { process.stderr.write(result.stderr); process.exit(1); }
    count++;
  }
  if (/\.html$/.test(file)) {
    const html = readFileSync(file, 'utf8');
    for (const match of html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script>/g)) {
      if (!match[2].trim() || /type=["']application\//.test(match[1])) continue;
      const result = spawnSync(process.execPath, ['--input-type=module', '--check'], { input: match[2], encoding: 'utf8' });
      if (result.status !== 0) { process.stderr.write(`${file}: ${result.stderr}`); process.exit(1); }
      count++;
    }
  }
}
console.log(`Syntax verified for ${count} JavaScript entry points and inline scripts.`);
