# chunktiming

```{=html}
<div class="timing-hero">
  <div class="timing-hero-copy">
    <h2>Find the slow chunks in your render.</h2>
    <p>Measure how long each R chunk takes in Quarto and R Markdown. Put the timings next to your results, in the terminal, or in a file you can analyse.</p>
    <div class="timing-hero-links">
      <a class="btn btn-primary" href="articles/chunktiming.html">Get started</a>
      <a class="btn btn-outline-secondary" href="reference/enable.html">Function reference</a>
    </div>
  </div>
  <figure class="timing-preview">
    <figcaption>Example Quarto output</figcaption>
    <div class="timing-preview-row">
      <div class="timing-preview-chunk">
        <pre><code>Sys.sleep(0.1)
sum(1:10)</code></pre>
        <samp>[1] 55</samp>
      </div>
      <span class="timing-preview-note"><i class="fa-regular fa-clock" aria-hidden="true"></i>Elapsed time: 0.108 s</span>
    </div>
  </figure>
</div>
```

## Install and enable timing

```r
pak::pkg_install("numbats/chunktime")
```

Add this hidden setup chunk before the computations you want to measure in your Quarto document.

````markdown
```{r}
#| include: false
#| cache: false
chunktiming::enable()
```
````

Run `quarto render`. Set `#| timing: false` in any chunk you want to omit from the timing report.

## Choose where timings appear

```{=html}
<div class="timing-modes">
  <section>
    <h3><code>inline</code></h3>
    <p>See the duration beside each visible chunk in Quarto HTML. On narrow screens it appears below the chunk.</p>
  </section>
  <section>
    <h3><code>log</code></h3>
    <p>Watch timings in the render terminal as chunks finish, including chunks with hidden output.</p>
  </section>
  <section>
    <h3><code>file</code></h3>
    <p>Write a JSON Lines report beside the source document for later analysis.</p>
  </section>
</div>
```

Set `timing-location` in Quarto YAML or pass the mode directly, as in `chunktiming::enable("log")`. The default is `inline`.
