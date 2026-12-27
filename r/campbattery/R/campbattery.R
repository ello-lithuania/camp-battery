check_num <- function(x, name, low = 0, high = Inf, open = FALSE) {
  if (!is.numeric(x) || any(!is.finite(x)) || any(x < low) || any(x > high) || (open && any(x == low)))
    stop(name, " is out of range", call. = FALSE)
  invisible(TRUE)
}

battery_wh <- function(amp_hours, volts = 12, usable = 80) {
  check_num(amp_hours, "amp_hours", open = TRUE)
  check_num(volts, "volts", open = TRUE)
  check_num(usable, "usable", 0, 100, open = TRUE)
  amp_hours * volts * usable / 100
}

daily_use <- function(watts, hours, quantity = 1, efficiency = 100) {
  check_num(watts, "watts")
  check_num(hours, "hours", 0, 24)
  check_num(quantity, "quantity")
  check_num(efficiency, "efficiency", 0, 100, open = TRUE)
  watts * hours * quantity * 100 / efficiency
}

days_of_power <- function(capacity_wh, used_wh, solar_wh = 0) {
  check_num(capacity_wh, "capacity_wh", open = TRUE)
  check_num(used_wh, "used_wh")
  check_num(solar_wh, "solar_wh")
  net <- sum(used_wh) - solar_wh
  ifelse(net > 0, capacity_wh / net, Inf)
}
