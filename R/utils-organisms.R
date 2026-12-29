## Helper functions for the organisms and annotations, so recount3 can work
## with custom organisms and annotations, such as the output of Monorail
## (https://github.com/langmead-lab/monorail-external) for an organism or an
## annotation that recount3 doesn't provide. Custom organisms and annotations
## only work with your own recount3_url: for the recount3 servers, the errors
## list the organisms and annotations that are available.
## See https://github.com/LieberInstitute/recount3/issues/16

## The organisms available from the recount3 servers
.recount3_organisms <- c("human", "mouse", "rat", "pig", "rabbit")

## The annotations available from the recount3 servers, with the annotation
## names as used by the R package and their codes in the file names
.builtin_annotations <- function(organism) {
    spikeins <- c(ercc = "ERCC", sirv = "SIRV")
    ext <- switch(organism,
        human = c(
            gencode_v26 = "G026",
            gencode_v29 = "G029",
            fantom6_cat = "F006",
            refseq = "R109",
            gencode_v50 = "G050",
            refseq_r202611 = "R202611",
            spikeins
        ),
        mouse = c(gencode_v23 = "M023", gencode_v25 = "M025", spikeins),
        ## rat, pig, and rabbit have a single main annotation from Ensembl
        rat = c(ensembl = "M105", spikeins),
        pig = c(ensembl = "MP11", spikeins),
        rabbit = c(ensembl = "MR20", spikeins),
        character(0)
    )
    data.frame(
        annotation = as.character(names(ext)),
        annotation_ext = unname(ext)
    )
}

## Check the organism. Like match.arg(), the default vector of organisms means
## "human", and unique partial matches are allowed for the recount3 organisms.
## Other organisms are allowed with your own recount3_url.
.check_organism <- function(organism, recount3_url,
    arg = rlang::caller_arg(organism), call = rlang::caller_env()) {
    if (identical(organism, .recount3_organisms)) {
        return(.recount3_organisms[1])
    }
    if (!is.character(organism) || length(organism) != 1 || is.na(organism) ||
        organism == "") {
        cli::cli_abort(
            c(
                "{.arg {arg}} should be the name of one organism, such as
                {.val human}.",
                "x" = "You supplied {.obj_type_friendly {organism}}."
            ),
            call = call
        )
    }
    i <- pmatch(organism, .recount3_organisms)
    if (!is.na(i)) {
        return(.recount3_organisms[i])
    }
    if (.recount3_server(recount3_url) != "other") {
        organisms <- .recount3_organisms
        cli::cli_abort(
            c(
                "{.arg {arg}} should be one of {.or {.val {organisms}}}.",
                "x" = "You supplied {.val {organism}}.",
                "i" = "Other organisms only work with your own
                {.arg recount3_url}, such as a local directory with the
                output of Monorail. See {.help recount3::annotation_options}."
            ),
            call = call
        )
    }
    if (!grepl("^[A-Za-z0-9_-]+$", organism)) {
        cli::cli_abort(
            c(
                "{.arg {arg}} should only have letters, numbers, {.val _}, or
                {.val -}, since it's part of the {.pkg recount3} file names.",
                "x" = "You supplied {.val {organism}}."
            ),
            call = call
        )
    }
    organism
}

## The annotations for an organism: the ones available from the recount3
## servers, plus custom ones when using your own recount3_url. Returns a
## data.frame() with the columns annotation, annotation_ext, source, version,
## genome, and documentation. The last 4 columns are only filled in for the
## custom annotations that describe them in their annotation_index file.
.annotation_table <- function(organism, recount3_url,
    call = rlang::caller_env()) {
    res <- .builtin_annotations(organism)
    res[c("source", "version", "genome", "documentation")] <-
        rep(list(rep(NA_character_, nrow(res))), 4)
    if (.recount3_server(recount3_url) == "other") {
        custom <- .custom_annotations(organism, recount3_url, call = call)
        custom <- custom[!custom$annotation %in% res$annotation &
            !custom$annotation_ext %in% res$annotation_ext, , drop = FALSE]
        res <- rbind(res, custom[, colnames(res)])
    }
    if (nrow(res) == 0) {
        cli::cli_abort(
            c(
                "Could not find any annotations for {.val {organism}} at
                {.file {recount3_url}}.",
                "i" = "Add a {.file {organism}/annotation_index} file that
                lists them, or the
                {.file {organism}/annotations/gene_sums/{organism}.gene_sums.<annotation_ext>.gtf.gz}
                files to a local {.arg recount3_url}. See
                {.help recount3::annotation_options}."
            ),
            call = call
        )
    }
    rownames(res) <- NULL
    res
}

