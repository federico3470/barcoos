import json
import threading
import unittest
import urllib.error
import urllib.request

from barco_store import server


class ServerTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.httpd, cls.port = server.create_server(0)
        cls.thread = threading.Thread(target=cls.httpd.serve_forever, daemon=True)
        cls.thread.start()
        cls.base = "http://127.0.0.1:%d" % cls.port

    @classmethod
    def tearDownClass(cls):
        cls.httpd.shutdown()
        cls.httpd.server_close()
        cls.thread.join(timeout=5)

    def get(self, path):
        with urllib.request.urlopen(self.base + path, timeout=10) as response:
            return response.status, response.read()

    def test_index_has_token_and_csp(self):
        with urllib.request.urlopen(self.base + "/", timeout=10) as response:
            body = response.read().decode("utf-8")
            self.assertEqual(response.status, 200)
            self.assertIn(server.TOKEN, body)
            self.assertNotIn("__BARCO_TOKEN__", body)
            self.assertIn("Content-Security-Policy", response.headers)

    def test_static_assets(self):
        for name in ("styles.css", "app.js", "store.svg"):
            status, body = self.get("/static/" + name)
            self.assertEqual(status, 200)
            self.assertGreater(len(body), 100)

    def test_state(self):
        status, body = self.get("/api/state")
        self.assertEqual(status, 200)
        data = json.loads(body)
        self.assertIn("catalog", data)
        self.assertIn("installed", data)
        self.assertIn("system", data)
        self.assertGreater(len(data["catalog"]), 10)

    def test_post_requires_token(self):
        request = urllib.request.Request(
            self.base + "/api/install",
            data=b'{"app_id":"org.gimp.GIMP"}',
            headers={"Content-Type": "application/json"},
            method="POST",
        )
        with self.assertRaises(urllib.error.HTTPError) as caught:
            urllib.request.urlopen(request, timeout=10)
        self.assertEqual(caught.exception.code, 403)


if __name__ == "__main__":
    unittest.main()
