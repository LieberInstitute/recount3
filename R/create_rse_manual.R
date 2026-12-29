#' Internal function for creating a recount3 RangedSummarizedExperiment object
#'
#' This function is used internally by `create_rse()` to construct a `recount3`
#' [RangedSummarizedExperiment-class][SummarizedExperiment::RangedSummarizedExperiment-class]
#' object that contains the base-pair coverage counts at the `gene` or `exon`
#' feature level for a given annotation.
#'
#' @param type  A `character(1)` specifying whether you want to access gene,
#' exon, or exon-exon junction counts.
#' @param samples A `character()` with the `external_id` of the samples you
#' want, in the order you want them. You can find them with
#' `available_samples()`. When `NULL` (default), all the samples of the
#' project are included. Only these samples are read from the counts files,
#' which uses less memory and time for projects with many samples. The full
#' counts files of the project are still downloaded and cached.
#' @inheritParams locate_url
#' @inheritParams file_retrieve
#'
#' @return A
#'  [RangedSummarizedExperiment-class][SummarizedExperiment::RangedSummarizedExperiment-class]
#'  object. Its `seqinfo()` has the length of each sequence, which ones are
#'  circular (like `chrM`), and the UCSC name of the reference genome (like
#'  `hg38`), which is `NA` for the ERCC and SIRV spike-in controls. For `gene`
#'  and `exon` objects, `metadata()$annotation_info` describes the annotation
#'  that was used, including a link to its documentation; see
#'  `annotation_info()`. When you use `samples`, `metadata()$samples` lists
#'  them.
#' @export
#' @importFrom SummarizedExperiment SummarizedExperiment "assayNames<-"
#' @importFrom SummarizedExperiment "metadata<-"
#' @importFrom S4Vectors DataFrame
#' @importFrom rtracklayer import.gff
#' @importFrom Matrix readMM
#' @importFrom GenomicRanges GRanges mcols mcols<-
#' @importFrom sessioninfo package_info
#' @references
#'
#' <https://doi.org/10.12688/f1000research.12223.1> for details on the
#' base-pair coverage counts used in recount2 and recount3.
#'
#' @family internal functions for accessing the recount3 data
#' @examples
#'
#' ## Unlike create_rse(), here we create an RSE object by
#' ## fully specifying all the arguments for locating this study
#' rse_gene_SRP009615_manual <- create_rse_manual(
#'     "SRP009615",
#'     "data_sources/sra"
#' )
#' rse_gene_SRP009615_manual
#'
#' ## Check how much memory this RSE object uses
#' lobstr::obj_size(rse_gene_SRP009615_manual)
#'
#' ## Create an RSE object with only two of the samples of this study
#' rse_gene_SRP009615_two <- create_rse_manual(
#'     "SRP009615",
#'     "data_sources/sra",
#'     samples = c("SRR387777", "SRR389077")
#' )
#' rse_gene_SRP009615_two
#'
#' ## Test with a collection that has a single sample
#' ## NOTE: this requires loading the full data for this study when
#' ## creating the RSE object
#' rse_gene_ERP110066_collection_manual <- create_rse_manual(
#'     "ERP110066",
#'     "collections/geuvadis_smartseq",
#'     recount3_url = "http://snaptron.cs.jhu.edu/data/temp/recount3"
#' )
#' rse_gene_ERP110066_collection_manual
#'
#' ## Check how much memory this RSE object uses
#' lobstr::obj_size(rse_gene_ERP110066_collection_manual)
#'
#' ## Mouse example
#' rse_gene_DRP002367_manual <- create_rse_manual(
#'     "DRP002367",
#'     "data_sources/sra",
#'     organism = "mouse"
#' )
#' rse_gene_DRP002367_manual
#'
#' ## Information about how this RSE was made
#' metadata(rse_gene_DRP002367_manual)
#'
#' ## Rat example
#' rse_gene_SRP037986_manual <- create_rse_manual(
#'     "SRP037986",
#'     "data_sources/sra",
#'     organism = "rat"
#' )
#' rse_gene_SRP037986_manual
#'
#' ## Test with a collection that has one sample, at the exon level
#' ## NOTE: this requires loading the full data for this study (nearly 6GB!)
#' \dontrun{
#' rse_exon_ERP110066_collection_manual <- create_rse_manual(
#'     "ERP110066",
#'     "collections/geuvadis_smartseq",
#'     type = "exon",
#'     recount3_url = "http://snaptron.cs.jhu.edu/data/temp/recount3"
#' )
#' rse_exon_ERP110066_collection_manual
#'
#'
#' ## Check how much memory this RSE object uses
#' lobstr::obj_size(rse_exon_ERP110066_collection_manual)
#' # 409 MB
#'
#' ## Test with a collection that has one sample, at the junction level
#' ## NOTE: this requires loading the full data for this study
#' system.time(rse_jxn_ERP110066_collection_manual <- create_rse_manual(
#'     "ERP110066",
#'     "collections/geuvadis_smartseq",
#'     type = "jxn",
#'     recount3_url = "http://snaptron.cs.jhu.edu/data/temp/recount3"
#' ))
#' rse_jxn_ERP110066_collection_manual
#'
#' ## Check how much memory this RSE object uses
#' ## NOTE: this doesn't run since 2 files are missing on the test site!
#' lobstr::obj_size(rse_jxn_ERP110066_collection_manual)
#' }
#'
#' \dontrun{
#' ## For testing and debugging
#' project <- "ERP110066"
#' project_home <- "collections/geuvadis_smartseq"
#'
#' project <- "SRP009615"
#' project_home <- "data_sources/sra"
#' type <- "gene"
#' organism <- "human"
#' annotation <- "gencode_v26"
#' jxn_format <- "ALL"
#' bfc <- recount3_cache()
#' recount3_url <- "http://idies.jhu.edu/recount3/data"
#' verbose <- TRUE
#' }
create_rse_manual <- function(project,
    project_home = project_homes(
        organism = organism,
        recount3_url = recount3_url
    ),
    type = c("gene", "exon", "jxn"),
    organism = c("human", "mouse", "rat", "pig", "rabbit"),
    annotation = annotation_options(organism, recount3_url),
    bfc = recount3_cache(),
    jxn_format = c("ALL", "UNIQUE"),
    recount3_url = getOption("recount3_url", "http://duffel.rail.bio/recount3"),
    verbose = getOption("recount3_verbose", TRUE),
    samples = NULL) {
    project_home <- match.arg(project_home)
    type <- match.arg(type)
    organism <- .check_organism(organism, recount3_url)
    annotation <- .check_annotation(annotation, organism, recount3_url)
    jxn_format <- match.arg(jxn_format)

    ## First the metadata which is the smallest
    if (verbose) {
        cli::cli_inform(c(
            "i" = "{format(Sys.time())} downloading and reading the metadata."
        ))
    }

    metadata <- read_metadata(file_retrieve(
        url = locate_url(
            project = project,
            project_home = project_home,
            type = "metadata",
            organism = organism,
            annotation = annotation,
            recount3_url = recount3_url
        ),
        bfc = bfc,
        verbose = verbose
    ))

    ## Keep only the samples the user asked for, in their order. The rest of
    ## the function uses the metadata to choose which samples to read.
    ## See https://github.com/LieberInstitute/recount3/issues/11
    if (!is.null(samples)) {
        samples <- .check_samples(samples, metadata$external_id, project)
        if (verbose) {
            cli::cli_inform(c(
                "i" = "{format(Sys.time())} keeping {length(samples)} of the
                {nrow(metadata)} sample{?s} of project {.val {project}}."
            ))
        }
        metadata <- metadata[match(samples, metadata$external_id), ,
            drop = FALSE
        ]
    }

    ## Update the project_home based on the metadata
    project_home_original <- project_home
    project_home <- metadata$recount_project.file_source[1]

    ## Add the URLs to the BigWig files
    metadata$BigWigURL <- locate_url(
        project = project,
        project_home = project_home,
        type = "bw",
        organism = organism,
        annotation = annotation,
        recount3_url = recount3_url,
        sample = metadata$external_id
    )

    if (type == "jxn") {
        jxn_files <- locate_url(
            project = project,
            project_home = project_home,
            type = "jxn",
            organism = organism,
            annotation = annotation,
            jxn_format = jxn_format,
            recount3_url = recount3_url
        )
    }

    if (verbose) {
        cli::cli_inform(c(
            "i" = "{format(Sys.time())} downloading and reading the feature
            information."
        ))
    }
    ## Read the feature information
    if (type %in% c("gene", "exon")) {
        feature_info <-
            rtracklayer::import.gff(file_retrieve(
                url = locate_url_ann(
                    type = type,
                    organism = organism,
                    annotation = annotation,
                    recount3_url = recount3_url
                ),
                bfc = bfc,
                verbose = verbose
            ))
    } else if (type == "jxn") {
        feature_info <- utils::read.delim(file_retrieve(
            url = jxn_files[grep("\\.RR\\.gz$", jxn_files)],
            bfc = bfc,
            verbose = verbose
        ))
        ## Testing with ERP001942 revealed an issue here
        # > table(x$strand)
        #       -       ?       +
        # 1409791    7842 1432569
        feature_info$strand[feature_info$strand == "?"] <- "*"

        feature_info <- GenomicRanges::GRanges(feature_info)
    }

    if (type %in% c("gene", "exon")) {
        counts_file <- file_retrieve(
            url = locate_url(
                project = project,
                project_home = project_home,
                type = type,
                organism = organism,
                annotation = annotation,
                recount3_url = recount3_url
            ),
            bfc = bfc,
            verbose = verbose
        )
        ## Some samples don't have counts for the annotations that were added
        ## later, as they don't have BigWig files
        metadata <- .keep_with_counts(
            metadata,
            counts_file,
            samples,
            type,
            annotation,
            project
        )
    }

    if (verbose) {
        cli::cli_inform(c(
            "i" = "{format(Sys.time())} downloading and reading the counts:
            {nrow(metadata)} sample{?s} across {length(feature_info)}
            features."
        ))
    }
    if (type %in% c("gene", "exon")) {
        counts <- read_counts(counts_file, samples = metadata$external_id)
    } else if (type == "jxn") {
        counts <- Matrix::readMM(file_retrieve(
            url = jxn_files[grep("\\.MM\\.gz$", jxn_files)],
            bfc = bfc,
            verbose = verbose
        ))

        if (verbose) {
            cli::cli_inform(c(
                "i" = "{format(Sys.time())} matching exon-exon junction counts
                with the metadata."
            ))
        }
        ## The samples in the MM jxn table are not in the same order as the
        ## metadata! The MM rows are the junctions in the RR file, and the MM
        ## columns are the samples in the ID file, which is sorted by rail_id.
        ## See https://github.com/LieberInstitute/recount3/issues/60
        jxn_rail <- read.delim(file_retrieve(
            url = jxn_files[grep("\\.ID\\.gz$", jxn_files)],
            bfc = bfc,
            verbose = verbose
        ))
        m <- match(metadata$rail_id, jxn_rail$rail_id)
        if (all(is.na(m))) {
            cli::cli_abort(
                "None of the samples in the metadata are in the exon-exon
                junctions {.file ID} file of project {.val {project}}."
            )
        }
        ## Samples without any exon-exon junction reads are not included in
        ## the jxn files, so give them counts of 0 to keep all the samples.
        ## See https://github.com/LieberInstitute/recount3/issues/34
        no_jxn <- is.na(m)
        if (any(no_jxn)) {
            cli::cli_inform(c(
                "!" = "{sum(no_jxn)} sample{?s} ha{?s/ve} no exon-exon
                junction reads, so {?its/their} counts are 0:
                {.val {metadata$external_id[no_jxn]}}.",
                "i" = "These samples are not in the exon-exon junction files
                of project {.val {project}}. They typically have very few
                reads, as shown by {.code recount_qc.star.all_mapped_reads}."
            ))
            counts <- cbind(
                counts,
                Matrix::sparseMatrix(
                    i = integer(0),
                    j = integer(0),
                    dims = c(nrow(counts), 1L),
                    repr = "T"
                )
            )
            m[no_jxn] <- ncol(counts)
        }
        counts <- counts[, m, drop = FALSE]
        colnames(counts) <- metadata$external_id
    }

    ## Build the RSE object
    if (verbose) {
        cli::cli_inform(c(
            "i" = "{format(Sys.time())} constructing the
            {.cls RangedSummarizedExperiment} ({.arg rse}) object."
        ))
    }

    stopifnot(
        "Metadata external_id and counts colnames are not matching." =
            identical(metadata$external_id, colnames(counts))
    )

    if (type == "gene") {
        stopifnot(
            "Gene names and count rownames are not matching." =
                identical(feature_info$gene_id, rownames(counts))
        )
    } else if (type == "exon") {
        stopifnot(
            "Exon names and count rownames are not matching." =
                identical(feature_info$recount_exon_id, rownames(counts))
        )
    } else if (type == "jxn") {
        rownames(counts) <- as.character(feature_info)
    }

    ## Make names consistent
    names(feature_info) <- rownames(counts)
    rownames(metadata) <- colnames(counts)
    recount3_pkg <- sessioninfo::package_info(
        pkgs = "recount3",
        include_base = FALSE,
        dependencies = FALSE
    )

    ## Change "score" for "bp_length"
    ## Related to https://github.com/LieberInstitute/recount3/issues/4
    colnames(mcols(feature_info))[colnames(mcols(feature_info)) == "score"] <- "bp_length"

    ## Add the sequence lengths, which sequences are circular, and the genome
    ## Related to https://github.com/LieberInstitute/recount3/issues/1
    Seqinfo::seqinfo(feature_info) <- .recount3_seqinfo(
        Seqinfo::seqlevels(feature_info),
        organism
    )

    rse <- SummarizedExperiment::SummarizedExperiment(
        assays = list(counts = counts),
        colData = S4Vectors::DataFrame(metadata, check.names = FALSE),
        rowRanges = feature_info,
        metadata = list(
            time_created = Sys.time(),
            recount3_version = as.data.frame(recount3_pkg),
            project = project,
            project_home = project_home_original,
            type = type,
            organism = organism,
            annotation = annotation,
            jxn_format = jxn_format,
            recount3_url = recount3_url
        )
    )
    if (!is.null(samples)) {
        S4Vectors::metadata(rse)$samples <- samples
    }
    if (type %in% c("gene", "exon")) {
        ## Describe the annotation that was used
        ann_info <- annotation_info(organism, recount3_url = recount3_url)
        S4Vectors::metadata(rse)$annotation_info <-
            ann_info[ann_info$annotation == annotation, ]

        ## Change the name for gene and exons, just to highlight that these
        ## are not read counts
        assayNames(rse) <- "raw_counts"

        ## Remove jxn_format since it has nothing to do with genes/exons
        S4Vectors::metadata(rse)$jxn_format <- NULL
    }
    return(rse)
}

