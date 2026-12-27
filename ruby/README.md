# camp-battery

How many days a battery lasts at a campsite. Plain Ruby 2.7 or newer, no dependencies.

```ruby
require "camp_battery"

battery = CampBattery.battery_wh(100, 12.8, usable: 90)
loads = ["Fridge:45:8", "Lamp:5:4:2"].map { |text| CampBattery.parse_load(text) }
plan = CampBattery.plan(battery, loads, solar_wh: 150)
plan.used_wh_per_day # => 400.0
plan.days.round(1)   # => 4.6
```

Add it to a `Gemfile` straight from GitHub:

```ruby
gem "camp-battery", github: "ello-lithuania/camp-battery", glob: "ruby/*.gemspec"
```

Inputs that make no sense raise an `ArgumentError` instead of giving a wrong number.

Made by [aktyviam.lt](https://aktyviam.lt/), a Lithuanian shop for sports, camping and outdoor leisure, including [car fridges](https://aktyviam.lt/produkto-kategorija/automobiliniai-saldytuvai/) (in Lithuanian). MIT licence.
