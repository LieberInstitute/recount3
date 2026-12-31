test_that("citation works", {
    expect_equal(length(citation("recount3")), 3)
    ## The documentation website prints the second and third ones
    expect_equal(citation("recount3")[2]$doi, "10.1186/s13059-021-02533-6")
    expect_equal(citation("recount3")[3]$doi, "10.5281/zenodo.25820933")
})
