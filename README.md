# chunktiming

An R package that measures the elapsed wall time of R chunks executed by knitr.

Read the [documentation](https://numbats.github.io/chunktime/) for a live timing example and a walkthrough of the knitr hooks.

## Install

Run `pak::pkg_install("numbats/chunktime")` in R. The package uses `knitr`, `jsonlite`, and `htmltools`. Render `example.qmd` from the package checkout with `quarto render example.qmd` to try it.

## Use in a document

Put this setup chunk before any chunks you want to measure.

````markdown
```{r}
#| label: timing-setup
#| include: false
#| cache: false
chunktiming::enable()
```
````

Render with `quarto render`. Put `#| timing: false` at the top of any R chunk you want to omit from timing reports. In an R Markdown document, use `timing = FALSE` in the chunk header.

For project-wide activation, put `knitr::knit_hooks$set(before.knit = chunktiming::enable)` in the project’s `.Rprofile`. If you already have a `before.knit` hook, add `chunktiming::enable()` to it.

## Reporting modes

Set `timing-location` in your Quarto document or project YAML. You can also pass a mode directly, for example `chunktiming::enable("log")`, which works in Quarto and R Markdown.

| `timing-location` | Where timings appear |
| --- | --- |
| `inline` (default) | Quarto HTML shows a right accent bar and a clock badge centred beside each timed chunk. The badge flows below the chunk on small screens. Other formats show timing below the chunk. |
| `log` | In the terminal as chunks finish, including hidden chunks. Use a regular render without `--quiet` to see this output. |
| `file` | In a JSON Lines file beside the source, including hidden chunks. Rendering `example.qmd` to HTML writes `example.html.chunk-timing.jsonl`. Each line contains `document`, `format`, `label`, and `seconds`. |

The timer includes time spent waiting, such as `Sys.sleep()`. Log and file modes report fresh evaluations only. Cached chunks can retain their original duration in inline mode. Frozen output retains the notes present when it was generated. Refresh execution to apply a new reporting mode to frozen output.

A render that runs knitr in file mode replaces the report after knitting completes, even if there are zero fresh timings. An aborted knit or a render that skips knitr entirely leaves any existing report in place.

## Build the documentation site

Run `pkgdown::build_site()` from the package checkout to build the site locally. Open `docs/index.html` to browse it.

The **Publish pkgdown site** workflow builds and deploys the documentation to GitHub Pages after pushes to `main`.
