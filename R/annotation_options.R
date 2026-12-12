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
annotation_options <- function(organism = c("human", "mouse", "rat", "pig", "rabbit")) {
    organism <- match.arg(organism)
    if (organism == "human") {
        options <- c(
            "gencode_v26",
            "gencode_v29",
            "fantom6_cat",
            "refseq",
            "ercc",
            "sirv"
        )
    } else if (organism == "mouse") {
        options <- c(
            "gencode_v23",
            "ercc",
            "sirv"
        )
    } else {
        ## rat, pig, and rabbit have a single main annotation from Ensembl
        options <- c(
            "ensembl",
            "ercc",
            "sirv"
        )
    }
    return(options)
}
