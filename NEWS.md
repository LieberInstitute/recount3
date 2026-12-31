# recount3 1.24.27

BUG FIXES

* Updated the test of `project_homes()` for the IDIES copy of recount3, which
will also have the projects that were added after the original release.

# recount3 1.24.26

NEW FEATURES

* The "recount3 counts guide" vignette and the documentation of `create_rse()`,
`transform_counts()`, `compute_read_counts()`, and `compute_scale_factors()` now
explain why the total of the raw counts of a sample can be larger than its total
coverage: the same bases count for each of the genes that overlap. This was part
of the report by @matthewhirschey at
<https://github.com/LieberInstitute/recount3/issues/62>.

# recount3 1.24.25

NEW FEATURES

* `citation("recount3")` and the vignettes now include the DOI of the repository
with the code and checks of the files corrected in December 2026, and of the
annotations added then: <https://doi.org/10.5281/zenodo.25820933>. This DOI is
for all the versions of the repository.

# recount3 1.24.24

BUG FIXES

* Updated the tests of `available_projects()` for the IDIES copy of recount3,
which has the corrected files since 2026-12-30.

# recount3 1.24.23

NEW FEATURES

* `annotation_options()` has 3 new annotations, with gene and exon counts for
all the samples with BigWig files: `"gencode_v50"` (GENCODE v50) and
`"refseq_r202611"` (RefSeq `RS_2026_11`) for human, and `"gencode_v25"`
(GENCODE M25) for mouse. The default annotations are the same as before. See
<https://rna.recount.bio/docs/whats-new.html>.
* `create_rse()` and `create_rse_manual()` now drop, with a warning, the
samples that don't have counts for the annotation you asked for, instead of
stopping with an error. This happens with the new annotations in
`ANSWER_ALS_V5`, where 665 samples don't have BigWig files. If no sample has
counts, the error suggests using another annotation.

BUG FIXES

* `file_retrieve()`, and thus `create_rse()` and related functions, now
downloads again the files in your cache that have changed on the recount3
servers. Previously, you kept using the old version of a file that was
corrected, unless you removed it with `recount3_cache_rm()`.
* `create_rse()` and `create_rse_manual()` no longer warn about the 1,843 mouse
projects with wrong gene and exon counts reported by @matthewhirschey at
<https://github.com/LieberInstitute/recount3/issues/62>, since their files have
been corrected. While fixing them we checked the files of all the human and
mouse projects, and corrected the others that had errors, including the exon
counts of 805 human projects. See
<https://rna.recount.bio/docs/whats-new.html> for the list.
* `read_metadata()` now keeps the samples that are missing from the
`recount_pred` file of their project, with `NA` in the `recount_pred` columns.
Previously, `create_rse()` dropped them without a message. This affected 1,754
samples of 59 human projects. The projects without any sample in this file were
not affected.

# recount3 1.24.22

BUG FIXES

* `read_metadata()`, and thus `create_rse()` and related functions, now always
uses the name `recount_qc.intron_sum_%`. The `recount_qc` metadata files of
10,088 mouse projects had a typo in this column name (`Iintron_sum_%`), so it
was `recount_qc.iintron_sum_%` for them, unlike for the human projects and the
28 other mouse projects. The values were right. If your code uses
`recount_qc.iintron_sum_%`, change it to `recount_qc.intron_sum_%`.

# recount3 1.24.21

BUG FIXES

* The "recount3 advanced guide" vignette no longer reads a BigWig file with
`rtracklayer::import.bw()` when it's built on Windows, where `rtracklayer`
doesn't support BigWig files and failed with "UCSC library operation
failed". This is how the `derfinder` vignettes handle it. The vignette
explains this, and how to use the BigWig files on Windows.

# recount3 1.24.20

DOCUMENTATION

