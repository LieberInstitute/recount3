test_that("annotation_info() describes all the annotations", {
    info <- annotation_info()
    expect_equal(
        nrow(info),
        sum(lengths(lapply(
            c("human", "mouse", "rat", "pig", "rabbit"),
            annotation_options
        )))
    )
    expect_false(anyNA(info$documentation))
    expect_true(all(is.na(info$genome[info$annotation %in% c("ercc", "sirv")])))
    expect_equal(
        subset(info, organism == "human" & annotation == "gencode_v26")$genome,
        "hg38"
    )
    expect_equal(
        annotation_info("rat")$gene_gtf[1],
        unname(locate_url_ann(organism = "rat", annotation = "ensembl"))
    )
    expect_equal(unique(annotation_info("mouse")$organism), "mouse")
})

test_that("the seqinfo table covers the expected sequences", {
    ## Main chromosomes, contigs named by their GenBank accession as in GENCODE,
    ## their UCSC names as in the BigWig files, and the spike-in controls
    si <- .recount3_seqinfo(
        c("chr1", "chrM", "GL000009.2", "chr14_GL000009v2_random", "ERCC-00002", "SIRV1", "not_a_sequence"),
        "human"
    )
    expect_equal(
        unname(Seqinfo::seqlengths(si)),
        c(248956422L, 16569L, 201709L, 201709L, 1061L, 12643L, NA)
    )
    expect_equal(
        unname(Seqinfo::isCircular(si)),
        c(FALSE, TRUE, FALSE, FALSE, FALSE, FALSE, NA)
    )
    expect_equal(
        unname(Seqinfo::genome(si)),
        c(rep("hg38", 4), NA, NA, NA)
    )
    for (organism in c("mouse", "rat", "pig", "rabbit")) {
        expect_true(Seqinfo::isCircular(.recount3_seqinfo("chrM", organism)))
    }
})

test_that("create_rse() fills the seqinfo and describes the annotation", {
    proj_info <- subset(
        available_projects(),
        project == "SRP009615" & project_type == "data_sources"
    )
    rse_gene <- create_rse(proj_info)
    si <- Seqinfo::seqinfo(rse_gene)
    expect_false(anyNA(Seqinfo::seqlengths(si)))
    expect_equal(unique(Seqinfo::genome(si)), "hg38")
    expect_true(Seqinfo::isCircular(si)[["chrM"]])
    expect_equal(
        S4Vectors::metadata(rse_gene)$annotation_info$annotation,
        "gencode_v26"
    )

    rse_jxn <- create_rse(proj_info, type = "jxn")
    expect_false(anyNA(Seqinfo::seqlengths(rse_jxn)))
    expect_null(S4Vectors::metadata(rse_jxn)$annotation_info)
})
