import {readFileSync,writeFileSync,rmSync} from 'node:fs';
import {dirname,resolve} from 'node:path';
import {fileURLToPath} from 'node:url';
import {spawnSync} from 'node:child_process';
import {releaseFiles} from './release_manifest.mjs';

const root=resolve(dirname(fileURLToPath(import.meta.url)),'..');
const receipt=resolve(root,'.release/build-receipt.json');
rmSync(receipt,{force:true});
const defs=JSON.parse(readFileSync(resolve(root,'.release/web-defines.json'),'utf8'));
if(defs.USE_FIREBASE_EMULATORS!=='false'||!defs.FIREBASE_PROJECT_ID||defs.FIREBASE_PROJECT_ID.startsWith('demo-')) {
  throw Error('Prepare real production settings before building.');
}
const result=spawnSync(process.env.FLUTTER_BIN||'flutter',[
  'build','web','--release','--dart-define-from-file=.release/web-defines.json',
],{cwd:root,stdio:'inherit'});
if(result.error) throw result.error;
if(result.status!==0) process.exit(result.status||1);
writeFileSync(receipt,JSON.stringify({projectId:defs.FIREBASE_PROJECT_ID,builtAt:new Date().toISOString(),files:releaseFiles(root)},null,2)+'\n');
console.log('Production build verified and recorded. Nothing deployed.');
