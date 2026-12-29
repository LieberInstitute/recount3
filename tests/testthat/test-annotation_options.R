test_that("Annotation options by organism", {
    expect_equal(
        annotation_options("human"),
        c(
            "gencode_v26",
            "gencode_v29",
            "fantom6_cat",
            "refseq",
            "gencode_v50",
            "refseq_r202611",
            "ercc",
            "sirv"
        )
    )
    expect_equal(
        annotation_options("mouse"),
        c("gencode_v23", "gencode_v25", "ercc", "sirv")
    )
    for (organism in c("rat", "pig", "rabbit")) {
        expect_equal(annotation_options(organism), c("ensembl", "ercc", "sirv"))
    }
    expect_error(annotation_options("dog"), "should be one of")
})