## The custom annotations at your own recount3_url. They are read from the
## <organism>/annotation_index file, which is a tab-delimited file with the
## columns annotation and annotation_ext, and optionally the columns source,
## version, genome, and documentation. Without this file, the annotations of a
## local recount3_url are the ones with gene GTF files, named after their
## annotation_ext.
.custom_annotations <- function(organism, recount3_url,
    call = rlang::caller_env()) {
    index <- paste(recount3_url, organism, "annotation_index", sep = "/")
    is_url <- grepl("^https?://", recount3_url)
    if (is_url) {
        ## Choose cached values if they exist
        option_name <- paste0(
            "recount3_organism_", organism, "_annotations_URL_", recount3_url
        )
        cached <- getOption(option_name)
        if (!is.null(cached)) {
            return(cached)
        }
        res <- if (.url_status(index)$ok) {
            .read_annotation_index(index, call = call)
        } else {
            .read_annotation_index(NULL)
        }
        options(stats::setNames(list(res), option_name))
        return(res)
    }
    if (file.exists(index)) {
        return(.read_annotation_index(index, call = call))
    }
    gtfs <- dir(
        file.path(recount3_url, organism, "annotations", "gene_sums"),
        pattern = paste0("^", organism, "\\.gene_sums\\..+\\.gtf\\.gz$")
    )
    ext <- sub(
        paste0("^", organism, "\\.gene_sums\\.(.+)\\.gtf\\.gz$"),
        "\\1",
        gtfs
    )
    no_info <- rep(NA_character_, length(ext))
    data.frame(
        annotation = ext,
        annotation_ext = ext,
        source = no_info,
        version = no_info,
        genome = no_info,
        documentation = no_info
    )
}

## Read an annotation_index file. With NULL, it returns an empty table.
.read_annotation_index <- function(index, call = rlang::caller_env()) {
    cols <- c(
        "annotation",
        "annotation_ext",
        "source",
        "version",
        "genome",
        "documentation"
    )
    if (is.null(index)) {
        return(as.data.frame(
            stats::setNames(rep(list(character(0)), length(cols)), cols)
        ))
    }
    res <- utils::read.delim(
        index,
        colClasses = "character",
        check.names = FALSE
    )
    missing <- setdiff(cols[1:2], colnames(res))
    if (length(missing) > 0) {
        cli::cli_abort(
            c(
                "The annotation index file {.file {index}} should be a
                tab-delimited file with the columns {.val {cols[1:2]}}.",
                "x" = "It is missing the {.val {missing}} column{?s}."
            ),
            call = call
        )
    }
    for (col in setdiff(cols, colnames(res))) {
        res[[col]] <- rep(NA_character_, nrow(res))
    }
    res[, cols]
}

## Check the annotation. Like match.arg(), the default vector of annotations
## means the first one, and unique partial matches are allowed.
.check_annotation <- function(annotation, organism, recount3_url,
    arg = rlang::caller_arg(annotation), call = rlang::caller_env()) {
    choices <- .annotation_table(organism, recount3_url, call = call)$annotation
    if (identical(annotation, choices)) {
        return(choices[1])
    }
    i <- if (is.character(annotation) && length(annotation) == 1) {
        pmatch(annotation, choices)
    } else {
        NA
    }
    if (is.na(i)) {
        cli::cli_abort(
            c(
                "{.arg {arg}} should be one of {.or {.val {choices}}} for
                {.val {organism}}.",
                "x" = if (is.character(annotation) && length(annotation) == 1) {
                    "You supplied {.val {annotation}}."
                } else {
                    "You supplied {.obj_type_friendly {annotation}}."
                },
                "i" = if (.recount3_server(recount3_url) != "other") {
                    "Other annotations only work with your own
                    {.arg recount3_url}. See
                    {.help recount3::annotation_options}."
                }
            ),
            call = call
        )
    }
    choices[i]
}
