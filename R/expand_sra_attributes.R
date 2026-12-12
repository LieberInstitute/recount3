#' Expand SRA attributes
#'
#' This function expands the SRA attributes stored in `sra.sample_attributes`
#' variable in the `colData()` slot of a
#' [RangedSummarizedExperiment-class][SummarizedExperiment::RangedSummarizedExperiment-class]
#' produced by `create_rse()`.
#'
#' Note that this function will work on projects available from SRA only.
#' Furthermore, SRA attributes are project-specific. Thus, if you use this
#' function in more than one RSE object, you won't be able to combine them
#' easily with `cbind()` and will need to manually merge the `colData()` slots
#' from your set of RSE files before being able to run `cbind()`.
#'
#' Samples can have different SRA attributes, or none at all. The attributes
#' are matched by name across samples and those missing from a sample are set
#' to `NA`. If a sample lists the same attribute more than once, its values
#' are combined with `"|"`.
#'
#' @param rse A [RangedSummarizedExperiment-class][SummarizedExperiment::RangedSummarizedExperiment-class]
#' object created by `create_rse()` or `create_rse_manual()`.
#'
#' @return A [RangedSummarizedExperiment-class][SummarizedExperiment::RangedSummarizedExperiment-class]
#' object with expanded metadata columns.
#' @export
#' @importFrom SummarizedExperiment colData<-
#' @author Andrew E Jaffe modified by Leonardo Collado-Torres.
#'
#' @examples
#'
#' ## Find all available human projects
#' human_projects <- available_projects()
#'
#' ## Find the project you are interested in
#' proj_info <- subset(
#'     human_projects,
#'     project == "SRP009615" & project_type == "data_sources"
#' )
#'
#' ## Create a RSE object at the gene level
#' rse_gene_SRP009615 <- create_rse(proj_info)
#'
#' ## Expand the SRA attributes (see details for more information)
#' rse_gene_SRP009615 <- expand_sra_attributes(rse_gene_SRP009615)
expand_sra_attributes <- function(rse) {
    if (!"sra.sample_attributes" %in% colnames(colData(rse))) {
        cli::cli_warn(c(
            "{.field sra.sample_attributes} was absent from the input
            {.arg rse}.",
            "i" = "Returning the original {.arg rse} object."
        ))
        return(rse)
    }

    ## Each sample has its attributes as "key1;;value1|key2;;value2". Samples
    ## can have different attributes, in a different order, or none at all
    attributes <- as.character(rse$sra.sample_attributes)
    attributes[is.na(attributes)] <- ""
    d <- lapply(strsplit(attributes, "|", fixed = TRUE), function(x) {
        x <- x[nzchar(x)]
        key <- sub(";;.*$", "", x)
        value <- ifelse(
            grepl(";;", x, fixed = TRUE),
            sub("^.*?;;", "", x, perl = TRUE),
            NA_character_
        )
        ## Combine the values of an attribute listed more than once
        vapply(split(value, factor(key, levels = unique(key))), function(v) {
            if (all(is.na(v))) NA_character_ else paste(v[!is.na(v)], collapse = "|")
        }, character(1))
    })

    ## Match the attributes by name across samples
    keys <- unique(unlist(lapply(d, names), use.names = FALSE))
    if (length(keys) == 0) {
        cli::cli_warn(c(
            "None of the samples have SRA attributes in
            {.field sra.sample_attributes}.",
            "i" = "Returning the original {.arg rse} object."
        ))
        return(rse)
    }
    d <- matrix(
        unlist(lapply(d, function(x) unname(x[keys])), use.names = FALSE),
        nrow = ncol(rse),
        byrow = TRUE,
        dimnames = list(
            colnames(rse),
            paste0("sra_attribute.", gsub(" ", "_", keys))
        )
    )
    colData(rse) <- cbind(
        colData(rse),
        S4Vectors::DataFrame(d, check.names = FALSE)
    )
    return(rse)
}
