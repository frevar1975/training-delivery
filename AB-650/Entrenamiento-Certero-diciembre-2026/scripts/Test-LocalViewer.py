"""Offline regression tests; no Microsoft connections or real tenant data."""
from pathlib import Path
from tempfile import TemporaryDirectory
import importlib.util
import json
import threading
import unittest
import urllib.request
import urllib.error

spec = importlib.util.spec_from_file_location("serve", Path(__file__).with_name("Serve-AB650.py"))
serve = importlib.util.module_from_spec(spec)
spec.loader.exec_module(serve)

def fixture():
    return {"schemaVersion": 1, "tenants": {
        "antiguo": {"domain": "old-lab.onmicrosoft.com", "tenantId": "11111111-1111-1111-1111-111111111111", "admin": "trainer@old-lab.onmicrosoft.com"},
        "copilot": {"domain": "mct-lab.onmicrosoft.com", "tenantId": "22222222-2222-2222-2222-222222222222", "admin": "trainer@mct-lab.onmicrosoft.com"}},
        "azure": {"domain": "azure-lab.onmicrosoft.com", "tenantId": "33333333-3333-3333-3333-333333333333", "subscriptionId": "44444444-4444-4444-4444-444444444444"}}

class ViewerTests(unittest.TestCase):
    def setUp(self):
        self.tmp = TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.file = Path(self.tmp.name) / "profiles.json"

    def write(self, data):
        self.file.write_text(json.dumps(data), encoding="utf-8")
        return serve.profiles_summary(self.file)

    def test_missing_and_invalid(self):
        self.assertEqual(serve.profiles_summary(self.file)["reason"], "missing")
        self.file.write_text("{")
        self.assertEqual(serve.profiles_summary(self.file)["reason"], "invalid")

    def test_private_fields_and_masks(self):
        data = fixture()
        data["tenants"]["antiguo"]["password"] = "NOT-EXPOSED"
        result = self.write(data)
        self.assertTrue(result["available"])
        self.assertTrue(result["azure"]["configured"])
        self.assertEqual(result["tenants"]["antiguo"]["adminAlias"], "trainer")
        output = json.dumps(result)
        self.assertNotIn("NOT-EXPOSED", output)
        for key in ("antiguo", "copilot"):
            self.assertNotIn(data["tenants"][key]["tenantId"], output)
        self.assertNotIn(data["azure"]["subscriptionId"], output)

    def test_m365_duplicate_and_wrong_admin(self):
        data = fixture()
        data["tenants"]["copilot"]["tenantId"] = data["tenants"]["antiguo"]["tenantId"]
        self.assertEqual(self.write(data)["reason"], "invalid")
        data = fixture()
        data["tenants"]["copilot"]["admin"] = data["tenants"]["antiguo"]["admin"]
        self.assertEqual(self.write(data)["reason"], "invalid")

    def test_azure_conflict_never_usable(self):
        data = fixture()
        data["azure"]["tenantId"] = data["tenants"]["antiguo"]["tenantId"]
        result = self.write(data)
        self.assertTrue(result["available"])
        self.assertFalse(result["azure"]["configured"])
        self.assertEqual(result["azure"]["reason"], "conflict")

    def test_local_http_read_only_and_origin(self):
        self.write(fixture())
        original = serve.PROFILE_FILE
        self.addCleanup(setattr, serve, "PROFILE_FILE", original)
        serve.PROFILE_FILE = self.file
        server = serve.CourseServer(("127.0.0.1", 0))
        self.addCleanup(server.server_close)
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()
        self.addCleanup(server.shutdown)
        url = server.origin + "/__ab650/profiles"
        with urllib.request.urlopen(url) as response:
            self.assertTrue(json.load(response)["available"])
        for request, code in [(urllib.request.Request(url, headers={"Origin": "https://example.invalid"}), 403),
                              (urllib.request.Request(url, method="POST", data=b"{}"), 405)]:
            with self.assertRaises(urllib.error.HTTPError) as err:
                urllib.request.urlopen(request)
            self.assertEqual(err.exception.code, code)

if __name__ == "__main__":
    unittest.main()
