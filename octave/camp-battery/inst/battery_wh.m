## -*- texinfo -*-
## @deftypefn {} {@var{wh} =} battery_wh (@var{amp_hours})
## @deftypefnx {} {@var{wh} =} battery_wh (@var{amp_hours}, @var{volts})
## @deftypefnx {} {@var{wh} =} battery_wh (@var{amp_hours}, @var{volts}, @var{usable})
## Usable energy of a battery in watt hours.
##
## @var{usable} is the share of the capacity that may be used, in percent.  About
## 50 suits a lead-acid battery, 80 to 90 a lithium iron phosphate one.
##
## @example
## @group
## battery_wh (100, 12, 80)
##     @result{} 960
## @end group
## @end example
## @end deftypefn

function wh = battery_wh (amp_hours, volts = 12, usable = 80)

  if (nargin < 1)
    print_usage ();
  endif
  check_num (amp_hours, "amp_hours", 0, Inf, true);
  check_num (volts, "volts", 0, Inf, true);
  check_num (usable, "usable", 0, 100, true);
  wh = amp_hours .* volts .* usable / 100;

endfunction

%!assert (battery_wh (100), 960, 1e-9)
%!assert (battery_wh (100, 24, 50), 1200, 1e-9)
%!error <usable is out of range> battery_wh (100, 12, 120)
