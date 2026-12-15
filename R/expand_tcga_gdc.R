#' Add the current GDC information to TCGA samples
#'
#' This function matches the TCGA samples of a
#' [RangedSummarizedExperiment-class][SummarizedExperiment::RangedSummarizedExperiment-class]
#' object made by `create_rse()` to the current data of the
#' [NCI Genomic Data Commons](https://gdc.cancer.gov/) (GDC), using the
#' [GDC API](https://docs.gdc.cancer.gov/API/Users_Guide/Getting_Started/).
#' It adds the current GDC file and case identifiers to the `colData()`, as
#' well as the case information listed in `fields`, such as clinical data.
#'
#' The TCGA data in `recount3` was processed from the files that were
#' available at the GDC in 2019. The `external_id` of each TCGA sample in
#' `recount3` is the GDC file UUID of that time, also available in
#' `tcga.gdc_file_id`. These files were in the GDC Legacy Archive, which is no
#' longer available, and the RNA-seq files currently at the GDC have different
#' UUIDs. Similarly, some GDC fields have been renamed since then: for
#' example, `demographic.gender` is now `demographic.sex_at_birth`. Thus, you
#' can't match the `recount3` TCGA samples to the current GDC data by their
#' UUIDs, and the `tcga.gdc_*` columns of `colData()` reflect the GDC data
#' from 2019.
#'
#' The TCGA barcodes don't change, so this function matches the samples by
#' them:
#'
#' * the aliquot barcode in `tcga.tcga_barcode`, such as
#'   `TCGA-W5-AA30-11A-11R-A41I-07`, is matched to the current GDC
#'   `STAR - Counts` gene expression files of the same aliquot, and
#' * the patient barcode, which is the first 12 characters of the aliquot
#'   barcode, such as `TCGA-W5-AA30`, is matched to the GDC case
#'   `submitter_id`.
#'
#' Some aliquots processed by `recount3` are no longer at the GDC, so their
#' `gdc_current.file_id` is `NA`. If the GDC has more than one file for an
#' aliquot, their UUIDs are combined with `"|"`.
#'
#' The `fields` can be any GDC case field that has one value per case, which
#' are the case fields (like `disease_type`) and the `demographic.*` fields,
#' as well as the `diagnoses.*` fields. A case can have more than one
#' diagnosis, so the values of the diagnosis where
#' `diagnoses.diagnosis_is_primary_disease` is `TRUE` are used, or of the only
#' diagnosis of a case. Otherwise, the `diagnoses.*` values are `NA`. You can
#' find the names of the GDC case fields at
#' <https://docs.gdc.cancer.gov/Data_Dictionary/viewer/> or with
#' `jsonlite::fromJSON("https://api.gdc.cancer.gov/cases/_mapping")$fields`.
#'
#' The GDC data changes between data releases, so the GDC data release used is
#' stored in `metadata(rse)$gdc_current`, along with the date of the query.
#' This function needs internet access to the GDC API.
#'
#' @param rse A [RangedSummarizedExperiment-class][SummarizedExperiment::RangedSummarizedExperiment-class]
#' object created by `create_rse()` or `create_rse_manual()` for a TCGA
#' project.
#' @param fields A `character()` with the GDC case fields to add.
#' @param gdc_url A `character(1)` with the URL of the GDC API.
#' @inheritParams create_rse_manual
#'
#' @return A [RangedSummarizedExperiment-class][SummarizedExperiment::RangedSummarizedExperiment-class]
#' object with the columns `gdc_current.file_id`, `gdc_current.case_id`, and
#' `gdc_current.<field>` for each of the `fields` added to its `colData()`.
#' @export
#' @importFrom SummarizedExperiment colData<-
#' @importFrom jsonlite fromJSON toJSON
#' @importFrom httr POST GET
#' @references
#'
#' <https://docs.gdc.cancer.gov/Encyclopedia/pages/TCGA_Barcode/> for the
#' structure of the TCGA barcodes.
#'
#' @examples
#'
#' ## Find the TCGA cholangiocarcinoma project, which has 45 samples
#' human_projects <- available_projects()
#' proj_info <- subset(
#'     human_projects,
#'     project == "CHOL" & file_source == "tcga" &
#'         project_type == "data_sources"
#' )
#'
#' ## Create a RSE object at the gene level
#' rse_gene_CHOL <- create_rse(proj_info)
#'
#' ## Add the current GDC information
#' rse_gene_CHOL <- expand_tcga_gdc(rse_gene_CHOL)
#'
#' ## The new columns
#' gdc_cols <- grep("^gdc_current", colnames(colData(rse_gene_CHOL)))
#' colData(rse_gene_CHOL)[, gdc_cols]
#'
#' ## The GDC data release that was used
#' metadata(rse_gene_CHOL)$gdc_current
expand_tcga_gdc <- function(rse,
    fields = c(
        "demographic.sex_at_birth",
        "demographic.vital_status",
        "demographic.days_to_death",
        "diagnoses.age_at_diagnosis",
        "diagnoses.ajcc_pathologic_stage",
        "diagnoses.primary_diagnosis"
    ),
    gdc_url = getOption("recount3_gdc_url", "https://api.gdc.cancer.gov"),
    verbose = getOption("recount3_verbose", TRUE)) {
    .check_rse(rse)
    .check_flag(verbose)
    needed <- c("tcga.tcga_barcode", "tcga.gdc_cases.project.project_id")
    missing <- setdiff(needed, colnames(colData(rse)))
    if (length(missing) > 0) {
        cli::cli_abort(c(
            "{.arg rse} should be a TCGA project made by {.fn create_rse}.",
            "x" = "Its {.fn colData} lacks {.field {missing}}.",
            "i" = "Use {.code file_source == \"tcga\"} on the output of
            {.fn available_projects} to find the TCGA projects."
        ))
    }
    if (!is.character(gdc_url) || length(gdc_url) != 1 || is.na(gdc_url)) {
        cli::cli_abort(c(
            "{.arg gdc_url} should be a {.cls character} string.",
            "x" = "You supplied {.obj_type_friendly {gdc_url}}."
        ))
    }
    gdc_url <- sub("/+$", "", gdc_url)

    ## Check the fields against those of the current GDC data release
    fields <- .check_gdc_fields(fields, .gdc_case_fields(gdc_url))
    release <- .gdc_release(gdc_url)
    projects <- unique(as.character(rse$tcga.gdc_cases.project.project_id))
    projects <- projects[!is.na(projects)]
    if (verbose) {
        cli::cli_inform(c(
            "i" = "{format(Sys.time())} querying the GDC ({release}) for the
            current files and cases of {.val {projects}}."
        ))
    }

    ## Current STAR gene counts files, matched by aliquot barcode
    files <- .gdc_files(projects, gdc_url)
    aliquot <- as.character(rse$tcga.tcga_barcode)
    file_id <- files$file_id[match(aliquot, files$aliquot)]

    ## Current cases, matched by patient barcode
    cases <- .gdc_cases(projects, fields, gdc_url)
    patient <- substr(aliquot, 1, 12)
    m_case <- match(patient, cases$submitter_id)

    new <- S4Vectors::DataFrame(
        gdc_current.file_id = file_id,
        gdc_current.case_id = cases$case_id[m_case],
        check.names = FALSE
    )
    for (field in fields) {
        new[[paste0("gdc_current.", field)]] <- cases[[field]][m_case]
    }

    ## Report the samples that were not matched
    no_file <- is.na(file_id)
    if (verbose) {
        cli::cli_inform(c(
            "v" = "{sum(!no_file)} of {length(aliquot)} sample{?s} matched a
            current GDC {.val STAR - Counts} file by aliquot barcode."
        ))
    }
    if (any(no_file)) {
        gone <- unique(aliquot[no_file])
        cli::cli_inform(c(
            "!" = "{sum(no_file)} sample{?s} did not match: {length(gone)}
            aliquot{?s} {?is/are} no longer in the GDC {.val STAR - Counts}
            files: {.val {gone}}."
        ))
    }
    no_case <- is.na(m_case)
    if (any(no_case)) {
        cli::cli_inform(c(
            "!" = "{length(unique(patient[no_case]))} patient{?s} {?is/are} no
            longer a GDC case: {.val {unique(patient[no_case])}}."
        ))
    }
    has_diag <- any(grepl("^diagnoses\\.", fields))
    if (has_diag && any(cases$n_diagnoses_unused > 0)) {
        unused <- cases$submitter_id[cases$n_diagnoses_unused > 0 &
            cases$submitter_id %in% patient]
        if (length(unused) > 0) {
            cli::cli_inform(c(
                "!" = "{length(unused)} case{?s} ha{?s/ve} more than one
                diagnosis and none is the primary disease, so {?its/their}
                {.field diagnoses} fields are {.code NA}: {.val {unused}}."
            ))
        }
    }

    ## Replace the columns from a previous run
    old <- grepl("^gdc_current\\.", colnames(colData(rse)))
    if (any(old)) {
        if (verbose) {
            cli::cli_inform(c(
                "i" = "Replacing the {.field gdc_current} columns that were
                already in {.arg rse}."
            ))
        }
        colData(rse) <- colData(rse)[, !old, drop = FALSE]
    }
    colData(rse) <- cbind(colData(rse), new)
    S4Vectors::metadata(rse)$gdc_current <- list(
        gdc_url = gdc_url,
        data_release = release,
        date = Sys.time(),
        fields = fields
    )
    return(rse)
}

