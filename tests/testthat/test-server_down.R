## Tests for when a recount3 server is not available, such as a 503 error
## See https://github.com/LieberInstitute/recount3/issues/59

server_down <- function(url) {
    list(
        ok = FALSE,
        server_down = TRUE,
        reason = "Server error: (503) Service Unavailable"
    )
}
not_found <- function(url) {
    list(
        ok = FALSE,
        server_down = FALSE,
        reason = "Client error: (404) Not Found"
    )
}

test_that(".url_status() detects servers that can't be reached", {
    ## A local path is not a server that is down
    expect_false(.url_status(file.path(tempdir(), "random"))$server_down)

    ## Nothing is listening on this port
    res <- .url_status("http://127.0.0.1:9/recount3/human/homes_index")
    expect_false(res$ok)
    expect_true(res$server_down)
})

test_that("project_homes() explains when the server is not available", {
    local_mocked_bindings(.url_status = server_down)
    expect_error(
        project_homes(
            "human",
            recount3_url = "http://recount3.example.org/server_down"
        ),
        class = "rlang_error",
        regexp = "not available right now"
    )
    ## Suggest another recount3 server. project_homes() saves the project
    ## homes it found in an option, so remove it for this test.
    duffel_option <- "recount3_organism_human_project_homes_URL_http://duffel.rail.bio/recount3"
    old_options <- options(stats::setNames(list(NULL), duffel_option))
    on.exit(options(old_options), add = TRUE)
    expect_error(
        project_homes(
            "human",
            recount3_url = "http://duffel.rail.bio/recount3"
        ),
        regexp = "recount-opendata.s3.amazonaws.com"
    )

    ## A missing homes_index file still means that recount3_url is not valid
    local_mocked_bindings(.url_status = not_found)
    expect_error(
        project_homes(
            "human",
            recount3_url = "http://recount3.example.org/not_found"
        ),
        regexp = "not a valid supported URL"
    )
})

test_that("file_retrieve() uses the cache when the server is not available", {
    bfc <- BiocFileCache::BiocFileCache(tempfile(), ask = FALSE)
    url <- "http://recount3.example.org/recount3/human/test.txt"
    local_file <- tempfile(fileext = ".txt")
    writeLines("cached", local_file)
    BiocFileCache::bfcadd(bfc, rname = url, fpath = local_file)

    local_mocked_bindings(.url_status = server_down)
    expect_message(
        cached <- file_retrieve(url, bfc = bfc, verbose = FALSE),
        "Using the cached copy"
    )
    expect_equal(readLines(cached), "cached")

    ## Without a cached copy, explain why the file can't be downloaded
    expect_error(
        file_retrieve(
            "http://recount3.example.org/recount3/human/other.txt",
            bfc = bfc
        ),
        class = "rlang_error",
        regexp = "not available right now"
    )

    ## A file that doesn't exist still returns NA with a warning
    local_mocked_bindings(.url_status = not_found)
    expect_warning(
        missing <- file_retrieve(
            "http://recount3.example.org/recount3/human/missing.txt",
            bfc = bfc
        ),
        "does not exist"
    )
    expect_true(is.na(missing))
})