* All the vignettes now load the recount3 Google tag (GTM-KKHG2J3Q, which
sends the data to the recount3 GA4 property), like the pkgdown website
already did, so the visits to the vignettes at the Bioconductor website are
also counted. The tag is in `vignettes/google-analytics.html`, and it's not
loaded when you open a vignette from your computer. The pkgdown website keeps
using the tag from `_pkgdown.yml`, so its pages load it only once.
* The quick start guide now shows the map of the visitors to the recount3
websites by country, like the README.
* Replaced the figure cross-references in the quick start and counts guides,
which the pkgdown website showed as `@ref(fig:...)` text.
* Updated the version in the README citation, which was 1.25.15.
* The quick start guide now uses the same pandoc citations as the other
vignettes, with the R package citations from `knitr::write_bib()`, instead of
`knitcitations`. The Windows GitHub Actions build failed with "reached
elapsed time limit" while `knitcitations::bibliography()` printed the
references, because `RefManageR:::cleanupLatex()` sets a 0.5 second elapsed
time limit that can still be active after the call that needed it.
`knitcitations` and `RefManageR` are no longer suggested.

# recount3 1.24.19

DOCUMENTATION

* Split the quick start guide into shorter guides, as discussed at
<https://github.com/LieberInstitute/recount3/issues/45>. The quick start guide
now focuses on finding a project, creating a RSE object, and exploring its
sample metadata, and it lists all the guides. The new "recount3 counts"
vignette explains what the `raw_counts` are, and how to transform them into
read counts with `compute_read_counts()`, scaled counts with
`transform_counts()`, and RPKM or TPM values, which users frequently ask
about. The new "recount3 advanced guide" vignette has the sections on the
annotations, the exon and exon-exon junction counts, the BigWig files, the
local cache, and using your own mirror from the quick start guide, plus how
to read a region of a BigWig file with `rtracklayer::import.bw()` and how
`create_rse()` works step by step. The website lists the guides in that
order, and the README links to all of them.

# recount3 1.24.18

DOCUMENTATION

* Added two vignettes: "recount3 for GTEx data" and "recount3 for TCGA
data". They explain how the GTEx and TCGA projects are organized in
`recount3`, which metadata they have, and how to choose samples with the
`samples` argument of `create_rse()`. The GTEx guide shows how to choose
samples in the GTEx analysis freeze and how to combine GTEx and TCGA samples.
The TCGA guide explains the TCGA barcodes and how to match the samples to
the current GDC data with `expand_tcga_gdc()`. Both use small projects
(GTEx `KIDNEY`, TCGA `KICH` and `CHOL`) so that they are quick to build.
The quick start guide and the README link to them. See
<https://github.com/LieberInstitute/recount3/issues/46>. They are also a
first step towards splitting the documentation into shorter guides, as
discussed at <https://github.com/LieberInstitute/recount3/issues/45>.

# recount3 1.24.17

NEW FEATURES

* Added `expand_tcga_gdc()` to add the current NCI Genomic Data Commons (GDC)
information to the `colData()` of TCGA RSE objects, using the GDC API. The
GDC file UUIDs that `recount3` uses as `external_id` for TCGA samples, and
that are in `tcga.gdc_file_id`, are from the files at the GDC in 2019, which
are no longer available. The current GDC RNA-seq files have different UUIDs,
and some GDC fields have been renamed, such as `demographic.gender`, now
`demographic.sex_at_birth`. `expand_tcga_gdc()` matches the samples by their
TCGA barcodes instead: the aliquot barcode for the current GDC
`STAR - Counts` files and the patient barcode for the GDC cases. It adds the
`gdc_current.file_id` and `gdc_current.case_id` columns, plus the GDC case
fields you choose, such as clinical data, and stores the GDC data release
in `metadata(rse)$gdc_current`. For `diagnoses.*` fields, it uses the
primary diagnosis of each case. It only uses `httr` and `jsonlite`, which
`recount3` already depended on. The quick start vignette now has a short
section about it. Related to
<https://github.com/LieberInstitute/recount3/issues/46>.

# recount3 1.24.16

NEW FEATURES

* `create_rse()` and `create_rse_manual()` have a new `samples` argument for
making an RSE object with only some of the samples of a project. Give it the
`external_id` of the samples you want, which you can find with
`available_samples()`. Only those samples are read from the counts files, in
the order you give them, which uses less memory and time for projects with
thousands of samples. The full counts files of the project are still
downloaded and cached. The samples are listed in `metadata(rse)$samples`.
Requested by @schelhorn at
<https://github.com/LieberInstitute/recount3/issues/11>.

# recount3 1.24.15

BUG FIXES

