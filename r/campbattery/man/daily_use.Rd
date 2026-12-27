\name{daily_use}
\alias{daily_use}
\title{Energy used by a device in a day}
\description{Energy used by a device in a day.}
\usage{
daily_use(watts, hours, quantity = 1, efficiency = 100)
}
\arguments{
\item{watts}{Power of one device in watts.}
\item{hours}{Hours of real running time a day.}
\item{quantity}{Number of devices.}
\item{efficiency}{Efficiency of the inverter or converter in percent; 100 for none.}
}
\value{Energy in watt hours a day. All arguments may be vectors.}
\examples{
daily_use(watts = c(45, 5), hours = c(8, 4), quantity = c(1, 2))
}
