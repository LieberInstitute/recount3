## The recount3 test files at http://snaptron.cs.jhu.edu are used by a few
## tests about collections and a custom recount3_url. Skip those tests when this server is not
## available.
skip_if_no_test_server <- function() {
    test_url <- "http://snaptron.cs.jhu.edu/data/temp/recount3/human/collections/geuvadis_smartseq/metadata/geuvadis_smartseq.recount_project.gz"
    available <- tryCatch(
        !httr::http_error(test_url, httr::timeout(10)),
        error = function(e) FALSE
    )
    testthat::skip_if_not(
        available,
        "The recount3 test files at http://snaptron.cs.jhu.edu are not available"
    )
}
