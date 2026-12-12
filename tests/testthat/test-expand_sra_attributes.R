test_that("expand_sra_attributes() matches attributes by name", {
    rse <- SummarizedExperiment::SummarizedExperiment(
        assays = list(counts = matrix(1:8, nrow = 2)),
        colData = S4Vectors::DataFrame(
            sra.sample_attributes = c(
                "age;;4|cell line;;SHSY5Y",
                "",
                NA,
                "cell line;;HeLa|age;;30|sex;;female"
            ),
            row.names = paste0("sample", 1:4)
        )
    )
    expanded <- expand_sra_attributes(rse)
    expect_equal(ncol(expanded), 4)
    expect_equal(
        expanded$sra_attribute.age,
        c("4", NA, NA, "30")
    )
    expect_equal(
        expanded$sra_attribute.cell_line,
        c("SHSY5Y", NA, NA, "HeLa")
    )
    expect_equal(
        expanded$sra_attribute.sex,
        c(NA, NA, NA, "female")
    )
    ## The original columns are kept
    expect_identical(
        expanded$sra.sample_attributes,
        rse$sra.sample_attributes
    )
})

test_that("expand_sra_attributes() combines repeated attributes", {
    rse <- SummarizedExperiment::SummarizedExperiment(
        assays = list(counts = matrix(1:2, nrow = 1)),
        colData = S4Vectors::DataFrame(
            sra.sample_attributes = c(
                "treatment;;drug A|treatment;;drug B",
                "treatment;;none"
            )
        )
    )
    expect_equal(
        expand_sra_attributes(rse)$sra_attribute.treatment,
        c("drug A|drug B", "none")
    )
})

test_that("expand_sra_attributes() warns when there is nothing to expand", {
    rse <- SummarizedExperiment::SummarizedExperiment(
        assays = list(counts = matrix(1:2, nrow = 1)),
        colData = S4Vectors::DataFrame(sra.sample_attributes = c("", NA))
    )
    expect_warning(
        res <- expand_sra_attributes(rse),
        "None of the samples have SRA attributes"
    )
    expect_identical(res, rse)

    rse_no_column <- SummarizedExperiment::SummarizedExperiment(
        assays = list(counts = matrix(1:2, nrow = 1))
    )
    expect_warning(
        expand_sra_attributes(rse_no_column),
        "was absent from the input"
    )
})

test_that("expand_sra_attributes() works with SRP017465", {
    ## Most samples from this project have empty SRA attributes, as reported
    ## at https://github.com/LieberInstitute/recount3/issues/35
    rse <- create_rse_manual("SRP017465", "data_sources/sra")
    expanded <- expand_sra_attributes(rse)
    expect_equal(ncol(expanded), ncol(rse))
    has_attributes <- nzchar(rse$sra.sample_attributes)
    expect_equal(sum(has_attributes), 2)
    expect_equal(
        unique(expanded$sra_attribute.cell_line[has_attributes]),
        "SHSY5Y"
    )
    expect_true(all(is.na(expanded$sra_attribute.cell_line[!has_attributes])))
})
