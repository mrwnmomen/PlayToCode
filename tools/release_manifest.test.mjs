import {test} from 'node:test';
import assert from 'node:assert/strict';
import {mkdtempSync,mkdirSync,writeFileSync,copyFileSync,rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {spawnSync} from 'node:child_process';
import {releaseFiles} from './release_manifest.mjs';

test('deploy check rejects missing receipts, changed assets and emulator settings',()=>{
  const root=mkdtempSync(join(tmpdir(),'ptc-receipt-'));
  try {
    for(const folder of ['tools','build/web','.release/instructor']) mkdirSync(join(root,folder),{recursive:true});
    for(const file of ['verify_release.mjs','release_manifest.mjs']) copyFileSync(new URL(file,import.meta.url),join(root,'tools',file));
    const defs={USE_FIREBASE_EMULATORS:'false',FIREBASE_PROJECT_ID:'ptc-production'};
    writeFileSync(join(root,'.release/web-defines.json'),JSON.stringify(defs));
    writeFileSync(join(root,'firebase.production.json'),'{}');
    writeFileSync(join(root,'build/web/main.dart.js'),'compiled production client');
    writeFileSync(join(root,'.release/instructor/public-config.js'),'production instructor');
    const check=()=>spawnSync(process.execPath,[join(root,'tools/verify_release.mjs')],{encoding:'utf8'});
    const record=()=>writeFileSync(join(root,'.release/build-receipt.json'),JSON.stringify({projectId:defs.FIREBASE_PROJECT_ID,files:releaseFiles(root)}));
    assert.notEqual(check().status,0);
    record(); assert.equal(check().status,0);
    writeFileSync(join(root,'build/web/main.dart.js'),'stale emulator client');
    assert.notEqual(check().status,0);
    record(); assert.equal(check().status,0);
    writeFileSync(join(root,'build/web/extra.js'),'unrecorded file');
    assert.notEqual(check().status,0);
    defs.USE_FIREBASE_EMULATORS='true';
    writeFileSync(join(root,'.release/web-defines.json'),JSON.stringify(defs));
    record(); assert.notEqual(check().status,0);
  } finally {rmSync(root,{recursive:true,force:true});}
});
