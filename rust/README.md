# camp-battery

How long a battery runs camping gear: lights, a cool box, a phone. No dependencies.

```rust
use camp_battery::{battery_wh, plan, Load};

let capacity = battery_wh(100.0, 12.0, 80.0)?; // Ah, volts, usable share in percent
let loads = [Load::new("fridge", 45.0, 10.0), "light:5:4:2".parse()?];
let result = plan(capacity, &loads, 100.0, 0.0)?; // efficiency in percent, solar Wh a day
assert_eq!(result.used_wh, 490.0);
assert_eq!(format!("{:.1}", result.days.unwrap()), "2.0");
# Ok::<(), camp_battery::Error>(())
```

Inputs that make no sense are returned as an `Error` instead of a wrong number.

Made by [aktyviam.lt](https://aktyviam.lt/), a Lithuanian shop for sports, camping and outdoor leisure. MIT licence.