## Keep the samples of the metadata that are in the gene or exon counts file,
## with a warning if there are others. The samples that the user asked for are
## not dropped: read_counts() explains which ones are not available.
.keep_with_counts <- function(metadata, counts_file, samples, type,
    annotation, project, call = rlang::caller_env()) {
    use_other <- c(
        "i" = "Samples without BigWig files don't have counts for the
        annotations added after the original {.pkg recount3} release. Try with
        another {.arg annotation}, see {.fn annotation_options}."
    )
    if (is.na(counts_file)) {
        cli::cli_abort(
            c(
                "There are no {type} counts of project {.val {project}} for the
                {.val {annotation}} annotation.",
                use_other
            ),
            call = call
        )
    }
    available <- colnames(utils::read.delim(
        counts_file,
        skip = 2,
        nrows = 1,
        check.names = FALSE
    ))
    has_counts <- metadata$external_id %in% available
    if (all(has_counts) || !is.null(samples)) {
        return(metadata)
    }
    if (!any(has_counts)) {
        cli::cli_abort(
            c(
                "None of the samples of project {.val {project}} have {type}
                counts for the {.val {annotation}} annotation.",
                use_other
            ),
            call = call
        )
    }
    n_drop <- sum(!has_counts)
    cli::cli_warn(
        c(
            "Dropping {n_drop} of the {nrow(metadata)} samples of project
            {.val {project}}, which {cli::qty(n_drop)}{?doesn't/don't} have
            {type} counts for the
            {.val {annotation}} annotation.",
            use_other
        ),
        call = call
    )
    metadata[has_counts, , drop = FALSE]
}

## Build the Seqinfo for a set of sequences using the table made by
## data-raw/seqinfo.R. Sequences that are not in this table get NA values.
.recount3_seqinfo <- function(seqlevels, organism) {
    x <- seqinfo_table[seqinfo_table$organism == organism, ]
    m <- match(seqlevels, x$seqname)
    Seqinfo::Seqinfo(
        seqnames = seqlevels,
        seqlengths = x$seqlength[m],
        isCircular = x$is_circular[m],
        genome = x$genome[m]
    )
}
