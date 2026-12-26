import contextlib, io, json, unittest
from camp_battery import battery_wh, parse_load, plan
from camp_battery.cli import main


def run(*args):
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        assert main(list(args)) == 0
    return out.getvalue()


class T(unittest.TestCase):
    def test_battery(self):
        self.assertAlmostEqual(battery_wh(100, 12), 960)
        self.assertAlmostEqual(battery_wh(100, 12, 50), 600)
        for bad in ((0, 12), (100, 0), (100, 12, 0), (100, 12, 101)):
            with self.assertRaises(ValueError):
                battery_wh(*bad)

    def test_load(self):
        self.assertEqual(parse_load("light:5:4:2"), ("light", 5, 4, 2))
        self.assertEqual(parse_load("tv:12,5:2"), ("tv", 12.5, 2, 1))
        for bad in ("x", ":5:4", "a:b:4", "a:5:25", "a:-5:2", "a:nan:2", "a:inf:2", "a:5:4:0", "a:5:4:1.5"):
            with self.assertRaises(ValueError):
                parse_load(bad)

    def test_plan(self):
        r = plan(960, [("f", 45, 10, 1), ("l", 5, 4, 2)])
        self.assertAlmostEqual(r["used_wh_per_day"], 490)
        self.assertAlmostEqual(r["days"], 960 / 490)
        self.assertAlmostEqual(plan(100, [("a", 80, 1, 1)], 80)["days"], 1)
        self.assertIsNone(plan(100, [("a", 10, 1, 1)], 100, 10)["days"])

    def test_cli(self):
        self.assertIn("Lasts about 2.0 days", run("100", "--load", "fridge:45:10", "--load", "light:5:4:2"))
        r = json.loads(run("500", "--wh", "--usable", "100", "--load", "a:50:10", "--solar", "100", "--sun", "4", "--json"))
        self.assertAlmostEqual(r["solar_wh_per_day"], 280)
        self.assertAlmostEqual(r["days"], 500 / 220)
        for bad in (["100"], ["0", "--load", "a:1:1"], ["5", "--load", "a"], ["5", "--load", "a:1:1", "--sun", "30"]):
            with self.assertRaises(SystemExit), contextlib.redirect_stderr(io.StringIO()):
                main(bad)


unittest.main()
