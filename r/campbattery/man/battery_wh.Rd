\name{battery_wh}
\alias{battery_wh}
\title{Usable energy of a battery}
\description{Usable energy of a battery.}
\usage{
battery_wh(amp_hours, volts = 12, usable = 80)
}
\arguments{
\item{amp_hours}{Capacity in ampere hours.}
\item{volts}{Nominal voltage.}
\item{usable}{Share of the capacity that may be used, in percent.}
}
\value{Energy in watt hours.}
\examples{
battery_wh(100, 12, 80)
}
