import importlib.util
import json
import os
import tempfile
import threading
import unittest
import urllib.error
import urllib.request
from http.server import ThreadingHTTPServer

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NETWORK = {"trips": {}, "stops": {"A": ["Alpha", 50.94, 6.95]}, "patterns": [["1", ["A"], 1]], "calendar": [], "exceptions": []}


class ServerTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory()
        os.makedirs(os.path.join(cls.tmp.name, "data"))
        json.dump(NETWORK, open(os.path.join(cls.tmp.name, "data", "koeln.json"), "w"))
        open(os.path.join(cls.tmp.name, "index.html"), "w").write("<!doctype html><title>Live Bahn test</title>")
        cls.old_cwd = os.getcwd()
        os.chdir(cls.tmp.name)                              # server.py reads data/koeln.json and index.html relative to cwd
        spec = importlib.util.spec_from_file_location("live_bahn_server", os.path.join(ROOT, "server.py"))
        cls.mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(cls.mod)                    # importing does not start the poller (guarded by __main__)
        cls.httpd = ThreadingHTTPServer(("127.0.0.1", 0), cls.mod.H)
        cls.base = f"http://127.0.0.1:{cls.httpd.server_address[1]}"
        threading.Thread(target=cls.httpd.serve_forever, daemon=True).start()

    @classmethod
    def tearDownClass(cls):
        cls.httpd.shutdown()
        cls.httpd.server_close()
        os.chdir(cls.old_cwd)
        cls.tmp.cleanup()

    def get(self, path):
        with urllib.request.urlopen(self.base + path, timeout=5) as r:
            return r.status, r.headers, r.read()

    def test_index(self):
        status, headers, body = self.get("/")
        self.assertEqual(status, 200)
        self.assertIn("text/html", headers["Content-Type"])
        self.assertIn(b"Live Bahn test", body)

    def test_api_network(self):
        status, headers, body = self.get("/api/network")
        d = json.loads(body)
        self.assertEqual(status, 200)
        self.assertEqual(d["stops"], NETWORK["stops"])
        self.assertEqual(d["patterns"], NETWORK["patterns"])
        self.assertEqual(headers["Cache-Control"], "no-store")

    def test_api_live_shape(self):
        status, _, body = self.get("/api/live")
        d = json.loads(body)
        self.assertEqual(status, 200)
        self.assertEqual(set(d), {"vehicles", "timestamp", "error"})
        self.assertIsInstance(d["vehicles"], list)

    def test_unknown_path_is_404(self):
        with self.assertRaises(urllib.error.HTTPError) as cm:
            self.get("/nope")
        self.assertEqual(cm.exception.code, 404)

    def test_gtfs_time_to_seconds(self):
        self.assertEqual(self.mod.sec("00:00:00"), 0)
        self.assertEqual(self.mod.sec("01:02:03"), 3723)
        self.assertEqual(self.mod.sec("25:00:00"), 90000)   # GTFS allows times past midnight


if __name__ == "__main__":
    unittest.main()
