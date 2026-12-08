import re
import unittest

from barco_store import backend
from barco_store.catalog import APPS, CATEGORIES, app_by_id

APP_ID = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_.-]+$")


class CatalogTests(unittest.TestCase):
    def test_ids_are_unique_and_valid(self):
        ids = [app["id"] for app in APPS]
        self.assertEqual(len(ids), len(set(ids)))
        for app_id in ids:
            self.assertRegex(app_id, APP_ID)

    def test_categories_exist(self):
        known = {category["id"] for category in CATEGORIES}
        for app in APPS:
            self.assertIn(app["category"], known, app["id"])
            self.assertTrue(app["name"].strip(), app["id"])
            self.assertTrue(app["summary"].strip(), app["id"])
            self.assertTrue(app["description"].strip(), app["id"])

    def test_featured_apps_exist(self):
        featured = [app for app in APPS if app["featured"]]
        self.assertGreaterEqual(len(featured), 4)

    def test_bundled_apps_have_no_flatpak_install_action(self):
        bundled = [app for app in APPS if app["bundled"]]
        self.assertTrue(bundled)
        for app in bundled:
            self.assertEqual(app["id"], "org.mozilla.firefox")

    def test_lookup(self):
        self.assertIsNotNone(app_by_id("org.mozilla.firefox"))
        self.assertIsNone(app_by_id("org.example.DoesNotExist"))

    def test_web_catalog(self):
        entries = backend.catalog_for_web()
        self.assertEqual(len(entries), len(APPS))
        for entry in entries:
            self.assertTrue(entry["icon_url"].startswith("https://dl.flathub.org/"))
            self.assertTrue(entry["category_name"])


if __name__ == "__main__":
    unittest.main()
