enable <- function(location = NULL) {
  if (!isTRUE(getOption("knitr.in.progress"))) {
    stop("Call enable() while knitting the main document.", call. = FALSE)
  }

  hooks <- knitr::knit_hooks
  previous <- hooks$get(c("evaluate", "chunk", "document", "after.knit"))
  if (isTRUE(attr(previous$evaluate, "chunktiming.active"))) {
    return(invisible(NULL))
  }
  if (isTRUE(knitr::opts_knit$get("child"))) {
    stop("Enable chunk timing in the parent document.", call. = FALSE)
  }

  info_path <- Sys.getenv("QUARTO_EXECUTE_INFO")
  info <- if (file.exists(info_path)) {
    jsonlite::fromJSON(info_path, simplifyVector = FALSE)
  }
  if (is.null(location)) {
    location <- info$format$metadata[["timing-location"]]
  }
  if (is.null(location)) {
    location <- "inline"
  }
  if (!is.character(location) || length(location) != 1L ||
      !location %in% c("inline", "log", "file")) {
    stop("Choose 'inline', 'log', or 'file' for the timing location.", call. = FALSE)
  }

  document <- info[["document-path"]]
  if (is.null(document)) {
    document <- knitr::current_input(dir = TRUE)
  }
  format <- info$format$identifier[["target-format"]]
  if (is.null(format)) {
    format <- knitr::opts_knit$get("rmarkdown.pandoc.to")
  }
  if (is.null(format)) {
    format <- "markdown"
  }
  if (location == "file" && is.null(document)) {
    stop("File timing requires a document with an input path.", call. = FALSE)
  }

  pending <- new.env(parent = emptyenv())
  records <- list()
  html_inline <- location == "inline" &&
    knitr::is_html_output(excludes = c("markdown", "gfm", "epub", "epub2"))

  evaluate_hook <- function(...) {
    options <- knitr::opts_current$get()
    label <- options$label
    if (!identical(options$engine, "R") || is.null(label) || isFALSE(options$timing)) {
      return(previous$evaluate(...))
    }

    started <- proc.time()[["elapsed"]]
    result <- previous$evaluate(...)
    seconds <- proc.time()[["elapsed"]] - started

    if (location == "inline") {
      pending[[label]] <- seconds
    } else if (location == "log") {
      source_name <- if (is.null(document)) "<text>" else basename(document)
      cat(sprintf("[chunk-timing] %s [%s] %s %.3f s\n",
                  source_name, format, label, seconds), file = stderr())
    } else {
      records[[length(records) + 1L]] <<- list(
        document = document, format = format, label = label, seconds = seconds
      )
    }
    result
  }
  attr(evaluate_hook, "chunktiming.active") <- TRUE

  chunk_hook <- function(x, options) {
    output <- previous$chunk(x, options)
    seconds <- pending[[options$label]]
    if (is.null(seconds)) {
      return(output)
    }
    rm(list = options$label, envir = pending)
    if (!isTRUE(options$include) || isFALSE(options$output) ||
        isTRUE(options$include.hidden)) {
      return(output)
    }

    marker <- c("::: {.quarto-chunk-timing}",
                sprintf("Elapsed time: %.3f s", seconds), ":::")
    paste0(output, "\n\n", paste0(options$indent, marker, collapse = "\n"), "\n\n")
  }

  document_hook <- function(x) {
    output <- previous$document(x)
    if (location == "file" && !isTRUE(knitr::opts_knit$get("child"))) {
      write_report(document, format, records)
    }

    # Chunk caches may contain an inline marker from an earlier render.
    marker <- paste0("(?m)^([ \\t]*)::: \\{\\.quarto-chunk-timing\\}\\n",
                     "\\1(Elapsed time: [0-9]+\\.[0-9]{3} s)\\n\\1:::[ \\t]*(?=\\n|$)")
    replacement <- if (location == "inline") "\\1\\2" else ""
    if (html_inline && any(grepl(marker, output, perl = TRUE))) {
      knitr::knit_meta_add(list(htmltools::htmlDependency(
        name = "chunktiming", version = utils::packageVersion("chunktiming"),
        src = c(file = "assets"), package = "chunktiming", stylesheet = "chunktiming.css"
      )))
      replacement <- "\\1[\\2]{.chunktiming-note}"
      if (identical(info$format$identifier[["base-format"]], "html")) {
        replacement <- paste("\\1::: {.aside}", replacement, "\\1:::", sep = "\n")
      }
    }
    gsub(marker, replacement, output, perl = TRUE)
  }

  after_knit <- function() {
    if (!isTRUE(knitr::opts_knit$get("child"))) {
      for (name in names(installed)) {
        if (identical(hooks$get(name), installed[[name]])) {
          hooks$set(previous[name])
        }
      }
    }
    if (is.function(previous$after.knit)) {
      previous$after.knit()
    }
  }

  installed <- list(evaluate = evaluate_hook, document = document_hook, after.knit = after_knit)
  if (location == "inline") {
    installed$chunk <- chunk_hook
  }
  hooks$set(installed)
  invisible(NULL)
}

write_report <- function(document, format, records) {
  format_suffix <- gsub("[^[:alnum:]_.+-]", "_", format)
  report <- paste0(tools::file_path_sans_ext(document), ".", format_suffix,
                   ".chunk-timing.jsonl")
  temporary <- tempfile(".chunk-timing-", tmpdir = dirname(report))
  on.exit(unlink(temporary), add = TRUE)
  lines <- vapply(records, function(record) {
    as.character(jsonlite::toJSON(record, auto_unbox = TRUE, digits = NA))
  }, character(1))
  writeLines(enc2utf8(lines), temporary, useBytes = TRUE)
  if (!file.rename(temporary, report)) {
    stop("Could not replace chunk timing report: ", report, call. = FALSE)
  }
}
