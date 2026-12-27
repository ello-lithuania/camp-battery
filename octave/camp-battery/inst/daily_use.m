## -*- texinfo -*-
## @deftypefn {} {@var{wh} =} daily_use (@var{watts}, @var{hours})
## @deftypefnx {} {@var{wh} =} daily_use (@var{watts}, @var{hours}, @var{quantity})
## @deftypefnx {} {@var{wh} =} daily_use (@var{watts}, @var{hours}, @var{quantity}, @var{efficiency})
## Energy a device uses in a day, in watt hours.
##
## @var{hours} is the real running time in a day.  @var{efficiency} is that of the
## inverter or converter in percent, 100 for none.  Vectors give one result per
## device.
##
## @example
## @group
## daily_use ([45 5], [8 4], [1 2])
##     @result{} 360    40
## @end group
## @end example
## @end deftypefn

function wh = daily_use (watts, hours, quantity = 1, efficiency = 100)

  if (nargin < 2)
    print_usage ();
  endif
  check_num (watts, "watts", 0, Inf, false);
  check_num (hours, "hours", 0, 24, false);
  check_num (quantity, "quantity", 0, Inf, false);
  check_num (efficiency, "efficiency", 0, 100, true);
  wh = watts .* hours .* quantity * 100 ./ efficiency;

endfunction

%!assert (daily_use ([45 5], [8 4], [1 2]), [360 40], 1e-9)
%!assert (daily_use (90, 1, 1, 90), 100, 1e-9)
%!error <hours is out of range> daily_use (10, 25)
