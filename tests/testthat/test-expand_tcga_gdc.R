## Offline tests use small GDC API responses written here, parsed like the
## real ones. The online test uses the TCGA CHOL project and is skipped when
## the GDC API is not available.

test_that(".check_gdc_fields() checks the fields", {
    valid <- c(
        "case_id", "submitter_id", "disease_type",
        "demographic.sex_at_birth", "demographic.vital_status",
        "diagnoses.age_at_diagnosis", "diagnoses.ajcc_pathologic_stage"
    )
    expect_equal(
        .check_gdc_fields(
            c("disease_type", "case_id", "demographic.sex_at_birth",
              "disease_type"),
            valid
        ),
        c("disease_type", "demographic.sex_at_birth")
    )
    expect_error(.check_gdc_fields(1, valid), "should be a <character>")
    expect_error(.check_gdc_fields(NA_character_, valid), "should be a")
    expect_error(
        .check_gdc_fields("diagnoses.treatments.treatment_type", valid),
        "more than one value per case"
    )
    expect_error(
        .check_gdc_fields("exposures.alcohol_history", valid),
        "more than one value per case"
    )
    ## A field renamed by the GDC, and a typo
    expect_error(
        .check_gdc_fields("demographic.gender", valid),
        "demographic.sex_at_birth"
    )
    expect_error(
        .check_gdc_fields("disease_typo", valid),
        "Did you mean \"disease_type\""
    )
})

test_that(".gdc_files_table() matches files to aliquots", {
    json <- '{"data": {"hits": [
        {"file_id": "f1", "associated_entities":
            [{"entity_submitter_id": "A1"}]},
        {"file_id": "f2", "associated_entities":
            [{"entity_submitter_id": "A2"}]},
        {"file_id": "f3", "associated_entities":
            [{"entity_submitter_id": "A2"}]},
        {"file_id": "f4", "associated_entities": []}
    ], "pagination": {"total": 4}}}'
    files <- .gdc_files_table(list(.gdc_parse(json)$data$hits))
    expect_equal(files$aliquot, c("A1", "A2"))
    expect_equal(files$file_id, c("f1", "f2|f3"))
    expect_equal(nrow(.gdc_files_table(list(list()))), 0L)
})

test_that(".gdc_cases_table() uses the primary diagnosis", {
    json <- '{"data": {"hits": [
        {"case_id": "c1", "submitter_id": "P1",
         "demographic": {"sex_at_birth": "female"},
         "diagnoses": [{"age_at_diagnosis": 100,
            "diagnosis_is_primary_disease": true}]},
        {"case_id": "c2", "submitter_id": "P2",
         "demographic": {"sex_at_birth": "male"},
         "diagnoses": [
            {"age_at_diagnosis": 200, "diagnosis_is_primary_disease": false},
            {"age_at_diagnosis": 300, "diagnosis_is_primary_disease": true}]},
        {"case_id": "c3", "submitter_id": "P3",
         "diagnoses": [
            {"age_at_diagnosis": 400, "diagnosis_is_primary_disease": false},
            {"age_at_diagnosis": 500, "diagnosis_is_primary_disease": false}]},
        {"case_id": "c4", "submitter_id": "P4"},
        {"case_id": "c5", "submitter_id": "P5",
         "diagnoses": [{"age_at_diagnosis": 600}]}
    ], "pagination": {"total": 5}}}'
    hits <- list(.gdc_parse(json)$data$hits)
    cases <- .gdc_cases_table(
        hits,
        c("demographic.sex_at_birth", "diagnoses.age_at_diagnosis",
          "diagnoses.ajcc_pathologic_stage")
    )
    expect_equal(cases$submitter_id, paste0("P", 1:5))
    expect_equal(
        cases$demographic.sex_at_birth,
        c("female", "male", NA, NA, NA)
    )
    ## The primary diagnosis, or the only one
    expect_equal(
        cases$diagnoses.age_at_diagnosis,
        c(100, 300, NA, NA, 600)
    )
    ## A field that no case has
    expect_true(all(is.na(cases$diagnoses.ajcc_pathologic_stage)))
    ## P3 has two diagnoses and none is the primary disease
    expect_equal(cases$n_diagnoses_unused, c(0L, 0L, 2L, 0L, 0L))

    ## Without diagnoses fields
    cases <- .gdc_cases_table(hits, "demographic.sex_at_birth")
    expect_equal(colnames(cases), c(
        "case_id", "submitter_id", "demographic.sex_at_birth",
        "n_diagnoses_unused"
    ))
})

