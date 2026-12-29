test_bfc <- recount3_cache(
    system.file(
        "test_files",
        package = "recount3",
        mustWork = TRUE
    )
)
test_url <-
    "http://duffel.rail.bio/recount3/human/data_sources/sra/metadata/35/DRP002835/sra.recount_project.DRP002835.MD.gz"

test_that("caching recount3 files", {
    expect_equivalent(
        file_retrieve(test_url, test_bfc),
        BiocFileCache::bfcrpath(test_bfc, test_url)
    )

    expect_equal(file_retrieve(tempdir()), tempdir())
    expect_error(
        file_retrieve(test_url, bfc = tempdir()),
        "should be a <BiocFileCache> object"
    )
    expect_warning(
        file_retrieve("http://idies.jhu.edu/recount4"),
        "does not exist or is not available"
    )
})

test_that("cached files that changed on the recount3 servers are detected", {
    f <- tempfile()
    writeLines("cached", f)
    size <- file.size(f)
    url <- "http://duffel.rail.bio/recount3/human/homes_index"
    before <- file.mtime(f) - 3600
    after <- file.mtime(f) + 3600
    expect_false(.has_changed(f, url, list(size = size, modified = before)))
    expect_true(.has_changed(f, url, list(size = size, modified = after)))
    expect_true(.has_changed(f, url, list(size = size + 1, modified = before)))
    ## When the server doesn't say it
    expect_false(.has_changed(f, url, list(size = NA, modified = NA)))
    expect_false(.has_changed(f, url, list(ok = TRUE)))
    ## Other servers, and files that are not in the cache any more
    expect_false(.has_changed(
        f,
        "https://example.org/recount3/human/homes_index",
        list(size = size + 1, modified = after)
    ))
    expect_false(.has_changed(tempfile(), url, list(size = 1, modified = after)))
})

test_that("cached files that changed are downloaded again", {
    url <- "http://duffel.rail.bio/recount3/human/homes_index"
    skip_if_not(.url_status(url)$ok, "The recount3 server is not available")
    bfc <- recount3_cache(tempfile("recount3_cache"))
    f <- file_retrieve(url, bfc, verbose = FALSE)
    right <- readLines(f)
    writeLines("an old version", f)
    expect_message(
        f2 <- file_retrieve(url, bfc, verbose = FALSE),
        "has changed since it was cached"
    )
    expect_equal(readLines(f2), right)
    expect_no_message(f3 <- file_retrieve(url, bfc, verbose = FALSE))
    expect_equal(f3, f2)
    expect_equal(nrow(BiocFileCache::bfcinfo(bfc)), 1)
})
