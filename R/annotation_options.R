#' List available annotation options for a given organism
#'
#' This function will return the available annotation options for a given
#' `organism`.
#'
#' The `"ercc"` and `"sirv"` options are for the ERCC and SIRV spike-in
#' sequences, which are available for all organisms. For rat, pig, and rabbit
#' the main annotation is `"ensembl"`, which corresponds to:
#'
#' * rat: Ensembl release 105 for the mRatBN7.2 genome assembly.
#' * pig: Ensembl release 111 for the Sscrofa11.1 genome assembly.
#' * rabbit: Ensembl for the OryCun2.0 genome assembly (gene build from May
#' 2019, which is the same across Ensembl releases 105 to 111).
#'
#' For human and mouse, these annotations were added after the original
#' `recount3` release, with counts made from the BigWig file of each sample:
#'
#' * `"gencode_v50"` (human): GENCODE v50.
#' * `"refseq_r202611"` (human): RefSeq `RS_2026_11`.
#' * `"gencode_v25"` (mouse): GENCODE M25, the last release for GRCm38 (mm10).
#'
#' Their exon files have one row for each unique exon: an exon that is part of
#' several genes has all their ids, separated by commas, in `gene_id`. They
#' are not available for about 12 thousand samples without BigWig files, from
#' some of the projects added to `recount3` after 2020 and the `ANSWER_ALS`
#' project home: use another annotation for them.
#'
#' @section Custom organisms and annotations:
#' With your own `recount3_url`, such as a local directory with the output of
#' [Monorail](https://github.com/langmead-lab/monorail-external) in the
#' `recount3` directory structure, you can use other organisms and
#' annotations. The organism is the name of its directory at `recount3_url`,
#' and can only have letters, numbers, `_`, or `-`. The annotations are listed
#' in the `<recount3_url>/<organism>/annotation_index` tab-delimited file,
#' with the columns `annotation` (the name you use in `create_rse()`) and
#' `annotation_ext` (the code in the file names, see `annotation_ext()`), and
#' optionally the columns `source`, `version`, `genome`, and `documentation`
#' used by `annotation_info()`. For example:
#'
#' ```
#' annotation	annotation_ext	source	version	genome
#' ensembl	Z111	Ensembl	111	danRer11
#' ```
#'
#' If there is no `annotation_index` file in a local `recount3_url`, the
#' annotations are the ones with a
#' `<organism>/annotations/gene_sums/<organism>.gene_sums.<annotation_ext>.gtf.gz`
#' file, and they are named after their `annotation_ext`. For `"human"`,
#' `"mouse"`, `"rat"`, `"pig"`, and `"rabbit"`, the custom annotations are
#' added to the ones listed above. Custom organisms don't have the sequence
#' lengths in the `seqinfo()` of the objects made by `create_rse()`, and
#' `create_hub()` doesn't support them.
#'
#' For the `recount3` servers, only the organisms and annotations listed above
#' are available.
#'
#' @inheritParams locate_url
#'
#' @return A `character()` vector with the supported annotation options for the
#' given `organism`.
#' @export
#'
#' @examples
#'
#' annotation_options("human")
#' annotation_options("mouse")
#' annotation_options("rat")
#' annotation_options("pig")
#' annotation_options("rabbit")
annotation_options <- function(organism = c("human", "mouse", "rat", "pig", "rabbit"),
    recount3_url = getOption("recount3_url", "http://duffel.rail.bio/recount3")) {
    organism <- .check_organism(organism, recount3_url)
    .annotation_table(organism, recount3_url)$annotation
}
