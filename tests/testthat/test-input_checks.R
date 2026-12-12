## Tests for the errors when the user supplies invalid inputs
## See https://github.com/LieberInstitute/recount3/issues/51

fake_rse <- function(assay_name = "raw_counts") {
    assays <- list(matrix(c(10, 20, 30, 40), nrow = 2))
    names(assays) <- assay_name
    SummarizedExperiment::SummarizedExperiment(
        assays = assays,
        rowRanges = GenomicRanges::GRanges(c("chr1:1-10", "chr1:21-30")),
        colData = S4Vectors::DataFrame(
            external_id = c("s1", "s2"),
            recount_qc.bc_auc.all_reads_all_bases = c(1e6, 2e6),
            recount_qc.star.average_mapped_length = c(100, 100),
            recount_qc.star.all_mapped_reads = c(1e4, 2e4),
            recount_seq_qc.avg_len = c(50, 50)
        )
    )
}

test_that("transform_counts() and compute_read_counts() check their inputs", {
    rse <- fake_rse()
    expect_error(
        transform_counts(matrix(1:4, 2)),
        class = "rlang_error",
        regexp = "should be a .*RangedSummarizedExperiment"
    )
    expect_error(
        transform_counts(fake_rse("counts")),
        class = "rlang_error",
        regexp = "raw_counts"
    )
    expect_error(
        transform_counts(rse, round = "yes"),
        class = "rlang_error",
        regexp = "should be `TRUE` or `FALSE`"
    )
    expect_error(
        transform_counts(rse, targetSize = c(1, 2)),
        class = "rlang_error",
        regexp = "targetSize.*single number"
    )
    expect_error(
        compute_read_counts(matrix(1:4, 2)),
        class = "rlang_error",
        regexp = "should be a .*RangedSummarizedExperiment"
    )
    expect_error(
        compute_read_counts(rse, avg_mapped_read_length = "not_a_column"),
        class = "rlang_error",
        regexp = "not_a_column"
    )
    ## Valid inputs still work
    expect_equal(dim(transform_counts(rse)), c(2L, 2L))
    expect_equal(dim(compute_read_counts(rse)), c(2L, 2L))
})

test_that("compute_scale_factors() and is_paired_end() check the columns", {
    x <- SummarizedExperiment::colData(fake_rse())
    expect_error(
        compute_scale_factors(x[, -2]),
        class = "rlang_error",
        regexp = "recount_qc.bc_auc.all_reads_all_bases"
    )
    expect_error(
        compute_scale_factors(x, L = "100"),
        class = "rlang_error",
        regexp = "single number"
    )
    expect_error(
        is_paired_end(x[, -5]),
        class = "rlang_error",
        regexp = "recount_seq_qc.avg_len"
    )
})

test_that("create_rse() checks project_info", {
    expect_error(
        create_rse("SRP009615"),
        class = "rlang_error",
        regexp = "should be a .*data.frame"
    )
    two_rows <- data.frame(
        project = c("a", "b"),
        project_home = "data_sources/sra",
        organism = "human"
    )
    expect_error(
        create_rse(two_rows),
        class = "rlang_error",
        regexp = "should have one row"
    )
    expect_error(
        create_rse(two_rows[1, c("project", "organism")]),
        class = "rlang_error",
        regexp = "project_home"
    )
})

test_that("read_metadata() checks metadata_files", {
    expect_error(
        read_metadata(1),
        class = "rlang_error",
        regexp = "character"
    )
    expect_error(
        read_metadata(c(a = "not_a_file.MD.gz")),
        class = "rlang_error",
        regexp = "not_a_file"
    )
    metadata_file <- tempfile(fileext = ".MD")
    writeLines("rail_id\texternal_id\tstudy", metadata_file)
    expect_error(
        read_metadata(metadata_file),
        class = "rlang_error",
        regexp = "should be named"
    )
})

test_that("create_hub() checks x", {
    expect_error(
        create_hub(1),
        class = "rlang_error",
        regexp = "data.frame"
    )
    x <- data.frame(
        external_id = c("s1", "s2"),
        project = "p",
        organism = c("human", "mouse"),
        file_source = "sra",
        project_home = "data_sources/sra"
    )
    expect_error(
        create_hub(x[, -1]),
        class = "rlang_error",
        regexp = "external_id"
    )
    expect_error(
        create_hub(x),
        class = "rlang_error",
        regexp = "same organism"
    )
})
