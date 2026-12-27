## -*- texinfo -*-
## @deftypefn {} {@var{days} =} days_of_power (@var{capacity_wh}, @var{used_wh})
## @deftypefnx {} {@var{days} =} days_of_power (@var{capacity_wh}, @var{used_wh}, @var{solar_wh})
## Days until the battery is empty.
##
## @var{used_wh} is the daily use; a vector is added up.  @var{solar_wh} is what a
## solar panel gives in a day.  The result is @code{Inf} when the panel covers the
## whole use.
##
## @example
## @group
## days_of_power (960, [360 40], 160)
##     @result{} 4
## @end group
## @end example
## @end deftypefn

function days = days_of_power (capacity_wh, used_wh, solar_wh = 0)

  if (nargin < 2)
    print_usage ();
  endif
  check_num (capacity_wh, "capacity_wh", 0, Inf, true);
  check_num (used_wh, "used_wh", 0, Inf, false);
  check_num (solar_wh, "solar_wh", 0, Inf, false);
  net = sum (used_wh(:)) - solar_wh;
  days = capacity_wh ./ max (net, 0);

endfunction

%!assert (days_of_power (960, [360 40]), 2.4, 1e-12)
%!assert (days_of_power (960, [360 40], 160), 4, 1e-12)
%!assert (days_of_power (960, [360 40], 500), Inf)
%!error <capacity_wh is out of range> days_of_power (0, 10)
