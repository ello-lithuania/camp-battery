"""Compares the Windows program with the Python version of the same tool."""
import os
import subprocess
import sys

EXE = os.path.abspath(sys.argv[1])
SAME = ['100 --load fridge:45:10 --load light:5:4:2 --solar 100 --sun 4', '1000 --wh --load laptop:60:3 --efficiency 85', '100 --load lamp:5:4 --solar 100 --sun 4', '12,5 --volts 24 --usable 50 --load fan:7,5:3']
WRONG = ['100', 'x --load a:1:1', '100 --load a:1:30']


def run(command):
    r = subprocess.run(command, capture_output=True, text=True, encoding="utf-8")
    return r.returncode, r.stdout


for line in SAME:
    ours = run([EXE, *line.split()])
    python = run([sys.executable, "-m", "camp_battery.cli", *line.split()])
    assert ours == python and ours[0] == 0, (line, ours, python)
for line in WRONG:
    ours = run([EXE, *line.split()])
    assert ours == (2, ""), (line, ours)
assert run([EXE, "--version"]) == (0, "1.0.0\n")
assert "usage:" in run([EXE, "--help"])[1]
print(len(SAME) + len(WRONG) + 2, "checks passed")
