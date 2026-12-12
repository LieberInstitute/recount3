#' Construct the URL to access a particular `recount3` file
#'
#' Given an organism of interest, this function constructs the URL for accessing
#' one of the output files from the `recount3` project. You can then download
#' the file using `file_retrieve()`.
#'
#' @param project A `character(1)` with the ID for a given study.
#' @param project_home A `character(1)` with the home directory for the
#' `project`. You can find these using `project_homes()`.
#' @param type A `character(1)` specifying whether you want to access gene
#' counts, exon counts, exon-exon junctions or base-pair BigWig coverage files
#' (one per `sample`).
#' @param organism A `character(1)` specifying which organism you want to
#' download data from. Supported options are `"human"`, `"mouse"`, `"rat"`,
#' `"pig"`, or `"rabbit"`. Other organisms work with your own
#' `recount3_url`, as explained in `annotation_options()`.
#' @param sample A `character()` vector with the sample ID(s) you want to
#' download.
#' @param annotation A `character(1)` specifying which annotation you want to
#' download. Only used when `type` is either `gene` or `exon`. See
#' `annotation_options()` for the options.
#' @param jxn_format A `character(1)` specifying whether the exon-exon junction
#' files are derived from all the reads (`ALL`) or only the uniquely mapping
#' read counts (`UNIQUE`). Note that `UNIQUE` is only available for some
#' projects: GTEx and TCGA for human.
#' @param recount3_url A `character(1)` specifying the home URL for `recount3`
#' or a local directory where you have mirrored `recount3`. Defaults to
#' <http://duffel.rail.bio/recount3>, whose permalinks redirect to the files
#' on AWS since January 2023. It can also be
#' <https://recount-opendata.s3.amazonaws.com/recount3/release> from
#' <https://registry.opendata.aws/recount/> (the same files that duffel
#' redirects to) or from IDIES at JHU <https://idies.jhu.edu/recount3/data>
#' (which redirects to <https://data.idies.jhu.edu/recount3/data/>), which only
#' has the data from the original `recount3` release for human and mouse. You
#' can
#' set the R option `recount3_url` (for example in your `.Rprofile`) if
#' you have a favorite mirror.
#'
#' @return A `character()` with the URL(s) for the file(s) of interest.
#' @export
#'
#' @family internal functions for accessing the recount3 data
#' @examples
#'
#' ## Example for metadata files from a project from SRA
#' locate_url(
#'     "SRP009615",
#'     "data_sources/sra"
#' )
#'
#' ## Example for metadata files from a project that is part of a collection
#' locate_url(
#'     "ERP110066",
#'     "collections/geuvadis_smartseq",
#'     recount3_url = "http://snaptron.cs.jhu.edu/data/temp/recount3"
#' )
#'
#' ## Example for a BigWig file
#' locate_url(
#'     "SRP009615",
#'     "data_sources/sra",
#'     "bw",
#'     "human",
#'     "SRR387777"
#' )
#'
#' ## Data sources added after the original recount3 release, as well as
#' ## the rat, pig, and rabbit data, store each BigWig file in a directory
#' ## named after the sample
#' locate_url(
#'     "BSP1_DLPFC",
#'     "data_sources/LIBD",
#'     "bw",
#'     "human",
#'     "R3500"
#' )
#' locate_url(
#'     "SRP451453",
#'     "data_sources/sra",
#'     "bw",
#'     "pig",
#'     "SRR25424500"
#' )
#'
#' ## Projects added to the human and mouse sra data sources after the
#' ## original recount3 release also use one directory per sample. For these,
#' ## locate_url() checks which URL exists.
#' locate_url(
#'     "SRP044860",
#'     "data_sources/sra",
#'     "bw",
#'     "human",
#'     "SRR1525296"
#' )
#'
#' ## Locate the gene counts for a rat project
#' locate_url(
#'     "SRP037986",
#'     "data_sources/sra",
#'     "gene",
#'     "rat"
#' )
#'
#' ## Locate example gene count files
#' locate_url(
#'     "SRP009615",
#'     "data_sources/sra",
#'     "gene"
#' )
#' locate_url(
#'     "SRP009615",
#'     "data_sources/sra",
#'     "gene",
#'     annotation = "refseq"
#' )
#'
#' ## Example for a gene count file from a project that is part of a collection
#' locate_url(
#'     "ERP110066",
#'     "collections/geuvadis_smartseq",
#'     "gene",
#'     recount3_url = "http://snaptron.cs.jhu.edu/data/temp/recount3"
#' )
#'
#' ## Locate example junction files
#' locate_url(
#'     "SRP009615",
#'     "data_sources/sra",
#'     "jxn"
#' )
#'
#' ## Example for metadata files from a project from SRA
#' locate_url(
#'     "ERP001942",
#'     "data_sources/sra"
#' )
locate_url <-
    function(
        project,
        project_home = project_homes(
            organism = organism,
            recount3_url = recount3_url
        ),
        type = c("metadata", "gene", "exon", "jxn", "bw"),
        organism = c("human", "mouse", "rat", "pig", "rabbit"),
        sample = NULL,
        annotation = annotation_options(organism, recount3_url),
        jxn_format = c("ALL", "UNIQUE"),
        recount3_url = getOption(
            "recount3_url",
            "http://duffel.rail.bio/recount3"
        )
    ) {
        project_home <- match.arg(project_home)
        type <- match.arg(type)
        organism <- .check_organism(organism, recount3_url)
        annotation <- .check_annotation(annotation, organism, recount3_url)
        jxn_format <- match.arg(jxn_format)

        ## Define the base directories
        base_dir <- switch(
            type,
            metadata = "metadata",
            gene = "gene_sums",
            exon = "exon_sums",
            jxn = "junctions",
            bw = "base_sums"
        )

        ## Define the annotation to work with
        ann_ext <-
            annotation_ext(
                organism = organism,
                annotation = annotation,
                recount3_url = recount3_url
            )

        ## Define the file extensions
        file_ext <- paste0(
            ".",
            switch(
                type,
                metadata = "MD.gz",
                gene = paste0(ann_ext, ".gz"),
                exon = paste0(ann_ext, ".gz"),
                jxn = paste0(jxn_format, ".", c("MM.gz", "RR.gz", "ID.gz")),
                bw = "ALL.bw"
            )
        )

        ## Check that sample exists when type == 'bw'
        if (type == "bw") {
            if (is.null(sample)) {
                cli::cli_abort(
                    "You need to specify the {.arg sample} when
                    {.code type = 'bw'}."
                )
            }
        }

        ## Base URL
        base_url <- file.path(
            recount3_url,
            organism,
            project_home,
            base_dir,
            substr(project, nchar(project) - 1, nchar(project)),
            project
        )

        ## Metadata case
        if (type == "metadata") {
            file_tag <- c(
                basename(project_home),
                "recount_project",
                "recount_qc",
                "recount_seq_qc",
                "recount_pred"
            )
        } else {
            file_tag <- base_dir
        }

        ## Define the base file path
        base_file <-
            paste0(basename(project_home), ".", file_tag, ".", project)

        ## Handle the BigWig file case
        if (type == "bw") {
            base_url <- file.path(
                base_url,
                toupper(substr(
                    sample,
                    nchar(sample) - ifelse(grepl("gtex", project_home), 3, 1),
                    nchar(sample) -
                        ifelse(
                            grepl("gtex", project_home),
                            2,
                            0
                        )
                ))
            )
            base_file <- paste0(base_file, "_", sample)
            ## Data sources added after the original recount3 release, the
            ## rat, pig, and rabbit data, and the projects added to the human
            ## and mouse sra data sources after the original release store
            ## each BigWig file in a directory named after the sample
            if (!.bw_flat_layout(
                organism,
                project_home,
                flat_url = file.path(base_url[1], paste0(base_file[1], file_ext)),
                sample_url = file.path(
                    base_url[1],
                    sample[1],
                    paste0(base_file[1], file_ext)
                )
            )) {
                base_url <- file.path(base_url, sample)
            }
        }

        ## Construct the final url(s)
        if (dirname(project_home) == "collections") {
            ## Deal with metadata collection case

            ## Locate the file source from the metadata files
            url_collection_meta <- file.path(
                recount3_url,
                organism,
                project_home,
                "metadata",
                paste0(basename(project_home), ".recount_project.gz")
            )
            names(url_collection_meta) <-
                basename(url_collection_meta)

            metadata <- read_metadata(file_retrieve(url = url_collection_meta))
            i <- which(metadata$recount_project.project == project)
            stopifnot(
                "The 'project' is not part of this collection." = length(i) > 0
            )
            file_source <-
                metadata$recount_project.file_source[i[1]]

            ## Find the files from the file source
            url <- locate_url(
                project = project,
                project_home = file_source,
                type = type,
                organism = organism,
                sample = sample,
                annotation = annotation,
                recount3_url = recount3_url
            )

            ## Deal with metadata collection case
            if (type == "metadata") {
                ## Add the custom collection metadata
                url <- c(
                    url,
                    file.path(
                        recount3_url,
                        organism,
                        project_home,
                        "metadata",
                        paste0(basename(project_home), ".custom.gz")
                    )
                )
            }
        } else {
            url <- file.path(base_url, paste0(base_file, file_ext))
        }
        names(url) <- basename(url)

        ## Done
        return(url)
    }

## Whether the BigWig files are stored directly in the directory named after
## the last 2 characters of the sample ID (TRUE), as in the original recount3
## release for human and mouse, or in a sub-directory named after the sample
## ID (FALSE), as for data sources added later and for rat, pig, and rabbit.
## The human and mouse sra data sources have both layouts: the projects added
## after the original recount3 release use a sub-directory per sample. For
## these, check which URL of the first sample exists, and use the original
## layout if neither does or if the URLs can't be checked.
.bw_flat_layout <- function(organism, project_home, flat_url, sample_url) {
    original_homes <- list(
        human = c("data_sources/sra", "data_sources/gtex", "data_sources/tcga"),
        mouse = "data_sources/sra"
    )
    if (!project_home %in% original_homes[[organism]]) {
        return(FALSE)
    }
    if (project_home != "data_sources/sra" || !grepl("^https?://", flat_url)) {
        return(TRUE)
    }
    url_exists <- function(url) {
        tryCatch(
            !httr::http_error(httr::HEAD(url, httr::timeout(30))),
            error = function(e) NA
        )
    }
    if (!isFALSE(url_exists(flat_url))) {
        return(TRUE)
    }
    !isTRUE(url_exists(sample_url))
}
