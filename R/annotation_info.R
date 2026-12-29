#' Information about the annotations available in recount3
#'
#' This function describes each of the annotations used by recount3 for
#' summarizing the expression of genes and exons: where it comes from, its
#' version, the reference genome it is based on, and a link to the
#' documentation of its source, which explains the columns of the
#' `rowRanges()` of the objects made by `create_rse()`. For example, the
#' documentation of GENCODE explains what the `tag` column is.
#'
#' `create_rse()` stores the row of this table that matches the annotation it
#' used in `metadata(rse)$annotation_info`.
#'
#' @inheritParams annotation_options
#' @inheritParams locate_url_ann
#' @param organism A `character()` with the organisms to describe. By default
#' it describes all of them.
#'
#' @return A `data.frame()` with one row per organism and annotation, and the
#' columns:
#' * `organism`: the organism.
#' * `annotation`: the name of the annotation, as used by `create_rse()`.
#' * `annotation_ext`: the code of the annotation in the recount3 file names,
#' see `annotation_ext()`.
#' * `source`: where the annotation comes from.
#' * `version`: the version of the annotation.
#' * `genome`: the UCSC name of the reference genome the annotation is based on.
#' `NA` for the ERCC and SIRV spike-in controls.
#' * `documentation`: a link to the documentation of the annotation.
#' * `gene_gtf` and `exon_gtf`: the URLs of the gene and exon annotation files
#' used by recount3.
#' @export
#' @family internal functions for accessing the recount3 data
#'
#' @examples
#'
#' ## Information about all the annotations
#' annotation_info()
#'
#' ## Only for mouse
#' annotation_info("mouse")
annotation_info <- function(
    organism = c("human", "mouse", "rat", "pig", "rabbit"),
    recount3_url = getOption("recount3_url", "http://duffel.rail.bio/recount3")) {
    if (!identical(organism, .recount3_organisms)) {
        if (!is.character(organism) || length(organism) == 0) {
            cli::cli_abort(c(
                "{.arg organism} should be a {.cls character} vector with the
                names of the organisms.",
                "x" = "You supplied {.obj_type_friendly {organism}}."
            ))
        }
        organism <- unique(vapply(
            organism,
            .check_organism,
            character(1),
            recount3_url = recount3_url,
            arg = "organism",
            USE.NAMES = FALSE
        ))
    }

    gencode_doc <- "https://www.gencodegenes.org/pages/data_format.html"
    refseq_doc <- "https://www.ncbi.nlm.nih.gov/datasets/docs/v2/reference-docs/file-formats/annotation-files/about-ncbi-gff3/"
    ensembl_doc <- "https://www.ensembl.org/info/website/upload/gff.html"
    ercc <- data.frame(
        annotation = "ercc",
        source = "ERCC spike-in controls",
        version = "92 sequences",
        genome = NA_character_,
        documentation = "https://www.nist.gov/programs-projects/external-rna-controls-consortium"
    )
    sirv <- data.frame(
        annotation = "sirv",
        source = "SIRV spike-in controls",
        version = "7 sequences with 69 transcripts",
        genome = NA_character_,
        documentation = "https://www.lexogen.com/sirvs/"
    )
    ensembl <- function(version, genome) {
        data.frame(
            annotation = "ensembl",
            source = "Ensembl",
            version = version,
            genome = genome,
            documentation = ensembl_doc
        )
    }

    info <- list(
        human = rbind(
            data.frame(
                annotation = c(
                    "gencode_v26",
                    "gencode_v29",
                    "fantom6_cat",
                    "refseq",
                    "gencode_v50",
                    "refseq_r202611"
                ),
                source = c(
                    "GENCODE",
                    "GENCODE",
                    "FANTOM6 CAT",
                    "RefSeq",
                    "GENCODE",
                    "RefSeq"
                ),
                version = c(
                    "26 (Ensembl 88)",
                    "29 (Ensembl 94)",
                    "FANTOM6",
                    "annotation release 109",
                    "50",
                    "RS_2026_11"
                ),
                genome = "hg38",
                documentation = c(
                    gencode_doc,
                    gencode_doc,
                    "https://doi.org/10.1101/gr.254656.119",
                    refseq_doc,
                    gencode_doc,
                    refseq_doc
                )
            ),
            ercc,
            sirv
        ),
        mouse = rbind(
            data.frame(
                annotation = c("gencode_v23", "gencode_v25"),
                source = "GENCODE",
                version = c("M23 (Ensembl 98)", "M25 (Ensembl 100)"),
                genome = "mm10",
                documentation = gencode_doc
            ),
            ercc,
            sirv
        ),
        rat = rbind(ensembl("105", "rn7"), ercc, sirv),
        pig = rbind(ensembl("111", "susScr11"), ercc, sirv),
        rabbit = rbind(
            ensembl(
                "gene build from May 2019 (the same in Ensembl 105 to 111)",
                "oryCun2"
            ),
            ercc,
            sirv
        )
    )

    res <- do.call(rbind, lapply(organism, function(org) {
        ann <- .annotation_table(org, recount3_url)
        x <- info[[org]]
        if (is.null(x)) {
            x <- ann[0, colnames(ercc)]
        }
        stopifnot(all(x$annotation %in% ann$annotation))
        ## Custom annotations at your own recount3_url, described by their
        ## annotation_index file
        ## Related to https://github.com/LieberInstitute/recount3/issues/16
        x <- rbind(
            x,
            ann[!ann$annotation %in% x$annotation, colnames(ercc)]
        )
        x <- x[match(ann$annotation, x$annotation), ]
        x$annotation_ext <- ann$annotation_ext
        for (type in c("gene", "exon")) {
            x[[paste0(type, "_gtf")]] <- vapply(
                x$annotation,
                function(annotation) {
                    locate_url_ann(
                        type = type,
                        organism = org,
                        annotation = annotation,
                        recount3_url = recount3_url
                    )
                },
                character(1),
                USE.NAMES = FALSE
            )
        }
        x$organism <- org
        x[, c(
            "organism",
            "annotation",
            "annotation_ext",
            "source",
            "version",
            "genome",
            "documentation",
            "gene_gtf",
            "exon_gtf"
        )]
    }))
    rownames(res) <- NULL
    return(res)
}
