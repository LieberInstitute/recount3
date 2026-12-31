
<!-- README.md is generated from README.Rmd. Please edit that file -->

# recount3 <img src="man/figures/logo.png" align="right" width="200px" >

<!-- badges: start -->

[![Lifecycle:
stable](https://img.shields.io/badge/lifecycle-stable-brightgreen.svg)](https://lifecycle.r-lib.org/articles/stages.html#stable)
[![Bioc release
status](http://www.bioconductor.org/shields/build/release/bioc/recount3.svg)](https://bioconductor.org/checkResults/release/bioc-LATEST/recount3)
[![Bioc devel
status](http://www.bioconductor.org/shields/build/devel/bioc/recount3.svg)](https://bioconductor.org/checkResults/devel/bioc-LATEST/recount3)
[![R-universe
checks](https://bioc.r-universe.dev/recount3/badges/checks)](https://bioc.r-universe.dev/recount3)
[![Bioc downloads
rank](https://bioconductor.org/shields/downloads/release/recount3.svg)](http://bioconductor.org/packages/stats/bioc/recount3/)
[![Bioc
support](https://bioconductor.org/shields/posts/recount3.svg)](https://support.bioconductor.org/tag/recount3)
[![Bioc
history](https://bioconductor.org/shields/years-in-bioc/recount3.svg)](https://bioconductor.org/packages/release/bioc/html/recount3.html#since)
[![Bioc last
commit](https://bioconductor.org/shields/lastcommit/devel/bioc/recount3.svg)](http://bioconductor.org/checkResults/devel/bioc-LATEST/recount3/)
[![Bioc
dependencies](https://bioconductor.org/shields/dependencies/release/recount3.svg)](https://bioconductor.org/packages/release/bioc/html/recount3.html#since)
[![Codecov test
coverage](https://codecov.io/gh/LieberInstitute/recount3/branch/devel/graph/badge.svg)](https://codecov.io/gh/LieberInstitute/recount3?branch=devel)
[![R build
status](https://github.com/LieberInstitute/recount3/actions/workflows/check-bioc.yml/badge.svg)](https://github.com/LieberInstitute/recount3/actions/workflows/check-bioc.yml)
[![r-universe](https://github.com/LieberInstitute/recount3/actions/workflows/r-universe.yml/badge.svg)](https://github.com/LieberInstitute/recount3/actions/workflows/r-universe.yml)
[![GitHub
issues](https://img.shields.io/github/issues/LieberInstitute/recount3)](https://github.com/LieberInstitute/recount3/issues)
[![GitHub
pulls](https://img.shields.io/github/issues-pr/LieberInstitute/recount3)](https://github.com/LieberInstitute/recount3/pulls)
<!-- badges: end -->

The *[recount3](https://bioconductor.org/packages/3.24/recount3)*
R/Bioconductor package is part of the `recount3` project and is the
latest iteration of the `ReCount` family of projects that provide access
to uniformly-processed RNA sequencing datasets. The **main documentation
website** for all the `recount3`-related projects is available at
[**recount.bio**](https://LieberInstitute.github.io/recount3-docs).
Please check that website for more information about how this
R/Bioconductor package and other tools are related to each other.

## Documentation

For more information about
*[recount3](https://bioconductor.org/packages/3.24/recount3)* check the
vignettes [through
Bioconductor](http://bioconductor.org/packages/recount3) or at the
[documentation website](http://lieberinstitute.github.io/recount3). The
vignettes are:

- [quick start
  guide](https://research.libd.org/recount3/articles/recount3-quickstart.html):
  how to find a project and create a RSE object with its data,
- [recount3
  counts](https://research.libd.org/recount3/articles/recount3-counts.html):
  what the `raw_counts` are and how to transform them,
- [recount3 for GTEx
  data](https://research.libd.org/recount3/articles/recount3-gtex.html),
- [recount3 for TCGA
  data](https://research.libd.org/recount3/articles/recount3-tcga.html),
  and
- [recount3 advanced
  guide](https://research.libd.org/recount3/articles/recount3-advanced.html):
  other annotations, exon and exon-exon junction counts, BigWig files,
  the cache, and your own mirror.

## Installation instructions

Get the latest stable `R` release from
[CRAN](http://cran.r-project.org/). Then install
*[recount3](https://bioconductor.org/packages/3.24/recount3)* from
[Bioconductor](http://bioconductor.org/) using the following code:

``` r
if (!requireNamespace("BiocManager", quietly = TRUE)) {
    install.packages("BiocManager")
}

BiocManager::install("recount3")
```

## Citation

Below is the citation output from using `citation('recount3')` in R.
Please run this yourself to check for any updates on how to cite
**recount3**.

``` r
print(citation("recount3"), bibtex = TRUE)
#> To cite package 'recount3' in publications use:
#> 
#>   Collado-Torres L (2026). _Explore and download data from the recount3
#>   project_. doi:10.18129/B9.bioc.recount3
#>   <https://doi.org/10.18129/B9.bioc.recount3>.
#>   https://github.com/LieberInstitute/recount3 - R package version
#>   1.25.28, <http://www.bioconductor.org/packages/recount3>.
#> 
#> A BibTeX entry for LaTeX users is
#> 
#>   @Manual{,
#>     title = {Explore and download data from the recount3 project},
#>     author = {Leonardo Collado-Torres},
#>     year = {2026},
#>     url = {http://www.bioconductor.org/packages/recount3},
#>     note = {https://github.com/LieberInstitute/recount3 - R package version 1.25.28},
#>     doi = {10.18129/B9.bioc.recount3},
#>   }
#> 
#>   Wilks C, Zheng SC, Chen FY, Charles R, Solomon B, Ling JP, Imada EL,
#>   Zhang D, Joseph L, Leek JT, Jaffe AE, Nellore A, Collado-Torres L,
#>   Hansen KD, Langmead B (2021). "recount3: summaries and queries for
#>   large-scale RNA-seq expression and splicing." _Genome Biol_.
#>   doi:10.1186/s13059-021-02533-6
#>   <https://doi.org/10.1186/s13059-021-02533-6>.
#>   <https://doi.org/10.1186/s13059-021-02533-6>.
#> 
#> A BibTeX entry for LaTeX users is
#> 
#>   @Article{,
#>     title = {recount3: summaries and queries for large-scale RNA-seq expression and splicing},
#>     author = {Christopher Wilks and Shijie C. Zheng and Feng Yong Chen and Rone Charles and Brad Solomon and Jonathan P. Ling and Eddie Luidy Imada and David Zhang and Lance Joseph and Jeffrey T. Leek and Andrew E. Jaffe and Abhinav Nellore and Leonardo Collado-Torres and Kasper D. Hansen and Ben Langmead},
#>     year = {2021},
#>     journal = {Genome Biol},
#>     doi = {10.1186/s13059-021-02533-6},
#>     url = {https://doi.org/10.1186/s13059-021-02533-6},
#>   }
#> 
#>   Collado-Torres L (2026).
#>   "LieberInstitute/fix_counts_recount3_issue_62: recount3 issue 62 fix
#>   + new counts (human GENCODE v50 + RefSeq R202611 + mouse M25)."
#>   doi:10.5281/zenodo.25820933
#>   <https://doi.org/10.5281/zenodo.25820933>.
#>   <https://doi.org/10.5281/zenodo.25820933>.
#> 
#> A BibTeX entry for LaTeX users is
#> 
#>   @Misc{,
#>     title = {LieberInstitute/fix_counts_recount3_issue_62: recount3 issue 62 fix + new counts (human GENCODE v50 + RefSeq R202611 + mouse M25)},
#>     author = {Leonardo Collado-Torres},
#>     year = {2026},
#>     publisher = {Zenodo},
#>     doi = {10.5281/zenodo.25820933},
#>     url = {https://doi.org/10.5281/zenodo.25820933},
#>   }
```

Please note that
*[recount3](https://bioconductor.org/packages/3.24/recount3)* was only
made possible thanks to many other R and bioinformatics software
authors, which are cited either in the vignettes and/or the paper(s)
describing this package.

## Code of Conduct

Please note that the recount3 project is released with a [Contributor
Code of Conduct](https://bioconductor.org/about/code-of-conduct/). By
contributing to this project, you agree to abide by its terms.

## Development tools

- Continuous code testing is possible thanks to [GitHub
  actions](https://www.tidyverse.org/blog/2020/04/usethis-1-6-0/)
  through *[usethis](https://CRAN.R-project.org/package=usethis)*,
  *[remotes](https://CRAN.R-project.org/package=remotes)*,
  *[sysreqs](https://github.com/r-hub/sysreqs)* and
  *[rcmdcheck](https://CRAN.R-project.org/package=rcmdcheck)* customized
  to use [Bioconductor’s docker
  containers](https://www.bioconductor.org/help/docker/) and
  *[BiocCheck](https://bioconductor.org/packages/3.24/BiocCheck)*.
- Code coverage assessment is possible thanks to
  [codecov](https://codecov.io/gh) and
  *[covr](https://CRAN.R-project.org/package=covr)*.
- The [documentation website](http://lieberinstitute.github.io/recount3)
  is automatically updated thanks to
  *[pkgdown](https://CRAN.R-project.org/package=pkgdown)*.
- The code is styled automatically thanks to
  *[styler](https://CRAN.R-project.org/package=styler)*.
- The documentation is formatted thanks to
  *[devtools](https://CRAN.R-project.org/package=devtools)* and
  *[roxygen2](https://CRAN.R-project.org/package=roxygen2)*.

For more details, check the `dev` directory.

## Project history

To clarify the relationship between the R/Bioconductor packages and the
phases of `ReCount` please check the table below:

| Year | Phase | Main references | R/Bioconductor |
|----|----|----|----|
| 2011 | [`ReCount`](http://bowtie-bio.sourceforge.net/recount/) | DOI: [10.1186/1471-2105-12-449](https://doi.org/10.1186/1471-2105-12-449) | none |
| 2017 | [`recount2`](https://jhubiostatistics.shinyapps.io/recount/) | DOI: [10.1038/nbt.3838](https://doi.org/10.1038/nbt.3838) [10.12688/f1000research.12223.1](https://doi.org/10.12688/f1000research.12223.1) | *[recount](https://bioconductor.org/packages/3.24/recount)* |
| 2021 | [`recount3`](https://LieberInstitute.github.io/recount3-docs) | DOI: [10.1186/s13059-021-02533-6](https://doi.org/10.1186/s13059-021-02533-6) | *[recount3](https://bioconductor.org/packages/3.24/recount3)* |

## Teams involved

The `ReCount` family involves the following teams:

- [Ben Langmead’s lab at JHU Computer
  Science](http://www.langmead-lab.org/)
- [Kasper Daniel Hansen’s lab at JHBSPH Biostatistics
  Department](https://www.hansenlab.org/)
- [Leonardo Collado-Torres](http://lcolladotor.github.io/) and
  [Andrew E. Jaffe](http://aejaffe.com/) from
  [LIBD](https://www.libd.org/)
- [Abhinav Nellore](https://github.com/nellore)
- [Jeff Leek’s lab at JHBSPH Biostatistics
  Deparment](http://jtleek.com/)
- Data hosted by the [Registry of Open Data on
  AWS](https://registry.opendata.aws/recount/) and [SciServer from IDIES
  at JHU](https://www.sciserver.org/). The default `recount3_url` uses
  the [duffel](https://github.com/nellore/digitalocean-duffel)
  permalinks, which redirect to the files on AWS since January 2023.

|  |  |  |  |
|----|----|----|----|
| <a href="https://www.langmead-lab.org/"><img src="https://raw.githubusercontent.com/LieberInstitute/recount3-docs/master/logos/hopkins.png" width="250px"></a> | <a href="https://www.libd.org/"><img src="http://lcolladotor.github.io/img/LIBD_logo.jpg" width="250px"></a> | <a href="https://www.sciserver.org/"><img src="https://skyserver.sdss.org/dr14/en/images/sciserver_logo_inverted_vertical.png" width="250px"></a> | <a href="https://registry.opendata.aws/recount/"><img src="https://assets.opendata.aws/img/AWS-Logo_White-Color_300x180.png" width="250px"></a> |

## Where our visitors come from

The number of engaged visits to the `recount3` websites ([rna.recount.bio](https://rna.recount.bio/), its documentation, the [study explorer](https://jhubiostatistics.shinyapps.io/recount3-study-explorer/), and this website) by country over the last 12 months, from Google Analytics. Engaged visits last longer than 10 seconds or view more than one page, which leaves out most visits from bots. We started collecting this information in December 2026. You can also open the [full report](https://datastudio.google.com/reporting/b3b9b74d-96d9-4ab2-ad39-6a0e99265664).

<div class="ga-map" data-external="1" data-src="https://datastudio.google.com/embed/reporting/b3b9b74d-96d9-4ab2-ad39-6a0e99265664/page/U2eFG" data-title="Visitors to the recount3 websites by country" data-canvas="1000x449" data-parts="map:15,30,552,405;table:567,30,400,405"></div>
<script>
/* Show a Data Studio map report so it can be read on any screen.
   Each <div class="ga-map"> names the report (data-src), its canvas size in
   pixels (data-canvas="1000x449") and where its parts sit on that canvas
   (data-parts="map:x,y,w,h;table:x,y,w,h"). Wide screens show the whole
   report. Narrow screens show the report at full size, cropped into its parts
   stacked one above the other, each scaled to the screen width. If the report
   layout changes in Data Studio, update data-canvas and data-parts. */
(function () {
  if (window.gaMapInit) return;
  window.gaMapInit = true;
  var NARROW = 760;
  var SANDBOX = "allow-storage-access-by-user-activation allow-scripts allow-same-origin allow-popups allow-popups-to-escape-sandbox";
  function nums(s) { return s.split(/[x,]/).map(Number); }
  function frame(el, title) {
    var f = document.createElement("iframe");
    f.src = el.getAttribute("data-src");
    f.title = title;
    f.loading = "lazy";
    f.setAttribute("frameborder", "0");
    f.setAttribute("allowfullscreen", "");
    f.setAttribute("sandbox", SANDBOX);
    f.style.border = "0";
    return f;
  }
  function fit(el) {
    var fs = el.querySelectorAll("iframe[data-w]");
    for (var i = 0; i < fs.length; i++) {
      var f = fs[i], s = f.parentNode.clientWidth / Number(f.getAttribute("data-w"));
      f.style.transform = "scale(" + s + ") translate(" + -f.getAttribute("data-x") + "px, " + -f.getAttribute("data-y") + "px)";
    }
  }
  function draw(el) {
    var width = el.clientWidth;
    if (!width) return;
    var mode = width < NARROW ? "narrow" : "wide";
    var canvas = nums(el.getAttribute("data-canvas"));
    var title = el.getAttribute("data-title") || "Visitors by country";
    if (el.getAttribute("data-mode") !== mode) {
      el.setAttribute("data-mode", mode);
      el.textContent = "";
      if (mode === "wide") {
        var f = frame(el, title);
        f.style.display = "block";
        f.style.width = "100%";
        f.style.aspectRatio = canvas[0] + " / " + canvas[1];
        el.appendChild(f);
      } else {
        var parts = el.getAttribute("data-parts").split(";");
        for (var i = 0; i < parts.length; i++) {
          var name = parts[i].split(":")[0], p = nums(parts[i].split(":")[1]);
          var box = document.createElement("div");
          box.style.cssText = "position:relative;width:100%;overflow:hidden;aspect-ratio:" + p[2] + " / " + p[3] + (i ? ";margin-top:1.25rem" : "");
          var g = frame(el, title + " (" + name + ")");
          g.style.cssText += ";position:absolute;top:0;left:0;transform-origin:0 0;width:" + canvas[0] + "px;height:" + canvas[1] + "px";
          g.setAttribute("data-x", p[0]);
          g.setAttribute("data-y", p[1]);
          g.setAttribute("data-w", p[2]);
          box.appendChild(g);
          el.appendChild(box);
        }
      }
    }
    if (mode === "narrow") fit(el);
  }
  function init() {
    var els = document.querySelectorAll(".ga-map[data-src]");
    for (var i = 0; i < els.length; i++) {
      (function (el) {
        draw(el);
        if (window.ResizeObserver) new ResizeObserver(function () { draw(el); }).observe(el);
      })(els[i]);
    }
  }
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", init); else init();
})();
</script>
