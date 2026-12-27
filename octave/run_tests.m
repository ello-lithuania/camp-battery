## Install the packaged file, run every test block and check that the help renders.
pkg ("install", "dist/camp-battery-1.0.0.tar.gz");
pkg ("load", "camp-battery");
bad = 0;
for f = {"battery_wh", "daily_use", "days_of_power"}
  [n, nmax] = test (which (f{1}), "quiet");
  [txt, fmt] = get_help_text (f{1});
  [h, status] = __makeinfo__ (txt, "plain text");
  printf ("%-20s %d of %d tests, help %d characters\n", f{1}, n, nmax, numel (h));
  if (n != nmax || nmax == 0 || status != 0)
    bad++;
  endif
endfor
printf ("described functions:\n");
pkg ("describe", "camp-battery");
exit (bad > 0);
