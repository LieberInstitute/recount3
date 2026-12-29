#' Download a remote file and cache it to re-use later
#'
#' The files that are already in the cache are downloaded again if they changed
#' on the `recount3` servers, as some files were corrected after the original
#' `recount3` release. See <https://rna.recount.bio/docs/whats-new.html>.
#'
#' @param url A `character(1)` with the file URL or the actual local path in
#' which case, it won't be cached. If `length(url) > 1` , this function
#' will be used recursively.
#' @param bfc A [BiocFileCache-class][BiocFileCache::BiocFileCache-class]
#' object where the files will be cached to, typically created by
#' `recount3_cache()`.
#' @param verbose A `logical(1)` indicating whether to show messages with
#' updates.
#'
#' @return A `character(1)` with the path to the cached file.
#' @export
#' @importFrom BiocFileCache bfcrpath
#' @importFrom methods is
#' @family internal functions for accessing the recount3 data
#' @examples
#'
#' ## Download the metadata file for project SRP009615
#' url_SRP009615_meta <- locate_url(
#'     "SRP009615",
#'     "data_sources/sra"
#' )
#' local_SRP009615_meta <- file_retrieve(
#'     url = url_SRP009615_meta
#' )
#' local_SRP009615_meta
#'
#' ## Download the gene counts file for project SRP009615
#' url_SRP009615_gene <- locate_url(
#'     "SRP009615",
#'     "data_sources/sra",
#'     type = "gene"
#' )
#' local_SRP009615_gene <- file_retrieve(
#'     url = url_SRP009615_gene
#' )
#' local_SRP009615_gene
file_retrieve <-
    function(
        url,
        bfc = recount3_cache(),
        verbose = getOption("recount3_verbose", TRUE)
    ) {
        ## In case you are working with more than one url (like with metadata)
        if (length(url) > 1) {
            return(vapply(
                url,
                file_retrieve,
                character(1),
                bfc = bfc,
                verbose = verbose
            ))
        }

        ## In case the url is a local file, there's no need to cache it then
        if (file.exists(url)) {
            return(url)
        } else {
            url_status <- .url_status(url)
            ## When the server is not available right now (such as a 503
            ## error), use the cached file if there is one, or explain why
            ## the file can't be downloaded.
            ## See https://github.com/LieberInstitute/recount3/issues/59
            if (!url_status$ok && url_status$server_down) {
                .check_bfc(bfc)
                cached <- BiocFileCache::bfcquery(
                    bfc,
                    url,
                    field = "rname",
                    exact = TRUE
                )
                if (nrow(cached) > 0) {
                    cli::cli_inform(c(
                        "!" = "Using the cached copy of {basename(url)} since
                        the server is not available right now:
                        {url_status$reason}"
                    ))
                    res <- unname(BiocFileCache::bfcrpath(
                        bfc,
                        rids = cached$rid[1]
                    ))
                    names(res) <- names(url)
                    return(res)
                }
                cli::cli_abort(c(
                    "Could not download {.url {url}}.",
                    .server_down_bullets(url, url_status$reason)
                ))
            }
            if (!url_status$ok) {
                ## The recount_seq_qc and recount_pred metadata files are not
                ## available for all projects, such as GTEx and TCGA
                ## (recount_pred) or projects processed after the original
                ## recount3 release (both), so don't warn about them
                if (!grepl("\\.recount_pred\\.|\\.recount_seq_qc\\.", url)) {
                    cli::cli_warn(
                        "This {.arg url} does not exist or is not available:
                        {.url {url}}."
                    )
                }
                res <- as.character(NA)
                names(res) <- names(url)
                return(res)
            }
        }

        .check_bfc(bfc)
        ## Download again the files that changed on the recount3 servers
        cached <- BiocFileCache::bfcquery(
            bfc,
            url,
            field = "rname",
            exact = TRUE
        )
        cached_file <- if (nrow(cached) == 1) {
            unname(BiocFileCache::bfcrpath(bfc, rids = cached$rid))
        }
        if (!is.null(cached_file) && !is.na(cached_file) &&
            .has_changed(cached_file, url, url_status)) {
            cli::cli_inform(c(
                "!" = "{basename(url)} has changed since it was cached:
                downloading the new version."
            ))
            BiocFileCache::bfcdownload(bfc, cached$rid, ask = FALSE)
        }
        if (verbose) {
            cli::cli_inform(c("i" = "{format(Sys.time())} caching file {basename(url)}."))
        }
        res <- BiocFileCache::bfcrpath(
            bfc,
            url,
            exact = TRUE
        )
        names(res) <- names(url)
        return(res)
    }
