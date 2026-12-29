test_bfc <- recount3_cache(
    system.file(
        "test_files",
        package = "recount3",
        mustWork = TRUE
    )
)

url_DRP002835_meta <- locate_url(
    "DRP002835",
    "data_sources/sra"
)

test_that("Reading metadata files works", {
    meta <-
        read_metadata(file_retrieve(url_DRP002835_meta, bfc = test_bfc))
    expect_s3_class(meta, "data.frame")
    expect_equal(nrow(meta), 2)
    expect_equal(ncol(meta), 174)
    expect_error(read_metadata(NULL), "There are no metadata files to work with")
})

## Some files have issues, like the one reported at:
## https://github.com/LieberInstitute/recount3/issues/5
test_that("Incomplete metadata", {
    url <- locate_url(project = "SRP103067", project_home = "data_sources/sra", type = "metadata")
    metadata_files <- file_retrieve(url)
    expect_warning(read_metadata(metadata_files), "The following metadata files are empty and will be dropped")
})

test_that("The intron_sum_% typo of the mouse projects is fixed", {
    write_qc <- function(column) {
        qc <- data.frame(1:2, c("SRR1", "SRR2"), "SRP1", c(1.5, 2.5), c(10L, 20L))
        colnames(qc) <- c("rail_id", "external_id", "study", column, "intron_sum")
        f <- tempfile(fileext = ".MD.gz")
        con <- gzfile(f, "w")
        on.exit(close(con))
        write.table(qc, con, sep = "\t", quote = FALSE, row.names = FALSE)
        c("sra.recount_qc.SRP1.MD.gz" = f)
    }
    typo <- write_qc("Iintron_sum_%")
    right <- write_qc("intron_sum_%")
    expect_true("Iintron_sum_%" %in% strsplit(readLines(typo)[1], "\t")[[1]])

    ## It's not something that users need to know about
    expect_silent(meta <- read_metadata(typo))
    expect_equal(meta[["recount_qc.intron_sum_%"]], c(1.5, 2.5))
    expect_identical(meta, read_metadata(right))
})

test_that("Samples missing from recount_pred are kept", {
    write_md <- function(name, ids, ...) {
        md <- data.frame(rail_id = ids, external_id = paste0("SRR", ids), study = "SRP1", ...)
        f <- tempfile(fileext = ".MD.gz")
        con <- gzfile(f, "w")
        on.exit(close(con))
        write.table(md, con, sep = "\t", quote = FALSE, row.names = FALSE)
        setNames(f, paste0("sra.", name, ".SRP1.MD.gz"))
    }
    qc <- write_md("recount_qc", c(10L, 9L, 2L), x = 1:3)
    pred <- write_md("recount_pred", c(9L, 2L), type = c("rna-seq", "scrna-seq"))
    meta <- read_metadata(c(qc, pred))
    expect_equal(meta$external_id, c("SRR2", "SRR9", "SRR10"))
    expect_equal(meta$recount_qc.x, 3:1)
    expect_equal(meta$recount_pred.type, c("scrna-seq", "rna-seq", NA))
    ## But not the ones missing from the other files
    expect_equal(read_metadata(c(qc, write_md("recount_seq_qc", 9L, y = 1)))$external_id, "SRR9")
})
