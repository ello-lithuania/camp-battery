\name{days_of_power}
\alias{days_of_power}
\title{Days until the battery is empty}
\description{Days until the battery is empty.}
\usage{
days_of_power(capacity_wh, used_wh, solar_wh = 0)
}
\arguments{
\item{capacity_wh}{Usable battery energy in watt hours.}
\item{used_wh}{Daily use in watt hours; a vector is added up.}
\item{solar_wh}{Energy a solar panel gives in a day, in watt hours.}
}
\value{Number of days, or \code{Inf} when solar covers the whole use.}
\examples{
days_of_power(battery_wh(100), daily_use(c(45, 5), c(8, 4)))
}
