## Combine the results of 05_run_checks.sh into results/<organism>.tsv and the
## list of projects with wrong counts in inst/extdata/wrong_counts_projects.csv
wrong <- lapply(c("human", "mouse"), function(organism) {
    projects <- read.delim(paste0("projects_", organism, ".tsv"),
        header = FALSE, col.names = c("project", "project_home")
    )
    res <- do.call(rbind, lapply(
        dir(file.path("checks", organism), pattern = "\\.tsv$", full.names = TRUE),
        read.delim,
        header = FALSE,
        col.names = c("project", "wrong", "genes", "samples", "n_samples"),
        colClasses = c(project = "character")
    ))
    ## Keep the successful check of each project, if any
    res <- res[order(is.na(res$wrong)), ]
    res <- res[!duplicated(res$project), ]
    res <- merge(projects, res, all.x = TRUE)
    res <- res[order(res$project_home, res$project), ]
    dir.create("results", showWarnings = FALSE)
    write.table(res, file.path("results", paste0(organism, ".tsv")),
        sep = "\t", quote = FALSE, row.names = FALSE
    )

    ## Affected projects had at least 27 of the 74 chrM gene counts wrong,
    ## while every other project had 0 or 1
    res <- res[!is.na(res$wrong) & res$wrong > 4, ]
    if (nrow(res) == 0) {
        return(NULL)
    }
    data.frame(organism = organism, project_home = res$project_home, project = res$project)
})
wrong <- do.call(rbind, wrong)
wrong <- wrong[order(wrong$organism, wrong$project), ]
write.csv(wrong, here::here("inst", "extdata", "wrong_counts_projects.csv"),
    row.names = FALSE, quote = FALSE
)
table(wrong$organism, substr(wrong$project, nchar(wrong$project), nchar(wrong$project)))
##          3   5
##   mouse 866 977
