# Python library

```python
from camp_battery import battery_wh, plan

p = plan(battery_wh(100, 12), [("fridge", 45, 10, 1), ("light", 5, 4, 2)], solar_wh=280)
print(p["used_wh_per_day"], round(p["days"], 1))   # 490.0 4.6
```

## `battery_wh(amp_hours, volts, usable=80.0)`

Energy you can take from a battery, in Wh. `usable` is a percentage.

## `parse_load(text)`

Reads `NAME:WATTS:HOURS[:QUANTITY]` and returns `(name, watts, hours, quantity)`. A decimal comma is accepted.

## `plan(capacity_wh, loads, efficiency=100.0, solar_wh=0.0)`

`loads` is a list of `(name, watts, hours, quantity)`. Returns a dictionary:

| Key | Meaning |
| --- | --- |
| `loads` | name and `wh_per_day` of each appliance |
| `used_wh_per_day` | total use including losses |
| `solar_wh_per_day` | energy from the sun |
| `battery_wh` | usable energy in the battery |
| `days` | days the battery lasts, or `None` if the sun covers the use |

Values that make no sense, such as a day longer than 24 hours, raise `ValueError`.
