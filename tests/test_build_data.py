import json
import os
import subprocess
import sys
import tempfile
import unittest

from gtfs_fixture import make_gtfs_zip

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


class BuildDataTest(unittest.TestCase):
    def build(self, **kw):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        os.makedirs(os.path.join(tmp.name, "data"))
        make_gtfs_zip(os.path.join(tmp.name, "data", "static.zip"), **kw)
        p = subprocess.run([sys.executable, "-I", os.path.join(ROOT, "build_data.py")], cwd=tmp.name,
                           capture_output=True, text=True, timeout=60)
        return tmp.name, p

    def test_summary_and_content(self):
        cwd, p = self.build(n_trips=3)
        self.assertEqual(p.returncode, 0, p.stderr)
        self.assertIn("trips 3 stops 2 patterns 1 missing stops 0", p.stdout)
        d = json.load(open(os.path.join(cwd, "data", "koeln.json")))
        self.assertEqual(sorted(d["trips"]), ["T0", "T1", "T2"])            # only tram lines of agency 50
        self.assertEqual(sorted(d["stops"]), ["A", "B"])                    # unused stop C dropped
        self.assertEqual(d["stops"]["A"], ["Alpha", 50.94, 6.95])
        self.assertEqual(d["patterns"], [["1", ["A", "B"], 3]])
        self.assertEqual(d["trips"]["T0"]["stops"][0][:2], [1, "A"])
        self.assertEqual(max(r["end_date"] for r in d["calendar"]), "20991231")
        self.assertEqual(len(d["exceptions"]), 1)

    def test_atomic_write_leaves_no_partial_file(self):
        cwd, p = self.build()
        self.assertEqual(p.returncode, 0, p.stderr)
        self.assertFalse(os.path.exists(os.path.join(cwd, "data", "koeln.json.part")))

    def test_fails_without_archive(self):
        with tempfile.TemporaryDirectory() as tmp:
            os.makedirs(os.path.join(tmp, "data"))
            p = subprocess.run([sys.executable, "-I", os.path.join(ROOT, "build_data.py")], cwd=tmp,
                               capture_output=True, text=True, timeout=60)
            self.assertNotEqual(p.returncode, 0)


if __name__ == "__main__":
    unittest.main()
