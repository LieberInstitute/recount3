## Helper functions for checking the URLs of the recount3 servers, so we can
## tell a file that doesn't exist (like a 404 error) apart from a server that
## is not available right now (like a 503 error or no connection).
## See https://github.com/LieberInstitute/recount3/issues/59

## The recount3 servers (mirrors) with all the recount3 data
.recount3_mirrors <- c(
    "http://duffel.rail.bio/recount3",
    "https://recount-opendata.s3.amazonaws.com/recount3/release"
)

## Check the status of a URL. Returns a list with:
## * ok: whether the URL exists and is available
## * server_down: whether the server responded with a 5xx status code or
##   could not be reached at all
## * reason: the HTTP status, or the connection error message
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
        reason = httr::http_status(res)$message
    )
}

## The bullets explaining that a server is not available, with suggestions.
## They are formatted here (and their braces escaped) so they can be used in
## the cli messages of other functions.
.server_down_bullets <- function(url, reason) {
    server <- sub("^(https?://[^/]+).*$", "\\1", url)
    others <- .recount3_mirrors[!startsWith(url, .recount3_mirrors)]
    bullets <- c(
        "x" = "The server at {.url {server}} is not available right now:
        {reason}",
        "i" = "This is usually temporary, so please try again later.",
        "i" = "You can also use another {.pkg recount3} server with
        {.code options(recount3_url = \"{others[1]}\")}.",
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
