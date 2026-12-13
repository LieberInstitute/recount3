## For each project, compare the chrM gene counts of its first and last samples
## with the chrM coverage of their BigWig files. megadepth
## (https://github.com/ChristopherWilks/megadepth) computes the coverage over
## the regions of the chrM BED file from 03_chrM_bed.R, reading only that
## part of the remote BigWig files. megadepth needs to be in the PATH.
##
## Usage:
## Rscript 04_check_projects.R <organism> <annotation> <chrM.bed> <out.tsv> <projects.tsv>
## for example:
## Rscript 04_check_projects.R mouse M023 chrM_mouse.bed out.tsv projects_mouse.tsv
## Rscript 04_check_projects.R human G026 chrM_human.bed out.tsv projects_human.tsv
##
## projects.tsv has the project and project_home columns, without a header, as
## made by 02_project_lists.R. For each project, out.tsv gets one line with the
## columns: project, the number of chrM gene counts that don't match the
## BigWig files over the samples checked (NA if the check failed), the number
## of chrM genes compared per sample, the samples checked (or the error
## message), and the number of samples. The projects already in out.tsv are
## skipped, so the script can be run again to resume.

options(timeout = 3600)
args <- commandArgs(TRUE)
if (length(args) != 5) {
    stop("Usage: Rscript 04_check_projects.R <organism> <annotation> <chrM.bed> <out.tsv> <projects.tsv>")
}
org <- args[1]
ann <- args[2]
out <- args[4]
bed <- read.delim(args[3], header = FALSE, col.names = c("chr", "start", "end", "gene"))
projects <- read.delim(args[5], header = FALSE, col.names = c("project", "home"))
B <- paste0("https://recount-opendata.s3.amazonaws.com/recount3/release/", org)
done <- if (file.exists(out)) read.delim(out, header = FALSE)[[1]] else character(0)
tmp <- tempfile("md_")
dir.create(tmp)
bw_chrM <- function(url) {
    prefix <- file.path(tmp, "x")
    unlink(paste0(prefix, ".annotation.tsv"))
    status <- system2("megadepth", c(
        shQuote(url), "--annotation", shQuote(args[3]), "--op", "sum",
        "--no-annotation-stdout", "--prefix", shQuote(prefix)
    ), stdout = FALSE, stderr = FALSE)
    res_file <- paste0(prefix, ".annotation.tsv")
    if (status != 0 || !file.exists(res_file) || file.size(res_file) == 0) {
        return(NULL)
    }
    res <- read.delim(res_file, header = FALSE, col.names = c("chr", "start", "end", "sum"))
    m <- merge(bed, unique(res), by = c("chr", "start", "end"))
    if (nrow(m) != nrow(bed)) {
        return(NULL)
    }
    tapply(m$sum, m$gene, sum)
}
for (i in which(!projects$project %in% done)) {
    p <- projects$project[i]
    home <- projects$home[i]
    src <- basename(home)
    d <- substr(p, nchar(p) - 1, nchar(p))
    res <- tryCatch(
        {
            f <- tempfile(fileext = ".gz", tmpdir = tmp)
            download.file(sprintf(
                "%s/%s/gene_sums/%s/%s/%s.gene_sums.%s.%s.gz",
                B, home, d, p, src, p, ann
            ), f, quiet = TRUE, mode = "wb")
            g <- data.table::fread(f, skip = "gene_id", data.table = FALSE)
            unlink(f)
            rownames(g) <- g[[1]]
            g <- g[rownames(g) %in% bed$gene, -1, drop = FALSE]
            samples <- unique(colnames(g)[c(1, ncol(g))])
            stats <- vapply(samples, function(s) {
                n <- nchar(s)
                s2 <- if (src == "gtex") {
                    toupper(substr(s, n - 3, n - 2))
                } else {
                    toupper(substr(s, n - 1, n))
                }
                urls <- c(
                    sprintf("%s/%s/base_sums/%s/%s/%s/%s.base_sums.%s_%s.ALL.bw", B, home, d, p, s2, src, p, s),
                    sprintf("%s/%s/base_sums/%s/%s/%s/%s/%s.base_sums.%s_%s.ALL.bw", B, home, d, p, s2, s, src, p, s)
                )
                bw <- NULL
                for (u in urls) {
                    bw <- bw_chrM(u)
                    if (!is.null(bw)) break
                }
                if (is.null(bw)) {
                    return(c(NA, NA))
                }
                ids <- intersect(names(bw), rownames(g))
                c(sum(abs(g[ids, s] - bw[ids]) > 0.5), length(ids))
            }, numeric(2))
            c(sum(stats[1, ]), stats[2, 1], paste(samples, collapse = ","), ncol(g))
        },
        error = function(e) c(NA, NA, gsub("[\t\n]", " ", conditionMessage(e)), NA)
    )
    cat(p, res, sep = "\t", file = out, append = TRUE)
    cat("\n", file = out, append = TRUE)
}
