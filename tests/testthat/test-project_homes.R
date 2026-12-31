test_that("Default project homes by organism", {
    ## More project homes can be added to recount3 over time
    expect_true(all(
        c(
            "data_sources/sra",
            "data_sources/gtex",
            "data_sources/tcga",
            "data_sources/ANSWER_ALS",
            "data_sources/TARGET_ALS",
            "data_sources/ega",
            "data_sources/LIBD"
        ) %in% project_homes("human")
    ))
    expect_true("data_sources/sra" %in% project_homes("mouse"))
    expect_true("data_sources/sra" %in% project_homes("rat"))
    expect_true("data_sources/sra" %in% project_homes("pig"))
    expect_true("data_sources/sra" %in% project_homes("rabbit"))

    ## The original recount3 release. IDIES can also have the data sources that
    ## were added later, so we check that we have at least the original ones.
    expect_true(all(
        c(
            "data_sources/sra",
            "data_sources/gtex",
            "data_sources/tcga"
        ) %in%
            project_homes(
                "human",
                recount3_url = "https://data.idies.jhu.edu/recount3/data"
            )
    ))
    expect_error(
        project_homes(recount3_url = file.path(tempdir(), "random")),
        "is not a valid supported URL"
    )
    expect_equal(project_homes(recount3_url = tempdir()), character(0))
})
