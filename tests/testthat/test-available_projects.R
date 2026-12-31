test_that("number of available projects by organism works", {
    ## The number of projects at the default recount3_url can increase as new
    ## data is added to recount3, so we check that we have at least as many
    ## projects as on 2026-12-12
    human_projects <- available_projects("human")
    expect_equal(ncol(human_projects), 6)
    expect_gte(nrow(human_projects), 8882)
    expect_true(all(
        c(
            "data_sources/sra",
            "data_sources/gtex",
            "data_sources/tcga",
            "data_sources/ANSWER_ALS",
            "data_sources/TARGET_ALS",
            "data_sources/ega",
            "data_sources/LIBD"
        ) %in% human_projects$project_home
    ))
    mouse_projects <- available_projects("mouse")
    expect_equal(ncol(mouse_projects), 6)
    expect_gte(nrow(mouse_projects), 10116)

    ## Rat, pig, and rabbit data
    ## suppressWarnings() is used since "data_sources/NEUMORA" is listed for
    ## rat but its files are not available as of 2026-12-12
    rat_projects <- suppressWarnings(available_projects("rat"))
    expect_gte(nrow(rat_projects), 1)
    expect_equal(unique(rat_projects$organism), "rat")
    pig_projects <- available_projects("pig")
    expect_gte(nrow(pig_projects), 2)
    expect_equal(unique(pig_projects$organism), "pig")
    rabbit_projects <- available_projects("rabbit")
    expect_gte(nrow(rabbit_projects), 3)
    expect_equal(unique(rabbit_projects$organism), "rabbit")

    ## Test https://idies.jhu.edu/recount3/data URLs, which have the projects
    ## from the original recount3 release: 8,742 for human and 10,088 for mouse.
    ## Since 2026-12-30 the mouse list can also have the projects added later, so
    ## we check that we have at least the original ones.
    human_idies <- available_projects(
        "human",
        recount3_url = "https://idies.jhu.edu/recount3/data"
    )
    expect_equal(ncol(human_idies), 6)
    expect_gte(nrow(human_idies), 8742)
    mouse_idies <- available_projects(
        "mouse",
        recount3_url = "https://idies.jhu.edu/recount3/data"
    )
    expect_equal(ncol(mouse_idies), 6)
    expect_gte(nrow(mouse_idies), 10088)

    ## Note that https://idies.jhu.edu/recount3/data actually redirects to
    ## https://data.idies.jhu.edu/recount3/data/
    expect_equal(
        available_projects(
            "human",
            recount3_url = "https://data.idies.jhu.edu/recount3/data/"
        ),
        human_idies
    )
})

test_that("project homes without metadata files are dropped", {
    expect_warning(
        human_sra <- available_projects(
            "human",
            available_homes = c("data_sources/sra", "data_sources/random")
        ),
        "doesn't have a metadata file"
    )
    expect_equal(unique(human_sra$project_home), "data_sources/sra")
    expect_error(
        suppressWarnings(available_projects(
            "human",
            available_homes = "data_sources/random"
        )),
        "There are no project homes with a metadata file"
    )
})
