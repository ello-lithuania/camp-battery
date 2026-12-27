//! Command line version of the `camp-battery` library.

use camp_battery::{battery_wh, plan, Load};

const NAME: &str = "camp-battery";
const HELP: &str = r#"Work out how many days a battery lasts at a campsite.

usage: camp-battery CAPACITY --load NAME:WATTS:HOURS[:QTY] [options]

  CAPACITY           battery capacity in Ah, or in Wh with --wh
  --load ...         appliance and its hours of running a day; may be repeated
  --wh               the capacity is in Wh, as on power stations
  --volts N          battery voltage (default 12)
  --usable N         percent of the capacity to use (default 80; often 50 for lead-acid)
  --efficiency N     percent left after inverter losses (default 100)
  --solar N          solar panel power in W
  --sun N            hours of full sun a day
  --solar-yield N    percent of the panel power reaching the battery (default 70)

example: camp-battery 100 --load fridge:45:10 --load light:5:4:2 --solar 100 --sun 4
"#;

/// Command line split into plain values and `--name value` options.
struct Args {
    plain: Vec<String>,
    named: Vec<(String, String)>,
    flags: Vec<String>,
}

fn fail(message: &str) -> ! {
    eprintln!("{NAME}: error: {message}\nRun {NAME} --help for the options.");
    std::process::exit(2)
}

fn number(text: &str) -> f64 {
    match text.replace(',', ".").parse::<f64>() {
        Ok(v) if v.is_finite() => v,
        _ => fail(&format!("not a number: {text}")),
    }
}

impl Args {
    fn read(with_value: &[&str], switches: &[&str]) -> Self {
        let mut out = Args { plain: vec![], named: vec![], flags: vec![] };
        let mut items = std::env::args().skip(1);
        while let Some(item) = items.next() {
            let (key, inline) = match item.split_once('=') {
                Some((k, v)) if k.starts_with("--") => (k.to_string(), Some(v.to_string())),
                _ => (item.clone(), None),
            };
            match key.as_str() {
                "--help" | "-h" => {
                    print!("{HELP}");
                    std::process::exit(0)
                }
                "--version" => {
                    println!("{}", env!("CARGO_PKG_VERSION"));
                    std::process::exit(0)
                }
                k if with_value.contains(&k) => match inline.or_else(|| items.next()) {
                    Some(v) => out.named.push((key, v)),
                    None => fail(&format!("{k} needs a value")),
                },
                k if switches.contains(&k) && inline.is_none() => out.flags.push(key),
                k if k.starts_with("--") => fail(&format!("unknown option: {k}")),
                _ => out.plain.push(item),
            }
        }
        out
    }

    fn text(&self, name: &str) -> Option<&str> {
        self.named.iter().rev().find(|(k, _)| k == name).map(|(_, v)| v.as_str())
    }

    fn num(&self, name: &str, default: f64) -> f64 {
        self.text(name).map_or(default, number)
    }
}

fn main() {
    if let Err(e) = run() {
        fail(&e.to_string())
    }
}

fn run() -> Result<(), Box<dyn std::error::Error>> {
    let a = Args::read(
        &["--load", "--volts", "--usable", "--efficiency", "--solar", "--sun", "--solar-yield"],
        &["--wh"],
    );
    let [capacity] = a.plain.as_slice() else { fail("give one battery capacity") };
    let volts = if a.flags.is_empty() { a.num("--volts", 12.0) } else { 1.0 };
    let usable = battery_wh(number(capacity), volts, a.num("--usable", 80.0))?;
    let mut loads: Vec<Load> = vec![];
    for (name, value) in &a.named {
        if name == "--load" {
            loads.push(value.parse()?);
        }
    }
    if loads.is_empty() {
        fail("give at least one --load NAME:WATTS:HOURS");
    }
    let (solar, sun, share) = (a.num("--solar", 0.0), a.num("--sun", 0.0), a.num("--solar-yield", 70.0));
    if solar < 0.0 || !(0.0..=24.0).contains(&sun) || !(0.0..=100.0).contains(&share) {
        fail("solar values out of range");
    }
    let from_sun = solar * sun * share / 100.0;
    let p = plan(usable, &loads, a.num("--efficiency", 100.0), from_sun)?;
    for (load, wh) in loads.iter().zip(&p.rows) {
        println!("{:20.20} {wh:8.0} Wh a day", load.name);
    }
    println!("{:20} {:8.0} Wh a day", "Used", p.used_wh);
    if from_sun > 0.0 {
        println!("{:20} {from_sun:8.0} Wh a day", "From the sun");
    }
    println!("{:20} {usable:8.0} Wh", "Usable in battery");
    match p.days {
        Some(days) => println!("Lasts about {days:.1} days."),
        None => println!("The sun covers the daily use."),
    }
    Ok(())
}
