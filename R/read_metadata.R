#' Read the metadata files
#'
#' This function reads in the `recount3` metadata files into R. You can first
#' locate the files using `locate_url()` then download it to your computer
#' using `file_retrieve()`.
#'
#' @param metadata_files A `character()` with the local path to `recount3`
#' metadata files.
#'
#' @return A `data.frame()` with all lower case column names for the sample
#' metadata. The `recount_qc.intron_sum_%` column always has this name, though
#' the files of most mouse projects had a typo in it (`Iintron_sum_%`).
#' @export
#' @importFrom utils read.delim
#'
#' @family internal functions for accessing the recount3 data
#' @examples
#'
#' ## Download the metadata files for project ERP110066
#' url_ERP110066_meta <- locate_url(
#'     "ERP110066",
#'     "data_sources/sra"
#' )
#' local_ERP110066_meta <- file_retrieve(
#'     url = url_ERP110066_meta
#' )
#'
#' ## Read the metadata
#' ERP110066_meta <- read_metadata(local_ERP110066_meta)
#' dim(ERP110066_meta)
#' colnames(ERP110066_meta)
#'
#' ## Read the metadata files for a project in a collection
#' ## Note: using the test files since I can't access collections right now
#' ## for this collection
#' ERP110066_collection_meta <- read_metadata(
#'     metadata_files = file_retrieve(
#'         locate_url(
#'             "ERP110066",
#'             "collections/geuvadis_smartseq",
#'             recount3_url = "http://snaptron.cs.jhu.edu/data/temp/recount3"
#'         )
#'     )
#' )
#' dim(ERP110066_collection_meta)
#' ## New columns for this collection
#' colnames(ERP110066_collection_meta)[!colnames(ERP110066_collection_meta) %in% colnames(ERP110066_meta)]
#'
#' ## Read the metadata for a mouse project
#' DRP002367_meta <- read_metadata(
#'     metadata_files = file_retrieve(
#'         locate_url("DRP002367", "data_sources/sra", organism = "mouse")
#'     )
#' )
#' dim(DRP002367_meta)
#'
#' ## Locate and read the GTEx bladder metadata
#' gtex_bladder_meta <- read_metadata(
#'     file_retrieve(
#'         locate_url("BLADDER", "data_sources/gtex")
#'     )
#' )
#'
#' dim(gtex_bladder_meta)
#' colnames(gtex_bladder_meta)
read_metadata <- function(metadata_files) {
    metadata_files <- metadata_files[!is.na(metadata_files)]
    if (length(metadata_files) == 0) {
        cli::cli_abort("There are no metadata files to work with.")
    }

    ## Check the inputs
    if (!is.character(metadata_files)) {
        cli::cli_abort(c(
            "{.arg metadata_files} should be a {.cls character} vector with
            the paths to the metadata files.",
            "x" = "You supplied {.obj_type_friendly {metadata_files}}."
        ))
    }
    missing_files <- metadata_files[!file.exists(metadata_files)]
    if (length(missing_files) > 0) {
        cli::cli_abort(c(
            "{.arg metadata_files} should point to local files that exist.",
            "x" = "{cli::qty(missing_files)}{?This file does/These files do}
            not exist: {.file {missing_files}}.",
            "i" = "Use {.fn file_retrieve} to download them."
        ))
    }
    if (length(names(metadata_files)) != length(metadata_files)) {
        cli::cli_abort(c(
            "{.arg metadata_files} should be named, like the output of
            {.fn locate_url} with {.code type = \"metadata\"}.",
            "i" = "Use single brackets {.code [ ]} instead of double brackets
            {.code [[ ]]} to keep the names when you select some of the files."
        ))
    }

    ## Read in the metadata files
    meta_list <- lapply(
        metadata_files,
        utils::read.delim,
        sep = "\t",
        check.names = FALSE,
        quote = "",
        comment.char = ""
    )

    meta_rows <- vapply(meta_list, nrow, integer(1)) > 0
    if (any(!meta_rows)) {
        cli::cli_warn(
            "The following metadata files are empty and will be dropped:
            {.file {names(meta_rows)[!meta_rows]}}."
        )
    }
    meta_list <- meta_list[meta_rows]

    ## Key columns
    keys <- c("rail_id", "external_id", "study")

    ## Make column names consistent
    for (i in seq_along(meta_list)) {
        ## Make all column names consistently lower case
        colnames(meta_list[[i]]) <- tolower(colnames(meta_list[[i]]))

        ## Add support for older recount3 files
        if ("study_acc" %in% colnames(meta_list[[i]]) && !"study" %in% colnames(meta_list[[i]])) {
            cli::cli_warn("Replacing {.field study_acc} by {.field study} in {.file {names(meta_list)[i]}}.")
            colnames(meta_list[[i]])[colnames(meta_list[[i]]) == "study_acc"] <- "study"
        }
        if ("run_acc" %in% colnames(meta_list[[i]]) && !"external_id" %in% colnames(meta_list[[i]])) {
            cli::cli_warn("Replacing {.field run_acc} by {.field external_id} in {.file {names(meta_list)[i]}}.")
            colnames(meta_list[[i]])[colnames(meta_list[[i]]) == "run_acc"] <- "external_id"
        }

        ## The recount_qc files of most mouse projects had a typo in this
        ## column name, and users can have older copies in their cache
        colnames(meta_list[[i]])[colnames(meta_list[[i]]) == "iintron_sum_%"] <- "intron_sum_%"
    }

    ## Merge the metadata files
    ## The recount_pred files don't have all the samples of some projects: keep
    ## the samples, with NAs in the recount_pred columns
    meta <- meta_list[[1]]
    for (i in seq_along(meta_list)[-1]) {
        meta <- merge(
            meta,
            meta_list[[i]],
            by = keys,
            all.x = grepl("\\.recount_pred\\.", names(meta_list)[i]) &&
                !all(meta$external_id %in% meta_list[[i]]$external_id)
        )
    }

    ## Add the origin to the colnames
    origin <- vapply(
        strsplit(names(meta_list), "\\."),
        "[",
        character(1),
        2
    )
    origin_n <- vapply(meta_list, ncol, integer(1)) - length(keys)
    stopifnot(all(origin_n >= 0))
    colnames(meta) <- paste0(
        rep(
            c("", paste0(origin, ".")),
            c(length(keys), origin_n)
        ),
        colnames(meta)
    )
    return(meta)
}