test_that("expand_tcga_gdc() checks its input", {
    test_bfc <- recount3_cache(
        system.file("test_files", package = "recount3", mustWork = TRUE)
    )
    rse_sra <- create_rse_manual(
        project = "DRP002835",
        annotation = "ercc",
        bfc = test_bfc,
        verbose = FALSE
    )
    expect_error(expand_tcga_gdc(rse_sra), "should be a TCGA project")
    expect_error(expand_tcga_gdc(1), "RangedSummarizedExperiment")
    expect_error(
        expand_tcga_gdc(rse_sra, verbose = NA),
        "should be `TRUE` or `FALSE`"
    )
})

test_that("expand_tcga_gdc() adds the current GDC data", {
    gdc_up <- tryCatch(
        !httr::http_error(httr::GET(
            "https://api.gdc.cancer.gov/status",
            httr::timeout(20)
        )),
        error = function(e) FALSE
    )
    skip_if_not(gdc_up, "The GDC API is not available")

    hp <- available_projects()
    proj_info <- subset(
        hp,
        project == "CHOL" & file_source == "tcga" &
            project_type == "data_sources"
    )
    rse <- create_rse(proj_info, verbose = FALSE)

    expect_message(
        rse_gdc <- expand_tcga_gdc(rse, verbose = FALSE),
        "TCGA-W5-AA2R-01A-11R-A41I-07"
    )
    new <- c(
        "gdc_current.file_id", "gdc_current.case_id",
        "gdc_current.demographic.sex_at_birth",
        "gdc_current.demographic.vital_status",
        "gdc_current.demographic.days_to_death",
        "gdc_current.diagnoses.age_at_diagnosis",
        "gdc_current.diagnoses.ajcc_pathologic_stage",
        "gdc_current.diagnoses.primary_diagnosis"
    )
    expect_equal(
        setdiff(colnames(colData(rse_gdc)), colnames(colData(rse))),
        new
    )
    expect_equal(sum(!is.na(rse_gdc$gdc_current.file_id)), 44L)
    expect_true(all(!is.na(rse_gdc$gdc_current.case_id)))
    ## The recount3 file UUIDs are no longer at the GDC
    expect_false(any(rse_gdc$external_id %in% rse_gdc$gdc_current.file_id))
    ## Sex agrees with the GDC data from 2019
    expect_equal(
        tolower(rse_gdc$gdc_current.demographic.sex_at_birth),
        tolower(rse_gdc$tcga.gdc_cases.demographic.gender)
    )
    gdc_meta <- S4Vectors::metadata(rse_gdc)$gdc_current
    expect_match(gdc_meta$data_release, "^Data Release")
    expect_equal(gdc_meta$fields, sub("^gdc_current\\.", "", new[-(1:2)]))

    ## Running it again replaces the columns
    rse_gdc2 <- expand_tcga_gdc(
        rse_gdc,
        fields = "disease_type",
        verbose = FALSE
    )
    expect_equal(
        grep("^gdc_current", colnames(colData(rse_gdc2)), value = TRUE),
        c(new[1:2], "gdc_current.disease_type")
    )

    ## A field renamed by the GDC since recount3 was made
    expect_error(
        expand_tcga_gdc(rse, fields = "demographic.gender", verbose = FALSE),
        "demographic.sex_at_birth"
    )
})