* Restored the import of `SummarizedExperiment::metadata<-()`, which
`roxygen2` 8 dropped from the `NAMESPACE` because it ignores unindented
continuation lines of a multi-line `@importFrom` tag. Each of those tags is now
written on its own line. `create_rse_manual()` kept working because
`SummarizedExperiment` is in `Depends`, but the import should not rely on that.

# recount3 1.24.14

SIGNIFICANT USER-VISIBLE CHANGES

* Added Nicholas J. Eagles (@Nick-Eagles) as a contributor (`ctb`). Nick
helps maintain `recount3`.

# recount3 1.24.13

SIGNIFICANT USER-VISIBLE CHANGES

* `create_rse()` and `create_rse_manual()` now warn when the gene or exon
counts of a project are known to be wrong. The gene and exon count files of
1,843 mouse SRA projects from the original `recount3` release have wrong
values for many genes, while their BigWig files and the `recount_qc` sample
metadata are correct. For each sample, the counts are correct for the first
chromosomes in alphabetical order (like `chr1` and `chr10` to `chr14`), but
starting at some point, many counts don't match the BigWig files, which can
make the counts several times larger than the sample's coverage. All the
affected projects have IDs ending in 3 or 5, such as `SRP170963`. We checked
the human and mouse projects by comparing the chrM gene counts of their first
and last samples to their BigWig files, and no human projects were affected.
The list of affected projects is in
`system.file("extdata", "wrong_counts_projects.csv", package = "recount3")`
and was made with the scripts in the `data-raw/wrong_counts_projects`
directory of the `recount3` GitHub repository, which also has the results of
the check for every project. Reported by @matthewhirschey at
<https://github.com/LieberInstitute/recount3/issues/62>.
* This version has the same code and documentation as recount3 1.25.16.

# recount3 1.24.12

NEW FEATURES

* With your own `recount3_url`, such as a local directory with the output of
Monorail, `recount3` now works with organisms and annotations that it doesn't
provide, like zebrafish. The organism is the name of its directory at
`recount3_url`. The annotations are listed in a new
`<organism>/annotation_index` tab-delimited file with the columns
`annotation` and `annotation_ext` (and optionally `source`, `version`,
`genome`, and `documentation`), or for a local directory, found from the
gene annotation GTF files. See the _Custom organisms and annotations_ section
of `?annotation_options` for the details. For the `recount3` servers, the
errors still list the organisms and annotations that are available, now with
`cli` messages instead of `match.arg()` errors. Resolves
<https://github.com/LieberInstitute/recount3/issues/16>.
* `annotation_options()` and `annotation_ext()` have a new `recount3_url`
argument, which is the last argument so it doesn't change existing code.
* This version has the same code and documentation as recount3 1.25.15.

# recount3 1.24.11

SIGNIFICANT USER-VISIBLE CHANGES

