import unittest 

from health_check import health_check

class TestHealth(unittest.TestCase):
    def test_health(self):
        self.assertEqual(health_check(), "Application is healthy")
