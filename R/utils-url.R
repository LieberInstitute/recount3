## Helper functions for checking the URLs of the recount3 servers, so we can
## tell a file that doesn't exist (like a 404 error) apart from a server that
## is not available right now (like a 503 error or no connection).
## See https://github.com/LieberInstitute/recount3/issues/59

## The recount3 servers:
## * duffel: the default recount3_url. It provides permalinks that, since
##   January 2023, redirect all the recount3 files to AWS. See
##   https://github.com/nellore/digitalocean-duffel/commit/6004428e. If the
##   file is not available on AWS, duffel returns a 404 error.
## * aws: the Registry of Open Data on AWS, with all the recount3 data.
## * idies: SciServer from IDIES at JHU, with only the data from the original
##   recount3 release for human and mouse.
.recount3_servers <- c(
    duffel = "http://duffel.rail.bio/recount3",
    aws = "https://recount-opendata.s3.amazonaws.com/recount3/release",
    idies = "https://data.idies.jhu.edu/recount3/data"
)

## Which recount3 server a URL is from: "duffel", "aws", "idies", or "other"
.recount3_server <- function(url) {
    hosts <- c(
        duffel = "duffel.rail.bio",
        aws = "recount-opendata.s3.amazonaws.com",
        idies = "idies.jhu.edu"
    )
    host <- sub("^https?://([^/]+).*$", "\\1", url)
    found <- names(hosts)[host == hosts | endsWith(host, paste0(".", hosts))]
    if (length(found) == 0) "other" else found[1]
}

## Check the status of a URL. Returns a list with:
## * ok: whether the URL exists and is available
## * server_down: whether the server responded with a 5xx status code or
##   could not be reached at all
## * reason: the HTTP status, or the connection error message
## * size and modified: the size in bytes of the file and when it was last
##   modified, if the server says it, or NA
.url_status <- function(url) {
    ## Local paths (or anything else that is not a URL) can't be from a
    ## server that is down
    if (!grepl("^https?://", url)) {
        return(list(ok = FALSE, server_down = FALSE, reason = "not a URL"))
    }
    res <- tryCatch(
        httr::HEAD(url),
        error = function(e) e
    )
    if (inherits(res, "error")) {
        return(list(
            ok = FALSE,
            server_down = TRUE,
            reason = conditionMessage(res)
        ))
    }
    status <- httr::status_code(res)
    list(
        ok = status < 400,
        server_down = status >= 500,
        reason = httr::http_status(res)$message,
        size = .header(res, "content-length", as.numeric),
        modified = .header(res, "last-modified", httr::parse_http_date)
    )
}

## A header of a response, or NA
.header <- function(res, name, convert) {
    value <- httr::headers(res)[[name]]
    if (is.null(value)) {
        return(NA)
    }
    suppressWarnings(convert(value))
}

## Whether a file from the recount3 servers has changed since it was cached.
## Some files were corrected after the original recount3 release, such as the
## ones from https://github.com/LieberInstitute/recount3/issues/62, and
## BiocFileCache::bfcrpath() doesn't check it. The files from other servers are
## not checked since they might always have a new date.
.has_changed <- function(cached_file, url, url_status) {
    if (.recount3_server(url) == "other" || !file.exists(cached_file)) {
        return(FALSE)
    }
    info <- file.info(cached_file)
    isTRUE(url_status$size != info$size) ||
        isTRUE(url_status$modified > info$mtime)
}

## The bullets explaining that a server is not available, with suggestions.
## They are formatted here (and their braces escaped) so they can be used in
## the cli messages of other functions.
.server_down_bullets <- function(url, reason) {
    server <- sub("^(https?://[^/]+).*$", "\\1", url)
    which_server <- .recount3_server(url)
    duffel <- .recount3_servers[["duffel"]]
    aws <- .recount3_servers[["aws"]]
    idies <- .recount3_servers[["idies"]]
    use_aws <- c(
        "i" = "You can use the {.pkg recount3} files on AWS directly with
        {.code options(recount3_url = \"{aws}\")}."
    )
    use_idies <- c(
        "i" = "You can also use the IDIES mirror with
        {.code options(recount3_url = \"{idies}\")}, which only has the data
        from the original {.pkg recount3} release for human and mouse."
    )
    ## IDIES only has the human and mouse data from the original release
    if (grepl("/(rat|pig|rabbit)/", url)) {
        use_idies <- NULL
    }
    suggestions <- switch(which_server,
        duffel = c(
            "i" = "{.url {server}} redirects to the {.pkg recount3} files on
            AWS (since January 2023), so the problem might be with either of
            them.",
            use_aws,
            use_idies
        ),
        aws = c(
            use_idies,
            "i" = "Note that {.url {duffel}} (the
            default {.arg recount3_url}) redirects to AWS, so it won't help."
        ),
        idies = use_aws,
        c(use_aws, use_idies)
    )
    bullets <- c(
        "x" = "The server at {.url {server}} is not available right now:
        {reason}",
        "i" = "This is usually temporary, so please try again later.",
        suggestions,
        "i" = "Check {.url https://rna.recount.bio/docs/raw-files.html} for
        all the {.pkg recount3} servers."
    )
    formatted <- vapply(
        bullets,
        cli::format_inline,
        character(1),
        .envir = environment()
    )
    formatted <- gsub("}", "}}", gsub("{", "{{", formatted, fixed = TRUE),
        fixed = TRUE
    )
    names(formatted) <- names(bullets)
    formatted
}
