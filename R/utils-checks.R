## Helper functions for checking the inputs supplied by the user, as in
## .check_bfc(). 'arg' is the name of the argument and 'call' is used to name
## the function the user called in the error message.
## See https://github.com/LieberInstitute/recount3/issues/51

## Check that 'rse' is a RangedSummarizedExperiment object with the raw_counts
## assay, as made by create_rse()
.check_rse <- function(rse, arg = rlang::caller_arg(rse),
    call = rlang::caller_env()) {
    if (!methods::is(rse, "RangedSummarizedExperiment")) {
        cli::cli_abort(
            c(
                "{.arg {arg}} should be a
                {.cls RangedSummarizedExperiment} object made by
                {.fn create_rse}.",
                "x" = "You supplied {.obj_type_friendly {rse}}."
            ),
            call = call
        )
    }
    if (!"raw_counts" %in% SummarizedExperiment::assayNames(rse)) {
        cli::cli_abort(
            c(
                "{.arg {arg}} should have a {.val raw_counts} assay, like the
                objects made by {.fn create_rse}.",
                "x" = "Its assays are: {.val {SummarizedExperiment::assayNames(rse)}}."
            ),
            call = call
        )
    }
    invisible(rse)
}

## Check that 'x' is TRUE or FALSE
.check_flag <- function(x, arg = rlang::caller_arg(x),
    call = rlang::caller_env()) {
    if (!is.logical(x) || length(x) != 1 || is.na(x)) {
        cli::cli_abort(
            c(
                "{.arg {arg}} should be {.code TRUE} or {.code FALSE}.",
                "x" = "You supplied {.obj_type_friendly {x}}."
            ),
            call = call
        )
    }
    invisible(x)
}

## Check that 'x' is a single number
.check_number <- function(x, arg = rlang::caller_arg(x),
    call = rlang::caller_env()) {
    if (!is.numeric(x) || length(x) != 1 || is.na(x)) {
        cli::cli_abort(
            c(
                "{.arg {arg}} should be a single number.",
                "x" = "You supplied {.obj_type_friendly {x}}."
            ),
            call = call
        )
    }
    invisible(x)
}

## Check that the data.frame-like 'x' has the columns 'columns'
.check_columns <- function(x, columns, arg = rlang::caller_arg(x),
    call = rlang::caller_env()) {
    missing <- columns[!columns %in% colnames(x)]
    if (length(missing) > 0) {
        cli::cli_abort(
            c(
                "{.arg {arg}} is missing {cli::qty(missing)}th{?is/ese}
                column{?s}: {.val {missing}}.",
                "i" = "It should have the column{?s} {.val {columns}}."
            ),
            call = call
        )
    }
    invisible(x)
}
