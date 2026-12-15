test_bfc <- recount3_cache(
    system.file(
        "test_files",
        package = "recount3",
        mustWork = TRUE
    )
)

test_that("Creating an RSE works (ercc) - user friendly function", {
    rse_DRP002835_test_userfriendly <-
        create_rse(
            data.frame(
                project = "DRP002835",
                organism = "human",
                project_home = "data_sources/sra"
            ),
            annotation = "ercc",
            bfc = test_bfc
        )
    rse_DRP002835_test <-
        create_rse_manual(
            project = "DRP002835",
            annotation = "ercc",
            bfc = test_bfc
        )

    expect_equivalent(rse_DRP002835_test_userfriendly, rse_DRP002835_test)
})


test_that("Check non-standard recount3_url", {
    skip_if_no_test_server()
    test_url <- "http://snaptron.cs.jhu.edu/data/temp/recount3test"
    hp <- available_projects(
        recount3_url = test_url,
        available_homes = "data_sources/sra"
    )
    expect_equal(sort(hp$project), c("DRP004088", "ERP001942"))
    ## Using the homes_index file at this custom recount3_url
    expect_equal(available_projects(recount3_url = test_url), hp)

    proj_info <- subset(hp, project == "DRP004088")
    rse_gene_DRP004088 <- create_rse(proj_info, recount3_url = test_url)
    expect_equal(dim(rse_gene_DRP004088), c(63856L, 2L))
    expect_equal(
        S4Vectors::metadata(rse_gene_DRP004088)$recount3_url,
        test_url
    )
})

test_that("Samples without exon-exon junctions get counts of 0", {
    ## SRP187599 has 119 samples, but 6 of them have no exon-exon junction
    ## reads and are not in the jxn files.
    ## See https://github.com/LieberInstitute/recount3/issues/34
    expect_message(
        rse_jxn_SRP187599 <- create_rse_manual(
            "SRP187599",
            "data_sources/sra",
            type = "jxn",
            verbose = FALSE
        ),
        "6 samples have no exon-exon junction reads"
    )
    expect_equal(ncol(rse_jxn_SRP187599), 119L)
    expect_s4_class(assay(rse_jxn_SRP187599, "counts"), "dgTMatrix")
    no_jxn <- c(
        "SRR8671321", "SRR8671322", "SRR8671324",
        "SRR8671384", "SRR8671389", "SRR8671404"
    )
    jxn_reads <- Matrix::colSums(assay(rse_jxn_SRP187599, "counts"))
    expect_true(all(jxn_reads[no_jxn] == 0))
    expect_true(all(jxn_reads[!names(jxn_reads) %in% no_jxn] > 0))

    ## Keep only some samples, including one without exon-exon junction reads
    ## See https://github.com/LieberInstitute/recount3/issues/11
    some <- c(colnames(rse_jxn_SRP187599)[c(10, 2)], no_jxn[1])
    expect_message(
        rse_jxn_SRP187599_some <- create_rse_manual(
            "SRP187599",
            "data_sources/sra",
            type = "jxn",
            verbose = FALSE,
            samples = some
        ),
        "1 sample has no exon-exon junction reads"
    )
    expect_equal(colnames(rse_jxn_SRP187599_some), some)
    expect_equal(
        as.matrix(assay(rse_jxn_SRP187599_some, "counts")),
        as.matrix(assay(rse_jxn_SRP187599, "counts")[, some])
    )
})
