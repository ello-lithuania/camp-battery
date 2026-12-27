# frozen_string_literal: true

# How long a battery lasts at a campsite.
#
#   battery = CampBattery.battery_wh(100, 12.8, usable: 90)
#   loads = ["Fridge:45:8", "Lamp:5:4:2"].map { |text| CampBattery.parse_load(text) }
#   CampBattery.plan(battery, loads, solar_wh: 150).days
module CampBattery
  VERSION = "1.0.0"

  # One appliance: power in watts, hours of use per day and how many there are.
  Load = Struct.new(:name, :watts, :hours, :quantity)

  # Result of {CampBattery.plan}. +loads+ maps each name and its Wh per day,
  # +days+ is nil when the sun gives at least as much as is used.
  Plan = Struct.new(:loads, :used_wh_per_day, :solar_wh_per_day, :battery_wh, :days)

  NUMBER = /\A\s*[+-]?(?:\d+(?:\.\d+)?|\.\d+)(?:e[+-]?\d+)?\s*\z/i.freeze
  private_constant :NUMBER

  module_function

  # Energy you can take from a battery.
  # @param amp_hours [Numeric] capacity in Ah
  # @param volts [Numeric] nominal voltage
  # @param usable [Numeric] share you are willing to use, in percent
  # @return [Float] energy in Wh
  # @raise [ArgumentError] if a value is out of range
  def battery_wh(amp_hours, volts, usable: 80)
    amp_hours, volts, usable = numbers(amp_hours, volts, usable)
    raise ArgumentError, "battery capacity and voltage must be above zero" unless amp_hours.positive? && volts.positive?
    raise ArgumentError, "usable share must be above 0 and at most 100" unless usable.positive? && usable <= 100

    amp_hours * volts * usable / 100
  end

  # Reads NAME:WATTS:HOURS or NAME:WATTS:HOURS:QUANTITY. A decimal comma is accepted.
  # @param text [String] for example "Fridge:45:8"
  # @return [Load]
  # @raise [ArgumentError] if the text cannot be read or a value is out of range
  def parse_load(text)
    name, watts, hours, quantity, extra = text.split(":", -1)
    if name.nil? || name.strip.empty? || hours.nil? || extra
      raise ArgumentError, "write a load as NAME:WATTS:HOURS[:QUANTITY], not #{text.inspect}"
    end

    watts, hours = [watts, hours].map { |part| part.tr(",", ".") }
    quantity ||= "1"
    unless watts.match?(NUMBER) && hours.match?(NUMBER) && quantity.match?(/\A\s*[+-]?\d+\s*\z/)
      raise ArgumentError, "not a number in #{text.inspect}"
    end

    load = Load.new(name.strip, watts.to_f, hours.to_f, quantity.to_i)
    check(load)
    load
  end

  # Daily use of each load and the days the battery lasts.
  # @param capacity_wh [Numeric] usable energy, see {battery_wh}
  # @param loads [Array<Load>] appliances
  # @param efficiency [Numeric] percent, covers losses in an inverter or converter
  # @param solar_wh [Numeric] energy from solar panels per day
  # @return [Plan]
  # @raise [ArgumentError] if a value is out of range
  def plan(capacity_wh, loads, efficiency: 100, solar_wh: 0)
    capacity_wh, efficiency, solar_wh = numbers(capacity_wh, efficiency, solar_wh)
    raise ArgumentError, "battery energy cannot be negative" if capacity_wh.negative?
    raise ArgumentError, "efficiency must be above 0 and at most 100" unless efficiency.positive? && efficiency <= 100
    raise ArgumentError, "solar energy cannot be negative" if solar_wh.negative?

    loads.each { |load| check(load) }
    rows = loads.map { |load| [load.name, load.watts * load.hours * load.quantity * 100.0 / efficiency] }
    used = rows.sum(0.0) { |_, wh| wh }
    net = used - solar_wh
    Plan.new(rows, used, solar_wh, capacity_wh, net.positive? ? capacity_wh / net : nil)
  end

  # @private
  def numbers(*values)
    values.map do |value|
      number = Float(value)
      raise ArgumentError, "values must be finite" unless number.finite?

      number
    end
  end
  private_class_method :numbers

  # @private
  def check(load)
    watts, hours = numbers(load.watts, load.hours)
    return if !watts.negative? && hours.between?(0, 24) && load.quantity >= 1

    raise ArgumentError, "value out of range in #{load.name.inspect}"
  end
  private_class_method :check
end
