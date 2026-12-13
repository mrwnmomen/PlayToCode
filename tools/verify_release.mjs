import {readFileSync} from 'node:fs';
import {dirname,resolve} from 'node:path';
import {fileURLToPath} from 'node:url';
import {isDeepStrictEqual} from 'node:util';
import {releaseFiles} from './release_manifest.mjs';

const root=resolve(dirname(fileURLToPath(import.meta.url)),'..');
try {
  const receipt=JSON.parse(readFileSync(resolve(root,'.release/build-receipt.json'),'utf8'));
  const defs=JSON.parse(readFileSync(resolve(root,'.release/web-defines.json'),'utf8'));
  if(defs.USE_FIREBASE_EMULATORS!=='false'||defs.FIREBASE_PROJECT_ID?.startsWith('demo-')||receipt.projectId!==defs.FIREBASE_PROJECT_ID) throw Error('Project settings mismatch.');
  if(!isDeepStrictEqual(receipt.files,releaseFiles(root))) throw Error('Release files changed after the production build.');
  console.log(`Verified production web artifacts for ${receipt.projectId}.`);
} catch(error) {
  console.error(`Deployment stopped: ${error.message}\nRun node tools/build_release.mjs after preparing production settings.`);
  process.exit(1);
}
