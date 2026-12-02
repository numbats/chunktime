\name{enable}
\alias{enable}
\title{Enable elapsed timing for R chunks}
\usage{
enable(location = NULL)
}
\arguments{
  \item{location}{Where to report timings. One of \code{"inline"},
  \code{"log"}, or \code{"file"}. With \code{NULL}, use the Quarto
  \code{timing-location} setting when available, otherwise use \code{"inline"}.}
}
\description{
Measure elapsed wall time around R evaluation in knitr. Call from a hidden,
uncached setup chunk in the main document.
}
\details{
Use \code{timing = FALSE} in a knitr chunk, or \verb{#| timing: false} in
Quarto, to omit it. The log and file modes include hidden chunks and report
fresh evaluations only. The file mode writes a JSON Lines report beside the
input document when knitting completes successfully.
}
\value{Invisibly returns \code{NULL}.}
