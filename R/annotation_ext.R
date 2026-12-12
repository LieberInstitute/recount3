#' Obtain the file extension for a given organism and annotation
#'
#' Given an `organism` and an `annotation`, this function returns the
#' corresponding file extension used in the `recount3` files.
#'
#' @param annotation A `character(1)` specifying which annotation you want to
#' use.
#' @inheritParams locate_url
#'
#'
#' @return A `character(1)` with the annotation file extension to be used.
#' @export
#'
#' @family internal functions for accessing the recount3 data
#' @examples
#'
#' annotation_ext("human")
#' annotation_ext("human", "fantom6_cat")
#' annotation_ext("human", "refseq")
#' annotation_ext("mouse")
#' annotation_ext("rat")
#' annotation_ext("pig")
#' annotation_ext("rabbit", "ercc")
annotation_ext <- function(organism = c("human", "mouse", "rat", "pig", "rabbit"),
    annotation = annotation_options(organism, recount3_url),
    recount3_url = getOption("recount3_url", "http://duffel.rail.bio/recount3")) {
    organism <- .check_organism(organism, recount3_url)
    annotation <- .check_annotation(annotation, organism, recount3_url)
    ann <- .annotation_table(organism, recount3_url)
    ann$annotation_ext[ann$annotation == annotation]
}
