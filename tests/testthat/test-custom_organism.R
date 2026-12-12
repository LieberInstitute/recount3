## Related to https://github.com/LieberInstitute/recount3/issues/16

test_that("Custom organisms and annotations need your own recount3_url", {
    expect_error(annotation_options("zebrafish"), "Other organisms only work")
    expect_error(
        locate_url("DRP002835", "data_sources/sra", organism = "zebrafish"),
        "Other organisms only work"
    )
    expect_error(
        annotation_ext("human", "gencode_v40"),
        "Other annotations only work"
    )
    expect_error(
        annotation_options("zebra fish", recount3_url = tempdir()),
        "should only have letters"
    )
    expect_error(annotation_options(c("human", "mouse")), "one organism")
    expect_error(
        annotation_options("zebrafish", recount3_url = tempdir()),
        "Could not find any annotations"
    )
    ## Partial matches still work, as with match.arg()
    expect_equal(annotation_ext("hu", "fantom"), "F006")
})

test_that("create_rse() works with a custom organism and annotation", {
    root <- make_custom_organism()
    on.exit(unlink(dirname(root), recursive = TRUE), add = TRUE)

    ## The annotations are found from the gene GTF files
    expect_equal(annotation_options("zebrafish", recount3_url = root), "Z011")
    expect_equal(
        annotation_ext("zebrafish", "Z011", recount3_url = root),
        "Z011"
    )
    info <- annotation_info("zebrafish", recount3_url = root)
    expect_equal(info$annotation, "Z011")
    expect_true(file.exists(info$gene_gtf))

    proj <- available_projects("zebrafish", recount3_url = root)
    expect_equal(proj$organism, "zebrafish")
    expect_equal(proj$n_samples, 2L, ignore_attr = TRUE)

    rse <- create_rse(proj, recount3_url = root, verbose = FALSE)
    expect_s4_class(rse, "RangedSummarizedExperiment")
    expect_equal(dim(rse), c(92L, 2L))
    expect_equal(S4Vectors::metadata(rse)$organism, "zebrafish")
    expect_equal(S4Vectors::metadata(rse)$annotation_info$annotation, "Z011")

    rse_exon <- create_rse(proj, type = "exon", recount3_url = root,
        verbose = FALSE)
    expect_equal(ncol(rse_exon), 2L)

    ## A custom annotation for a recount3 organism is added to its options
    human_gtf <- file.path(root, "human", "annotations", "gene_sums")
    dir.create(human_gtf, recursive = TRUE)
    file.create(file.path(human_gtf, "human.gene_sums.G047.gtf.gz"))
    expect_equal(
        annotation_options("human", recount3_url = root),
        c(annotation_options("human"), "G047")
    )
})

test_that("annotation_index files name and describe custom annotations", {
    root <- make_custom_organism()
    on.exit(unlink(dirname(root), recursive = TRUE), add = TRUE)
    index <- file.path(root, "zebrafish", "annotation_index")

    writeLines(
        c(
            "annotation\tannotation_ext\tsource\tversion\tgenome",
            "ensembl\tZ011\tEnsembl\t111\tdanRer11"
        ),
        index
    )
    expect_equal(annotation_options("zebrafish", recount3_url = root), "ensembl")
    info <- annotation_info("zebrafish", recount3_url = root)
    expect_equal(info$source, "Ensembl")
    expect_equal(info$genome, "danRer11")
    expect_true(is.na(info$documentation))

    proj <- available_projects("zebrafish", recount3_url = root)
    rse <- create_rse(proj, annotation = "ensembl", recount3_url = root,
        verbose = FALSE)
    expect_equal(S4Vectors::metadata(rse)$annotation, "ensembl")
    expect_equal(nrow(rse), 92L)

    writeLines(c("name\text", "ensembl\tZ011"), index)
    expect_error(
        annotation_options("zebrafish", recount3_url = root),
        "missing the \"annotation\" and \"annotation_ext\" columns"
    )
})
