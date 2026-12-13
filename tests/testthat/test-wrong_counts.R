## Related to https://github.com/LieberInstitute/recount3/issues/62

test_that("the list of projects with wrong counts is valid", {
    wrong <- .wrong_counts_projects()
    expect_equal(colnames(wrong), c("organism", "project_home", "project"))
    expect_false(anyDuplicated(wrong) > 0)
    expect_true(all(wrong$organism == "mouse"))
    expect_true(all(wrong$project_home == "data_sources/sra"))
    expect_true(all(grepl("[35]$", wrong$project)))
    ## The project reported in the issue
    expect_true("SRP170963" %in% wrong$project)
})

test_that("create_rse_manual() warns about projects with wrong counts", {
    test_bfc <- recount3_cache(
        system.file("test_files", package = "recount3", mustWork = TRUE)
    )
    ## Pretend that the counts of the DRP002835 test project are wrong
    local_mocked_bindings(.wrong_counts_projects = function() {
        data.frame(
            organism = "human",
            project_home = "data_sources/sra",
            project = "DRP002835"
        )
    })
    expect_warning(
        rse <- create_rse_manual(
            project = "DRP002835",
            annotation = "ercc",
            bfc = test_bfc,
            verbose = FALSE
        ),
        "wrong values"
    )
    expect_s4_class(rse, "RangedSummarizedExperiment")
    expect_warning(
        create_rse_manual(
            project = "DRP002835",
            annotation = "ercc",
            type = "exon",
            bfc = test_bfc,
            verbose = FALSE
        ),
        "issues/62"
    )

    ## No warning for other projects
    local_mocked_bindings(.wrong_counts_projects = function() {
        data.frame(
            organism = "mouse",
            project_home = "data_sources/sra",
            project = "DRP002835"
        )
    })
    expect_no_warning(
        create_rse_manual(
            project = "DRP002835",
            annotation = "ercc",
            bfc = test_bfc,
            verbose = FALSE
        )
    )
})