* When a `recount3` server is not available, the error now describes the
`recount3` servers accurately. Since January 2023, the default `recount3_url`
<http://duffel.rail.bio/recount3> redirects all the `recount3` files to AWS
(<https://github.com/nellore/digitalocean-duffel/commit/6004428e>), so when
duffel is not available, the error suggests using AWS directly or the IDIES
mirror at <https://data.idies.jhu.edu/recount3/data>, which only has the data
from the original `recount3` release for human and mouse. When AWS is not
available, it suggests IDIES instead of duffel.
* duffel returns a 404 error when a file is not available on AWS. So
`project_homes()` now treats a missing `homes_index` file at duffel or AWS,
which always have these files, as a server that is not available instead of
an invalid `recount3_url`. Related to
<https://github.com/LieberInstitute/recount3/issues/59>.

DOCUMENTATION

* The documentation of `recount3_url`, the vignette, and the README now explain
that duffel redirects to AWS, instead of describing duffel as a load balancer
between AWS and IDIES.
* This version has the same code and documentation as recount3 1.25.14.

# recount3 1.24.10

SIGNIFICANT USER-VISIBLE CHANGES

* When a `recount3` server is not available, such as when it returns a 503
error, `project_homes()` (and thus `available_projects()`, `create_rse()`, and
other functions) and `file_retrieve()` now say so, instead of saying that
`recount3_url` is not valid or that a file does not exist. The error suggests
trying again later or using another `recount3` server with
`options(recount3_url = ...)`. Missing files and invalid URLs give the same
messages as before. Related to
<https://github.com/LieberInstitute/recount3/issues/59>.
* When a `recount3` server is not available, `file_retrieve()` now uses the
cached copy of a file if you downloaded it before, so you can keep working
with the files you already have.
* This version has the same code and documentation as recount3 1.25.13.

# recount3 1.24.9

BUG FIXES

* `create_rse()` and `create_rse_manual()` with `type = "jxn"` no longer fail
with the error `'NA' indices are not (yet?) supported for sparse Matrices`
for projects where some samples have no exon-exon junction reads, such as
SRP187599. These samples are not in the exon-exon junction files, so they now
get counts of 0, and a message lists them. Resolves
<https://github.com/LieberInstitute/recount3/issues/34>.
* This version has the same code and documentation as recount3 1.25.12.

# recount3 1.24.8

DOCUMENTATION

* The vignette now explains that `recount::getRPKM()` and `recount::getTPM()`
need the `counts` assay from `transform_counts()` and the `bp_length` column
of `rowData()`, which older `recount3` versions (before 1.3.3) named `score`.
It also shows how to compute TPMs. Related to
<https://github.com/LieberInstitute/recount3/issues/30>.
* This version has the same code and documentation as recount3 1.25.11.

# recount3 1.24.7

SIGNIFICANT USER-VISIBLE CHANGES

* The recount3 test files at <http://snaptron.cs.jhu.edu/data/temp/recount3>
are available again, so the examples and tests that use them run again. These
include the examples for the `collections/geuvadis_smartseq` collection in
`create_rse_manual()`, `locate_url()`, and `read_metadata()`, as well as the
examples with a custom `recount3_url` in `available_projects()`. The tests are
still skipped when this server is not available.
* This version has the same code and documentation as recount3 1.25.10.

# recount3 1.24.6

SIGNIFICANT USER-VISIBLE CHANGES

* The checks of the inputs of `transform_counts()`, `compute_scale_factors()`,
`is_paired_end()`, `compute_read_counts()`, `create_rse()`, `read_metadata()`,
and `create_hub()` now use `cli` instead of `stopifnot()`. The errors now
explain what was expected and what you supplied, such as which columns are
missing. Resolves <https://github.com/LieberInstitute/recount3/issues/51>.
* This version has the same code and documentation as recount3 1.25.9.

# recount3 1.24.5

DOCUMENTATION

* The vignette now explains how the 3 exon-exon junction raw files (`MM`, `RR`,
and `ID`) fit together, and links to an example in the documentation website.
Related to <https://github.com/LieberInstitute/recount3/issues/60>.
* This version has the same code and documentation as recount3 1.25.8.

# recount3 1.24.4

NEW FEATURES

* The objects made by `create_rse()` now have a complete `seqinfo()`: the
length of each sequence, which ones are circular (like `chrM`), and the UCSC
name of the reference genome (`hg38`, `mm10`, `rn7`, `susScr11`, or `oryCun2`).
The genome is `NA` for the ERCC and SIRV spike-in controls. Resolves
<https://github.com/LieberInstitute/recount3/issues/1>.
* New function `annotation_info()`, which describes each annotation: its
source, version, reference genome, the URLs of its files, and a link to its
documentation, which explains the columns of the `rowRanges()` such as the
`tag` column from GENCODE. `create_rse()` stores this information for the
annotation it used in `metadata(rse)$annotation_info` for gene and exon
objects.

DOCUMENTATION

* Replaced the broken logo of the Langmead lab in the `README`.
* Updated the link for Abhinav Nellore in the vignette and the `README`, since
<http://nellore.bio/> no longer exists and he is no longer at OHSU. The OHSU
logo was removed from the `README`.
* This version has the same code and documentation as recount3 1.25.7.

# recount3 1.24.3

BUG FIXES

* `expand_sra_attributes()` now works when some samples have no SRA attributes,
which made it fail with "different row counts implied by arguments" for
projects such as SRP017465. Resolves
<https://github.com/LieberInstitute/recount3/issues/35>.
* `expand_sra_attributes()` now matches the SRA attributes by name across
samples, and sets those that are missing from a sample to `NA`. Before, it
combined them by their position, which put values in the wrong columns when
samples had different attributes. For example, in SRP009615 some samples have
a `cells` attribute and others a `cell line` attribute, and their values were
all reported under `sra_attribute.cells`. If a sample lists the same attribute
more than once, its values are now combined with `"|"`.
* Backported from recount3 1.25.5.

# recount3 1.24.2

BUG FIXES

* `locate_url()` now finds the BigWig files of the projects that were added to
the human and mouse `sra` data sources after the original `recount3` release,
which are stored in one directory per sample like the newer data sources. As
of 2026-12-12, 20 of the 125 new human `sra` projects and 5 of the 28 new
mouse `sra` projects have BigWig files. For the human and mouse `sra` data
sources, `locate_url()` checks whether the BigWig file of the first sample
exists to choose between the two layouts. This change was backported from
`recount3` version 1.25.4 in Bioconductor devel.

# recount3 1.24.1

NEW FEATURES

* `recount3` now supports the rat, pig, and rabbit data that was added to
`recount3` in 2026 (a few projects per organism). Use
`organism = "rat"`, `organism = "pig"`, or `organism = "rabbit"` with
`available_projects()`, `create_rse_manual()`, `locate_url()`, and other
functions. Their main annotation is `"ensembl"`: Ensembl release 105 for rat
(mRatBN7.2), Ensembl release 111 for pig (Sscrofa11.1), and Ensembl for
rabbit (OryCun2.0, gene build from May 2019). See `annotation_options()`.
* The ERCC and SIRV spike-in annotations (`"ercc"` and `"sirv"`) are now
available for mouse and the new organisms, not only human.
* `locate_url()` now supports the BigWig files of the data added after the
original `recount3` release, such as the human `ANSWER_ALS`, `TARGET_ALS`,
`ega`, and `LIBD` data sources and the rat, pig, and rabbit data, which are
stored in one directory per sample.
* `create_hub()` now supports the rat (`rn7`), pig (`susScr11`), and rabbit
(`oryCun2`) UCSC genomes.

SIGNIFICANT USER-VISIBLE CHANGES

* `recount3` now uses `cli` and `rlang` for its error, warning, and other
messages, following the tidyverse style, as done in `biocthis` for
<https://github.com/lcolladotor/biocthis/issues/47>. Errors now include the
value you supplied when it was invalid, such as for `bfc`, `hub_name`, and
`recount3_url`.

MINOR IMPROVEMENTS

* Updated the GitHub Actions workflow with `biocthis::use_bioc_github_action()`
from `biocthis` version 1.25.24, keeping the lines specific to `recount3`.
* Added the R-universe GitHub Actions workflow with
`biocthis::use_bioc_runiverse_action()`. It runs the same build, check, and
`BiocCheck` steps that R-universe runs for Bioconductor packages. The `README`
now has two R-universe badges: one for the Bioconductor R-universe checks at
<https://bioc.r-universe.dev/recount3> and one for the results of this workflow.
* The `URL` field of `DESCRIPTION` and `_pkgdown.yml` now include the URL of
the documentation website, as `pkgdown::check_pkgdown()` requires.
* The GitHub Actions workflow of the `RELEASE_3_24` branch checks the package
with Bioconductor 3.24.

BUG FIXES

* Updated the tests and examples for the new human data sources
(`ANSWER_ALS`, `TARGET_ALS`, `ega`, and `LIBD`) and the new projects in
`recount3`, which made `project_homes("human")` and
`available_projects("human")` return more results than the tests expected.
The tests now check for a minimum number of projects at the default
`recount3_url`, since new projects can be added over time.
* `available_samples()` and `available_projects()` now drop project homes that
don't have a metadata file, with a warning, instead of failing. This is the
case for the rat `data_sources/NEUMORA` project home as of 2026-12-12.
* `file_retrieve()` no longer warns when the `recount_seq_qc` or
`recount_pred` metadata files are missing, since they are not available for
the projects processed after the original `recount3` release.
* The examples and tests that use the `recount3` test files at
<http://snaptron.cs.jhu.edu> are no longer run, or are skipped, since this
server is not available at the moment.
* Fixed a typo in the error message of `read_metadata()`: "The are no
metadata files" is now "There are no metadata files". The tests of
`recount3_cache_files()` and `recount3_cache_rm()` now check the error
message for an invalid `bfc`, instead of passing it as an unused argument.
* These changes were backported from `recount3` versions 1.25.1 to 1.25.3 in
Bioconductor devel.

# recount3 1.21.1

BUG FIXES

* Switched from `pryr` to `lobstr`. This was done by @gpertea.

# recount3 1.19.3

SIGNIFICANT USER-VISIBLE CHANGES

* We have verified that the data hosted by IDIES at JHU is accessible via either
<https://idies.jhu.edu/recount3/data> or
<https://data.idies.jhu.edu/recount3/data/>. See 
<https://github.com/LieberInstitute/recount3/issues/58> for the details.

# recount3 1.19.2

SIGNIFICANT USER-VISIBLE CHANGES

* `recount3` no longer suggests using `interactiveDisplayBase::display()` as
that package will be deprecated on bioc-devel. While the interactive sub-setting
of a table was a nice little feature, it was not an important feature. Related
to <https://github.com/LieberInstitute/recount3/issues/57>.

# recount3 1.19.1

BUG FIXES

* Fixed a bug in `file_retrieve()` as noted at
<https://github.com/LieberInstitute/recount3/issues/56>. The bug and solution
to it was reported by @LiNk-NY.

# recount3 1.11.2

SIGNIFICANT USER-VISIBLE CHANGES

* Windows users can now use <http://duffel.rail.bio/recount3> again! The switch
to `httr::http_error()` resolved the duffel access problem for Windows users.

# recount3 1.11.1

SIGNIFICANT USER-VISIBLE CHANGES

* Switched from using `RCurl::url.exists()` to `!httr::http_error()`.

# recount3 1.3.9

BUG FIXES

* Resolved https://github.com/LieberInstitute/recount3/issues/7.

# recount3 1.3.7

NEW FEATURES

* Added the `create_hub()` function for creating UCSC track hub configuration
files for using the UCSC Genome Browser to explore the recount3 BigWig
base-pair coverage files.

# recount3 1.3.2

SIGNIFICANT USER-VISIBLE CHANGES

* `rowRanges(rse_gene)$score` is now `rowRanges(rse_gene)$bp_length` to
make it easier to use `recount::getTPM()` and `recount::getRPKM()` with
recount3 objects. Resolves https://github.com/LieberInstitute/recount3/issues/4.

# recount3 1.3.2

BUG FIXES

* Updated `read_metadata()` based on
https://github.com/LieberInstitute/recount3/issues/5. The empty metadata will
be dropped with a warning in situations like that.

# recount3 1.1.7

BUG FIXES

* `read_counts()` now reads the gene/exon counts for every sample as numeric
instead of integer in order to support count values that exceed the 32bit
integer threshold (such as `2447935369`). Previously, `read_counts()` would
report tiny fractions for such large numbers. This bug was reported by
Christopher Wilks.

# recount3 1.1.6

BUG FIXES

* Now `project_homes()` reads in a text file from
`recount3_url`/`organism`/homes_index which enables support for custom URLs such
as http://snaptron.cs.jhu.edu/data/temp/recount3test.

# recount3 1.1.4

BUG FIXES

* Fixed `project_homes()`, `available_projects()` and `available_samples()` to
support using non-standard `recount3_url`s where the user knows that are the
`project_homes()` for their organism of choice. This fix enables users to 
create their own custom recount3-like webservers and access their data using
the functions in this package. This fix introduces the argument
`available_homes` to both `available_projects()` and `available_samples()`. This
bug was reported by Christopher Wilks.

# recount3 1.1.3

NEW FEATURES

* Added `expand_sra_attributes()` that was contributed by Andrew E Jaffe. This
function expands the SRA attributes stored in a given SRA study, which makes it
easier to use that data. However, it makes it harder to merge studies and thus
should be used with caution.

# recount3 1.1.1

BUG FIXES

* Fixed `locate_url()` for GTEx & TCGA BigWig files.

# recount3 0.99.0

NEW FEATURES

* Added a `NEWS.md` file to track changes to the package.
* Documentation website is now available at
http://LieberInstitute.github.io/recount3/. It gets updated with every commit on
the master branch (bioc-devel) using GitHub Actions and pkgdown.
