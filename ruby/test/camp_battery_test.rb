# frozen_string_literal: true

require "minitest/autorun"
require "camp_battery"

# Expected numbers come from the Python version in ../../src.
class CampBatteryTest < Minitest::Test
  LOADS = ["Fridge:45:8", "Lamp:5,5:4:2"].map { |text| CampBattery.parse_load(text) }.freeze

  def test_plan
    battery = CampBattery.battery_wh(100, 12.8, usable: 90)
    assert_in_delta 1152.0, battery, 1e-9
    plan = CampBattery.plan(battery, LOADS, efficiency: 85, solar_wh: 150)
    assert_equal %w[Fridge Lamp], plan.loads.map(&:first)
    assert_in_delta 51.76470588235294, plan.loads.last.last, 1e-9
    assert_in_delta 475.2941176470588, plan.used_wh_per_day, 1e-9
    assert_in_delta 3.5414104882459316, plan.days, 1e-9
  end

  def test_enough_sun
    assert_nil CampBattery.plan(500, LOADS, solar_wh: 5000).days
    assert_nil CampBattery.plan(500, []).days
  end

  def test_reads_loads
    assert_equal ["Lamp", 5.5, 4.0, 2], LOADS.last.to_a
    assert_equal ["Fan", 0.5, 24.0, 1], CampBattery.parse_load(" Fan :.5:24").to_a
    ["", "Fan", "Fan:5", ":5:4", "Fan:5:4:", "Fan:x:4", "Fan:5:25", "Fan:-5:4", "Fan:5:4:0", "Fan:5:4:1.5",
     "Fan:0x1A:4", "Fan:1e999:4", "Fan:5:4:1:1"].each do |bad|
      assert_raises(ArgumentError, bad) { CampBattery.parse_load(bad) }
    end
  end

  def test_refuses_impossible_values
    [[0, 12, 80], [100, -1, 80], [100, 12, 0], [100, 12, 101], [Float::NAN, 12, 80]].each do |ah, volts, usable|
      assert_raises(ArgumentError) { CampBattery.battery_wh(ah, volts, usable: usable) }
    end
    assert_raises(ArgumentError) { CampBattery.plan(500, LOADS, efficiency: 0) }
    assert_raises(ArgumentError) { CampBattery.plan(500, LOADS, solar_wh: -1) }
    assert_raises(ArgumentError) { CampBattery.plan(-1, LOADS) }
    assert_raises(ArgumentError) { CampBattery.plan(500, [CampBattery::Load.new("Fan", 5, 25, 1)]) }
  end
end
