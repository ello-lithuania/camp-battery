#![doc = include_str!("../README.md")]
#![forbid(unsafe_code)]
#![warn(missing_docs)]

/// Why an input was refused.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Error(String);

impl std::fmt::Display for Error {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(&self.0)
    }
}

impl std::error::Error for Error {}

fn ensure(ok: bool, message: &str) -> Result<(), Error> {
    if ok {
        Ok(())
    } else {
        Err(Error(message.to_string()))
    }
}

/// One device and how it is used in a day.
#[derive(Debug, Clone, PartialEq)]
pub struct Load {
    /// What to call the device.
    pub name: String,
    /// Power it draws while running.
    pub watts: f64,
    /// Hours of use in a day, from 0 to 24.
    pub hours: f64,
    /// How many of them there are.
    pub quantity: u32,
}

impl Load {
    /// A single device.
    pub fn new(name: &str, watts: f64, hours: f64) -> Self {
        Load { name: name.to_string(), watts, hours, quantity: 1 }
    }

    fn check(&self) -> Result<(), Error> {
        ensure(!self.name.is_empty(), "the name is empty")?;
        ensure(self.watts.is_finite() && self.watts >= 0.0, "watts must be zero or more")?;
        ensure((0.0..=24.0).contains(&self.hours), "hours must be from 0 to 24")?;
        ensure(self.quantity >= 1, "quantity must be at least 1")
    }
}

/// Reads `NAME:WATTS:HOURS[:QUANTITY]`; decimal commas are accepted.
impl std::str::FromStr for Load {
    type Err = Error;

    fn from_str(text: &str) -> Result<Self, Error> {
        let wrong = |_| Error("expected NAME:WATTS:HOURS[:QUANTITY]".to_string());
        let parts: Vec<&str> = text.split(':').map(str::trim).collect();
        ensure(
            parts.len() == 3 || parts.len() == 4,
            "expected NAME:WATTS:HOURS[:QUANTITY]",
        )?;
        let number = |s: &str| s.replace(',', ".").parse::<f64>().map_err(|_| wrong(()));
        let load = Load {
            name: parts[0].to_string(),
            watts: number(parts[1])?,
            hours: number(parts[2])?,
            quantity: match parts.get(3) {
                Some(q) => q.parse().map_err(|_| wrong(()))?,
                None => 1,
            },
        };
        load.check()?;
        Ok(load)
    }
}

/// Result of [`plan`].
#[derive(Debug, Clone, PartialEq)]
pub struct Plan {
    /// Daily watt-hours of every load, in the order they were given.
    pub rows: Vec<f64>,
    /// Watt-hours taken from the battery in a day.
    pub used_wh: f64,
    /// The same after solar charging; negative when solar covers more than the use.
    pub net_wh: f64,
    /// Days until the battery is empty; `None` when solar covers the use.
    pub days: Option<f64>,
}

/// Usable watt-hours of a battery; `usable_percent` is the share you allow to be drained.
pub fn battery_wh(amp_hours: f64, volts: f64, usable_percent: f64) -> Result<f64, Error> {
    ensure(
        amp_hours.is_finite() && amp_hours > 0.0 && volts.is_finite() && volts > 0.0,
        "capacity and voltage must be greater than zero",
    )?;
    ensure(
        usable_percent > 0.0 && usable_percent <= 100.0,
        "usable share must be above 0 and at most 100",
    )?;
    Ok(amp_hours * volts * usable_percent / 100.0)
}

/// Daily use and the number of days the battery lasts.
///
/// `efficiency_percent` is 100 for devices run straight from the battery and lower behind an
/// inverter; `solar_wh` is what a panel puts back in a day.
pub fn plan(
    capacity_wh: f64,
    loads: &[Load],
    efficiency_percent: f64,
    solar_wh: f64,
) -> Result<Plan, Error> {
    ensure(
        capacity_wh.is_finite() && capacity_wh > 0.0,
        "capacity must be greater than zero",
    )?;
    ensure(
        efficiency_percent > 0.0 && efficiency_percent <= 100.0,
        "efficiency must be above 0 and at most 100",
    )?;
    ensure(solar_wh.is_finite() && solar_wh >= 0.0, "solar must be zero or more")?;
    let mut rows = Vec::with_capacity(loads.len());
    for l in loads {
        l.check()?;
        rows.push(l.watts * l.hours * f64::from(l.quantity) * 100.0 / efficiency_percent);
    }
    let used_wh: f64 = rows.iter().sum();
    let net_wh = used_wh - solar_wh;
    Ok(Plan {
        rows,
        used_wh,
        net_wh,
        days: (net_wh > 0.0).then_some(capacity_wh / net_wh),
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    fn near(a: f64, b: f64) -> bool {
        (a - b).abs() <= 1e-9 * b.abs().max(1.0)
    }

    #[test]
    fn capacity() {
        assert!(near(battery_wh(100.0, 12.0, 80.0).unwrap(), 960.0));
        assert!(near(battery_wh(100.0, 12.0, 50.0).unwrap(), 600.0));
        for (ah, v, p) in [
            (0.0, 12.0, 80.0),
            (100.0, 0.0, 80.0),
            (100.0, 12.0, 0.0),
            (100.0, 12.0, 101.0),
            (100.0, 12.0, f64::NAN),
        ] {
            assert!(battery_wh(ah, v, p).is_err());
        }
    }

    #[test]
    fn reads_loads() {
        let light = Load { quantity: 2, ..Load::new("light", 5.0, 4.0) };
        assert_eq!("light:5:4:2".parse(), Ok(light));
        assert_eq!("tv:12,5:2".parse(), Ok(Load::new("tv", 12.5, 2.0)));
        for bad in [
            "x", ":5:4", "a:b:4", "a:5:25", "a:-5:2", "a:nan:2", "a:inf:2", "a:5:4:0", "a:5:4:1.5",
        ] {
            assert!(bad.parse::<Load>().is_err(), "{bad}");
        }
    }

    #[test]
    fn plans() {
        let loads = [
            Load::new("fridge", 45.0, 10.0),
            Load { quantity: 2, ..Load::new("light", 5.0, 4.0) },
        ];
        let p = plan(960.0, &loads, 100.0, 0.0).unwrap();
        assert!(near(p.used_wh, 490.0));
        assert!(near(p.days.unwrap(), 960.0 / 490.0));
        let inverter = plan(100.0, &[Load::new("a", 80.0, 1.0)], 80.0, 0.0).unwrap();
        assert!(near(inverter.days.unwrap(), 1.0));
        let sunny = plan(100.0, &[Load::new("a", 10.0, 1.0)], 100.0, 10.0).unwrap();
        assert_eq!(sunny.days, None);
        assert!(plan(100.0, &[Load::new("a", 10.0, 25.0)], 100.0, 0.0).is_err());
        assert!(plan(0.0, &[], 100.0, 0.0).is_err());
        assert!(plan(100.0, &[], 100.0, -1.0).is_err());
    }
}
