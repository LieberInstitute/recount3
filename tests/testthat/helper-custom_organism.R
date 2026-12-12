## Make a local recount3 directory for a custom organism, like the output of
## Monorail for an organism that recount3 doesn't provide. It re-uses the
## files for the DRP002835 human project and its ERCC annotation from
## inst/test_files, with the custom annotation code "Z011".
## Related to https://github.com/LieberInstitute/recount3/issues/16
make_custom_organism <- function(organism = "zebrafish", ann_ext = "Z011") {
    test_files <- system.file("test_files", package = "recount3", mustWork = TRUE)
    test_file <- function(pattern) {
        dir(test_files, pattern = pattern, full.names = TRUE)[1]
    }
    root <- file.path(tempfile("recount3_custom_"), "recount3")

    home <- file.path(root, organism, "data_sources", "sra")
    copy <- function(from, to_dir, to_file) {
        dir.create(to_dir, recursive = TRUE, showWarnings = FALSE)
        file.copy(from, file.path(to_dir, to_file))
    }
    ## The metadata files for the project and for the project home
    meta_dir <- file.path(home, "metadata", "35", "DRP002835")
    for (tag in c("recount_project", "sra", "recount_qc", "recount_seq_qc", "recount_pred")) {
        copy(
            test_file(paste0("_sra\\.", tag, "\\.DRP002835\\.MD\\.gz$")),
            meta_dir,
            paste0("sra.", tag, ".DRP002835.MD.gz")
        )
    }
    copy(
        test_file("_sra\\.recount_project\\.DRP002835\\.MD\\.gz$"),
        file.path(home, "metadata"),
        "sra.recount_project.MD.gz"
    )
    ## The gene and exon counts, and their annotation files
    for (type in c("gene_sums", "exon_sums")) {
        copy(
            test_file(paste0("_sra\\.", type, "\\.DRP002835\\.ERCC\\.gz$")),
            file.path(home, type, "35", "DRP002835"),
            paste0("sra.", type, ".DRP002835.", ann_ext, ".gz")
        )
        copy(
            test_file(paste0("_human\\.", type, "\\.ERCC\\.gtf\\.gz$")),
            file.path(root, organism, "annotations", type),
            paste0(organism, ".", type, ".", ann_ext, ".gtf.gz")
        )
    }
    root
}