## Send a request to the GDC API and parse the JSON response. 'body' is a list
## for POST requests, or NULL for GET requests.
.gdc_request <- function(gdc_url, endpoint, body = NULL,
    call = rlang::caller_env()) {
    url <- paste0(gdc_url, "/", endpoint)
    res <- tryCatch(
        if (is.null(body)) {
            httr::GET(url, httr::timeout(120))
        } else {
            httr::POST(
                url,
                body = jsonlite::toJSON(body, auto_unbox = TRUE),
                httr::content_type_json(),
                httr::timeout(120)
            )
        },
        error = function(e) {
            cli::cli_abort(
                c(
                    "Could not connect to the GDC API at {.url {gdc_url}}.",
                    "i" = "Check your internet connection and the GDC status
                    at {.url https://gdc.cancer.gov}."
                ),
                parent = e,
                call = call
            )
        }
    )
    if (httr::http_error(res)) {
        cli::cli_abort(
            c(
                "The GDC API request to {.url {url}} failed.",
                "x" = "{httr::http_status(res)$message}.",
                "i" = "Check the GDC status at {.url https://gdc.cancer.gov}."
            ),
            call = call
        )
    }
    .gdc_parse(httr::content(res, as = "text", encoding = "UTF-8"))
}

.gdc_parse <- function(json) {
    jsonlite::fromJSON(json, flatten = TRUE)
}

## Query all the pages of the 'files' or 'cases' GDC endpoint
.gdc_hits <- function(gdc_url, endpoint, filters, fields, size = 5000,
    call = rlang::caller_env()) {
    hits <- list()
    from <- 0
    repeat {
        res <- .gdc_request(
            gdc_url,
            endpoint,
            body = list(
                filters = filters,
                fields = paste(fields, collapse = ","),
                format = "JSON",
                size = size,
                from = from
            ),
            call = call
        )
        hits[[length(hits) + 1]] <- res$data$hits
        from <- from + size
        if (from >= res$data$pagination$total) break
    }
    hits
}

## The GDC case fields of the current data release
.gdc_case_fields <- function(gdc_url, call = rlang::caller_env()) {
    .gdc_request(gdc_url, "cases/_mapping", call = call)$fields
}

## The current GDC data release, like "Data Release 44"
.gdc_release <- function(gdc_url, call = rlang::caller_env()) {
    status <- .gdc_request(gdc_url, "status", call = call)
    release <- status$data_release
    if (is.null(release)) {
        return(NA_character_)
    }
    sub(" - .*", "", release)
}

## Check that the fields are GDC case fields with one value per case
.check_gdc_fields <- function(fields, valid, arg = rlang::caller_arg(fields),
    call = rlang::caller_env()) {
    if (!is.character(fields) || anyNA(fields)) {
        cli::cli_abort(
            c(
                "{.arg {arg}} should be a {.cls character} vector of GDC case
                fields.",
                "x" = "You supplied {.obj_type_friendly {fields}}."
            ),
            call = call
        )
    }
    fields <- unique(fields)
    ## The ids are always added as gdc_current.case_id
    fields <- setdiff(fields, c("case_id", "submitter_id"))

    one_per_case <- !grepl(".", fields, fixed = TRUE) |
        grepl("^(demographic|diagnoses)\\.[^.]+$", fields)
    if (any(!one_per_case)) {
        cli::cli_abort(
            c(
                "{.arg {arg}} can only have case fields, {.field demographic.*}
                fields, and {.field diagnoses.*} fields.",
                "x" = "These fields can have more than one value per case:
                {.val {fields[!one_per_case]}}."
            ),
            call = call
        )
    }

    unknown <- fields[!fields %in% valid]
    if (length(unknown) > 0) {
        ## Fields renamed by the GDC since recount3 was made, and close matches
        renamed <- c(
            "demographic.gender" = "demographic.sex_at_birth",
            "diagnoses.vital_status" = "demographic.vital_status",
            "diagnoses.days_to_death" = "demographic.days_to_death",
            "diagnoses.tumor_stage" = "diagnoses.ajcc_pathologic_stage"
        )
        hints <- vapply(unknown, function(f) {
            if (f %in% names(renamed)) {
                return(renamed[[f]])
            }
            close <- valid[utils::adist(f, valid)[1, ] <= 2]
            if (length(close) == 0) NA_character_ else close[1]
        }, character(1))
        hints <- hints[!is.na(hints)]
        cli::cli_abort(
            c(
                "Not all {.arg {arg}} are current GDC case fields.",
                "x" = "Unknown field{?s}: {.val {unknown}}.",
                if (length(hints) > 0) {
                    c("i" = "Did you mean {.val {unname(hints)}} instead of
                    {.val {names(hints)}}?")
                },
                "i" = "See the GDC data dictionary at
                {.url https://docs.gdc.cancer.gov/Data_Dictionary/viewer/}."
            ),
            call = call
        )
    }
    fields
}

## The current STAR gene counts files of some GDC projects: one row per
## aliquot barcode, with the file UUIDs combined with "|"
.gdc_files <- function(projects, gdc_url, call = rlang::caller_env()) {
    filters <- list(op = "and", content = list(
        list(op = "in", content = list(
            field = "cases.project.project_id",
            value = I(projects)
        )),
        list(op = "=", content = list(
            field = "data_type",
            value = "Gene Expression Quantification"
        )),
        list(op = "=", content = list(
            field = "analysis.workflow_type",
            value = "STAR - Counts"
        ))
    ))
    hits <- .gdc_hits(
        gdc_url,
        "files",
        filters,
        c("file_id", "associated_entities.entity_submitter_id"),
        call = call
    )
    .gdc_files_table(hits)
}

.gdc_files_table <- function(hits) {
    pairs <- do.call(rbind, lapply(hits, function(h) {
        if (is.null(h) || NROW(h) == 0) {
            return(NULL)
        }
        aliquot <- lapply(h$associated_entities, function(a) {
            if (is.null(a) || NROW(a) == 0) {
                NA_character_
            } else {
                a$entity_submitter_id
            }
        })
        data.frame(
            aliquot = unlist(aliquot, use.names = FALSE),
            file_id = rep(h$file_id, lengths(aliquot))
        )
    }))
    if (is.null(pairs)) {
        return(data.frame(aliquot = character(0), file_id = character(0)))
    }
    pairs <- pairs[!is.na(pairs$aliquot), ]
    file_id <- tapply(pairs$file_id, pairs$aliquot, function(x) {
        paste(sort(unique(x)), collapse = "|")
    })
    data.frame(aliquot = names(file_id), file_id = as.character(file_id))
}

## The current cases of some GDC projects: one row per case with the fields
.gdc_cases <- function(projects, fields, gdc_url, call = rlang::caller_env()) {
    filters <- list(op = "in", content = list(
        field = "project.project_id",
        value = I(projects)
    ))
    query <- c("case_id", "submitter_id", fields)
    if (any(grepl("^diagnoses\\.", fields))) {
        query <- c(query, "diagnoses.diagnosis_is_primary_disease")
    }
    hits <- .gdc_hits(gdc_url, "cases", filters, unique(query), call = call)
    .gdc_cases_table(hits, fields)
}

.gdc_cases_table <- function(hits, fields) {
    hits <- hits[vapply(hits, NROW, integer(1)) > 0]
    diag_fields <- grep("^diagnoses\\.", fields, value = TRUE)
    other_fields <- setdiff(fields, diag_fields)
    tables <- lapply(hits, function(h) {
        res <- data.frame(
            case_id = h$case_id,
            submitter_id = h$submitter_id
        )
        for (f in other_fields) {
            res[[f]] <- if (f %in% colnames(h)) h[[f]] else NA
        }
        if (length(diag_fields) > 0) {
            diagnoses <- if ("diagnoses" %in% colnames(h)) {
                h$diagnoses
            } else {
                vector("list", nrow(h))
            }
            diag <- .gdc_primary_diagnosis(
                diagnoses,
                sub("^diagnoses\\.", "", diag_fields)
            )
            res[diag_fields] <- diag$values
            res$n_diagnoses_unused <- diag$unused
        } else {
            res$n_diagnoses_unused <- 0L
        }
        res
    })
    if (length(tables) == 0) {
        res <- data.frame(
            case_id = character(0),
            submitter_id = character(0),
            n_diagnoses_unused = integer(0)
        )
        for (f in fields) res[[f]] <- logical(0)
        return(res)
    }
    do.call(rbind, tables)
}

## For each case, the values of its primary diagnosis, or of its only
## diagnosis. 'unused' counts the diagnoses of the cases where none was used.
.gdc_primary_diagnosis <- function(diagnoses, fields) {
    picked <- lapply(diagnoses, function(d) {
        if (is.null(d) || NROW(d) == 0) {
            return(NULL)
        }
        if (NROW(d) == 1) {
            return(d)
        }
        primary <- if ("diagnosis_is_primary_disease" %in% colnames(d)) {
            d$diagnosis_is_primary_disease %in% TRUE
        } else {
            rep(FALSE, NROW(d))
        }
        if (sum(primary) == 1) d[primary, , drop = FALSE] else NULL
    })
    unused <- ifelse(
        vapply(picked, is.null, logical(1)),
        vapply(diagnoses, NROW, integer(1)),
        0L
    )
    values <- lapply(fields, function(f) {
        v <- lapply(picked, function(d) {
            if (is.null(d) || !f %in% colnames(d)) NA else d[[f]][1]
        })
        unlist(v, use.names = FALSE)
    })
    names(values) <- paste0("diagnoses.", fields)
    list(
        values = as.data.frame(values, check.names = FALSE),
        unused = as.integer(unused)
    )
}
