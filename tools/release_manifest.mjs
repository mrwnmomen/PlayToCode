import {createHash} from 'node:crypto';
import {readdirSync,readFileSync} from 'node:fs';
import {join,relative} from 'node:path';

export function releaseFiles(root) {
  const files = {};
  function add(path) {
    files[relative(root,path)] = createHash('sha256').update(readFileSync(path)).digest('hex');
  }
  function walk(path) {
    for (const entry of readdirSync(path,{withFileTypes:true}).sort((a,b)=>a.name.localeCompare(b.name))) {
      if (entry.isDirectory()) walk(join(path,entry.name));
      else if (entry.isFile()) add(join(path,entry.name));
      else throw Error(`Unexpected link in release: ${entry.name}`);
    }
  }
  add(join(root,'.release/web-defines.json'));
  add(join(root,'firebase.production.json'));
  walk(join(root,'build/web'));
  walk(join(root,'.release/instructor'));
  return files;
}
