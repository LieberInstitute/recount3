## Helper functions for warning about the projects whose gene and exon count
## files on the recount3 servers have wrong values for many genes, while their
## BigWig files are correct. This affects many mouse SRA projects from the
## original recount3 release with project IDs ending in 3 or 5 (1,843 projects
## found in December 2026; no human projects). The list of
## projects is at inst/extdata/wrong_counts_projects.csv and was made with the
## scripts in data-raw/wrong_counts_projects.
## See https://github.com/LieberInstitute/recount3/issues/62

## The projects with wrong gene and exon counts
.wrong_counts_projects <- function() {
    utils::read.csv(
        system.file(
            "extdata",
            "wrong_counts_projects.csv",
            package = "recount3",
            mustWork = TRUE
        )
    )
}

## Warn if the gene or exon counts of a project are wrong. Returns TRUE if it
## warned.
.warn_wrong_counts <- function(project, project_home, organism, type) {
    wrong <- .wrong_counts_projects()
    is_wrong <- any(
        wrong$organism == organism &
            wrong$project_home == project_home &
            wrong$project == project
    )
    if (!is_wrong) {
        return(invisible(FALSE))
    }
    cli::cli_warn(c(
        "The {type} counts of the {organism} project {.val {project}} have
        wrong values for many genes in the {.pkg recount3} files.",
        "i" = "Starting at some point of the chromosomes (in alphabetical
        order), many counts don't match the BigWig files, which are correct.
        This affects many {.pkg recount3} mouse SRA projects with IDs ending
        in 3 or 5.",
        "i" = "See {.url https://github.com/LieberInstitute/recount3/issues/62}
        for the details and any updates."
    ))
    invisible(TRUE)
}
