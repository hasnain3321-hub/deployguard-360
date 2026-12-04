import unittest
from unittest.mock import patch

from app.server import health_payload


class HealthTests(unittest.TestCase):

    @patch.dict("os.environ", {
        "APP_HEALTH": "healthy",
        "APP_VERSION": "1.0.0"
    })
    def test_stable_release(self):

        code, data = health_payload()

        self.assertEqual(code, 200)
        self.assertEqual(data["status"], "healthy")
        self.assertEqual(data["version"], "1.0.0")

    @patch.dict("os.environ", {
        "APP_HEALTH": "unhealthy"
    })
    def test_faulty_release(self):

        code, data = health_payload()

        self.assertEqual(code, 503)
        self.assertEqual(data["status"], "unhealthy")

    @patch.dict("os.environ", {
        "APP_VERSION": "2.0.0"
    })
    def test_version(self):

        _, data = health_payload()

        self.assertEqual(data["version"], "2.0.0")

    @patch.dict("os.environ", {
        "APP_HEALTH": "invalid"
    })
    def test_unknown_health(self):

        code, _ = health_payload()
        self.assertEqual(code, 503)


if __name__ == "__main__":
    unittest.main()
