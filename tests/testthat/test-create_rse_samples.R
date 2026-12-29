## Tests for the 'samples' argument of create_rse() and create_rse_manual()
## See https://github.com/LieberInstitute/recount3/issues/11
test_bfc <- recount3_cache(
    system.file(
        "test_files",
        package = "recount3",
        mustWork = TRUE
    )
)

rse_DRP002835_all <- create_rse_manual(
    project = "DRP002835",
    annotation = "ercc",
    bfc = test_bfc,
    verbose = FALSE
)

test_that("samples keeps only the samples asked for, in their order", {
    ## The two samples of DRP002835, in the reverse order
    rev_samples <- rev(colnames(rse_DRP002835_all))
    rse_rev <- create_rse_manual(
        project = "DRP002835",
        annotation = "ercc",
        bfc = test_bfc,
        verbose = FALSE,
        samples = rev_samples
    )
    expect_equal(colnames(rse_rev), rev_samples)
    expect_equal(rse_rev$external_id, rev_samples)
    expect_equal(
        assay(rse_rev, "raw_counts"),
        assay(rse_DRP002835_all, "raw_counts")[, rev_samples]
    )
    expect_equal(
        as.data.frame(colData(rse_rev)),
        as.data.frame(colData(rse_DRP002835_all))[rev_samples, ]
    )
    expect_equal(S4Vectors::metadata(rse_rev)$samples, rev_samples)

    ## A single sample, through create_rse()
    rse_one <- create_rse(
        data.frame(
            project = "DRP002835",
            organism = "human",
            project_home = "data_sources/sra"
        ),
        annotation = "ercc",
        bfc = test_bfc,
        verbose = FALSE,
        samples = "DRR028130"
    )
    expect_equal(dim(rse_one), c(nrow(rse_DRP002835_all), 1L))
    expect_equal(
        assay(rse_one, "raw_counts"),
        assay(rse_DRP002835_all, "raw_counts")[, "DRR028130", drop = FALSE]
    )

    ## Without samples, the metadata has no samples entry, as before
    expect_null(S4Vectors::metadata(rse_DRP002835_all)$samples)
})

test_that("samples is checked", {
    expect_warning(
        rse_dup <- create_rse_manual(
            project = "DRP002835",
            annotation = "ercc",
            bfc = test_bfc,
            verbose = FALSE,
            samples = c("DRR028130", "DRR028130")
        ),
        "Dropping 1 duplicated sample"
    )
    expect_equal(colnames(rse_dup), "DRR028130")

    expect_error(
        create_rse_manual(
            project = "DRP002835",
            annotation = "ercc",
            bfc = test_bfc,
            verbose = FALSE,
            samples = c("DRR028130", "SRR000000")
        ),
        "SRR000000"
    )
    expect_error(
        create_rse_manual(
            project = "DRP002835",
            annotation = "ercc",
            bfc = test_bfc,
            verbose = FALSE,
            samples = 1:2
        ),
        "should be a <character> vector"
    )
    expect_error(
        create_rse_manual(
            project = "DRP002835",
            annotation = "ercc",
            bfc = test_bfc,
            verbose = FALSE,
            samples = character(0)
        ),
        "should be a <character> vector"
    )
})

test_that("read_counts() returns the samples in the order asked for", {
    counts_file <- file_retrieve(
        locate_url(
            "DRP002835",
            "data_sources/sra",
            type = "gene",
            annotation = "ercc"
        ),
        bfc = test_bfc,
        verbose = FALSE
    )
    rev_samples <- c("DRR028130", "DRR028129")
    expect_equal(
        colnames(read_counts(counts_file, samples = rev_samples)),
        rev_samples
    )
})

test_that("samples without counts for an annotation are dropped", {
    metadata <- data.frame(external_id = c("a", "b", "c"))
    write_counts <- function(samples) {
        f <- tempfile(fileext = ".gz")
        con <- gzfile(f, "w")
        on.exit(close(con))
        writeLines(c("##annotation=G050", "##date.generated=x", paste(c("gene_id", samples), collapse = "\t"), paste(c("g1", rep(1, length(samples))), collapse = "\t")), con)
        f
    }
    keep <- function(f, samples = NULL) {
        .keep_with_counts(metadata, f, samples, "gene", "gencode_v50", "SRP1")
    }
    expect_silent(all <- keep(write_counts(c("c", "b", "a"))))
    expect_equal(all, metadata)
    expect_warning(some <- keep(write_counts(c("c", "a"))), "Dropping 1 of the 3 samples.*doesn't")
    expect_equal(some$external_id, c("a", "c"))
    ## read_counts() has the error for the samples that the user asked for
    f <- write_counts("a")
    expect_equal(keep(f, samples = "b"), metadata)
    expect_error(read_counts(f, samples = "b"), "Invalid sample name")
    expect_error(keep(write_counts("d")), "None of the samples")
    expect_error(keep(NA_character_), "There are no gene counts")
})
