import unittest, tempfile, pathlib, shutil, subprocess, os, json

class RuntimeSnapshotTests(unittest.TestCase):
    def test_snapshot_fallback_is_coherent_and_rejects_damaged_cache(self):
        with tempfile.TemporaryDirectory(prefix='ptc-runtime-test-') as folder:
            root=pathlib.Path(folder)/'source';runtime=pathlib.Path(folder)/'runtime'
            (root/'tools').mkdir(parents=True)
            shutil.copy2(pathlib.Path(__file__).with_name('prepare_local_runtime.py'),root/'tools/prepare_local_runtime.py')
            for name in ['firebase.json','.firebaserc','firestore.rules','firestore.indexes.json','storage.rules','backend/package.json','backend/package-lock.json','backend/src/app.js','backend/content/classic.json','instructor/index.html']:
                p=root/name;p.parent.mkdir(parents=True,exist_ok=True);p.write_text('original '+name)
            env={**os.environ,'PLAYTOCODE_RUNTIME_DIR':str(runtime)}
            def run():return subprocess.run(['python3',str(root/'tools/prepare_local_runtime.py')],env=env,capture_output=True,text=True)
            r=run();self.assertEqual(r.returncode,0,r.stderr)
            self.assertEqual((runtime/'backend/src/app.js').read_text(),'original backend/src/app.js')
            # A new edit followed by an unreadable file must not create a mixed snapshot.
            (root/'firebase.json').write_text('new configuration')
            (root/'storage.rules').unlink()
            r=run();self.assertEqual(r.returncode,0,r.stderr);self.assertIn('New edits are not synchronized',r.stderr)
            self.assertEqual((runtime/'firebase.json').read_text(),'original firebase.json')
            (runtime/'backend/src/app.js').write_text('damaged cache')
            r=run();self.assertNotEqual(r.returncode,0);self.assertIn('Cached runtime is incomplete',r.stderr)

if __name__=='__main__':unittest.main()
